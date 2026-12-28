-- Greedy Goblin: the Crafting tab. What a craft really earns:
--   materials  what the whole amount costs now: listing by listing from the last scan, a merchant when that is cheaper, or
--              made by yourself when that is cheaper. What you own counts at the same price (you could sell it instead)
--   income     the realm's market value, never a lone dear listing; less the cut and deposits. Or a merchant, or disenchanting
--   speed      how long the crafts take to sell, behind everything already listed cheaper
-- Works on the recipes of all your characters, read when a profession window is opened (Professions.lua). Fills the queue, buys nothing by itself.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local Settings, Money = ns.Settings, ns.Money
local ui = ns.ui
local C, W, Box, Text, FlatButton, List, Page = ui.C, ui.W, ui.Box, ui.Text, ui.FlatButton, ui.List, ui.Page
local GREEN, RED, GREY = "|cff5fd38d", "|cffff8a65", "|cffaaaaaa"
local FRESH, SLOW, DEEP = 3 * 3600, 3, 3     -- seconds a scan counts as current; days; how many crafts deep materials are made
local KEEP = 86400                           -- materials queued for a craft are not posted or sold by a plan this long

local function Tsm(src, id) return ns.HasTSM() and ns.TsmPrice(src, id) or nil end
local function Latest() return GreedyGoblinDB.market and GreedyGoblinDB.market.latest end

-- materials of a planned craft: left alone by Make a plan and the bag letters for a day
function ns.ForCrafting(id)
    local t = ns.TradeQueue().craft
    t = t and t[id]
    return t and time() - t < KEEP or false
end
function ns.KeepForCrafting(id)
    local q = ns.TradeQueue()
    q.craft = q.craft or {}
    q.craft[id] = time()
end

---------------------------------------------------------------------------
-- Materials
---------------------------------------------------------------------------
local function Made(r) return ((r.minMade or 1) + (r.maxMade or r.minMade or 1)) / 2 end

-- the recipes of all your characters, each once: { { r, who, prof } }. The character you play comes first, then the higher skill.
-- only: just this character's. all: enchants too, which make no item
local function Known(only, all)
    local books, out, seen = {}, {}, {}
    for name, c in pairs(GreedyGoblinDB.chars or {}) do
        if not only or name == only then
            for prof, p in pairs(c.professions or {}) do table.insert(books, { who = name, prof = prof, rank = p.rank or 0, recipes = p.recipes or {} }) end
        end
    end
    table.sort(books, function(a, b)
        if (a.who == ns.charKey) ~= (b.who == ns.charKey) then return a.who == ns.charKey end
        if a.rank ~= b.rank then return a.rank > b.rank end
        if a.who ~= b.who then return a.who < b.who end
        return a.prof < b.prof
    end)
    for _, book in ipairs(books) do
        for _, r in ipairs(book.recipes) do
            if (r.output or all) and #r.reagents > 0 and not seen[r.id] then seen[r.id] = true; table.insert(out, { r = r, who = book.who, prof = book.prof }) end
        end
    end
    return out
end
local function Who(name) return (name:match("^[^-]+")) or name end   -- without the realm

-- known recipes by what they make; the second result says who knows them
local function Makers()
    local out, who = {}, {}
    for _, k in ipairs(Known()) do if not out[k.r.output] then out[k.r.output], who[k.r.output] = k.r, k.who end end
    return out, who
end

-- how many of an item all your characters hold, in bags and bank (as last seen on each)
local function Owned(id)
    local n = 0
    for _, c in pairs(GreedyGoblinDB.chars or {}) do n = n + (c.bags and c.bags[id] or 0) + (c.bank and c.bank[id] or 0) end
    return n
end

-- qty of one item from the auction house and a merchant, whichever is cheaper for each unit.
-- { cost, ah = units, vendor = units, top = dearest AH price, short = not enough listed }, or nil: no price known
local function Buy(id, qty)
    local shop, m = Tsm("VendorBuy", id), Latest()
    local it = m and time() - (m.time or 0) < FRESH and m.items[id]
    local b = { cost = 0, ah = 0, vendor = 0 }
    local left = qty
    local function Take(n, price) b.cost, b.ah, b.top, left = b.cost + n * price, b.ah + n, price, left - n end
    if it then
        local listed, last = it.q or 0, nil
        for _, t in ipairs(ns.Ladder(it.ladder)) do
            if left <= 0 or shop and t[1] >= shop then break end
            Take(math.min(left, t[2]), t[1])
            last = t[1]
        end
        -- the scan keeps the cheapest prices only: the rest costs at least the last one
        if left > 0 and not shop and last then b.short = listed < qty; Take(left, last) end
    end
    if left > 0 and shop then b.cost, b.vendor, left = b.cost + left * shop, left, 0 end
    if left > 0 then
        local price = Tsm("DBMinBuyout", id) or ns.ValueOf(id)
        if not price then return nil end
        b.short = m and time() - (m.time or 0) < FRESH or nil   -- the scan is new and has none
        Take(left, math.floor(price + 0.5))
    end
    return b
end

-- the cheapest way to get qty of an item: { id, qty, cost, buy = Buy() } or { id, qty, cost, make = recipe, times, parts }
local function Get(id, qty, makers, deep, seen)
    local b = Buy(id, qty)
    local best = b and { id = id, qty = qty, cost = b.cost, buy = b }
    local r = deep < DEEP and not seen[id] and makers[id]
    if r then
        seen[id] = true
        local times = math.ceil(qty / Made(r))
        local cost, parts = 0, {}
        for _, g in ipairs(r.reagents) do
            local part = Get(g.id, g.qty * times, makers, deep + 1, seen)
            if not part then cost = nil break end
            cost = cost + part.cost
            table.insert(parts, part)
        end
        seen[id] = nil
        if cost and (not best or cost < best.cost) then best = { id = id, qty = qty, cost = cost, make = r, times = times, parts = parts } end
    end
    return best
