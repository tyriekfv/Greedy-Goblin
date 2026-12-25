-- Greedy Goblin: the Browse tab. Search the auction house with filters and buy by hand, like in the game's own window.
--
-- The server filters by name, category, needed level, quality and "usable". It doesn't always keep to the category, and
-- knows no item level, price or class filter, so those are checked here on what it sent.
-- Protected calls: only in ClickBuy and ClickAuction, one per click. A purchase always takes two clicks:
--   stackable items   Buy asks the server for the price, Confirm buys. More than the button said: called off
--   gear              Buy, then Sure? on the same auction
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local ui, Money = ns.ui, ns.Money
local C, W, Box, Text, FlatButton, List, Input, Page = ui.C, ui.W, ui.Box, ui.Text, ui.FlatButton, ui.List, ui.Input, ui.Page
local GREEN, RED, GREY = "|cff5fd38d", "|cffff8a65", "|cffaaaaaa"

local PART = 500            -- results loaded per search; "Load more" gets as many again
local TIMEOUT, TRIES = 8, 3 -- seconds to wait for an answer
local QUOTE_LIFE = 15       -- seconds a price from the server is good for
local TIME_LEFT = { [0] = "under 30 min", "30 min - 2 h", "2 - 12 h", "over 12 h" }
local QUALITY = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic", "Legendary" }
local QUALITY_FILTER = { [0] = "PoorQuality", "CommonQuality", "UncommonQuality", "RareQuality", "EpicQuality", "LegendaryQuality" }
local WEAPON, ARMOR, ROBE, CHEST = 2, 4, 20, 5

-- weapon and armor subclasses each class can learn to use in WoW Forever (armor 0: rings, trinkets and the like)
local CLASSES = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }
local CAN_USE = {
    WARRIOR = { [WEAPON] = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18 }, [ARMOR] = { 0, 1, 2, 3, 4, 6 } },
    PALADIN = { [WEAPON] = { 0, 1, 4, 5, 6, 7, 8 }, [ARMOR] = { 0, 1, 2, 3, 4, 6, 7 } },
    HUNTER = { [WEAPON] = { 0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18 }, [ARMOR] = { 0, 1, 2, 3 } },
    ROGUE = { [WEAPON] = { 0, 2, 3, 4, 7, 13, 15, 16, 18 }, [ARMOR] = { 0, 1, 2 } },
    PRIEST = { [WEAPON] = { 4, 10, 15, 19 }, [ARMOR] = { 0, 1 } },
    SHAMAN = { [WEAPON] = { 0, 1, 4, 5, 10, 13, 15 }, [ARMOR] = { 0, 1, 2, 3, 6, 9 } },
    MAGE = { [WEAPON] = { 7, 10, 15, 19 }, [ARMOR] = { 0, 1 } },
    WARLOCK = { [WEAPON] = { 7, 10, 15, 19 }, [ARMOR] = { 0, 1 } },
    DRUID = { [WEAPON] = { 4, 5, 6, 10, 13, 15 }, [ARMOR] = { 0, 1, 2, 8 } },
}
local function ClassName(c) return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[c] or c:sub(1, 1) .. c:sub(2):lower() end

-- f: the filters. raw: the server's results. rows: what the filters leave of them (nil: work it out again)
-- sel: the opened item { key, ks, id, rows, commodity }. buy: the purchase under way. sure: the auction pressed once
local B = { f = { quality = {} }, raw = {}, rows = {}, sort = "min", status = "", msg = "", limit = PART }
ns.browse = B
local names = {}             -- full names ("... of the Bear") by key
local page

local function Redraw() if page then ns.TradeRefresh() end end
local function Status(s) B.status = s; Redraw() end
local function Msg(s) B.msg = s; Redraw() end
local function KeyText(k) return table.concat({ k.itemID or 0, k.itemLevel or 0, k.itemSuffix or 0, k.battlePetSpeciesID or 0 }, ":") end
local ORDER = Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0
local SORTS = { { sortOrder = ORDER, reverseSort = false } }

