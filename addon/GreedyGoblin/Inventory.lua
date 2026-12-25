-- Greedy Goblin: bags, bank, character location, auction mails
local _, ns = ...
local Char, ItemIDFromLink = ns.Char, ns.ItemIDFromLink

---------------------------------------------------------------------------
-- Containers
---------------------------------------------------------------------------
local GetNumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
local GetSlotLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink

-- the bags carried: backpack, bags and the reagent bag
function ns.BagList()
    local out = {}
    for b = 0, (NUM_BAG_SLOTS or 4) do table.insert(out, b) end
    local reagents = Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag
    if reagents then table.insert(out, reagents) end
    return out
end
-- the bank: tabs on WoW Forever, a bank window with bank bags on older clients
local function BankList()
    local out, index = {}, Enum and Enum.BagIndex
    for i = 1, 9 do
        local tab = index and index["CharacterBankTab_" .. i]
        if tab then table.insert(out, tab) end
    end
    if #out > 0 then return out end
    out[1] = BANK_CONTAINER or -1
    local first = (NUM_BAG_SLOTS or 4) + 1
    for b = first, first + (NUM_BANKBAGSLOTS or 6) - 1 do table.insert(out, b) end
    return out
end

local function SlotCount(bag, slot)   -- count, soulbound
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        return info and info.stackCount or 0, info and info.isBound or false, info and info.hasNoValue
    end
    local _, count = GetContainerItemInfo(bag, slot)
    return count or 0, false
end