end

---------------------------------------------------------------------------
-- What a craft brings
---------------------------------------------------------------------------
-- { use = "ah" | "vendor" | "de", net, each, sells (days), perDay } for qty of an item; nil: not known (yet)
local function Income(id, qty, noAuction)
    local name, _, quality, _, _, _, _, _, _, _, sell, class, _, bind = GetItemInfo(id)
    if not name then return nil end
    sell = sell or 0
    local best = sell > 0 and { use = "vendor", net = sell * qty, each = sell, sells = 0 } or nil
    if (class == 2 or class == 4) and quality and quality >= 2 and quality <= 4 and ns.AnyoneDisenchants() then
        local de = Tsm("Destroy", id)
        if de and de * (1 - ns.AH_CUT) * qty > (best and best.net or 0) then best = { use = "de", net = de * (1 - ns.AH_CUT) * qty, each = de, sells = 0 } end
    end
    local market = bind ~= 1 and not noAuction and ns.ValueOf(id)
    if market then
        local m = Latest()
        local it = m and time() - (m.time or 0) < FRESH and m.items[id] or nil
        local ladder = it and not it.v and ns.Ladder(it.ladder) or {}
        -- the price fell and TSM is behind: what the others really ask
        local price = ns.ResaleValue(id, ns.DroppedTo(id, ladder, market) or market)
        local net = ns.PostNet(id, qty, sell, price)
        if net > (best and best.net or 0) then
            local _, perDay = ns.SalesOf(id)
            local ahead = it and ns.BelowMarket(it, ladder, price) or 0
            best = { use = "ah", net = net, each = price, perDay = perDay, sells = perDay and perDay > 0 and (ahead + qty) / perDay or nil }
        end
    end
    return best
end

-- for the skill-up plan (Skillup.lua)
function ns.Material(id, qty) return Get(id, qty, Makers(), 1, {}) end
ns.CraftIncome, ns.OwnedByAll = Income, Owned

-- one recipe, n times: { r, n, id, parts, cost, income, profit, margin (%), good }. cost / income nil: not known
function ns.CraftValue(r, n, makers)
    makers = makers or Makers()
    local e = { r = r, n = n, id = r.output, parts = {}, cost = 0 }
    for _, g in ipairs(r.reagents) do
        local part = Get(g.id, g.qty * n, makers, 1, r.output and { [r.output] = true } or {})
        table.insert(e.parts, part or { id = g.id, qty = g.qty * n })
        e.cost = part and e.cost and e.cost + part.cost or nil
    end
    e.income = r.output and Income(r.output, Made(r) * n)
    if e.cost and e.income then
        e.profit = math.floor(e.income.net - e.cost + 0.5)
        e.margin = e.cost > 0 and e.profit / e.cost * 100 or nil
        e.good = e.profit > 0 and (e.margin or 100) >= (tonumber(Settings().minRoi) or 15) and e.income.sells ~= nil and e.income.sells <= SLOW
    end
    return e
end

-- how many are worth making now: the most profit in all, for what sells in part of a day (setting gapDay), what you hold counted
function ns.CraftMost(r)
    local makers, best, most = Makers(), 0, 0
    local _, perDay = ns.SalesOf(r.output)
    local room = math.floor((perDay or 0) * (tonumber(Settings().gapDay) or 50) / 100) - ns.Holding(r.output)
    for n = 1, 100 do
        local e = ns.CraftValue(r, n, makers)
        if not e.profit or e.income.use == "ah" and Made(r) * n > math.max(1, room) or e.income.use == "de" and n > 20 then break end   -- 20: the dust must sell too
        if e.profit > most then best, most = n, e.profit elseif e.profit < most then break end
    end
    return best, most
end

-- every known recipe of your characters that makes something to sell. sort: "profit" | "margin"; onlyGood: only what pays and sells;
-- who: only this character's; prof: only this profession; all: enchants too
function ns.CraftList(n, sort, onlyGood, who, prof, all)
    local makers, out, known = Makers(), {}, 0
    for _, k in ipairs(Known(who, all)) do
        if not prof or k.prof == prof then
            known = known + 1
            local e = ns.CraftValue(k.r, n, makers)
            e.who, e.prof = k.who, k.prof
            if e.good or not onlyGood then table.insert(out, e) end
        end
    end
    -- what pays but hardly sells goes below what does both
    local function Rank(e) return e.good and 3 or e.profit and e.profit > 0 and 2 or e.profit and 1 or 0 end
    local key = sort == "margin" and "margin" or "profit"
    table.sort(out, function(x, y)
        local a, b = Rank(x), Rank(y)
        if a ~= b then return a > b end
        a, b = x[key] or -math.huge, y[key] or -math.huge
        if a ~= b then return a > b end
        return x.r.name < y.r.name
    end)
    return out, known
end

---------------------------------------------------------------------------
-- The craft queue: a list of recipes to make (one list for all characters), and everything to get for all of them together
---------------------------------------------------------------------------
function ns.MyCrafts()
    GreedyGoblinDB.crafts = GreedyGoblinDB.crafts or {}
    return GreedyGoblinDB.crafts
