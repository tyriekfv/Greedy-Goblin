-- Greedy Goblin: prices in item tooltips: market value, lowest listing, sales, what you paid and what to do with it.
-- Same prices as the lists and the bag letters (this realm's; only sales per day are TSM's region figure).
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local FRESH = 3 * 3600   -- an older market scan doesn't say what is listed now
local LOOK = { AH = "Post it", V = "Sell to a merchant", DE = "Disenchant" }

local function Cheapest(ladder) return tonumber(tostring(ladder or ""):match("^(%d+):")) end

-- { { label, value }, ... } for one item. key: its ending (Endings.lua), bound: soulbound
function ns.TooltipLines(id, key, bound)
    local out = {}
    local name, _, _, _, _, _, _, _, _, _, _, _, _, bind = GetItemInfo(id)
    if not name then return out end
    local function Add(label, value) table.insert(out, { label, value }) end
    if not bound and bind ~= 1 then
        local market
        if key then market = ns.EndingValue(id, key) else market = ns.ValueOf(id) end
        if market then Add("Market value, your realm", ns.Money(math.floor(market + 0.5))) end
        local scan = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
        local it = scan and scan.items and scan.items[id]
        local at = it and it.t or scan and scan.time or 0
        if time() - at < FRESH then
            local low
            if key then low = it and it.v and Cheapest(it.v[key]) else low = it and it.min end
            if low then Add("Lowest, " .. ns.AgoText(at), ns.Money(low))
            elseif market then Add("Lowest, " .. ns.AgoText(at), "none listed") end
        elseif not key and ns.HasTSM() then
            local low = ns.TsmPrice("DBMinBuyout", id)
            if low then Add("Lowest, from TSM", ns.Money(low)) end
        end
        local _, perDay = ns.SalesOf(id)
        if market and perDay then Add("Sold per day, region", perDay >= 10 and string.format("%d", perDay + 0.5) or string.format("%.1f", perDay)) end
    end
    local paid = ns.PaidFor(id)
    if paid then Add("You paid, average", ns.Money(paid)) end
    if ns.Settings().keep[id] then Add("Best use", "you keep it")
    elseif ns.ForCrafting(id) then Add("Best use", "for a craft you planned")
    else
        local use, each = ns.BestUse(id, key, bound or bind == 1)
        if use then Add("Best use: " .. LOOK[use], ns.Money(math.floor(each + 0.5)) .. " each") end
    end
    return out
end

local cache, cachedAt = {}, 0
local function Lines(link, id, bound)
    if GetTime() - cachedAt > 5 then cache, cachedAt = {}, GetTime() end
    local k = link .. (bound and "b" or "")
    if not cache[k] then cache[k] = ns.TooltipLines(id, ns.PricedEnding(link), bound) end
    return cache[k]
end

-- the game hides some values from addons in fights: those can't be used
local function Hidden(v) return issecretvalue and issecretvalue(v) or false end
-- the item's full link. In the bags the tooltip's own link can come without the ending ("of the Bear"), which decides the
-- price: then the item itself and the tooltip are asked
local function FullLink(tip, data)
    local own = type(data.hyperlink) == "string" and data.hyperlink or nil
    if own and ns.EndingOf(own) then return own end
    local function Try(f, ...)
        if not f then return end
        local ok, a, b = pcall(f, ...)
        local link = ok and (type(b) == "string" and b or a) or nil
        if type(link) == "string" and not Hidden(link) and ns.ItemIDFromLink(link) == data.id and ns.EndingOf(link) then return link end
    end
    local I = C_Item or {}
    return data.guid and Try(I.GetItemLinkByGUID, data.guid)
        or data.guid and Try(I.GetItemLocation and I.GetItemLink and function(guid) return I.GetItemLink(I.GetItemLocation(guid)) end, data.guid)
        or Try(TooltipUtil and TooltipUtil.GetDisplayedItem, tip) or own or "item:" .. data.id
end
local function Fill(tip, data)
    if ns.dormant or not ns.charKey or not ns.Settings().tooltip then return end
    if tip ~= GameTooltip and tip ~= ItemRefTooltip then return end
    if not data or Hidden(data.id) or Hidden(data.hyperlink) or Hidden(data.guid) or type(data.id) ~= "number" then return end
    local link = FullLink(tip, data)
    local bound = false
    if data.guid and C_Item and C_Item.GetItemLocation and C_Item.IsBound then   -- an item you hold
        local loc = C_Item.GetItemLocation(data.guid)
        -- only when it is this very item, and one that can be soulbound at all
        bound = loc and C_Item.DoesItemExist(loc) and C_Item.GetItemID(loc) == data.id and (select(14, GetItemInfo(data.id)) or 0) ~= 0
            and C_Item.IsBound(loc) or false
    end
    local lines = Lines(link, data.id, bound)
    if #lines == 0 then return end
    tip:AddLine(" ")
    tip:AddLine("Greedy Goblin", 0.2, 0.8, 0.5)
    for _, l in ipairs(lines) do tip:AddDoubleLine(l[1], l[2], 0.75, 0.75, 0.75, 1, 1, 1) end
end
-- an error here must never break the game's tooltips: told once, then quiet
local told = false
local function Safe(tip, data)
    local ok, err = pcall(Fill, tip, data)
    if not ok and not told then told = true; print("|cffff4444Greedy Goblin|r tooltip error: " .. tostring(err)) end
end

ns.On("PLAYER_LOGIN", function()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, Safe)
    end
end)
