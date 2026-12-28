-- Greedy Goblin: the tabs of the window besides the trade queue and "My auctions" (AHFrame.lua): dashboard, one tab per kind
-- of deal, my bags, sales, prices, settings. Pages only show things and fill the queue; no protected calls here.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local ui, Settings, Money = ns.ui, ns.Settings, ns.Money
local C, W, Box, Text, FlatButton, List, Page = ui.C, ui.W, ui.Box, ui.Text, ui.FlatButton, ui.List, ui.Page
local GREEN, RED, GREY = "|cff5fd38d", "|cffff8a65", "|cffaaaaaa"

local function Signed(c) return (c < 0 and RED .. "-" or GREEN .. "+") .. Money(math.abs(c)) .. "|r" end
local function Short(b, text, on) b.label:SetText(text); b.on = on; b.fill:SetColorTexture(unpack(on and C.hover or C.btn)) end

---------------------------------------------------------------------------
-- Sales: bought and sold per item, from the auction mails and our own log of purchases
---------------------------------------------------------------------------
-- { [item name] = { bought, cost, sold, got } } since `from`; proceeds are after the 5% cut, without returned deposits
function ns.SalesSummary(from)
    local out, names = {}, {}
    local function Row(n) out[n] = out[n] or { name = n, bought = 0, cost = 0, sold = 0, got = 0 }; return out[n] end
    for _, m in ipairs(GreedyGoblinDB.mySales or {}) do
        local qty, price = m.qty or 1, m.price or 0
        if (m.t or 0) >= from and m.item then
            if m.kind == "sold" then
                -- stacks: the mail's price field holds the quantity, but the cut is 5% of the whole sale
                local got = (price > qty and qty == 1) and price * (1 - ns.AH_CUT) or (m.cut and m.cut > 0 and m.cut * 19) or m.net or 0
                local r = Row(m.item); r.sold, r.got = r.sold + qty, r.got + got
            elseif m.kind == "bought" and qty == 1 and price > 1 then
                local r = Row(m.item); r.bought, r.cost = r.bought + 1, r.cost + price
            end
        end
    end
    -- stacks bought: our log has their price
    for _, e in ipairs(GreedyGoblinDB.ahLog or {}) do
        if e.kind == "bought" and e.ok and (e.t or 0) >= from and e.id and e.price and (e.qty or 0) > 0 then
            local known = GreedyGoblinDB.items and GreedyGoblinDB.items[e.id]
            local n = names[e.id] or GetItemInfo(e.id) or (known and known.name)
            if n then
                names[e.id] = n
                local r = Row(n)
                if not (e.qty == 1 and e.price > 1 and r.bought > 0) then r.bought, r.cost = r.bought + e.qty, r.cost + e.price end
                r.id = e.id
            end
        end
    end
    return out
end

-- profit on what was sold: against the average paid (this range, else ever); nil when nothing is known about the cost
local function SalesRows(days)
    local from = days and time() - days * 86400 or 0
    local now, ever = ns.SalesSummary(from), ns.SalesSummary(0)
    local rows, total, unknown = {}, 0, 0
    for n, r in pairs(now) do
        local e = r.bought > 0 and r or ever[n]
        if r.sold > 0 and e.bought > 0 then r.profit = r.got - r.sold * e.cost / e.bought; total = total + r.profit
        elseif r.sold > 0 then unknown = unknown + r.got end
        table.insert(rows, r)
    end
    table.sort(rows, function(x, y)
        local a, b = x.profit or x.got, y.profit or y.got
        if a ~= b then return a > b end
        return x.name < y.name
    end)
    return rows, total, unknown
end
ns.SalesRows = SalesRows

-- item ids by name, for icons and tooltips
local byName, byNameOf
local function IdOf(name)
    local items = GreedyGoblinDB.items
    if items and byNameOf ~= items then
        byName, byNameOf = {}, items
        for id, i in pairs(items) do if i.name then byName[i.name] = id end end
    end
    return byName and byName[name]
end

---------------------------------------------------------------------------
-- Dashboard
---------------------------------------------------------------------------
local KINDS = { { "snipe", "Snipes" }, { "gap", "Gap flips" }, { "ending", "Good endings" }, { "de", "Disenchant" }, { "vendor", "To merchant" } }