end
-- n more (or fewer) of a recipe; 0 left: off the list
function ns.AddCraft(id, n)
    local list = ns.MyCrafts()
    for i, x in ipairs(list) do
        if x.id == id then
            x.n = x.n + n
            if x.n <= 0 then table.remove(list, i) end
            return
        end
    end
    if n > 0 then table.insert(list, { id = id, n = n }) end
end
function ns.Crafts(id) for _, x in ipairs(ns.MyCrafts()) do if x.id == id then return x.n end end return 0 end
function ns.SetCraft(id, n) ns.AddCraft(id, n - ns.Crafts(id)) end

-- everything needed for list = { { r, n } }, as one shopping trip: the same material of two crafts is priced as one amount.
-- { rows = { { id, need, have, buy, shop, make, cost, top } }, cash = to pay, unknown = item id without a price }
function ns.CraftShopping(list)
    local makers = Makers()
    local left, rows, byId, need, order = {}, {}, {}, {}, {}
    local function Left(id)
        if not left[id] then left[id] = Owned(id) end
        return left[id]
    end
    local function Want(id, qty)
        if not need[id] then need[id] = 0; table.insert(order, id) end
        need[id] = need[id] + qty
    end
    local out = { rows = rows, cash = 0 }
    -- what one craft of the list makes, another may use
    for _, x in ipairs(list) do if x.r.output then left[x.r.output] = Left(x.r.output) + math.floor(Made(x.r) * x.n) end end
    for _, x in ipairs(list) do for _, g in ipairs(x.r.reagents) do Want(g.id, g.qty * x.n) end end
    local i, rounds = 1, 0
    while order[i] and rounds < 200 do
        rounds = rounds + 1
        local id = order[i]
        i = i + 1
        local qty = need[id]
        need[id] = nil
        local row = byId[id]
        if not row then row = { id = id, need = 0, have = 0, buy = 0, shop = 0, make = 0, cost = 0 }; byId[id] = row; table.insert(rows, row) end
        local own = math.min(Left(id), qty)
        left[id] = left[id] - own
        row.need, row.have = row.need + qty, row.have + own
        qty = qty - own
        if qty > 0 then
            local g = Get(id, qty, makers, row.make > 0 and DEEP or 1, {})
            if not g then row.unknown = true; out.unknown = id
            elseif g.make then
                row.make = row.make + qty
                for _, x in ipairs(g.make.reagents) do Want(x.id, x.qty * g.times) end
            else
                row.buy, row.shop, row.cost = row.buy + g.buy.ah, row.shop + g.buy.vendor, row.cost + g.cost
                row.top = math.max(row.top or 0, g.buy.top or 0)
                row.short = row.short or g.buy.short
                out.cash = out.cash + g.cost
            end
        end
    end
    return out
end

-- puts what is missing into the trade queue. What a merchant sells, and what to make first, is only named
function ns.QueueMaterials(list)
    if ns.TradeBusy() then return end
    pcall(ns.ScanInventory)
    local s = ns.CraftShopping(list)
    if s.unknown then return "No price known for " .. (GetItemInfo(s.unknown) or "a material") .. ": nothing queued." end
    local steps = ns.TradeQueue().steps
    for i = #steps, 1, -1 do if steps[i].src == "craft" then table.remove(steps, i) end end   -- pressed again: replaced
    local count, shop, make = 0, {}, {}
    for _, row in ipairs(s.rows) do
        ns.KeepForCrafting(row.id)
        local name = GetItemInfo(row.id) or "item " .. row.id
        if row.shop > 0 then table.insert(shop, row.shop .. " " .. name) end
        if row.make > 0 then table.insert(make, row.make .. " " .. name) end
        if row.buy > 0 then
            local max, limit = math.ceil(row.top * 1.05), Tsm("VendorBuy", row.id)     -- prices move a little
            if limit then max = math.min(max, limit) end
            table.insert(steps, { a = "buy", id = row.id, qty = row.buy, max = max, src = "craft", use = "craft", why = "material for your crafts" })
            count = count + 1
        end
    end
    local say = count > 0 and count .. (count == 1 and " material" or " materials") .. " in the trade queue." or "Nothing to buy at the auction house."
    if #shop > 0 then say = say .. " From a merchant: " .. table.concat(shop, ", ") .. "." end
    if #make > 0 then say = say .. " Make first: " .. table.concat(make, ", ") .. "." end
    local mail, told = {}, {}
    for _, x in ipairs(list) do if x.who and x.who ~= ns.charKey and not told[x.who] then told[x.who] = true; table.insert(mail, Who(x.who)) end end
    if #mail > 0 then say = say .. " Mail the materials to " .. table.concat(mail, " and ") .. "." end
    if count > 0 and not ns.ahOpen then say = say .. " Buy them at the auction house with any character." end
    print("|cff33ff99Greedy Goblin|r crafting: " .. say)
    if ns.RepaintBags then pcall(ns.RepaintBags) end
    ns.TradePrepare()
    return say
end

---------------------------------------------------------------------------
-- The tab: the recipes on the left, the picked recipe or my crafts on the right
---------------------------------------------------------------------------
local USE = { ah = "Auction house", vendor = "Merchant", de = "Disenchant" }
local MOST = 999        -- crafts at a time
local function Ten() return IsShiftKeyDown and IsShiftKeyDown() and 10 or 1 end      -- Shift: steps of ten
local LEFT, RIGHT, MATS, MINE, SHOP = 440, 384, 8, 8, 12
local VIEWS = { group = "By category", profit = "Most profit", margin = "Best margin" }
local NEXT = { group = "profit", profit = "margin", margin = "group" }
-- the game's colours for how likely a skill point is
local SKILL = { optimal = { "|cffff8040", "a skill point every time" }, medium = { "|cffffff00", "a skill point most times" },
    easy = { "|cff40c040", "a skill point now and then" }, trivial = { "|cff909090", "no more skill points" } }
