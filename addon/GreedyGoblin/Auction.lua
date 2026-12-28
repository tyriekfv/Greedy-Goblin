-- Greedy Goblin: the "Auction" tab. Post anything in your bags by hand: any quantity, any price.
--
-- The rules of the trade queue (never below the realm's market value, never below cost) don't apply here: the player decides.
-- The tab only shows what others ask and warns before a price that looks like a typing mistake: that one needs a second press.
-- One press of Post = one auction (ns.PostByHand in Trade.lua), made directly in the click.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local ui, Money = ns.ui, ns.Money
local C, W, Box, Text, FlatButton, Input = ui.C, ui.W, ui.Box, ui.Text, ui.FlatButton, ui.Input

local GetNumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
local GetSlotLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
local LOOK_WAIT = 25          -- seconds until a look at the listings counts as failed
local BIG_DEPOSIT = 0.05     -- a deposit over this part of the price is shown in orange
local OTHERS = 8              -- lines of other sellers
local GREY, RED, GREEN, GOLD = "|cffaaaaaa", "|cffff8a65", "|cff5fd38d", "|cffffd100"

-- sel: key of the picked item. res: what others ask for it { commodity, rows }. auto: the price we filled in ourselves.
-- dur: the time the player picked for this item, nil: ours. sure: the odd price that was pressed once. waiting: a post is under way
local A = { msg = "" }
ns.auction = A
local page

local function KeyOf(id, var) return id .. ":" .. (var or "-") end
-- everything in the bags that can be sold; gear has one line per ending
local function Items()
    local out, at = {}, {}
    for _, bag in ipairs(ns.BagList()) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            local link = GetSlotLink(bag, slot)
            local id = ns.ItemIDFromLink(link)
            if id then
                local var = ns.IsGear(id) and (ns.EndingOf(link) or "") or nil
                local key = KeyOf(id, var)
                if not at[key] then
                    local n = 0
                    for _, s in ipairs(ns.SellSlots(id, var)) do n = n + s[3] end
                    local name, _, quality, _, _, _, _, _, _, _, sell = GetItemInfo(id)
                    local ending = var and ns.EndingName(var)
                    local each
                    if ending then each = ns.EndingValue(id, var) elseif not var or var == "" then each = ns.PostPrice(id, ns.ValueOf(id)) end
                    at[key] = { key = key, id = id, var = var, link = link, qty = n, sell = sell or 0, each = each and math.floor(each), quality = quality,
                        name = ending and ns.FullName(id, var) or name or "item " .. id }
                    if n > 0 then table.insert(out, at[key]) end
                end
            end
        end
    end
    table.sort(out, function(x, y)
        local a, b = (x.each or 0) * x.qty, (y.each or 0) * y.qty
        if a ~= b then return a > b end
        return x.key < y.key
    end)
    return out
end

local function Num(box) return math.max(0, math.floor(tonumber(box:GetText()) or 0)) end
local function Price() return Num(page.gold) * 10000 + Num(page.silver) * 100 + Num(page.copper) end
local function SetPrice(v)
    v = math.floor(v or 0)
    page.gold:SetText(v > 0 and tostring(math.floor(v / 10000)) or "")
    page.silver:SetText(v > 0 and tostring(math.floor(v / 100) % 100) or "")
    page.copper:SetText(v > 0 and tostring(v % 100) or "")
end
local function Picked() for _, e in ipairs(page.items or {}) do if e.key == A.sel then return e end end end
local function Redraw() if page and page:IsShown() then page.Refresh() end end

-- asks what others want for the picked item
local function Look()
    local e = Picked()
    if not e then return end
    local token = {}
    A.look, A.res, A.err = token, nil, nil
    if not ns.ahOpen then A.look = nil; return Redraw() end
    ns.LookUp(e.id, e.var, function(res, err, prices)
        if A.look ~= token then return end
        A.look, A.res, A.err = nil, res, err
        -- no price known before: what the live listings say
        if res and Price() == 0 and not A.auto then
            local v = e.var and e.var ~= "" and ns.EndingValue(e.id, e.var, prices) or res.rows[1] and res.rows[1][1]
            if v then A.auto = math.floor(v); SetPrice(A.auto) end
        end
        Redraw()
    end)
    C_Timer.After(LOOK_WAIT, function() if A.look == token then A.look, A.err = nil, "no answer"; Redraw() end end)
    Redraw()
end

local function Pick(e)
    if A.waiting then return end
    A.sel, A.sure, A.msg, A.auto, A.dur = e.key, nil, "", e.each, nil
    page.qty:SetText(tostring(e.qty))
    SetPrice(e.each)
    Look()
end

-- from other tabs: shows this item here
function ns.OpenAuction(id, var)
    if ns.TradeBusy() then return end
    ns.SelectAHPage("auction")
    if not (page and page:IsShown()) then return end
    for _, e in ipairs(page.items) do if e.id == id and (var == nil or e.var == var) then return Pick(e) end end
end

-- why a price looks like a mistake; nil: it doesn't
local function Odd(e, price)
    if price * (1 - ns.AH_CUT) < e.sell then return "A merchant pays more: " .. Money(e.sell) .. " each." end
    if e.each and price < e.each * 0.5 then return "That is less than half of what it is worth here (" .. Money(e.each) .. ")." end
end
-- one line per price: { { price, units }, ... }
local function Merged(rows)
    local out = {}
    for _, r in ipairs(rows) do
        local last = out[#out]
        if last and last[1] == r[1] then last[2] = last[2] + r[2] else table.insert(out, { r[1], r[2] }) end
    end
    return out
end
-- the gap price: the next price up after a jump of gapPct % (Settings) or more, at least what the item is worth. When even the
-- cheapest one is that far above its worth, that is the one. Over 2.5 times its worth is a joke price, no gap.
-- Returns the price, how many are cheaper, the line it is on
function ns.GapPrice(rows, worth)
    local jump, below = 1 + (tonumber(ns.Settings().gapPct) or 20) / 100, 0
    for i, r in ipairs(rows) do
        local before = i > 1 and rows[i - 1][1] or worth
        if worth and r[1] > worth * ns.ENDING_MAX then return nil end
        if before and r[1] >= before * jump and r[1] >= (worth or 0) then return r[1], below, i end
        below = below + r[2]
    end
end
-- how many this press posts: gear and other single things go up one auction per press
local function Amount(e) local n = math.min(Num(page.qty), e.qty); return A.res and not A.res.commodity and math.min(n, 1) or n, n end

local function Post()
    local e = Picked()
    if not e or A.waiting then return end
    if not A.res then if not A.look then Look() end return end
    local price, n = Price(), Amount(e)
    if price <= 0 or n <= 0 then return end
    local key = e.key .. ":" .. price
    if Odd(e, price) and A.sure ~= key then A.sure = key; return Redraw() end
    local ok, why = ns.PostByHand(e.id, e.var, A.res.commodity, n, price, A.dur, function()
        A.waiting, A.msg = nil, string.format("%sPosted %d x %s at %s.|r", GREEN, n, e.name, Money(price))
        if A.res and not A.res.commodity then page.qty:SetText(tostring(math.max(1, Num(page.qty) - 1))) end
        Redraw()
    end)
    if ok then A.waiting, A.msg = true, "" else A.msg = RED .. (why or "Not posted.") .. "|r" end
    Redraw()
end

local function Short(b, on) b.on = on; b.fill:SetColorTexture(unpack(on and C.hover or C.btn)) end

local function CreateAuction(w)
    local p = ui.Page(w)
    page = p
    p.items = {}
    p.find = Input(p, 240, 22, "Find in your bags", function() Redraw() end)
    p.find.back:SetPoint("TOPLEFT", 0, 0)
    local about = Text(p, "GameFontDisableSmall", 380)
    about:SetPoint("LEFT", p.find.back, "RIGHT", 10, 0)
    about:SetText("Click an item, type how many and the price, press Post.")

    p.list = ui.List(p, { { "Item", 350 }, { "Qty", 60, "RIGHT" }, { "Worth each", 130, "RIGHT" }, { "Total", 130, "RIGHT" }, { "Merchant pays", 120, "RIGHT" } }, function(r, e)
        local c = r.cells
        c[1]:SetText(ui.QualityColor(e.quality) .. e.name .. "|r"); c[2]:SetText(tostring(e.qty))
        c[3]:SetText(e.each and Money(e.each) or GREY .. "?|r"); c[4]:SetText(e.each and Money(e.each * e.qty) or "")
        c[5]:SetText(e.sell > 0 and Money(e.sell) or "")
        if e.key == A.sel then r.fill:SetColorTexture(unpack(C.now)) end
    end, 11)
    p.list.head:SetPoint("TOPLEFT", 0, -30)
    for _, r in ipairs(p.list.rows) do r:SetScript("OnClick", function(self) if self.entry then Pick(self.entry) end end) end

    local card = Box(p, C.card, W - 24, 228)
    card:SetPoint("TOPLEFT", 0, -277)
    p.name = Text(card, "GameFontNormal", 420)
    p.name:SetPoint("TOPLEFT", 12, -12)
    local form = CreateFrame("Frame", nil, card)
    form:SetAllPoints()
    p.form = form
    local function Label(text, y) local t = Text(form, "GameFontHighlight", 80); t:SetPoint("TOPLEFT", 12, y - 5); t:SetText(text) end
    local function Changed() A.sure = nil; if A.sel then Redraw() end end
    local function Number(width, x, y, letters)
        local e = Input(form, width, 24, "0", Changed)
        e.back:SetPoint("TOPLEFT", x, y)
        e.back:SetFrameLevel((card:GetFrameLevel() or 1) + 2)
        Box(e.back, C.bg, width, 24):SetAllPoints()     -- darker than the card
        e:SetFrameLevel((card:GetFrameLevel() or 1) + 5)
        e:SetNumeric(true); e:SetMaxLetters(letters); e:SetJustifyH("RIGHT")
        e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        e:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
        return e
    end
    Label("Quantity", -38)
    p.qty = Number(70, 100, -38, 5)
    p.all = FlatButton(form, "All", 44, 24, function() local e = Picked(); if e then p.qty:SetText(tostring(e.qty)); Changed() end end, "Every one you have in your bags.")
    p.all:SetPoint("LEFT", p.qty.back, "RIGHT", 6, 0)
    p.have = Text(form, "GameFontHighlightSmall", 170)
    p.have:SetPoint("LEFT", p.all, "RIGHT", 8, 0)
    Label("Price each", -70)
    p.gold, p.silver, p.copper = Number(70, 100, -70, 6), Number(40, 198, -70, 2), Number(40, 266, -70, 2)
    for i, b in ipairs({ p.gold, p.silver, p.copper }) do
        local t = Text(form, "GameFontHighlight", 16)
        t:SetPoint("LEFT", b.back, "RIGHT", 4, 0)
        t:SetText(({ GOLD .. "g|r", "|cffc7c7cfs|r", "|cffeda55fc|r" })[i])
    end
    local order = { p.qty, p.gold, p.silver, p.copper }
    for i, b in ipairs(order) do b:SetScript("OnTabPressed", function() order[i % #order + 1]:SetFocus() end) end
    Label("Time", -102)
    p.times = {}
    for i, h in ipairs({ 2, 8, 24 }) do
        p.times[i] = FlatButton(form, h .. " h", 52, 24, function() A.dur = i; Redraw() end, "A longer time costs a bigger deposit. You get it back when the item sells.")
        p.times[i]:SetPoint("TOPLEFT", 100 + (i - 1) * 56, -102)
    end
    p.gap = FlatButton(form, "Gap price", 164, 24, function() if p.gap.price and not A.waiting then SetPrice(p.gap.price); Changed() end end,
        "The next price up after a jump between the other sellers' prices. Press to take it. Anything cheaper usually sells first, so it can take longer.", false, "Gap price")
    p.gap:SetPoint("TOPLEFT", 272, -102)
    p.info = Text(form, "GameFontHighlightSmall", 425)
    p.info:SetPoint("TOPLEFT", 12, -134)
    p.info:SetHeight(46); p.info:SetJustifyV("TOP"); p.info:SetWordWrap(true)
    p.post = FlatButton(form, "Post", 230, 32, Post, "One press, one auction. Gear goes up one piece per press.", true)
    p.post:SetPoint("TOPLEFT", 12, -186)
    p.msg = Text(form, "GameFontHighlightSmall", 185)
    p.msg:SetPoint("LEFT", p.post, "RIGHT", 10, 0)
    p.msg:SetHeight(36); p.msg:SetWordWrap(true)

    p.title = Text(form, "GameFontNormalSmall", 250)
    p.title:SetPoint("TOPLEFT", 456, -14)
    p.again = FlatButton(form, "Look again", 84, 20, function() Look() end, "Asks the auction house again what others want for it.")
    p.again:SetPoint("TOPRIGHT", -12, -9)
    p.rows = {}
    for i = 1, OTHERS do
        local r = CreateFrame("Button", nil, form)
        r:SetSize(368, 20)
        r:SetPoint("TOPLEFT", 456, -34 - (i - 1) * 20)
        r.base = i % 2 == 1 and C.odd or C.even
        r.fill = ui.Fill(r, r.base)
        r.price = Text(r, "GameFontHighlightSmall", 150, "RIGHT"); r.price:SetPoint("LEFT", 4, 0)
        r.qty = Text(r, "GameFontHighlightSmall", 90, "RIGHT"); r.qty:SetPoint("LEFT", 160, 0)
        r.note = Text(r, "GameFontNormalSmall", 100, "RIGHT"); r.note:SetPoint("LEFT", 262, 0)
        r:SetScript("OnEnter", function(self) self.fill:SetColorTexture(unpack(C.hover)) end)
        r:SetScript("OnLeave", function(self) self.fill:SetColorTexture(unpack(self.base)) end)
        r:SetScript("OnClick", function(self) if self.unit and not A.waiting then SetPrice(self.unit); Changed() end end)
        p.rows[i] = r
    end
    p.hint = Text(form, "GameFontDisableSmall", 368)
    p.hint:SetPoint("TOPLEFT", 456, -200)

    function p.Refresh()
        if A.waiting and not ns.trade.pending then A.waiting, A.msg = nil, RED .. "The auction house didn't confirm it. Look in My auctions before you try again.|r" end
        p.items = Items()
        local find, shown = (p.find:GetText() or ""):lower(), {}
        for _, e in ipairs(p.items) do if find == "" or e.name:lower():find(find, 1, true) then table.insert(shown, e) end end
        p.list.data = shown
        p.list.empty:SetText(#p.items > 0 and "Nothing in your bags has that name." or "Nothing in your bags can be sold at the auction house.")
        p.list.Draw()
        local e = Picked()
        if not e then
            form:Hide()
            p.name:SetText(A.msg ~= "" and A.msg or GREY .. "Click an item in the list.|r")
            return
        end
        form:Show()
        p.name:SetText(ui.QualityColor(e.quality) .. e.name .. "|r")
        local typed, price, res = Num(p.qty), Price(), A.res
        local now, n = Amount(e)
        p.have:SetText((typed > e.qty and RED or GREY) .. "of " .. e.qty .. " in your bags|r")
        local dur, dep
        if res and n > 0 and price > 0 then dur, dep = ns.PostTerms(e.id, e.var, res.commodity, now, price, A.dur) end
        for i, b in ipairs(p.times) do Short(b, i == (A.dur or dur)) end

        local odd, lines = price > 0 and Odd(e, price), {}
        if price > 0 and n > 0 then
            local deposit = dep and string.format("Deposit %s%s.", Money(dep), n > now and " each" or "") or ""
            if dep and dep > price * now * BIG_DEPOSIT then deposit = RED .. deposit .. "|r" end
            lines[1] = string.format("%s in all, you get %s after the cut. %s", Money(price * n), Money(math.floor(price * n * (1 - ns.AH_CUT))), deposit)
            local paid = ns.PaidFor(e.id)
            if odd then lines[2] = RED .. odd .. "|r"
            elseif paid and price * (1 - ns.AH_CUT) < paid then lines[2] = RED .. "You paid about " .. Money(paid) .. " each: this is a loss.|r"
            elseif e.each then lines[2] = GREY .. "Worth " .. Money(e.each) .. " each on your realm.|r" end
        end
        p.info:SetText(table.concat(lines, "\n"))
        p.msg:SetText(A.msg)
        local ready = res and price > 0 and n > 0 and not A.waiting
        p.post.label:SetText(A.waiting and "Posting..." or not ns.ahOpen and "Open the auction house" or A.look and "Checking prices..." or not res and "Look again"
            or n == 0 and "Type a quantity" or price == 0 and "Type a price" or odd and A.sure == e.key .. ":" .. price and "Sure? Press again"
            or res.commodity and string.format("Post %d", n) or n > 1 and string.format("Post 1 of %d", n) or "Post")
        p.post:SetAlpha((ready or not res and not A.look and ns.ahOpen) and 1 or 0.4)

        local rows = Merged(res and res.rows or {})
        local gap, below, line = ns.GapPrice(rows, e.each)
        p.gap.price = gap
        if gap then p.gap.label:SetText("Gap price " .. Money(gap)); p.gap:Show() else p.gap:Hide() end
        p.title:SetText("Other sellers ask" .. (#rows > OTHERS and GREY .. "  (the cheapest " .. OTHERS .. ")|r" or ""))
        for i, r in ipairs(p.rows) do
            local o = rows[i]
            r.unit = o and o[1]
            if o then r.price:SetText(Money(o[1])); r.qty:SetText("x " .. o[2]); r.note:SetText(i == line and "gap price" or ""); r:Show() else r:Hide() end
        end
        p.hint:SetText(A.look and "Asking the auction house..." or A.err and "No answer: " .. A.err .. "." or not ns.ahOpen and "Shows at the auction house."
            or gap and below > 0 and string.format("%d cheaper than the gap price. Click a line to take that price.", below) or #rows > 0 and "Click a line to take that price." or res and "Nobody else is selling this." or "")
    end
    return p
end
ns.AddPage("auction", "Auction", CreateAuction, nil, "snipe")

ns.On("AUCTION_HOUSE_CLOSED", function() A.res, A.look, A.err, A.waiting, A.sure, A.msg = nil, nil, nil, nil, nil, "" end)
ns.On("BAG_UPDATE_DELAYED", Redraw)