---------------------------------------------------------------------------
-- Questions to the server: one search and one item at a time, sent again when dropped or not answered
---------------------------------------------------------------------------
local asks = {}
local function Ask(kind, fn, gaveUp, wait)
    local r = { tries = 0 }
    asks[kind] = r
    local function Fail(err) if asks[kind] == r then asks[kind] = nil; gaveUp(err) end end
    function r.go()
        r.tries, r.sent = r.tries + 1, false
        local try = r.tries
        local function Current() return asks[kind] == r and r.tries == try end
        if try > TRIES then return Fail("no answer from the auction house") end
        ns.AHSend(function() return Current() and (wait and wait() and "later" or true) end, function()
            r.sent = true
            C_Timer.After(TIMEOUT, function() if Current() then r.go() end end)
            fn()
        end, Fail)
    end
    r.go()
end

---------------------------------------------------------------------------
-- Searching
---------------------------------------------------------------------------
local function Query()
    local f, F = B.f, Enum and Enum.AuctionHouseFilter or {}
    local filters, classes = {}, {}
    -- the qualities are always sent: with another filter and no quality the server finds nothing
    for q = 0, 5 do if (not next(f.quality) or f.quality[q]) and F[QUALITY_FILTER[q]] then table.insert(filters, F[QUALITY_FILTER[q]]) end end
    if not next(f.quality) and F.ArtifactQuality then table.insert(filters, F.ArtifactQuality) end
    if f.usable and F.UsableOnly then table.insert(filters, F.UsableOnly) end
    if f.cat then classes = f.cat.filters or {}
    elseif f.class then
        for class, subs in pairs(CAN_USE[f.class]) do for _, sub in ipairs(subs) do table.insert(classes, { classID = class, subClassID = sub }) end end
    end
    return { searchString = f.text or "", minLevel = f.needLow or 0, maxLevel = f.needHigh or 0, filters = filters, itemClassFilters = classes, sorts = SORTS }
end

local function InCategory(id, class, sub)
    local cat, slot = B.f.cat, nil
    if not cat or not cat.filters or #cat.filters == 0 or not class then return true end
    for _, c in ipairs(cat.filters) do
        if c.classID == class and (c.subClassID == nil or c.subClassID == sub) then
            if c.inventoryType == nil then return true end
            slot = slot or C_Item and C_Item.GetItemInventoryTypeByID and C_Item.GetItemInventoryTypeByID(id)
            if not slot or slot == c.inventoryType or (slot == ROBE and c.inventoryType == CHEST) then return true end
        end
    end
    return false
end
-- a class was picked: gear must be of a kind it can use. Other things only show when their category was picked
local function ForClass(class, sub)
    local can = B.f.class and class and CAN_USE[B.f.class]
    if not can then return true end
    if not can[class] then return B.f.cat ~= nil end
    for _, s in ipairs(can[class]) do if s == sub then return true end end
    return false
end

local SORT = {
    name = function(e) return e.name end, ilvl = function(e) return e.ilvl end, need = function(e) return e.need end, qty = function(e) return e.qty end,
    min = function(e) return e.min end, market = function(e) return e.market end, pct = function(e) return e.pct end,
}
local function Rows()
    local f, out = B.f, {}
    for i, r in ipairs(B.raw) do
        local key = r.itemKey
        local id = key.itemID
        local name, _, quality, ilvl, need = GetItemInfo(id)
        local _, class, sub = ns.IsGear(id)
        if (key.itemLevel or 0) > 0 then ilvl = key.itemLevel end
        local ks = KeyText(key)
        local min = (r.minPrice or 0) > 0 and r.minPrice or nil
        local varies = (key.itemSuffix or 0) ~= 0      -- its price depends on the ending: the item's own market value says little
        local market = not varies and ns.ValueOf(id) or nil
        local pct = min and market and market > 0 and min / market * 100 or nil
        -- what isn't loaded yet stays in until it is known
        if InCategory(id, class, sub) and ForClass(class, sub)
            and not (quality and next(f.quality) and not f.quality[quality])
            and not (ilvl and (ilvl < (f.ilvlLow or 0) or ilvl > (f.ilvlHigh or math.huge)))
            and not (f.most and (not min or min > f.most))
            and not (f.below and not (pct and pct < 100)) then
            table.insert(out, { raw = r, id = id, key = key, ks = ks, name = names[ks] or name or "...", quality = quality, ilvl = ilvl, need = need,
                qty = r.totalQuantity or 0, min = min, market = market, varies = varies, pct = pct, order = i })
        end
    end
    local value, down = SORT[B.sort], B.down
    table.sort(out, function(x, y)
        local a, b = value(x), value(y)
        if a ~= b then
            if a == nil then return false elseif b == nil then return true end   -- unknown: always last
            if down then return a > b end
            return a < b
        end
        return x.order < y.order
    end)
    return out