local POINTS = { optimal = 1, medium = 2, easy = 3, trivial = 4 }
-- the game's heading for a recipe; not known: what kind of item it makes
local function Heading(r)
    if r.group then return r.group end
    if not r.output then return "Other" end
    local _, _, _, _, _, _, kind, _, slot, _, _, class = GetItemInfo(r.output)
    if class == 4 and slot and slot ~= "" and type(_G[slot]) == "string" then return _G[slot] end
    return type(kind) == "string" and kind ~= "" and kind or "Other"
end
local function Signed(c) return (c < 0 and RED .. "-" or GREEN .. "+") .. Money(math.abs(c)) .. "|r" end
local function Icon(id)
    local GetIcon = C_Item and C_Item.GetItemIconByID or GetItemIcon
    return id and GetIcon and GetIcon(id) or 134400
end
local function How(g)
    if g.make then return "make it yourself" end
    local b = g.buy
    if not b then return RED .. "no price|r" end
    local text = b.ah == 0 and "merchant" or b.vendor == 0 and "AH" or b.ah .. " AH, " .. b.vendor .. " merchant"
    return b.short and text .. RED .. " (too few)|r" or text
end
local function Short(s, find) return find == "" or s:lower():find(find, 1, true) ~= nil end

local page
-- a small line with an icon and the item's tooltip
local function ItemRow(parent, y, w)
    local r = CreateFrame("Button", nil, parent)
    r:SetSize(w, 19)
    r:SetPoint("TOPLEFT", 0, y)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(16, 16)
    r.icon:SetPoint("LEFT", 10, 0)
    r.item = false
    r:SetScript("OnEnter", function(self)
        if not self.item then return end
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. self.item)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end
local function Cell(r, x, w, justify, font)
    local t = Text(r, font or "GameFontHighlightSmall", w, justify)
    t:SetPoint("LEFT", x, 0)
    return t
end