local function DayRows(n)
    local days = GreedyGoblinDB.gold and GreedyGoblinDB.gold.days or {}
    local sum, out = {}, {}
    for key, d in pairs(days) do
        local day = key:match("|(.+)$")
        if day then local s = sum[day] or { 0, 0 }; s[1], s[2] = s[1] + d.inc, s[2] + d.out; sum[day] = s end
    end
    for i = 0, n - 1 do
        local t = time() - i * 86400
        local s = sum[date("%Y-%m-%d", t)] or { 0, 0 }
        table.insert(out, { day = i == 0 and "Today" or i == 1 and "Yesterday" or date("%a %d %b", t), inc = s[1], out = s[2] })
    end
    return out
end

local function CreateHome(w)
    local p = Page(w)
    p.cards = {}
    for i, title in ipairs({ "Your gold", "Today, all characters", "Flip profit, 7 days", "Listed for sale" }) do
        local b = Box(p, C.card, 203, 62)
        b:SetPoint("TOPLEFT", (i - 1) * 211, 0)
        local h = Text(b, "GameFontDisableSmall", 185)
        h:SetPoint("TOPLEFT", 10, -10)
        h:SetText(title)
        p.cards[i] = Text(b, "GameFontHighlight", 185)
        p.cards[i]:SetPoint("TOPLEFT", 10, -30)
    end
    p.plan = FlatButton(p, "Make a plan", 200, 44, function() ns.MakePlan() end, ns.PLAN_TIP, true)
    p.plan:SetPoint("TOPLEFT", 0, -78)
    local go = FlatButton(p, "Open the trade queue", 160, 44, function() ns.SelectAHPage("queue") end)
    go:SetPoint("LEFT", p.plan, "RIGHT", 8, 0)
    p.say = Text(p, "GameFontHighlightSmall", 440)
    p.say:SetPoint("LEFT", go, "RIGHT", 14, 0)
    p.say:SetHeight(44)
    p.say:SetWordWrap(true)
    p.kinds = {}
    for i, k in ipairs(KINDS) do
        local b = FlatButton(p, "", 160, 40, function() ns.SelectAHPage(k[1]) end)
        b:SetPoint("TOPLEFT", (i - 1) * 168, -138)
        p.kinds[k[1]] = b
    end
    p.list = List(p, { { "Day", 200 }, { "Earned", 180, "RIGHT" }, { "Spent", 180, "RIGHT" }, { "Difference", 180, "RIGHT" } }, function(r, e)
        local c = r.cells
        c[1]:SetText(e.day); c[2]:SetText(Money(e.inc)); c[3]:SetText(Money(e.out)); c[4]:SetText(Signed(e.inc - e.out))
    end, 12)
    p.list.head:SetPoint("TOPLEFT", 0, -206)
    function p.Refresh()
        local inc, out = ns.GoldToday()
        local _, profit = SalesRows(7)
        local listed, n = 0, 0
        for _, a in ipairs(ns.OwnAuctions()) do listed, n = listed + (a[4] or 0) * a[3], n + 1 end
        p.cards[1]:SetText(Money(GetMoney()))
        p.cards[2]:SetText(Signed(inc - out))
        p.cards[3]:SetText(Signed(profit))
        p.cards[4]:SetText(n > 0 and string.format("%s  %s(%d)|r", Money(listed), GREY, n) or GREY .. (ns.ahOpen and "nothing" or "at the AH only") .. "|r")
        local steps = #ns.TradeQueue().steps
        p.say:SetText(ns.planWanted and "Scanning the market. The plan is made when it is done; keep the auction house open."
            or steps > 0 and string.format("%s%d step(s) in the trade queue.", ns.planMsg and ns.planMsg .. "\n" or "", steps)
            or ns.planMsg or (ns.ahOpen and "Press Make a plan to start." or "Go to the auction house, then press Make a plan."))
        local count = {}
        for _, d in ipairs(ns.FoundDeals()) do count[d.src] = (count[d.src] or 0) + 1 end
        for _, k in ipairs(KINDS) do p.kinds[k[1]].label:SetText(string.format("%s: %s", k[2], ns.found and tostring(count[k[1]] or 0) or "-")) end
        p.list.data = DayRows(12)
        p.list.Draw()
    end
    return p