end

local function Done()
    if not B.rows then B.rows = Rows() end
    local hidden = #B.raw - #B.rows
    Status(string.format("%d item(s)%s%s", #B.rows, hidden > 0 and string.format(", %d more don't fit your filters", hidden) or "",
        B.full and "" or asks.browse and " - loading more..." or string.format(". Only the first %d results are loaded.", #B.raw)))
end
local function GaveUp(err) B.searching = false; Status("The search stopped: " .. tostring(err) .. ". Press Search to try again.") end

local function LoadMore()
    B.full = C_AuctionHouse.HasFullBrowseResults() and true or false
    if not B.full and #B.raw < B.limit then
        -- the opened item goes first
        Ask("browse", function() C_AuctionHouse.RequestMoreBrowseResults() end, GaveUp, function() return asks.item and not asks.item.sent end)
    end
    Done()
end
local function OnBrowse()
    if not (asks.browse and asks.browse.sent) then return end    -- another addon's search
    local had = #B.raw
    asks.browse = nil
    B.raw, B.rows, B.searching = C_AuctionHouse.GetBrowseResults() or {}, nil, false
    if had > 0 and #B.raw <= had then B.limit = 0 end             -- nothing new came: stop asking
    LoadMore()
end

local function CancelBuy()   -- a purchase that isn't confirmed yet
    if B.buy and (B.buy.kind == "quote" or B.buy.kind == "confirm") then
        B.buy = nil
        pcall(C_AuctionHouse.CancelCommoditiesPurchase)
    end
    B.sure = nil
end
function ns.BrowseBusy() return B.buy ~= nil end

local function Search()
    if not ns.ahOpen then return Status("Searching works at the auction house. Away from it, the Prices tab shows the last market scan.") end
    if B.buy and B.buy.kind == "wait" then return end
    CancelBuy()
    asks.item = nil
    B.raw, B.rows, B.sel, B.msg, B.limit, B.full, B.searched, B.searching = {}, {}, nil, "", PART, false, true, true
    if page then page.list.offset = 0 end
    local q = Query()
    Ask("browse", function() C_AuctionHouse.SendBrowseQuery(q) end, GaveUp)
    Status("Searching...")
end
ns.BrowseSearch = Search

---------------------------------------------------------------------------
-- One item: its auctions
---------------------------------------------------------------------------
local function Look()   -- asks for the opened item's auctions (again)
    local s = B.sel
    if not s or not ns.ahOpen then return end
    s.loading = true
    local since = GetTime()
    -- the server ignores searches for an item the game hasn't loaded yet; asking for its info starts that
    Ask("item", function() C_AuctionHouse.SendSearchQuery(s.key, SORTS, true) end,
        function(err) s.loading = false; Msg("Couldn't load the auctions: " .. tostring(err) .. ". Click the item again.") end,
        function() return not C_AuctionHouse.GetItemKeyInfo(s.key) and GetTime() - since < 10 end)
    Redraw()
end
local function Open(e)
    if B.buy and B.buy.kind == "wait" then return end
    CancelBuy()
    B.sel = { key = e.key, ks = e.ks, id = e.id, raw = e.raw, rows = {} }
    B.msg = ""
    if page then page.auctions.offset = 0; page.qty:SetText("1") end
    Look()
end

local function OnAuctions(commodity, ref)
    local s, AH = B.sel, C_AuctionHouse
    if not s then return end
    if commodity then if ref ~= s.id then return end
    elseif type(ref) ~= "table" or KeyText(ref) ~= s.ks then return end
    local full = commodity and AH.HasFullCommoditySearchResults(s.id) or (not commodity and AH.HasFullItemSearchResults(s.key))
    local n = (commodity and AH.GetNumCommoditySearchResults(s.id) or AH.GetNumItemSearchResults(s.key)) or 0
    if not AH.HasSearchResults(s.key) or (not full and n == 0) then return end   -- not the answer yet: asked again in a moment
    asks.item = nil
    local rows = {}
    for i = 1, n do
        if commodity then
            local r = AH.GetCommoditySearchResultInfo(s.id, i)
            if r and r.unitPrice then
                local mine = r.numOwnerItems or 0
                if r.quantity - mine > 0 then table.insert(rows, { id = s.id, unit = r.unitPrice, qty = r.quantity - mine }) end
                if mine > 0 then table.insert(rows, { id = s.id, unit = r.unitPrice, qty = mine, own = true }) end
            end
        else
            local r = AH.GetItemSearchResultInfo(s.key, i)     -- buyoutAmount is for ONE of `quantity` identical auctions
            if r then
                table.insert(rows, { id = s.id, unit = (r.buyoutAmount or 0) > 0 and r.buyoutAmount or nil, qty = r.quantity or 1, auction = r.auctionID,
                    own = r.containsOwnerItem, link = r.itemLink, var = ns.EndingOf(r.itemLink), left = r.timeLeft })
            end
        end
    end
    for i, r in ipairs(rows) do r.order = i end
    table.sort(rows, function(x, y)
        local a, b = x.unit or math.huge, y.unit or math.huge
        if a ~= b then return a < b end
        return x.order < y.order
    end)
    s.rows, s.commodity, s.loading, s.full = rows, commodity, false, full
    B.sure = nil
    -- the list above shows the price of now
    if s.raw then
        s.raw.minPrice = rows[1] and rows[1].unit or 0
        if full then s.raw.totalQuantity = 0; for _, r in ipairs(rows) do s.raw.totalQuantity = s.raw.totalQuantity + r.qty end end
        B.rows = nil
    end
    Redraw()
end

---------------------------------------------------------------------------
-- Buying
---------------------------------------------------------------------------
-- what n units cost now, and how many of them there are
local function Cost(n)
    local got, cost = 0, 0
    for _, r in ipairs(B.sel and B.sel.rows or {}) do
        if not r.own and got < n then
            local take = math.min(r.qty, n - got)
            got, cost = got + take, cost + take * r.unit
        end
    end
    return cost, got
end
local function Wanted() return math.max(0, math.floor(tonumber(page and page.qty:GetText()) or 0)) end

local function LookSoon() C_Timer.After(0.8, function() if B.sel then Look() end end) end
-- no answer within the time: forget the purchase and look at the auctions again
local function Expire(b, seconds, text)
    local kind = b.kind
    C_Timer.After(seconds, function()
        if B.buy ~= b or b.kind ~= kind then return end
        if kind == "wait" then B.buy = nil else CancelBuy() end
        Msg(text)
        LookSoon()
    end)
end
local function Bought(b, paid)
    B.buy = nil
    ns.NoteCost(b.id, b.n, paid)
    local text = string.format("Bought %d x %s for %s. It comes by mail.", b.n, b.name, Money(paid))
    print("|cff33ff99Greedy Goblin|r " .. text)
    if B.sel and B.sel.id == b.id then B.sel.loading = true end      -- no buying from the old list
    Msg(text)
    LookSoon()
end
local function MayBuy(cost)
    if not ns.ahOpen then return Msg("Buying works at the auction house.") end
    if B.sel.loading then return Msg("Wait a moment: the auctions are loading.") end
    if cost > GetMoney() then return Msg("Not enough gold: that costs " .. Money(cost) .. ".") end
    return not ns.TradeBusy()
end

-- stackable items: first click asks for the price, second click buys
local function ClickBuy()
    local s, b = B.sel, B.buy
    if b and b.kind == "confirm" then
        b.kind = "wait"
        Expire(b, TIMEOUT, "The auction house didn't confirm the purchase. Check your mail before you buy again.")
        ns.LedgerTag("browse", b.id)
        C_AuctionHouse.ConfirmCommoditiesPurchase(b.id, b.n)
        return Redraw()
    end
    if b or not (s and s.commodity) then return end
    local cost, n = Cost(Wanted())
    if n == 0 then return Msg("Type how many you want.") end
    if not MayBuy(cost) then return end
    b = { kind = "quote", id = s.id, n = n, cost = cost, name = ns.FullName(s.id) }
    B.buy = b
    Expire(b, TIMEOUT, "No price from the auction house. Press Buy again.")
    ns.LedgerTag("browse", s.id, 30)
    C_AuctionHouse.StartCommoditiesPurchase(s.id, n)
    Msg("Asking for the price...")
end
local function OnQuote(_, total)
    local b = B.buy
    if not (b and b.kind == "quote") then return end
    if (total or 0) > b.cost then
        CancelBuy()
        Msg(string.format("The price went up from %s to %s: not bought.", Money(b.cost), Money(total)))
        return LookSoon()
    end
    b.kind, b.total = "confirm", total
    Expire(b, QUOTE_LIFE, "The price is no longer valid. Press Buy again.")
    Msg(string.format("%d x %s for %s: press Confirm to buy.", b.n, b.name, Money(total)))
end

-- gear: one auction, asked once more
local function ClickAuction(r)
    if not r or not r.auction or not r.unit or r.own or B.buy then return end
    if B.sure ~= r.auction then B.sure = r.auction; return Redraw() end
    B.sure = nil
    if not MayBuy(r.unit) then return Redraw() end
    local b = { kind = "wait", id = r.id, n = 1, price = r.unit, auction = r.auction, name = ns.FullName(r.id, r.var) }
    B.buy = b
    Expire(b, TIMEOUT, "The auction house didn't confirm the purchase: someone may have been faster. Check your mail before you buy again.")
    ns.LedgerTag("browse", r.id)
    C_AuctionHouse.PlaceBid(r.auction, r.unit)
    Msg("Buying...")
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local function Short(b, text, on) b.label:SetText(text); b.on = on; b.fill:SetColorTexture(unpack(on and C.hover or C.btn)) end
local function Again() if B.searched and ns.ahOpen then Search() else B.rows = nil; Redraw() end end   -- a filter of the server changed
local function Menu(owner, fill)
    if MenuUtil and MenuUtil.CreateContextMenu then MenuUtil.CreateContextMenu(owner, function(_, root) fill(root) end) end
end

local function CategoryMenu(root)
    local f = B.f
    local function Pick(cat, label) return function() f.cat = cat and { name = label, filters = cat.filters, node = cat }; Again() end end
    root:CreateRadio("All categories", function() return not f.cat end, Pick())
    local function Add(menu, list, path)
        for _, c in ipairs(list) do
            local token = c.HasFlag and c:HasFlag("WOW_TOKEN_FLAG")
            if c.name and not c.implicitFilter and not token then
                local label = path and path .. " > " .. c.name or c.name
                local function On() return f.cat ~= nil and f.cat.node == c end
                if c.subCategories and #c.subCategories > 0 then
                    local sub = menu:CreateButton(c.name)
                    sub:CreateRadio("All of " .. c.name, On, Pick(c, label))
                    Add(sub, c.subCategories, label)
                else menu:CreateRadio(c.name, On, Pick(c, label)) end
            end
        end
    end
    Add(root, AuctionCategories or {})
end
local function ClassMenu(root)
    root:CreateRadio("Any class", function() return not B.f.class end, function() B.f.class = nil; Again() end)
    for _, c in ipairs(CLASSES) do root:CreateRadio(ClassName(c), function() return B.f.class == c end, function() B.f.class = c; Again() end) end
end
local function QualityColor(q) return q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q] and ITEM_QUALITY_COLORS[q].hex or "|cffffffff" end
local function QualityMenu(root)
    for q = 0, 5 do
        root:CreateCheckbox(QualityColor(q) .. QUALITY[q] .. "|r", function() return B.f.quality[q] == true end,
            function() B.f.quality[q] = not B.f.quality[q] or nil; Again() end)
    end
end
local function QualityText()
    local out = {}
    for q = 0, 5 do if B.f.quality[q] then table.insert(out, QUALITY[q]) end end
    return #out == 0 and "Any quality" or table.concat(out, ", ")
end

local function Pct(pct) return pct and string.format("%s%.0f%%|r", pct <= 70 and GREEN or pct > 105 and RED or "", pct) or "" end

local function CreateBrowse(w)
    local p = Page(w)
    page = p
    local f = B.f
    local clearing = false
    -- number boxes write straight into the filters. live: checked here, so the list follows while typing
    local function Number(key, x, y, width, hint, times, live)
        local e
        e = Input(p, width, 22, hint, function()
            if clearing then return end
            local v = tonumber(e:GetText())
            f[key] = v and v > 0 and v * (times or 1) or nil
            if live then B.rows = nil; p.list.offset = 0; if B.searched and not B.searching then Done() end end
        end, function() Search() end)
        e.back:SetPoint("TOPLEFT", x, y)
        p.boxes[key] = e
    end
    local function Label(text, x, y, width)
        local t = Text(p, "GameFontDisableSmall", width)
        t:SetPoint("TOPLEFT", x, y - 5)
        t:SetText(text)
    end
    p.boxes = {}
    p.name = Input(p, 250, 24, "Item name (empty: everything)", function() f.text = p.name:GetText() end, function() Search() end)
    p.name.back:SetPoint("TOPLEFT", 0, 0)
    p.cat = FlatButton(p, "", 190, 24, function(self) Menu(self, CategoryMenu) end, "Weapons, armor by type and slot, recipes, trade goods...", false, "Category")
    p.cat:SetPoint("TOPLEFT", 256, 0)
    p.class = FlatButton(p, "", 120, 24, function(self) Menu(self, ClassMenu) end, "Weapons and armor this class can learn to use.", false, "Class")
    p.class:SetPoint("TOPLEFT", 452, 0)
    p.quality = FlatButton(p, "", 120, 24, function(self) Menu(self, QualityMenu) end, "Pick one or more.", false, "Quality")
    p.quality:SetPoint("TOPLEFT", 578, 0)
    p.go = FlatButton(p, "Search", 132, 24, function() Search() end, nil, true)
    p.go:SetPoint("TOPLEFT", 704, 0)

    Label("Item level", 4, -30, 58)
    Number("ilvlLow", 62, -30, 42, "min", 1, true)
    Number("ilvlHigh", 108, -30, 42, "max", 1, true)
    Label("Needs level", 164, -30, 70)
    Number("needLow", 236, -30, 42, "min")
    Number("needHigh", 282, -30, 42, "max")
    Label("Price up to", 338, -30, 66)
    Number("most", 406, -30, 62, "gold", 10000, true)
    p.usable = FlatButton(p, "I can use it", 100, 22, function() f.usable = not f.usable or nil; Again() end, "Only what this character can use right now.")
    p.usable:SetPoint("TOPLEFT", 480, -30)
    p.below = FlatButton(p, "Below market", 100, 22, function() f.below = not f.below or nil; B.rows = nil; p.list.offset = 0; if B.searched and not B.searching then Done() else Redraw() end end,
        "Only items whose cheapest auction costs less than their market value.")
    p.below:SetPoint("TOPLEFT", 586, -30)
    p.reset = FlatButton(p, "Reset filters", 132, 22, function()
        clearing = true
        p.name:SetText("")
        for _, e in pairs(p.boxes) do e:SetText("") end
        clearing = false
        for k in pairs(f) do f[k] = nil end
        f.quality, f.text = {}, ""
        B.rows = nil
        Status("")
    end)
    p.reset:SetPoint("TOPLEFT", 704, -30)

    p.status = Text(p, "GameFontDisableSmall", 480)
    p.status:SetPoint("TOPLEFT", 4, -59)
    p.more = FlatButton(p, "Load more", 90, 16, function()
        if B.full or asks.browse or not ns.ahOpen then return end
        B.limit = #B.raw + PART
        LoadMore()
    end)
    p.more:SetPoint("TOPLEFT", 490, -57)

    -- the results
    local COLS = { { "Item", 300, nil, "name" }, { "Item level", 75, "RIGHT", "ilvl" }, { "Needs level", 80, "RIGHT", "need" }, { "Listed", 70, "RIGHT", "qty" },
        { "Cheapest", 105, "RIGHT", "min" }, { "Market value", 105, "RIGHT", "market" }, { "Of market", 71, "RIGHT", "pct" } }
    local top = CreateFrame("Frame", nil, p)
    top:SetPoint("TOPLEFT", 0, -76)
    top:SetSize(W - 24, 218)
    p.list = List(top, COLS, function(r, e)
        if not names[e.ks] and ns.ahOpen then
            local info = C_AuctionHouse.GetItemKeyInfo(e.key)
            if info and info.itemName then names[e.ks] = info.itemName end
        end
        local c = r.cells
        c[1]:SetText(QualityColor(e.quality) .. (names[e.ks] or e.name) .. "|r")
        c[2]:SetText(e.ilvl and tostring(e.ilvl) or ""); c[3]:SetText((e.need or 0) > 1 and tostring(e.need) or ""); c[4]:SetText(tostring(e.qty))
        c[5]:SetText(e.min and Money(e.min) or e.qty > 0 and GREY .. "bid only|r" or GREY .. "gone|r")
        c[6]:SetText(e.market and Money(e.market) or GREY .. (e.varies and "by ending" or "?") .. "|r")
        c[7]:SetText(Pct(e.pct))
        if B.sel and B.sel.ks == e.ks then r.fill:SetColorTexture(unpack(C.now)) end
    end, 10)
    p.list.head:SetPoint("TOPLEFT", 0, 0)
    for _, r in ipairs(p.list.rows) do r:SetScript("OnClick", function(self) if self.entry and ns.ahOpen then Open(self.entry) end end) end
    p.heads = {}
    local x = 30
    for _, col in ipairs(COLS) do
        local h = CreateFrame("Button", nil, p.list.head)      -- click a column title: sort by it, again: the other way round
        h:SetPoint("LEFT", x, 0)
        h:SetSize(col[2], 18)
        h:SetScript("OnClick", function()
            B.sort, B.down = col[4], B.sort == col[4] and not B.down
            B.rows, p.list.offset = nil, 0
            Redraw()
        end)
        p.heads[col[4]], x = h, x + col[2]
    end

    -- the opened item
    local bar = Box(p, C.card, W - 24, 30)
    bar:SetPoint("TOPLEFT", 0, -300)
    p.title = Text(bar, "GameFontHighlight", 330)
    p.title:SetPoint("LEFT", 8, 0)
    p.keep = FlatButton(bar, "", 90, 20, function() if B.sel then ns.ToggleKeep(B.sel.id); Redraw() end end,
        "For things you buy for yourself: a plan never posts or sells this item. Press again to undo.", false, "Keep it")
    p.keep:SetPoint("RIGHT", -8, 0)
    p.buy = FlatButton(bar, "", 210, 22, ClickBuy, "Asks the auction house for the exact price. A second press buys.", true, "Buy")
    p.buy:SetPoint("RIGHT", p.keep, "LEFT", -8, 0)
    p.qty = Input(bar, 60, 22, "how many", function()
        if B.buy and B.buy.kind ~= "wait" then CancelBuy() end
        Redraw()
    end)
    p.qty.back:SetPoint("RIGHT", p.buy, "LEFT", -6, 0)
    p.msg = Text(p, "GameFontHighlightSmall", 590)
    p.msg:SetPoint("TOPLEFT", 4, -334)
    local bottom = CreateFrame("Frame", nil, p)
    bottom:SetPoint("TOPLEFT", 0, -350)
    bottom:SetSize(W - 24, 138)
    p.auctions = List(bottom, { { "Auctions", 310 }, { "Qty", 70, "RIGHT" }, { "Price each", 120, "RIGHT" }, { "Of market", 80, "RIGHT" }, { "Time left", 120, "RIGHT" } }, function(r, a)
        local c = r.cells
        c[1]:SetText(ns.FullName(a.id, a.var) .. (a.own and GREY .. "  (yours)|r" or ""))
        c[2]:SetText(tostring(a.qty)); c[3]:SetText(a.unit and Money(a.unit) or GREY .. "bid only|r")
        local market
        if a.var then market = ns.EndingValue(a.id, a.var) else market = ns.ValueOf(a.id) end
        c[4]:SetText(Pct(a.unit and market and market > 0 and a.unit / market * 100)); c[5]:SetText(a.left and TIME_LEFT[a.left] or "")
        if a.auction and a.unit and not a.own then
            r.buy.label:SetText(B.buy and B.buy.auction == a.auction and "..." or B.sure == a.auction and "Sure?" or "Buy")
            r.buy:Show()
        else r.buy:Hide() end
    end, 6)
    p.auctions.head:SetPoint("TOPLEFT", 0, 0)
    for _, r in ipairs(p.auctions.rows) do
        r.buy = FlatButton(r, "Buy", 64, 16, function() ClickAuction(r.entry) end, "Buys this auction at its price. Asks once more.", true)
        r.buy:SetPoint("RIGHT", -8, 0)
        -- a price of a stackable item: everything up to it
        r:SetScript("OnClick", function(self)
            local s, n = B.sel, 0
            if not (self.entry and s and s.commodity) or B.buy then return end
            for _, a in ipairs(s.rows) do
                if not a.own then n = n + a.qty end
                if a == self.entry then break end
            end
            p.qty:SetText(tostring(n))
        end)
    end

    function p.Refresh()
        if not B.rows then B.rows = Rows() end
        p.cat.label:SetText(f.cat and f.cat.name or "All categories")
        p.class.label:SetText(f.class and ClassName(f.class) or "Any class")
        p.quality.label:SetText(QualityText())
        Short(p.usable, "I can use it", f.usable or false)
        Short(p.below, "Below market", f.below or false)
        p.status:SetText(B.status)
        if #B.raw > 0 and not B.full and not asks.browse and ns.ahOpen then p.more:Show() else p.more:Hide() end
        p.list.empty:SetText(B.searching and "Searching..." or not ns.ahOpen and "Go to the auction house to search it." or B.searched and "Nothing found with these filters."
            or "Type a name or pick a category, then press Search. Click a result to see its auctions.")
        p.list.data = B.rows
        p.list.Draw()

        local s, b = B.sel, B.buy
        p.title:SetText(s and (names[s.ks] or ns.FullName(s.id)) or GREY .. "Click a result above to buy it.|r")
        p.msg:SetText(B.msg)
        if s then
            local kept = ns.Settings().keep[s.id]
            Short(p.keep, kept and "Kept" or "Keep it", kept or false)
            p.keep:Show()
        else p.keep:Hide() end
        if s and s.commodity then
            local cost, n = Cost(Wanted())
            p.buy.label:SetText(b and (b.kind == "confirm" and "Confirm: " .. Money(b.total) or b.kind == "quote" and "Asking for the price..." or "Buying...")
                or n > 0 and string.format("Buy %d for %s", n, Money(cost)) or "Buy")
            p.buy:Show(); p.qty.back:Show()
        else p.buy:Hide(); p.qty.back:Hide() end
        p.auctions.empty:SetText(s and (s.loading and "Loading the auctions..." or "Nothing left: someone was faster.") or "")
        p.auctions.data = s and s.rows or {}
        p.auctions.Draw()
    end
    return p
end
ns.AddPage("browse", "Browse", CreateBrowse, nil, "snipe")

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
for _, e in ipairs({ "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" }) do ns.On(e, OnBrowse) end
ns.On("AUCTION_HOUSE_BROWSE_FAILURE", function() if asks.browse and asks.browse.sent then asks.browse.go() end end)
for _, e in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "COMMODITY_SEARCH_RESULTS_ADDED" }) do ns.On(e, function(_, id) OnAuctions(true, id) end) end
for _, e in ipairs({ "ITEM_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_ADDED" }) do ns.On(e, function(_, key) OnAuctions(false, key) end) end
-- after Trade.lua's handler, which sets the pause: ask again when it is over
ns.On("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED", function()
    for _, kind in ipairs({ "browse", "item" }) do if asks[kind] and asks[kind].sent then asks[kind].go() end end
end)
ns.On("COMMODITY_PRICE_UPDATED", function(_, unit, total) OnQuote(unit, total) end)
ns.On("COMMODITY_PRICE_UNAVAILABLE", function()
    if B.buy and (B.buy.kind == "quote" or B.buy.kind == "confirm") then CancelBuy(); Msg("The auction house has no price for that many. Try again."); LookSoon() end
end)
ns.On("COMMODITY_PURCHASE_SUCCEEDED", function() local b = B.buy; if b and b.kind == "wait" and not b.auction then Bought(b, b.total) end end)
ns.On("COMMODITY_PURCHASE_FAILED", function()
    if B.buy and not B.buy.auction then B.buy = nil; Msg("Not bought: someone was faster, or the price changed."); LookSoon() end
end)
ns.On("AUCTION_HOUSE_PURCHASE_COMPLETED", function(_, auction) local b = B.buy; if b and b.auction and b.auction == auction then Bought(b, b.price) end end)
ns.On("AUCTION_HOUSE_CLOSED", function()
    asks = {}
    B.buy, B.sure, B.sel, B.raw, B.rows, B.searched, B.searching, B.status, B.msg = nil, nil, nil, {}, {}, false, false, "", ""
end)
-- names and item levels the game loads later
local function Loaded() if page and #B.raw > 0 then B.rows = nil; Redraw() end end
ns.On("GET_ITEM_INFO_RECEIVED", function() if #B.raw > 0 then ns.Soon(Loaded) end end)
ns.On("ITEM_KEY_ITEM_INFO_RECEIVED", function() if #B.raw > 0 then ns.Soon(Loaded) end end)