-- book: the same page inside the profession window (ProfWindow.lua), for the open profession of the character you play:
-- { prof() = its name, count(recipe) = how many you can make, have(id) = how many you carry, after(entry) / mine() = draw the
-- buttons of the recipe / of the queue }
local function CreateCrafting(w, book)
    local p = Page(w)
    if not book then page = p end
    p.can = false      -- only what can be made now
    p.n, p.view, p.good, p.loaded, p.mostN, p.msg, p.mostFor, p.sel, p.shown, p.side = 1, "group", false, 0, 0, false, false, false, false, "recipe"
    p.closed, p.mine, p.who, p.prof = {}, {}, false, false

    -- left: the recipes
    local left = CreateFrame("Frame", nil, p)
    left:SetSize(LEFT, 506)
    left:SetPoint("TOPLEFT", 0, 0)
    p.search = ui.Input(left, 100, 22, "Search", function() if p.list then p.list.offset = 0; p.Refresh() end end)
    p.search.back:SetPoint("TOPLEFT", 0, -2)
    p.by = FlatButton(left, "", 110, 22, function() p.view = NEXT[p.view]; p.list.offset = 0; p.Refresh() end,
        "By category, most profit or best margin. Crafts that hardly sell come after the good ones.", false, "Order")
    p.by:SetPoint("TOPLEFT", 104, -2)
    p.only = FlatButton(left, "", 110, 22, function() p.good = not p.good; p.list.offset = 0; p.Refresh() end,
        "Good ones sell within three days and earn at least the least profit compared to the cost (Settings, normally 15%).", false, "Which recipes")
    p.only:SetPoint("TOPLEFT", 218, -2)
    p.char = FlatButton(left, "", 108, 22, function()
        local names, at = {}, 0
        for name, c in pairs(GreedyGoblinDB.chars or {}) do if next(c.professions or {}) then table.insert(names, name) end end
        table.sort(names)
        for i, name in ipairs(names) do if name == p.who then at = i end end
        p.who = names[at + 1] or false
        local has = false
        for _, k in ipairs(Known(p.who or nil)) do has = has or k.prof == p.prof end
        if not has then p.prof = false end
        p.list.offset = 0
        p.Refresh()
    end, "Whose recipes. A character's recipes are known after its profession window was open once.", false, "Character")
    p.char:SetPoint("TOPLEFT", 332, -2)
    p.pick = FlatButton(left, "", 214, 20, function(self)
        if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
        local count, names, all = {}, {}, 0
        for _, k in ipairs(Known(p.who or nil)) do
            if not count[k.prof] then count[k.prof] = 0; table.insert(names, k.prof) end
            count[k.prof], all = count[k.prof] + 1, all + 1
        end
        table.sort(names)
        MenuUtil.CreateContextMenu(self, function(_, root)
            local function Add(label, prof) root:CreateRadio(label, function() return p.prof == prof end, function() p.prof = prof; p.sel = false; p.list.offset = 0; p.Refresh() end) end
            Add(string.format("All professions (%d)", all), false)
            for _, name in ipairs(names) do Add(string.format("%s (%d)", name, count[name]), name) end
        end)
    end, "Shows one profession only, cooking and first aid too.", false, "Profession")
    p.pick:SetPoint("TOPLEFT", 0, -26)
    p.sum = Text(left, "GameFontDisableSmall", 218)
    p.sum:SetPoint("TOPLEFT", book and 4 or 222, -31)
    if book then
        p.char:Hide(); p.pick:Hide()
        p.now = FlatButton(left, "Can make now", 108, 22, function() p.can = not p.can; p.list.offset = 0; p.Refresh() end, "Only what your materials are enough for.")
        p.now:SetPoint("TOPLEFT", 332, -2)
    end

    p.list = List(left, { { "Recipe", 212 }, { "Profit", 80, "RIGHT" }, { "Margin", 54, "RIGHT" }, { "Sells in", 64, "RIGHT" } }, function(r, e)
        local c = r.cells
        if e.group then
            r.fill:SetColorTexture(unpack(e.level == 0 and C.bar or C.card))
            for _, t in ipairs(c) do t:SetText("") end
            r.can:SetText("")
            r.heading:ClearAllPoints()
            r.heading:SetPoint("LEFT", e.level == 0 and 8 or 22, 0)
            r.heading:SetText("|cffffd100" .. (p.closed[e.group] and "+  " or "-  ") .. e.label .. "|r")
            r.heading:Show()
            return
        end
        r.heading:Hide()
        local i, can = e.income, book and book.count(e.r)
        if not book then for _, g in ipairs(e.r.reagents) do local k = math.floor(Owned(g.id) / math.max(1, g.qty)); can = math.min(can or k, k) end end
        local skill = SKILL[e.r.difficulty]
        r.can:SetText(can and can > 0 and "|cffff9d3c" .. math.min(can, 999) .. "|r" or "")
        c[1]:SetText((skill and skill[1] or "|cffffffff") .. e.r.name .. "|r")
        c[2]:SetText(e.profit and Signed(e.profit) or GREY .. (not e.r.output and e.cost and Money(math.floor(e.cost + 0.5)) or "?") .. "|r")
        c[3]:SetText(e.margin and string.format("%s%.0f%%|r", e.margin < 0 and RED or e.margin < 15 and GREY or GREEN, e.margin) or "")
        c[4]:SetText(not e.r.output and GREY .. "cost only|r" or not i and "" or i.use == "vendor" and GREY .. "merchant|r" or i.use == "de" and GREY .. "disench.|r"
            or (not i.sells and GREY or i.sells <= 1 and GREEN or i.sells > SLOW and RED or "|cffffffff") .. ns.SellText(i.sells):gsub("^about ", "") .. "|r")
        if p.sel == e.r.id then r.fill:SetColorTexture(unpack(C.now)) end
    end, 22)
    p.list.head:SetPoint("TOPLEFT", 0, -48)
    p.list.head:SetWidth(LEFT)
    p.list.empty:SetWidth(LEFT - 40)
    p.list.more:SetWidth(160)
    for _, r in ipairs(p.list.rows) do
        r:SetWidth(LEFT)
        -- how many your materials are enough for, the icon, the name
        r.can = Cell(r, 4, 26, "RIGHT")
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", 34, 0)
        r.cells[1]:ClearAllPoints()
        r.cells[1]:SetPoint("LEFT", 56, 0)
        r.cells[1]:SetWidth(180)
        r.heading = Cell(r, 8, LEFT - 40, "LEFT", "GameFontNormalSmall")
        r:SetScript("OnClick", function(self)
            local e = self.entry
            if not e then return end
            if e.group then p.closed[e.group] = not p.closed[e.group] or nil
            else p.sel, p.msg, p.side = e.r.id, false, "recipe" end
            p.Refresh()
        end)
    end

    -- right: two cards on the same spot
    local function Side(key, x)
        local b = FlatButton(p, "", 120, 22, function() p.side = key; p.Refresh() end)
        b:SetPoint("TOPLEFT", LEFT + 12 + x, -2)
        local card = Box(p, C.card, RIGHT, 478)
        card:SetPoint("TOPLEFT", LEFT + 12, -28)
        return b, card
    end
    p.tabRecipe, p.cardRecipe = Side("recipe", 0)
    p.tabMine, p.cardMine = Side("mine", 124)
    p.tabRecipe.label:SetText("Recipe")
    p.read = FlatButton(p, "Read recipes", 130, 22, function() ns.UpdateAll() end,
        "Opens each profession for a moment. Not needed when you open a profession window yourself: it is read then.")
    p.read:SetPoint("TOPLEFT", LEFT + 12 + 254, -2)
    if book then p.read:Hide() end

    -- the picked recipe
    local card = p.cardRecipe
    p.icon = card:CreateTexture(nil, "ARTWORK")
    p.icon:SetSize(36, 36)
    p.icon:SetPoint("TOPLEFT", 10, -10)
    p.title = Text(card, "GameFontNormalLarge", RIGHT - 66)
    p.title:SetPoint("TOPLEFT", 56, -11)
    p.skill = Text(card, "GameFontHighlightSmall", RIGHT - 66)
    p.skill:SetPoint("TOPLEFT", 56, -32)
    local mh = Text(card, "GameFontNormalSmall", 200)
    mh:SetPoint("TOPLEFT", 10, -56)
    mh:SetText("Materials")
    p.mats = {}
    for i = 1, MATS do
        local r = ItemRow(card, -54 - i * 19, RIGHT)
        r.name, r.have, r.cost = Cell(r, 32, 190), Cell(r, 226, 66, "RIGHT"), Cell(r, 296, 78, "RIGHT")
        p.mats[i] = r
    end
    p.facts = {}
    for i, label in ipairs({ "Materials cost", "You get, after the cut", "Profit", "Best sold to", "Price each", "Sold per day, region", "Worth making now" }) do
        local a, b = Text(card, "GameFontDisableSmall", 170), Text(card, i == 3 and "GameFontHighlight" or "GameFontHighlightSmall", 190, "RIGHT")
        a:SetPoint("TOPLEFT", 10, -226 - i * 20); b:SetPoint("TOPLEFT", RIGHT - 200, -226 - i * 20)
        a:SetText(label)
        p.facts[i] = b
    end
    local function Count(n) p.n = n; p.msg = false; p.Refresh() end
    local function Step(up)
        p.count:ClearFocus()
        Count(math.max(1, math.min(MOST, p.n + (up and 1 or -1) * Ten())))
    end
    local tip = "All numbers are for this many crafts. More of them need dearer materials and take longer to sell. Type the number, or hold Shift for steps of ten."
    p.less = FlatButton(card, "-", 24, 24, function() Step(false) end, tip, false, "How many")
    p.less:SetPoint("BOTTOMLEFT", 10, 44)
    p.count = ui.Input(card, 46, 24, "", function()
        local n = tonumber(p.count and p.count:GetText())       -- empty while typing: the last number stays
        if n and n >= 1 and n ~= p.n then Count(math.min(MOST, math.floor(n))) end
    end)
    p.count:SetNumeric(true)
    p.count:SetMaxLetters(3)
    p.count:SetJustifyH("CENTER")
    p.count:SetScript("OnEditFocusLost", function(self) self:SetText(tostring(p.n)) end)
    p.count.back:SetPoint("LEFT", p.less, "RIGHT", 2, 0)
    p.plus = FlatButton(card, "+", 24, 24, function() Step(true) end, tip, false, "How many")
    p.plus:SetPoint("LEFT", p.count.back, "RIGHT", 2, 0)
    p.most = FlatButton(card, "Best number", 110, 24, function() if (p.mostN or 0) > 0 then Count(p.mostN) end end,
        "The number that earns the most: beyond it the materials get too dear, or more than a good part of a day's sales would be yours.")
    p.most:SetPoint("LEFT", p.plus, "RIGHT", 10, 0)
    p.add = FlatButton(card, "Add to queue", 140, 24, function()
        local e = p.shown
        if e then ns.AddCraft(e.r.id, p.n); p.msg = string.format("In the craft queue: %d x %s.", ns.Crafts(e.r.id), e.r.name); p.Refresh() end
    end, "The craft queue: buy the materials for all of its crafts in one go, then make them one after the other in the profession window.", true)
    p.add:SetPoint("BOTTOMRIGHT", -10, 44)
    p.note = Text(card, "GameFontHighlightSmall", RIGHT - 20)
    p.note:SetPoint("BOTTOMLEFT", 10, book and 74 or 16)

    -- my crafts
    card = p.cardMine
    local function Label(text, y, font, width, justify, x)
        local t = Text(card, font or "GameFontNormalSmall", width or 200, justify)
        t:SetPoint("TOPLEFT", x or 10, y)
        t:SetText(text)
        return t
    end
    Label("Crafts", -8)
    for i = 1, MINE do
        local r = ItemRow(card, -6 - i * 20, RIGHT)
        r.name, r.gain = Cell(r, 32, 178), Cell(r, 210, 84, "RIGHT")
        r.recipe = false
        r:SetScript("OnClick", function(self)      -- shows the recipe, set to the number in the queue
            if not self.recipe then return end
            p.sel, p.n, p.good, p.side, p.msg = self.recipe, math.max(1, ns.Crafts(self.recipe)), false, "recipe", false
            if not book then p.who, p.prof = false, false end
            p.Refresh()
        end)
        for j, b in ipairs({ { "-", -1 }, { "+", 1 }, { "x", -100000 } }) do
            r[j] = FlatButton(r, b[1], 22, 18, function() if r.recipe then ns.AddCraft(r.recipe, b[2] * Ten()); p.msg = false; p.Refresh() end end)
            r[j]:SetPoint("LEFT", 278 + j * 25, 0)
        end
        p.mine[i] = r
    end
    p.mineMore = Label("", -8, "GameFontDisableSmall", 200, "RIGHT", RIGHT - 210)
    Label("Materials for all of them", -192)
    p.shopSum = Label("", -192, "GameFontHighlightSmall", 180, "RIGHT", RIGHT - 190)
    p.shop = {}
    for i = 1, SHOP do
        local r = ItemRow(card, -190 - i * 17, RIGHT)
        r:SetHeight(17)
        r.icon:SetSize(14, 14)
        r.name, r.from, r.cost = Cell(r, 32, 166), Cell(r, 200, 98, "LEFT", "GameFontDisableSmall"), Cell(r, 300, 74, "RIGHT")
        p.shop[i] = r
    end
    p.say = Text(card, "GameFontHighlightSmall", RIGHT - 20)
    p.say:SetPoint("BOTTOMLEFT", 10, 42)
    p.say:SetHeight(28)
    p.say:SetWordWrap(true)
    p.clear = FlatButton(card, "Clear", 80, 24, function() GreedyGoblinDB.crafts = {}; p.msg = false; p.Refresh() end, "Empties this list. The trade queue stays as it is.")
    p.clear:SetPoint("BOTTOMLEFT", 10, 10)
    p.queue = FlatButton(card, "Queue materials", 150, 24, function()
        local list = p.MyList()
        if #list > 0 then p.msg = ns.QueueMaterials(list) or "The trade queue is busy: try again in a moment."; p.Refresh() end
    end, "Puts what you are missing into the trade queue. You press Next for every buy, and the live price is checked first.", true)
    p.queue:SetPoint("BOTTOMRIGHT", -10, 10)

    function p.MyList()
        local list = {}
        local byId = {}
        for _, k in ipairs(Known(nil, true)) do byId[k.r.id] = k end
        for _, x in ipairs(ns.MyCrafts()) do local k = byId[x.id]; if k then table.insert(list, { r = k.r, n = x.n, who = k.who }) end end
        return list
    end

    local function DrawRecipe(e, stamp)
        p.icon:SetTexture(Icon(e and e.id))
        if e then p.icon:Show() else p.icon:Hide() end
        p.title:SetText(e and (p.n > 1 and p.n .. " x " or "") .. e.r.name or "")
        local s = e and SKILL[e.r.difficulty]
        p.skill:SetText(e and Who(e.who) .. ", " .. e.prof .. (s and ": " .. s[1] .. s[2] .. "|r" or "") or "")
        local _, makerOf = Makers()
        for i, r in ipairs(p.mats) do
            local g = e and e.parts[i]
            r.item = g and g.id or false
            if g then
                local own = book and book.have(g.id) or Owned(g.id)
                local more = book and Owned(g.id) - own or 0     -- in the bank or with your other characters
                r.icon:SetTexture(Icon(g.id))
                r.name:SetText((GetItemInfo(g.id) or "...") .. GREY .. "  " .. (g.make and makerOf[g.id] ~= e.who and Who(makerOf[g.id]) .. " makes it" or own < g.qty and more > 0 and more .. " elsewhere" or How(g)) .. "|r")
                r.have:SetText((own >= g.qty and GREEN or RED) .. own .. "|r/" .. g.qty)
                r.cost:SetText(g.cost and Money(math.floor(g.cost + 0.5)) or "?")
                r:Show()
            else r:Hide() end
        end
        local f, i = p.facts, e and e.income
        f[1]:SetText(e and e.cost and Money(math.floor(e.cost + 0.5)) or ""); f[2]:SetText(i and Money(math.floor(i.net + 0.5)) or "")
        f[3]:SetText(e and e.profit and Signed(e.profit) .. (e.margin and string.format("  (%.0f%%)", e.margin) or "") or "")
        f[4]:SetText(i and USE[i.use] .. (i.use == "ah" and ", " .. ns.SellText(i.sells) or "") or "")
        f[5]:SetText(i and Money(math.floor(i.each + 0.5)) or "")
        local _, day
        if e and e.id then _, day = ns.SalesOf(e.id) end
        f[6]:SetText(day and string.format(day < 10 and "%.1f" or "%.0f", day) or "")
        if e and e.id and p.mostFor ~= stamp .. e.r.id then p.mostFor, p.mostN, p.mostGain = stamp .. e.r.id, ns.CraftMost(e.r) end
        local n = e and e.id and p.mostN or 0
        f[7]:SetText(e and e.id and (n > 0 and string.format("%d%s for %s", n, n == 100 and "+" or "", Signed(p.mostGain)) or RED .. "none|r") or "")
        if n > 0 then p.most:Show() else p.most:Hide() end
        if e then p.add:Show() else p.add:Hide() end
        if tonumber(p.count:GetText()) ~= p.n and not (p.count:HasFocus() and (tonumber(p.count:GetText()) or 0) < 1) then p.count:SetText(tostring(p.n)) end
        p.note:SetText(p.msg or "")
        if book then book.after(e) end
    end

    local function DrawMine()
        local list, makers, total = p.MyList(), Makers(), 0
        for i = 1, math.max(#list, MINE) do
            local x, r = list[i], p.mine[i]
            local e = x and ns.CraftValue(x.r, x.n, makers)
            if e and x.r.output then total = total and e.profit and total + e.profit or nil end     -- an enchant earns nothing by itself
            if r then
                r.item, r.recipe = x and x.r.output or false, x and x.r.id or false
                if x then
                    r.icon:SetTexture(Icon(x.r.output))
                    r.name:SetText(x.n .. " x " .. x.r.name .. (x.who ~= ns.charKey and GREY .. "  " .. Who(x.who) .. "|r" or ""))
                    r.gain:SetText(e.profit and Signed(e.profit) or x.r.output and "?" or GREY .. "enchant|r")
                    r:Show()
                else r:Hide() end
            end
        end
        p.mineMore:SetText(#list == 0 and "" or (#list > MINE and "+" .. #list - MINE .. " more   " or "") .. (total and "profit " .. Signed(total) or ""))
        local s = ns.CraftShopping(list)
        p.shopSum:SetText(#list > 0 and "still to pay " .. Money(math.floor(s.cash + 0.5)) or "")
        for i, r in ipairs(p.shop) do
            local x = s.rows[i]
            r.item = x and x.id or false
            if x then
                r.icon:SetTexture(Icon(x.id))
                r.name:SetText(x.need .. " x " .. (GetItemInfo(x.id) or "..."))
                local from = {}
                if x.buy > 0 then table.insert(from, x.buy .. " AH") end
                if x.shop > 0 then table.insert(from, x.shop .. " merchant") end
                if x.make > 0 then table.insert(from, "make " .. x.make) end
                r.from:SetText(x.unknown and RED .. "no price|r" or #from == 0 and GREEN .. "you have it|r" or table.concat(from, ", "))
                r.cost:SetText(x.cost > 0 and Money(math.floor(x.cost + 0.5)) or "")
                r:Show()
            else r:Hide() end
        end
        p.say:SetText(p.msg or #list == 0 and "Pick a recipe on the left and press Add to queue." or #s.rows > SHOP and "+" .. #s.rows - SHOP .. " more materials" or "")
        if #list > 0 then p.queue:Show(); p.clear:Show() else p.queue:Hide(); p.clear:Hide() end
        if book then book.mine() end
    end

    local cache, stamp = nil, nil
    function p.Refresh()
        local m = Latest()
        if book then p.who, p.prof = ns.charKey, book.prof() or false end
        local newest = 0
        for _, c in pairs(GreedyGoblinDB.chars or {}) do for _, x in pairs(c.professions or {}) do newest = math.max(newest, x.scanned or 0) end end
        local sort = p.view == "margin" and "margin" or "profit"
        local now = table.concat({ p.n, tostring(p.who), tostring(p.prof), sort, tostring(p.good), m and m.time or 0, newest, math.floor(GetTime() / 20), tostring(ns.quick == nil), p.loaded or 0 }, "|")
        if now ~= stamp then pcall(ns.FillHeadings); cache, stamp = { ns.CraftList(p.n, sort, p.good, p.who or nil, p.prof or nil, book ~= nil) }, now end
        local all, known = cache[1], cache[2]
        local find = (p.search:GetText() or ""):lower()
        local rows, names, e = {}, {}, nil
        -- profession > the game's category > recipes, those that still give skill points on top
        local first, several = all[1], false
        for _, x in ipairs(all) do several = several or x.who ~= first.who end
        local books = {}
        for i, x in ipairs(all) do
            if x.r.id == p.sel then e = x end
            if Short(x.r.name, find) and not (p.can and book.count(x.r) == 0) then
                if p.view == "group" then
                    local head = (several and Who(x.who) .. ": " or "") .. x.prof
                    local book = books[head]
                    if not book then book = { n = 0, groups = {}, names = {} }; books[head] = book; table.insert(names, head) end
                    local g = Heading(x.r)
                    if not book.groups[g] then book.groups[g] = { at = x.r.groupAt or 999 }; table.insert(book.names, g) end
                    book.groups[g].at = math.min(book.groups[g].at, x.r.groupAt or 999)
                    book.n, x.at = book.n + 1, i
                    table.insert(book.groups[g], x)
                else table.insert(rows, x) end
            end
        end
        table.sort(names)
        for _, head in ipairs(names) do
            local book = books[head]
            table.insert(rows, { group = head, level = 0, label = string.format("%s (%d)", head, book.n) })
            if not p.closed[head] or find ~= "" then
                table.sort(book.names, function(a, b)
                    if book.groups[a].at ~= book.groups[b].at then return book.groups[a].at < book.groups[b].at end
                    return a < b
                end)
                for _, g in ipairs(book.names) do
                    local key, list = head .. " > " .. g, book.groups[g]
                    table.insert(rows, { group = key, level = 1, label = g })
                    if not p.closed[key] or find ~= "" then
                        table.sort(list, function(a, b)
                            local x, y = POINTS[a.r.difficulty] or 5, POINTS[b.r.difficulty] or 5
                            if x ~= y then return x < y end
                            return a.at < b.at
                        end)
                        for _, x in ipairs(list) do table.insert(rows, x) end
                    end
                end
            end
        end
        if not e then for _, x in ipairs(rows) do if x.r then e = x break end end end
        p.sel, p.shown = e and e.r.id or false, e or false
        p.only.label:SetText(p.good and "Good ones only" or "All recipes")
        p.by.label:SetText(VIEWS[p.view])
        p.pick.label:SetText(p.prof or "All professions")
        p.pick.on = p.prof ~= false
        p.pick.fill:SetColorTexture(unpack(p.pick.on and C.hover or C.btn))
        p.char.label:SetText(p.who and Who(p.who) or "Everyone")
        if book then
            p.now.on = p.can
            p.now.fill:SetColorTexture(unpack(p.can and C.hover or C.btn))
        end
        local old = not m or time() - (m.time or 0) >= FRESH
        p.sum:SetText(known == 0 and "" or string.format("%d recipes, scan %s%s", known, ns.AgoText(m and m.time), old and RED .. " (old)|r" or ""))
        p.list.empty:SetText(known == 0 and book and "Reading your recipes..." or p.can and "You don't have the materials for any recipe." or known == 0 and "Open a profession window once (or press Read recipes): your recipes are read then."
            or find ~= "" and "No recipe with that name." or "No recipe makes a profit and sells quickly right now.")
        p.list.data = rows
        p.list.Draw()
        p.tabMine.label:SetText(string.format("Craft queue (%d)", #p.MyList()))
        for key, t in pairs({ recipe = { p.tabRecipe, p.cardRecipe }, mine = { p.tabMine, p.cardMine } }) do
            t[1].on = p.side == key
            t[1].fill:SetColorTexture(unpack(t[1].on and C.hover or C.btn))
            if t[1].on then t[2]:Show() else t[2]:Hide() end
        end
        if p.side == "recipe" then DrawRecipe(e, stamp) else DrawMine() end
    end
    return p
end
ns.CreateCraftPage = CreateCrafting
ns.AddPage("crafting", "Crafting", CreateCrafting, nil, "prices")

-- names the game loads later, and recipes just read
local function Again() if page and page:IsShown() then page.loaded = (page.loaded or 0) + 1; pcall(ns.TradeRefresh) end end
ns.CraftingChanged = Again
ns.On("GET_ITEM_INFO_RECEIVED", function() if page and page:IsShown() then ns.Soon(Again) end end)