-- items = { [id] = count }, bound = { [id] = true } for items with a soulbound copy (they can't be sold on the AH)
local function ScanBags(bagList)
    local items, bound = {}, {}
    for _, bag in ipairs(bagList) do
        local n = GetNumSlots(bag) or 0
        for slot = 1, n do
            local id = ItemIDFromLink(GetSlotLink(bag, slot))
            if id then
                local count, isBound, noValue = SlotCount(bag, slot)
                if noValue == true and ns.RefusedByMerchant then ns.RefusedByMerchant(id) end
                items[id] = (items[id] or 0) + count
                if isBound then bound[id] = true end
            end
        end
    end
    return items, bound
end

function ns.ScanInventory()
    if ns.GameGone() then return end
    local c = Char()
    c.bags, c.bound = ScanBags(ns.BagList())
    c.money = GetMoney()
    c.canDE = (IsPlayerSpell and IsPlayerSpell(13262)) or false   -- Disenchant: plan.ps1 drafts disenchant buys only then
    c.bagsScanned = time()
    pcall(ns.CountBankMaterials)
end

local bankOpen = false
local function ScanBank()
    if not bankOpen then return end    -- the game also reports bank changes at login, when nothing of the bank can be read
    local c = Char()
    c.bank = ScanBags(BankList())
    c.bankScanned = time()
end

-- how many crafting materials (of any character's recipes) are in this character's bank: the game knows that without a visit
function ns.CountBankMaterials()
    local Count = C_Item and C_Item.GetItemCount or GetItemCount
    if not Count then return end
    local c, seen = Char(), {}
    c.bank = c.bank or {}
    for _, x in pairs(GreedyGoblinDB.chars) do
        for _, p in pairs(x.professions or {}) do
            for _, r in ipairs(p.recipes or {}) do
                for _, g in ipairs(r.reagents) do
                    if not seen[g.id] then
                        seen[g.id] = true
                        local all, bags = Count(g.id, true, false, true), Count(g.id)
                        if all and bags then c.bank[g.id] = all > bags and all - bags or nil end
                    end
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Location: last known position of the character (zone, subzone, map coords).
-- Updated on zone changes and before every save; reaches disk on /reload or logout,
-- so it is "where the character was at the last save", not live.
---------------------------------------------------------------------------
function ns.ScanLocation()
    local loc = {
        zone = GetRealZoneText and GetRealZoneText() or nil,
        subZone = GetSubZoneText and GetSubZoneText() or nil,
        t = time(),
    }
    if loc.subZone == "" then loc.subZone = nil end
    if IsInInstance then
        local inInst, kind = IsInInstance()
        if inInst then loc.instance = kind end   -- "party" | "raid" | "pvp" | "arena" | "scenario"
    end
    if C_Map and C_Map.GetBestMapForUnit then
        local mapID = C_Map.GetBestMapForUnit("player")
        if mapID then
            loc.mapID = mapID
            local info = C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
            if info and info.name then loc.map = info.name end
            -- nil inside instances: the game hides coordinates there
            local pos = C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(mapID, "player")
            if pos then
                local x, y = pos:GetXY()
                if x and y and (x > 0 or y > 0) then
                    loc.x = math.floor(x * 1000 + 0.5) / 10   -- percent, 1 decimal, like /way
                    loc.y = math.floor(y * 1000 + 0.5) / 10
                end
            end
        end
    end
    Char().location = loc
end

function ns.LocationText(loc)
    if not loc then return "unknown" end
    local s = loc.zone or loc.map or "?"
    if loc.subZone then s = s .. " - " .. loc.subZone end
    if loc.x then s = s .. string.format(" (%.1f, %.1f)", loc.x, loc.y) end
    return s
end

---------------------------------------------------------------------------
-- Own AH results, read from the mailbox while it is open (no automation:
-- we only read mail headers/invoices the game already shows). Stored in
-- GreedyGoblinDB.mySales: { kind = sold|bought|expired|cancelled, item, qty, price (total
-- buyout), net, t (approx. time the mail arrived), exp (mail expiry), char }.
---------------------------------------------------------------------------
local MAIL_LIFE = 30 * 86400
local function SubjectPattern(fmt)   -- "Auction expired: %s" -> "^Auction expired: (.+)$"
    if type(fmt) ~= "string" then return nil end
    local p = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", "(.+)")
    return "^" .. p .. "$"
end

local function SameSale(a, b)
    return a.kind == b.kind and a.item == b.item and a.price == b.price and a.qty == b.qty
        and math.abs((a.exp or 0) - (b.exp or 0)) < 600
end

local function ScanMail()
    if not GetInboxNumItems or not GetInboxHeaderInfo then return end
    local log = GreedyGoblinDB.mySales or {}
    GreedyGoblinDB.mySales = log
    local pats = { expired = SubjectPattern(AUCTION_EXPIRED_MAIL_SUBJECT), cancelled = SubjectPattern(AUCTION_REMOVED_MAIL_SUBJECT) }
    local now, nBefore, found = time(), #log, {}
    for i = 1, (GetInboxNumItems() or 0) do
        local _, _, _, subject, money, _, daysLeft = GetInboxHeaderInfo(i)
        local e
        local ok, invType, itemName, player, bid, buyout, _, consignment, _, _, _, count = false
        if GetInboxInvoiceInfo then
            ok, invType, itemName, player, bid, buyout, _, consignment, _, _, _, count = pcall(GetInboxInvoiceInfo, i)
        end
        if ok and invType == "seller" and itemName then
            e = { kind = "sold", item = itemName, qty = count or 1, price = buyout or bid, net = money, cut = consignment }
        elseif ok and invType == "buyer" and itemName then
            e = { kind = "bought", item = itemName, qty = count or 1, price = buyout or bid }
        elseif type(subject) == "string" then
            for kind, p in pairs(pats) do
                local name = p and subject:match(p)
                if name then
                    e = { kind = kind, item = name }
                    if GetInboxItem then   -- returned item: count is the 4th value on new clients, 3rd on old ones
                        local r = { GetInboxItem(i, 1) }
                        e.qty = (#r >= 6 and r[4]) or r[3]
                    end
                    e.id = GetInboxItemLink and ItemIDFromLink(GetInboxItemLink(i, 1))
                end
            end
        end
        if e then
            e.exp = math.floor(now + (daysLeft or 0) * 86400)
            table.insert(found, e)
        end
    end
    -- add only mails not logged by an earlier scan (identical sales in one scan are all kept)
    local added = 0
    for k, e in ipairs(found) do
        local inScan, inLog = 0, 0
        for j = 1, k do if SameSale(found[j], e) then inScan = inScan + 1 end end
        for j = math.max(1, nBefore - 500), nBefore do if SameSale(log[j], e) then inLog = inLog + 1 end end
        if inScan > inLog then
            e.t = e.exp - MAIL_LIFE; e.char = ns.charKey
            table.insert(log, e); added = added + 1
        end
    end
    while #log > 3000 do table.remove(log, 1) end
    if added > 0 then
        print(string.format("|cff33ff99Greedy Goblin|r logged %d new auction mail(s) (sales/expired); /reload or logout saves them", added))
    end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
-- one function value each, so Soon() can coalesce bursts of events
local function SafeScanMail() pcall(ScanMail) end
local function SafeScanLocation() pcall(ns.ScanLocation) end

ns.On("PLAYER_LOGIN", function()
    ns.ScanInventory()
    pcall(ns.ScanLocation)
end)
ns.On("PLAYER_LOGOUT", function()
    if ns.GameGone() then return end
    pcall(ns.ScanInventory)
    pcall(ns.ScanLocation)
end)
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "PLAYER_MONEY" }) do
    ns.On(e, function() ns.Soon(ns.ScanInventory) end)
end
ns.On("BANKFRAME_OPENED", function() bankOpen = true end)
ns.On("BANKFRAME_CLOSED", function() bankOpen = false end)
for _, e in ipairs({ "BANKFRAME_OPENED", "PLAYERBANKSLOTS_CHANGED" }) do
    ns.On(e, function() ns.Soon(ScanBank) end)
end
for _, e in ipairs({ "MAIL_SHOW", "MAIL_INBOX_UPDATE" }) do
    ns.On(e, function() ns.Soon(SafeScanMail) end)
end
for _, e in ipairs({ "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_ENTERING_WORLD" }) do
    ns.On(e, function() ns.Soon(SafeScanLocation) end)
end