end

---------------------------------------------------------------------------
-- One tab per kind of deal
---------------------------------------------------------------------------
local ABOUT = {
    snipe = { "Listed far below what the item sells for. Bought to post again at market.", "Sell each" },
    gap = { "Buy the whole cheap part of a stackable item, then post at the next price up.", "Sell each" },
    ending = { "Green gear with a wanted ending (\"of the Bear\"), listed far below others with that ending.", "Sell each" },
    de = { "Gear that costs less than the dust and shards it disenchants into. \"Back in all\" is what the materials bring, on average, after the AH cut.", "Back in all" },
    vendor = { "Listed for less than a merchant pays. Never sold it before? Try one first: a few items have a price no merchant pays.", "Merchant pays" },
}
-- the amounts - and + go through: small steps for small ones
local GAP_LEAST = { 500, 1000, 1500, 2000, 2500, 3000, 4000, 5000, 7500, 10000, 15000, 20000, 30000, 40000, 50000, 75000, 100000, 200000, 500000 }
local function NextLeast(now, up)
    local new = now
    if up then for _, v in ipairs(GAP_LEAST) do if v > now then return v end end
    else for _, v in ipairs(GAP_LEAST) do if v < now then new = v end end end
    return new
end
local function CreateDeals(kind)
    return function(w)
        local p = Page(w)
        local about = Text(p, "GameFontHighlightSmall", 560)
        about:SetPoint("TOPLEFT", 4, -4)
        about:SetText(ABOUT[kind][1])
        p.sum = Text(p, "GameFontDisableSmall", 560)
        p.sum:SetPoint("TOPLEFT", 4, -22)
        local go = FlatButton(p, "Open the trade queue", 150, 26, function() ns.SelectAHPage("queue") end, nil, true)
        go:SetPoint("TOPRIGHT", 0, -4)
        p.list = List(p, { { "Item", 205 }, { "Qty", 50, "RIGHT" }, { "Each up to", 90, "RIGHT" }, { ABOUT[kind][2], 100, "RIGHT" },
            { "Cost in all", 100, "RIGHT" }, { "Profit about", 105, "RIGHT" }, { "Sells in", 80, "RIGHT" } }, function(r, d)
            local c = r.cells
            -- after a restart the game may not know the item yet: the name saved with the deal
            local name = d.name and not GetItemInfo(d.id) and d.name .. (d.var and " " .. (ns.EndingName(d.var) or "") or "") or ns.StepName(d)
            c[1]:SetText(name); c[2]:SetText(tostring(d.qty)); c[3]:SetText(Money(d.max))
            -- disenchanting: the total, next to the total cost. The others: what one brings
            local worth = kind == "de" and d.profit + d.cost or kind == "vendor" and math.floor((d.profit + d.cost) / d.qty + 0.5) or d.value
            if d.mats then c[1]:SetText(name .. GREY .. " > " .. d.mats .. " " .. (d.mat or "materials") .. "|r") end
            c[4]:SetText(worth and Money(worth) or "?"); c[5]:SetText(Money(d.cost)); c[6]:SetText(GREEN .. Money(d.profit) .. "|r")
            c[7]:SetText((not d.sells and GREY or d.sells <= 1 and GREEN or d.sells > 3 and RED or "|cffffffff") .. ns.SellText(d.sells) .. "|r")
            local on = ns.QueuedDeal(d) ~= nil
            Short(r.add, on and "Queued" or "Add", on)
        end)
        for _, r in ipairs(p.list.rows) do
            r.add = FlatButton(r, "Add", 64, 16, function() if r.entry then ns.ToggleDeal(r.entry); p.Refresh() end end,
                "Puts this deal into the trade queue, or takes it out again. The live price is checked before you buy.", false, "Trade queue")
            r.add:SetPoint("RIGHT", -8, 0)
        end
        p.list.head:SetPoint("TOPLEFT", 0, kind == "gap" and -78 or -50)
        if kind == "gap" then
            local t = Text(p, "GameFontHighlightSmall", 130)
            t:SetPoint("TOPLEFT", 4, -47)
            t:SetText("Least profit per flip:")
            local function Change(up) ns.SetGapProfit(NextLeast(tonumber(Settings().gapProfit) or 500, up)); p.list.offset = 0; p.Refresh() end
            local tip = "Flips that make less are hidden and never queued. Lower it to see more of the last scan; Add puts one into the queue."
            p.less = FlatButton(p, "-", 24, 20, function() Change(false) end, tip)
            p.less:SetPoint("TOPLEFT", 138, -43)
            p.least = Text(p, "GameFontHighlight", 90, "CENTER")
            p.least:SetPoint("LEFT", p.less, "RIGHT", 4, 0)
            p.more = FlatButton(p, "+", 24, 20, function() Change(true) end, tip)
            p.more:SetPoint("LEFT", p.least, "RIGHT", 4, 0)
            p.hidden = Text(p, "GameFontDisableSmall", 300)
            p.hidden:SetPoint("LEFT", p.more, "RIGHT", 12, 0)
        end
        function p.Refresh()
            if kind == "gap" then
                local least, n = tonumber(Settings().gapProfit) or 500, 0
                for _, d in ipairs(ns.found or {}) do if d.src == "gap" and d.profit < least then n = n + 1 end end
                p.least:SetText(Money(least))
                p.hidden:SetText(n > 0 and n .. " smaller hidden" or "")
            end
            local rows, cost, profit = {}, 0, 0
            for _, d in ipairs(ns.FoundDeals()) do
                if d.src == kind then table.insert(rows, d); cost, profit = cost + d.cost, profit + d.profit end
            end
            p.sum:SetText(ns.found and string.format("Market scan %s: %d found, all of them cost %s for about %s profit.", ns.AgoText(ns.foundAt), #rows, Money(cost), Money(profit)) or "")
            p.list.empty:SetText(ns.found and "None in the last market scan." or "Press Scan market or Make a plan at the auction house first.")
            p.list.data = rows
            p.list.Draw()
        end
        return p
    end
end

---------------------------------------------------------------------------
-- My bags
---------------------------------------------------------------------------
local ACT = { post = GREEN .. "Post|r", vendor = "|cffffd100Merchant|r", de = "|cffc58cffDisenchant|r", none = GREY .. "Leave|r" }
local function CreateBags(w)
    local p = Page(w)
    local about = Text(p, "GameFontHighlightSmall", 640)
    about:SetPoint("TOPLEFT", 4, -4)
    about:SetText("What a plan does with your bags. Keep: never posted or sold. Click an item to post it at your own price.")
    p.sum = Text(p, "GameFontDisableSmall", 640)
    p.sum:SetPoint("TOPLEFT", 4, -22)
    p.list = List(p, { { "Item", 280 }, { "Qty", 55, "RIGHT" }, { "Each", 110, "RIGHT" }, { "Total", 110, "RIGHT" }, { "Plan", 90, "CENTER" } }, function(r, e)
        local c = r.cells
        c[1]:SetText(e.name); c[2]:SetText(tostring(e.qty))
        c[3]:SetText(e.each > 0 and Money(e.each) or ""); c[4]:SetText(e.each > 0 and Money(e.each * e.qty) or "")
        c[5]:SetText(e.kept and "Keep" or ACT[e.act])
        local on = ns.PostQueued(e.id) ~= nil
        Short(r.post, on and "Queued" or "Post", on)
        if e.market and not ns.Char().bound[e.id] and not e.kept then r.post:Show() else r.post:Hide() end
        Short(r.keep, e.kept and "Kept" or "Keep", e.kept)
    end)
    for _, r in ipairs(p.list.rows) do
        r:SetScript("OnClick", function(self) if self.entry then ns.OpenAuction(self.entry.id) end end)
        r.keep = FlatButton(r, "Keep", 54, 16, function() if r.entry then ns.ToggleKeep(r.entry.id); p.Refresh() end end, "Never post or sell this item in a plan. Press again to undo.")
        r.keep:SetPoint("RIGHT", -8, 0)
        r.post = FlatButton(r, "Post", 60, 16, function() if r.entry then ns.TogglePost(r.entry); p.Refresh() end end, "Puts a post of this item into the trade queue, or takes it out again.")
        r.post:SetPoint("RIGHT", r.keep, "LEFT", -4, 0)
    end
    p.list.head:SetPoint("TOPLEFT", 0, -50)
    p.list.empty:SetText("Your bags are empty.")
    function p.Refresh()
        local rows, post, vendor, de = ns.BagPlan(), 0, 0, 0
        for _, e in ipairs(rows) do
            if e.act == "post" then post = post + e.each * e.qty elseif e.act == "vendor" then vendor = vendor + e.each * e.qty
            elseif e.act == "de" then de = de + e.each * e.qty end
        end
        p.sum:SetText(string.format("To post: about %s. For a merchant: %s.%s The price is checked again before each post.", Money(post), Money(vendor),
            de > 0 and " To disenchant: about " .. Money(de) .. "." or ""))
        p.list.data = rows
        p.list.Draw()
    end
    return p
end

---------------------------------------------------------------------------
-- Sales
---------------------------------------------------------------------------
local function CreateSales(w)
    local p = Page(w)
    local range, buttons = 7, {}
    for i, b in ipairs({ { 1, "24 hours" }, { 7, "7 days" }, { 30, "30 days" }, { 0, "All" } }) do
        local x = FlatButton(p, b[2], 80, 24, function() range = b[1]; p.Refresh() end)
        x:SetPoint("TOPLEFT", (i - 1) * 86, 0)
        x.days = b[1]
        buttons[i] = x
    end
    p.sum = Text(p, "GameFontHighlightSmall", 460, "RIGHT")
    p.sum:SetPoint("TOPRIGHT", -4, -6)
    p.list = List(p, { { "Item", 270 }, { "Bought", 65, "RIGHT" }, { "Paid each", 105, "RIGHT" }, { "Sold", 65, "RIGHT" }, { "Got each", 105, "RIGHT" },
        { "Got in all", 105, "RIGHT" }, { "Profit", 95, "RIGHT" } }, function(r, e)
        local c = r.cells
        c[1]:SetText(e.name)
        c[2]:SetText(e.bought > 0 and tostring(e.bought) or ""); c[3]:SetText(e.bought > 0 and Money(e.cost / e.bought) or "")
        c[4]:SetText(e.sold > 0 and tostring(e.sold) or ""); c[5]:SetText(e.sold > 0 and Money(e.got / e.sold) or "")
        c[6]:SetText(e.sold > 0 and Money(e.got) or ""); c[7]:SetText(e.profit and Signed(e.profit) or "")
    end)
    p.list.head:SetPoint("TOPLEFT", 0, -50)
    p.list.empty:SetText("No sales or purchases in this time. Sales are read from your auction mails when you open a mailbox.")
    function p.Refresh()
        for _, b in ipairs(buttons) do Short(b, b.label:GetText(), b.days == range) end
        local rows, total, unknown = SalesRows(range > 0 and range or nil)
        for _, r in ipairs(rows) do r.id = r.id or IdOf(r.name) end
        p.sum:SetText("Profit on what sold: " .. Signed(total) .. (unknown > 0 and "     sold without a known cost: " .. Money(unknown) or ""))
        p.list.data = rows
        p.list.Draw()
    end
    return p
end

---------------------------------------------------------------------------
-- Prices: look any item up in the last market scan
---------------------------------------------------------------------------
local MOST = 200
function ns.FindPrices(text)
    text = (text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local out = {}
    if not (m and #text >= 2) then return out, m end
    for id, it in pairs(m.items) do
        local name = it.name ~= "" and it.name or GetItemInfo(id)
        if name and name:lower():find(text, 1, true) then
            local _, day = ns.SalesOf(id)
            table.insert(out, { id = id, name = name, n = it.q or 0, min = it.min, market = ns.ValueOf(id), day = day })
        end
    end
    table.sort(out, function(x, y) if x.name ~= y.name then return x.name < y.name end return x.id < y.id end)
    while #out > MOST do table.remove(out) end
    return out, m
end
local function CreatePrices(w)
    local p = Page(w)
    p.box = ui.Input(p, 320, 26, "Item name", function() p.list.offset = 0; p.Refresh() end)
    local back = p.box.back
    back:SetPoint("TOPLEFT", 0, 0)
    p.sum = Text(p, "GameFontDisableSmall", 480)
    p.sum:SetPoint("LEFT", back, "RIGHT", 12, 0)
    p.list = List(p, { { "Item", 300 }, { "Listed", 80, "RIGHT" }, { "Cheapest", 120, "RIGHT" }, { "Market value", 120, "RIGHT" }, { "Of market", 80, "RIGHT" },
        { "Sold a day", 90, "RIGHT" } }, function(r, e)
        local c = r.cells
        c[1]:SetText(e.name); c[2]:SetText(tostring(e.n)); c[3]:SetText(e.min and Money(e.min) or ""); c[4]:SetText(e.market and Money(e.market) or "?")
        local pct = e.min and e.market and e.market > 0 and e.min / e.market * 100
        c[5]:SetText(pct and string.format("%s%.0f%%|r", pct <= 70 and GREEN or pct > 105 and RED or "", pct) or "")
        c[6]:SetText(e.day and string.format(e.day < 10 and "%.1f" or "%.0f", e.day) or "?")
    end)
    p.list.head:SetPoint("TOPLEFT", 0, -50)
    function p.Refresh()
        local text = p.box:GetText() or ""
        local rows, m = ns.FindPrices(text)
        p.sum:SetText(m and "Type part of a name. Prices from the scan " .. ns.AgoText(m.time) .. "; sold a day is for the whole region." or "")
        p.list.empty:SetText(not m and "No market scan yet: press Scan market at the auction house." or #text < 2 and "Type at least 2 letters." or "Nothing listed with that name.")
        p.list.data = rows
        p.list.Draw()
    end
    return p
end

---------------------------------------------------------------------------
-- Settings (a new setting: DEFAULTS in Core.lua + a line here)
---------------------------------------------------------------------------
local function Pct(v) return v .. "%" end
local NUMBERS = {
    { "uiSize", "Size of this window and its text (or drag its corner)", 10, 60, function() return ns.MaxSize() end, function(v) return math.min(v, ns.MaxSize()) .. "%" end, ns.ApplySize },
    { "budgetPct", "Gold deals may use per visit", 10, 10, 100, Pct },
    { "minProfit", "Least profit of a deal (gap flips: on their tab)", 100, 100, 100000, Money },
    { "minRoi", "Least profit compared to the cost", 5, 5, 100, Pct },
    { "minPerPress", "Least profit per button press", 50, 0, 5000, Money },
    { "snipePct", "Snipes: at or below this part of market value", 5, 20, 90, Pct },
    { "gapPct", "Gap flips: next price at least this much higher", 5, 10, 100, Pct },
    { "gapDay", "Gap flips: at most this part of a day of sales", 5, 5, 100, Pct },
    { "minSaleRate", "Only buy items with at least this sale rate", 5, 0, 90, Pct },
    { "giveUp", "Single items: tries at the auction house before merchant or disenchant", 1, 0, 10, function(v) return v == 0 and "Never" or v == 1 and "1 try" or v .. " tries" end },
    { "maxDeals", "Most deals added from one scan", 5, 5, 200, tostring },
}
local SWITCHES = {
    { "openFirst", "Open Greedy Goblin first at the auction house" },
    { "autoPlan", "Every market scan also plans my bags" },
    { "trackSellers", "Save seller names in market scans (bigger file)" },
    { "saleAlert", "Popup when an auction sells" },
    { "saleSound", "Coin sound when an auction sells" },
    { "bagMarks", "AH / V / DE letters on items in the bags" },
    { "tooltip", "Prices when you hover over an item" },
    { "profWindow", "Greedy Goblin's own profession window" },
}
local function CreateSettings(w)
    local p = Page(w)
    p.nums, p.switches = {}, {}
    for i, n in ipairs(NUMBERS) do
        local key, step, lo, hi = n[1], n[3], n[4], n[5]
        local row = Box(p, i % 2 == 1 and C.odd or C.even, W - 24, 24)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * 24)
        local t = Text(row, "GameFontHighlightSmall", 420)
        t:SetPoint("LEFT", 8, 0)
        t:SetText(n[2])
        local function Change(by)
            local s = Settings()
            local most = type(hi) == "function" and hi() or hi
            s[key] = math.max(lo, math.min(most, math.min(tonumber(s[key]) or lo, most) + by))
            if n[7] then n[7]() end
            p.Refresh()
        end
        local minus = FlatButton(row, "-", 24, 20, function() Change(-step) end)
        minus:SetPoint("LEFT", 440, 0)
        local v = Text(row, "GameFontHighlight", 110, "CENTER")
        v:SetPoint("LEFT", minus, "RIGHT", 4, 0)
        local plus = FlatButton(row, "+", 24, 20, function() Change(step) end)
        plus:SetPoint("LEFT", v, "RIGHT", 4, 0)
        p.nums[key] = { minus = minus, plus = plus, text = v, show = n[6] }
    end
    local y = -#NUMBERS * 24 - 10
    for i, s in ipairs(SWITCHES) do
        local b = FlatButton(p, "", 50, 20, function() Settings()[s[1]] = not Settings()[s[1]]; if ns.RepaintBags then ns.RepaintBags() end; p.Refresh() end)
        b:SetPoint("TOPLEFT", 4 + (i - 1) % 2 * 420, y - math.floor((i - 1) / 2) * 26)
        local t = Text(p, "GameFontHighlightSmall", 340)
        t:SetPoint("LEFT", b, "RIGHT", 8, 0)
        t:SetText(s[2])
        p.switches[s[1]] = b
    end
    y = y - math.ceil(#SWITCHES / 2) * 26 - 10
    p.prof = FlatButton(p, "Scan professions", 140, 24, function() ns.UpdateAll() end, "Opens each profession window for a moment and reads your recipes.")
    p.prof:SetPoint("TOPLEFT", 4, y)
    p.live = FlatButton(p, "Refresh my items", 140, 24, function() ns.RefreshMyItems() end, "At the auction house: live prices of your auctions, products and reagents, about 2 s each.")
    p.live:SetPoint("LEFT", p.prof, "RIGHT", 6, 0)
    local top = FlatButton(p, "Top recipes", 140, 24, function() ns.TopReport(10) end, "Prints your 10 most profitable recipes into chat.")
    top:SetPoint("LEFT", p.live, "RIGHT", 6, 0)
    p.status = Text(p, "GameFontDisableSmall", W - 40)
    p.status:SetPoint("TOPLEFT", 4, y - 36)
    p.status:SetWordWrap(true)
    p.status:SetSpacing(2)
    function p.Refresh()
        local s = Settings()
        for key, n in pairs(p.nums) do n.text:SetText(n.show(s[key])) end
        for key, b in pairs(p.switches) do Short(b, s[key] and "On" or "Off", s[key] and true or false) end
        p.status:SetText(ns.StatusLines())
    end
    return p
end

---------------------------------------------------------------------------
-- The sidebar, top to bottom
---------------------------------------------------------------------------
ns.AddPage("home", "Dashboard", CreateHome, nil, "queue")
for i, k in ipairs(KINDS) do ns.AddPage(k[1], k[2], CreateDeals(k[1]), i == 1 and "DEALS" or nil, "auctions") end
ns.AddPage("bags", "My bags", CreateBags, "MINE", "auctions")
ns.AddPage("sales", "Sales", CreateSales)
ns.AddPage("prices", "Prices", CreatePrices, "TOOLS")
ns.AddPage("settings", "Settings", CreateSettings)

-- the number of steps and deals next to the tab names
function ns.TabCounts(tabs)
    local count = { queue = #ns.TradeQueue().steps }
    for _, d in ipairs(ns.FoundDeals()) do count[d.src] = (count[d.src] or 0) + 1 end
    for key, b in pairs(tabs) do b.label:SetText(b.text .. ((count[key] or 0) > 0 and "  " .. GREY .. count[key] .. "|r" or "")) end
end

ns.On("PLAYER_LOGIN", function()
    local f, m = GreedyGoblinDB.found, GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    if type(f) == "table" and m and f.t == m.time then ns.found, ns.foundAt = f.list, f.t end
end)
