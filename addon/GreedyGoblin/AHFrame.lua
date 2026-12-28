-- Greedy Goblin: the auction house window. It takes the place of the game's own window, the way TSM does.
--
-- The game's window must stay "shown": hiding it ends the visit to the auctioneer. So it is scaled down to nothing while
-- ours is open and gets its own scale back as soon as ours closes (only the scale is touched: no moving, no hooks).
-- When TSM has opened its window, TSM has already put the game's window away: ours then only lies on top of TSM's, and
-- nothing of TSM or the game is changed.
-- If our window can't be built, the game's window is left alone.
--
-- Protected calls: Next (Trade.lua), the Buy buttons of Browse (Browse.lua) and the Cancel button of "My auctions" below. One call per click, made in the click.
local _, ns = ...
local Settings, Money = ns.Settings, ns.Money

local SIDE = 140               -- the sidebar with the tabs
local W, H = 860, 600          -- W: the part right of the sidebar
local ROWS, ROW_H = 16, 20
local TINY = 0.001              -- same as TSM's
local TSM_TAB = "TSM_AH_TAB"    -- TSM's tab on the game's window

local C = {
    bg = { 0.07, 0.07, 0.09, 0.98 }, bar = { 0.11, 0.11, 0.14, 1 }, card = { 0.14, 0.14, 0.18, 1 }, line = { 0.25, 0.25, 0.31, 1 },
    btn = { 0.20, 0.20, 0.26, 1 }, hover = { 0.29, 0.29, 0.37, 1 }, go = { 0.10, 0.45, 0.30, 1 }, goHover = { 0.13, 0.57, 0.38, 1 },
    odd = { 1, 1, 1, 0.03 }, even = { 1, 1, 1, 0 }, now = { 0.20, 0.80, 0.50, 0.16 },
}
local KIND = { buy = "|cff5fd38dBuy|r", post = "|cffffd100Post|r", cancel = "|cffff8a65Cancel|r" }
local SRC = { plan = "plan", bags = "my bags", snipe = "snipe", gap = "gap flip", ending = "good ending", de = "disenchant", vendor = "to merchant", undercut = "my auctions", clear = "buyout", resell = "resale", craft = "crafting" }

local win, opener
local page = "home"
local savedScale       -- set while the game's window is scaled down by us: its own scale
local hideLater        -- our window should be hidden as soon as combat ends

---------------------------------------------------------------------------
-- The game's window
---------------------------------------------------------------------------
local function Blizzard() return _G.AuctionHouseFrame end
local function Away(f) return (f:GetScale() or 1) < 0.01 end
local function Locked(f) return InCombatLockdown() and f:IsProtected() end
-- TSM's window is open: the game's one is put away, and not by us
local function TsmOpen()
    local f = Blizzard()
    return f ~= nil and Away(f) and not savedScale
end

local function PutAway()
    local f = Blizzard()
    if not f or Away(f) or Locked(f) then return end
    savedScale = f:GetScale() or 1
    f:SetScale(TINY)
end
local function BringBack()
    local f = Blizzard()
    if not (f and savedScale) or Locked(f) then return end
    if Away(f) then f:SetScale(savedScale) end
    savedScale = nil
end

---------------------------------------------------------------------------
-- Widgets: flat and dark
---------------------------------------------------------------------------
local function Fill(f, color)
    local t = f:CreateTexture(nil, "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(unpack(color))
    return t
end
local function Box(parent, color, w, h)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(w, h)
    Fill(f, color)
    return f
end
local function Text(parent, font, w, justify)
    local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    t:SetWidth(w)
    t:SetJustifyH(justify or "LEFT")
    t:SetWordWrap(false)
    return t
end
-- main: the green button. title: the tooltip's first line when it differs from the text
local function FlatButton(parent, text, w, h, onClick, tip, main, title)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b.fill = Fill(b, main and C.go or C.btn)
    b.on = false    -- a selected tab
    b.label = Text(b, main and "GameFontHighlight" or "GameFontHighlightSmall", w - 8, "CENTER")
    b.label:SetPoint("CENTER", 0, 0)
    b.label:SetText(text)
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
        self.fill:SetColorTexture(unpack(main and C.goHover or C.hover))
        if not tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(title or text)
        GameTooltip:AddLine(tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self)
        self.fill:SetColorTexture(unpack(self.on and C.hover or main and C.go or C.btn))
        GameTooltip:Hide()
    end)
    return b
end

-- a list with columns { title, width, justify }, scrolled with the mouse wheel. fill(row, entry) writes row.cells.
-- An entry's id gives the icon and the item tooltip (link or key: of exactly that version), its why a line in the tooltip.
local function List(parent, cols, fill, most)
    local ROWS = most or ROWS
    local l = { rows = {}, offset = 0, data = {} }
    local function Cells(f, font)
        local cells, x = {}, 30
        for i, c in ipairs(cols) do
            local t = Text(f, font, c[2] - 8, c[3])
            t:SetPoint("LEFT", x, 0)
            cells[i], x = t, x + c[2]
        end
        return cells
    end
    l.head = Box(parent, C.bar, W - 24, 18)
    for i, t in ipairs(Cells(l.head, "GameFontNormalSmall")) do t:SetText(cols[i][1]) end
    for i = 1, ROWS do
        local r = CreateFrame("Button", nil, parent)
        r:SetSize(W - 24, ROW_H)
        r:SetPoint("TOPLEFT", l.head, "BOTTOMLEFT", 0, -(i - 1) * ROW_H)
        r.base = i % 2 == 1 and C.odd or C.even
        r.fill = Fill(r, r.base)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(16, 16)
        r.icon:SetPoint("LEFT", 8, 0)
        r.cells = Cells(r)
        r:SetScript("OnEnter", function(self)
            local e = self.entry
            if not e then return end
            GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
            if e.key and GameTooltip.SetItemKey then pcall(GameTooltip.SetItemKey, GameTooltip, e.key.itemID, e.key.itemLevel or 0, e.key.itemSuffix or 0)
            elseif e.id then pcall(GameTooltip.SetHyperlink, GameTooltip, e.link or "item:" .. e.id) elseif not e.why then return end
            if e.why then GameTooltip:AddLine(e.why, 0.6, 0.9, 0.7, true) end
            GameTooltip:Show()
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        l.rows[i] = r
    end
    l.empty = Text(parent, "GameFontDisable", W - 80, "CENTER")
    l.empty:SetPoint("TOP", l.head, "BOTTOM", 0, -40)
    l.empty:SetWordWrap(true)
    l.more = Text(parent, "GameFontDisableSmall", 220, "RIGHT")
    l.more:SetPoint("BOTTOMRIGHT", l.head, "TOPRIGHT", -4, 4)
    function l.Draw()
        local n = #l.data
        l.offset = math.max(0, math.min(l.offset, n - ROWS))
        for i, r in ipairs(l.rows) do
            local e = l.data[i + l.offset]
            r.entry = e
            if e then
                local GetIcon = C_Item and C_Item.GetItemIconByID or GetItemIcon
                if e.id then r.icon:SetTexture(GetIcon and GetIcon(e.id) or 134400); r.icon:Show() else r.icon:Hide() end   -- 134400: question mark
                r.fill:SetColorTexture(unpack(r.base))
                fill(r, e)
                r:Show()
            else r:Hide() end
        end
        if n == 0 then l.empty:Show() else l.empty:Hide() end
        l.more:SetText(n > ROWS and string.format("%d-%d of %d (mouse wheel)", l.offset + 1, l.offset + ROWS, n) or "")
    end
    -- makes the column titles buttons: click(key), key = the 4th field of the column
    function l.Heads(click)
        local heads, x = {}, 30
        for _, col in ipairs(cols) do
            local h = CreateFrame("Button", nil, l.head)
            h:SetPoint("LEFT", x, 0)
            h:SetSize(col[2], 18)
            h:SetScript("OnClick", function() click(col[4]) end)
            heads[col[4]], x = h, x + col[2]
        end
        return heads
    end
    parent:EnableMouseWheel(true)
    parent:SetScript("OnMouseWheel", function(_, delta) l.offset = l.offset - delta * 3; l.Draw() end)
    return l
end

-- a text box; hint: grey text while it is empty. onChange runs on every change, onEnter on Enter
local function Input(parent, w, h, hint, onChange, onEnter)
    local back = Box(parent, C.card, w, h)
    local e = CreateFrame("EditBox", nil, back)
    e.back = back
    e:SetPoint("TOPLEFT", 6, 0)
    e:SetSize(w - 12, h)
    e:SetFontObject("GameFontHighlight")
    e:SetAutoFocus(false)
    local ghost = Text(back, "GameFontDisableSmall", w - 12)
    ghost:SetPoint("LEFT", 6, 0)
    ghost:SetText(hint or "")
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus(); if onEnter then onEnter() end end)
    e:SetScript("OnTextChanged", function(self)
        if (self:GetText() or "") == "" then ghost:Show() else ghost:Hide() end
        if onChange then onChange() end
    end)
    return e
end

local function Menu(owner, fill)
    if MenuUtil and MenuUtil.CreateContextMenu then MenuUtil.CreateContextMenu(owner, function(_, root) fill(root) end) end
end
local function QualityColor(q) return q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q] and ITEM_QUALITY_COLORS[q].hex or "|cffffffff" end

local function Page(w)
    local p = CreateFrame("Frame", nil, w)
    p:SetPoint("TOPLEFT", SIDE + 12, -44)
    p:SetSize(W - 24, 506)
    return p
end

---------------------------------------------------------------------------
-- Page 1: the trade queue
---------------------------------------------------------------------------
-- about what a buy step gains, after the auction house cut; nil when the step doesn't say
local function Profit(s)
    if s.a ~= "buy" then return nil end
    if s.profit then return s.profit end
    if s.use == "resell" and s.value and s.max then
        return ((not s.var and ns.ResaleValue(s.id, s.value) or s.value) * (1 - ns.AH_CUT) - s.max) * (s.qty or 1)
    end
end

local function CreateQueuePage(w)
    local p = Page(w)
    local card = Box(p, C.card, W - 24, 92)
    card:SetPoint("TOPLEFT", 0, 0)
    p.action = Text(card, "GameFontHighlight", 580)
    p.action:SetPoint("TOPLEFT", 12, -10)
    p.action:SetHeight(74)
    p.action:SetJustifyV("TOP")
    p.action:SetWordWrap(true)
    p.next = FlatButton(card, "Next", 150, 48, function() ns.TradeNext() end,
        "Does the action shown on the left: one buy, post or cancel per press. You can bind a key: Key Bindings > AddOns > Greedy Goblin.", true)
    p.next:SetPoint("TOPRIGHT", -12, -22)
    p.skip = FlatButton(card, "Skip", 60, 48, function() ns.TradeSkip() end, "Drop this step and go to the next one.")
    p.skip:SetPoint("RIGHT", p.next, "LEFT", -6, 0)

    p.msg = Text(p, "GameFontDisableSmall", W - 40)
    p.msg:SetPoint("TOPLEFT", 4, -99)

    local deals = FlatButton(p, "Make a plan", 100, 24, function() ns.MakePlan() end, ns.PLAN_TIP, true)
    deals:SetPoint("TOPLEFT", 0, -118)
    local resell = FlatButton(p, "Post resale items", 120, 24, function() ns.QueueResell() end,
        "Queues a post for everything you bought to resell, and for enchanting materials in your bags.")
    resell:SetPoint("LEFT", deals, "RIGHT", 6, 0)
    local clear = FlatButton(p, "Clear queue", 90, 24, function() ns.TradeClear() end, "Removes every step.")
    clear:SetPoint("LEFT", resell, "RIGHT", 6, 0)
    p.de = ns.SetupDisenchantButton(p)   -- the game's secure button: it keeps the game's look
    p.de:SetPoint("LEFT", clear, "RIGHT", 6, 0)

    p.list = List(p, { { "", 60 }, { "Item", 245 }, { "Qty", 45, "RIGHT" }, { "Presses", 55, "RIGHT" }, { "Price", 100, "RIGHT" }, { "Total", 110, "RIGHT" },
        { "Profit about", 105, "RIGHT" }, { "From", 91, "RIGHT" } }, function(r, s)
        local c = r.cells
        local price = s.a == "buy" and s.max or s.a == "post" and s.shown or s.price
        c[1]:SetText(KIND[s.a] or s.a)
        c[2]:SetText(ns.StepName(s) .. (ns.TradeParked(s) and " |cffaaaaaa(in mail)|r" or ""))
        c[3]:SetText(tostring(s.qty or 1))
        c[4]:SetText(tostring(ns.Presses(s) or ""))
        c[5]:SetText(price and Money(price) or "")
        c[6]:SetText(price and Money(price * (s.qty or 1)) or "")
        local g = Profit(s)
        c[7]:SetText(g and ((g < 0 and "-" or "") .. Money(math.abs(g))) or "")
        c[8]:SetText(SRC[s.src] or s.src or "")
        if s == p.current then r.fill:SetColorTexture(unpack(C.now)) end
    end)
    for _, r in ipairs(p.list.rows) do
        r:SetScript("OnClick", function(self) local s = self.entry; if s and s.a == "post" and not ns.TradeParked(s) then ns.OpenAuction(s.id, s.var) end end)
    end
    p.list.head:SetPoint("TOPLEFT", 0, -164)
    p.list.empty:SetText("Nothing to do yet. Press Make a plan: it scans the market, decides what to do with your bags and picks the best deals.")

    function p.Refresh()
        local T = ns.trade
        local s = ns.TradeCurrent()
        p.current = s
        p.action:SetText((s and s.why and T.phase ~= "job") and (T.text .. "\n|cffaaaaaa" .. s.why .. "|r") or T.text)
        local can = (T.phase == "ready" or T.phase == "confirm") and T.fn ~= nil
        p.next.label:SetText(T.phase == "confirm" and "Confirm" or can and "Next: do it" or "Next")
        p.msg:SetText(T.msg or "")
        p.list.data = ns.TradeQueue().steps
        p.list.Draw()
        if not InCombatLockdown() then
            local id = ns.NextToDisenchant()
            if id and ns.CanDisenchant() then p.de:SetText("Disenchant " .. ns.ItemName(id)); p.de:Show() else p.de:Hide() end
        end
    end
    return p
end

---------------------------------------------------------------------------
-- Page 2: my auctions. One line per auction; click one, then Cancel. Every cancel is its own press, and the next press only
-- counts once the server has confirmed the last one, so a double click never takes a second auction down.
---------------------------------------------------------------------------
local HOUR = 3600
local LEFT = { { "Under 30 minutes", 0, HOUR / 2 }, { "30 minutes to 2 hours", HOUR / 2, 2 * HOUR }, { "2 to 12 hours", 2 * HOUR, 12 * HOUR }, { "Over 12 hours", 12 * HOUR, math.huge } }
local CANCEL_WAIT = 6     -- seconds to wait for the server's confirmation
-- f: the filters. sel: the picked auction. wait: { auction, after } while a cancel is under way. gone: cancelled, the server may still list them
local own = { f = {}, sort = "name", gone = {}, msg = "" }

local function AskOwned()
    if ns.ahOpen then pcall(C_AuctionHouse.QueryOwnedAuctions, {}) end
end
local function LeftText(s)
    if not s then return "" end
    local color = s < 2 * HOUR and "|cffff8a65" or s < 12 * HOUR and "|cffffd100" or "|cff5fd38d"
    return color .. (s >= HOUR and math.floor(s / HOUR) .. "h" or math.max(1, math.floor(s / 60)) .. "m") .. "|r"
end
local function ClassLabel(class)
    local Info = C_Item and C_Item.GetItemClassInfo or GetItemClassInfo
    return Info and Info(class) or "Type " .. tostring(class)
end

-- every auction the server lists for us, the sold ones too
local function ReadAuctions()
    local out, AH = {}, C_AuctionHouse
    local sold = Enum and Enum.AuctionStatus and Enum.AuctionStatus.Sold or 1
    local scan = GreedyGoblinDB.market and GreedyGoblinDB.market.latest and GreedyGoblinDB.market.latest.items or {}
    for i = 1, (AH and AH.GetNumOwnedAuctions and AH.GetNumOwnedAuctions() or 0) do
        local a = AH.GetOwnedAuctionInfo(i)
        if a and a.auctionID and a.itemKey and not own.gone[a.auctionID] then
            local id = a.itemKey.itemID
            local var = ns.EndingOf(a.itemLink) or ((a.itemKey.itemSuffix or 0) ~= 0 and "?" or nil)
            local e = { auction = a.auctionID, id = id, var = var, link = a.itemLink, qty = a.quantity or 1, sold = a.status == sold, left = a.timeLeftSeconds, order = i }
            e.name = ns.FullName(id, var)
            e.quality = select(3, ns.GetItemInfo(id))
            e.class = select(2, ns.IsGear(id))
            e.unit = (a.buyoutAmount or 0) > 0 and a.buyoutAmount or nil
            e.bid = (a.bidAmount or 0) > 0 and a.bidAmount or e.unit
            -- once sold, the server gives the price of the whole stack, not of one
            if e.sold then e.unit, e.bid = e.unit and e.unit / e.qty, e.bid and e.bid / e.qty end
            e.hasBid = not e.sold and (a.bidder or "") ~= ""
            if var then e.market = ns.EndingValue(id, var) else e.market = ns.ValueOf(id) end
            e.low = not var and scan[id] and scan[id].min or nil     -- gear with an ending: the scan mixes the endings
            e.pct = e.unit and e.market and e.market > 0 and e.unit / e.market * 100 or nil
            if e.sold then e.why = "Sold. The gold comes by mail" .. (e.left and " in " .. LeftText(e.left) or "") .. "."
            elseif e.hasBid then e.why = "Someone has bid on it: cancelling costs a fee." end
            table.insert(out, e)
        end
    end
    return out
end
local function Fits(e)
    local f = own.f
    if f.text and not e.name:lower():find(f.text, 1, true) then return false end
    if f.left and not (e.left and e.left >= f.left[2] and e.left < f.left[3]) then return false end
    if f.class and e.class ~= f.class then return false end
    if f.noBids and e.hasBid or f.bids and not e.hasBid or f.sold and not e.sold then return false end
    return true
end
local function InOrder(x, y)
    if x.sold ~= y.sold then return x.sold end          -- sold ones on top
    local a, b = x[own.sort], y[own.sort]
    if a ~= b then
        if a == nil then return false elseif b == nil then return true end   -- unknown: always last
        if own.down then return a > b end
        return a < b
    end
    if x.name ~= y.name then return x.name < y.name end
    return x.order < y.order
end

local function CreateAuctionsPage(w)
    local p = Page(w)
    local f, all = own.f, {}
    local function Changed() p.list.offset = 0; p.Refresh() end

    p.left = FlatButton(p, "", 160, 24, function(self)
        Menu(self, function(root)
            root:CreateRadio("Any time left", function() return not f.left end, function() f.left = nil; Changed() end)
            for _, l in ipairs(LEFT) do root:CreateRadio(l[1], function() return f.left == l end, function() f.left = l; Changed() end) end
        end)
    end, "Only auctions with this much time left.", false, "Time left")
    p.left:SetPoint("TOPLEFT", 0, 0)
    p.class = FlatButton(p, "", 160, 24, function(self)
        Menu(self, function(root)
            root:CreateRadio("Any type", function() return not f.class end, function() f.class = nil; Changed() end)
            local seen = {}
            for _, e in ipairs(all) do
                if e.class and not seen[e.class] then
                    seen[e.class] = true
                    root:CreateRadio(ClassLabel(e.class), function() return f.class == e.class end, function() f.class = e.class; Changed() end)
                end
            end
        end)
    end, "Only one type of item: armor, weapons, trade goods...", false, "Type")
    p.class:SetPoint("TOPLEFT", 166, 0)
    p.text = Input(p, W - 24 - 332, 24, "Filter by name", function()
        local t = (p.text:GetText() or ""):lower()
        f.text = t ~= "" and t or nil
        if p.list then Changed() end
    end)
    p.text.back:SetPoint("TOPLEFT", 332, 0)

    -- check boxes
    p.checks = {}
    local x = 0
    for _, c in ipairs({ { "noBids", "Hide auctions with bids", 180, "bids" }, { "bids", "Only auctions with bids", 180, "noBids" }, { "sold", "Only sold auctions", 150 } }) do
        local b = CreateFrame("Button", nil, p)
        b:SetSize(c[3], 18)
        b:SetPoint("TOPLEFT", x, -31)
        local square = Box(b, C.btn, 14, 14)
        square:SetPoint("LEFT", 0, 0)
        b.tick = square:CreateTexture(nil, "OVERLAY")
        b.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        b.tick:SetPoint("CENTER", 0, 0)
        b.tick:SetSize(20, 20)
        local t = Text(b, nil, c[3] - 24)
        t:SetPoint("LEFT", 20, 0)
        t:SetText(c[2])
        b:SetScript("OnClick", function()
            f[c[1]] = not f[c[1]] or nil
            if c[4] then f[c[4]] = nil end        -- the two about bids rule each other out
            Changed()
        end)
        p.checks[c[1]], x = b, x + c[3]
    end
    p.clear = FlatButton(p, "Clear filters", 100, 18, function()
        for k in pairs(f) do f[k] = nil end
        p.text:SetText("")
        Changed()
    end)
    p.clear:SetPoint("TOPRIGHT", 0, -31)

    local COLS = { { "Item", 250, nil, "name" }, { "Qty", 38, "RIGHT", "qty" }, { "Time", 44, "RIGHT", "left" }, { "Market", 100, "RIGHT", "market" },
        { "Lowest in scan", 100, "RIGHT", "low" }, { "Of market", 62, "RIGHT", "pct" }, { "Bid", 106, "RIGHT", "bid" }, { "Buyout each", 106, "RIGHT", "unit" } }
    p.list = List(p, COLS, function(r, a)
        local c = r.cells
        c[1]:SetText(QualityColor(a.quality) .. a.name .. "|r")
        c[2]:SetText(tostring(a.qty))
        c[3]:SetText(LeftText(a.left))
        c[4]:SetText(a.market and Money(a.market) or "?")
        c[5]:SetText(a.low and Money(a.low) or "?")
        -- orange: above market. Green: at market. Far below it: no colour, that is neither good nor bad by itself
        c[6]:SetText(a.pct and string.format("%s%.0f%%|r", a.pct > 105 and "|cffff8a65" or a.pct >= 90 and "|cff5fd38d" or "|cffffffff", a.pct) or "")
        c[7]:SetText(a.sold and "|cffffd100Sold|r" or a.bid and (a.hasBid and "|cffffd100*|r " or "") .. Money(a.bid) or "")
        c[8]:SetText(a.unit and Money(a.unit) or "bid only")
        if a.auction == own.sel then r.fill:SetColorTexture(unpack(C.now)) end
    end, 18)
    p.list.head:SetPoint("TOPLEFT", 0, -56)
    p.heads = p.list.Heads(function(key)
        own.sort, own.down = key, own.sort == key and not own.down
        Changed()
    end)
    for _, r in ipairs(p.list.rows) do
        r:SetScript("OnClick", function(self)
            local a = self.entry
            if not a or a.sold or own.wait then return end
            own.sel, own.msg = own.sel ~= a.auction and a.auction or nil, ""
            p.Refresh()
        end)
    end

    local bar = Box(p, C.card, W - 24, 22)
    bar:SetPoint("TOPLEFT", 0, -438)
    p.sum = Text(bar, nil, 560)
    p.sum:SetPoint("LEFT", 8, 0)
    p.list.more:ClearAllPoints()
    p.list.more:SetPoint("RIGHT", bar, "RIGHT", -8, 0)

    p.check = FlatButton(p, "Check my auctions", 130, 28, function() ns.SelectAHPage("queue"); ns.CheckUndercuts() end,
        "Searches each item you have listed. Cheaper listings below market are bought out when reselling them pays and it fits the budget; " ..
        "your auctions priced above market are cancelled and reposted at market. Nothing is ever undercut. The steps go into the trade queue.")
    p.check:SetPoint("TOPLEFT", 0, -466)
    local again = FlatButton(p, "Refresh", 70, 28, AskOwned, "Asks the server for your auctions again.")
    again:SetPoint("LEFT", p.check, "RIGHT", 6, 0)
    p.info = Text(p, nil, 420, "CENTER")
    p.info:SetPoint("LEFT", again, "RIGHT", 8, 0)
    p.info:SetHeight(28)
    p.info:SetWordWrap(true)

    -- the line after an auction that can still be cancelled
    local function After(auction)
        local found
        for _, e in ipairs(p.list.data) do
            if found and not e.sold then return e.auction end
            if e.auction == auction then found = true end
        end
    end
    local function Picked()
        for i, e in ipairs(p.list.data) do if e.auction == own.sel and not e.sold then return e, i end end
    end
    local function ShowPicked()    -- scrolls to it
        local _, i = Picked()
        if i then p.list.offset = math.max(math.min(p.list.offset, i - 1), i - #p.list.rows) end
    end
    p.cancel = FlatButton(p, "Cancel", 90, 28, function()
        local a = Picked()
        if not a or own.wait or not ns.ahOpen or ns.TradeBusy() then return end
        local AH = C_AuctionHouse
        if AH.CanCancelAuction and not AH.CanCancelAuction(a.auction) then own.msg = "The game doesn't allow cancelling this one."; return p.Refresh() end
        if a.fee and a.fee > GetMoney() then own.msg = "Not enough gold for the fee of " .. Money(a.fee) .. "."; return p.Refresh() end
        local wait = { auction = a.auction, after = After(a.auction) }
        own.wait, own.msg = wait, ""
        AH.CancelAuction(a.auction)
        C_Timer.After(CANCEL_WAIT, function()
            if own.wait ~= wait then return end
            own.wait, own.msg = nil, "The auction house didn't confirm it. Check the list and try again."
            AskOwned()
            ns.TradeRefresh()
        end)
        p.Refresh()
    end, "Takes the picked auction down: the deposit is lost and the items come back by mail. Then the next line is picked, so you can go down the list. One press, one auction.", true)
    p.cancel:SetPoint("TOPRIGHT", 0, -466)
    p.skip = FlatButton(p, "Skip", 70, 28, function()
        if own.wait or not Picked() then return end
        own.sel, own.msg = After(own.sel), ""
        ShowPicked()
        p.Refresh()
    end, "Leaves this one up and picks the next line.")
    p.skip:SetPoint("RIGHT", p.cancel, "LEFT", -6, 0)

    function p.Canceled(auction)
        local wait = own.wait
        if not wait or (auction and auction ~= 0 and auction ~= wait.auction) then return end
        own.wait, own.gone[wait.auction] = nil, true
        own.sel = wait.after
        p.Refresh()
        ShowPicked()
        p.list.Draw()
    end

    function p.Refresh()
        all = ReadAuctions()
        local list, posted, total, sold, income = {}, 0, 0, 0, 0
        for _, e in ipairs(all) do
            local worth = (e.unit or e.bid or 0) * e.qty
            if e.sold then sold, income = sold + 1, income + worth else posted, total = posted + 1, total + worth end
            if Fits(e) then table.insert(list, e) end
        end
        table.sort(list, InOrder)
        p.list.data = list
        p.left.label:SetText(f.left and f.left[1] or "Any time left")
        p.class.label:SetText(f.class and ClassLabel(f.class) or "Any type")
        for key, b in pairs(p.checks) do if f[key] then b.tick:Show() else b.tick:Hide() end end
        p.sum:SetText(string.format("|cffffd100%d|r sold: %s     |cffffd100%d|r posted: %s%s", sold, Money(income), posted, Money(total),
            #list < #all and string.format("     |cffaaaaaa%d of %d shown|r", #list, #all) or ""))
        p.list.empty:SetText(#all > 0 and "None of your auctions fits these filters." or ns.ahOpen and "You have no active auctions." or "Your auctions show at the auction house.")

        local a = Picked()
        if a and a.hasBid and C_AuctionHouse.GetCancelCost then
            local ok, fee = pcall(C_AuctionHouse.GetCancelCost, a.auction)
            a.fee = ok and (fee or 0) > 0 and fee or nil
        end
        p.info:SetText(own.wait and "Cancelling..." or own.msg ~= "" and own.msg
            or a and string.format("Cancel %d x %s%s?", a.qty, a.name, a.fee and " (fee " .. Money(a.fee) .. ")" or "") or "|cffaaaaaaClick an auction to cancel it|r")
        local alpha = a and not own.wait and 1 or 0.4
        p.cancel:SetAlpha(alpha); p.skip:SetAlpha(alpha)
        p.list.Draw()
    end
    return p
end

---------------------------------------------------------------------------
-- The tabs. Pages.lua adds the others; `at` puts one before the tab with that key. create(w) returns a page with .Refresh()
---------------------------------------------------------------------------
ns.ui = { C = C, W = W, H = H, Fill = Fill, Box = Box, Text = Text, FlatButton = FlatButton, List = List, Input = Input, Page = Page, Menu = Menu, QualityColor = QualityColor }
ns.tabList = {}
function ns.AddPage(key, label, create, head, at)
    local pos = #ns.tabList + 1
    for i, t in ipairs(ns.tabList) do if t.key == at then pos = i end end
    table.insert(ns.tabList, pos, { key = key, label = label, create = create, head = head })
end
ns.AddPage("queue", "Trade queue", CreateQueuePage)
ns.AddPage("auctions", "My auctions", CreateAuctionsPage)

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local ShowOurs, HideOurs

-- the queue page holds the secure Disenchant button, so pages can't change in combat
function ns.SelectAHPage(name)
    if InCombatLockdown() then return print("Greedy Goblin: not in combat") end
    if not win.pages[name] then name = "queue" end
    page = name
    for n, b in pairs(win.tabs) do
        b.on = n == name
        b.fill:SetColorTexture(unpack(b.on and C.hover or C.btn))
        if b.on then win.pages[n]:Show() else win.pages[n]:Hide() end
    end
    if name == "auctions" then AskOwned() end
    ns.TradeRefresh()
end

local function TsmTab()
    local lib = LibStub and LibStub("LibAHTab-1-0", true)
    return lib and lib:DoesIDExist(TSM_TAB) and lib:GetButton(TSM_TAB) or nil
end
local function GoTsm()
    if TsmOpen() then return HideOurs() end      -- it is right underneath
    local tab = TsmTab()
    if not tab then return print("Greedy Goblin: TSM has no auction house window here - is TSM on?") end
    HideOurs()                                    -- first: TSM remembers the scale of the game's window when it puts it away
    tab:Click()
end
local function GoBlizzard()
    if TsmOpen() then print("Greedy Goblin: TSM's window is open. Its own switch button leads to the game's window.") end
    HideOurs()
end
local function CloseAll()
    HideOurs()
    if ns.ahOpen then C_AuctionHouse.CloseAuctionHouse() end
end

local function Footer()
    local inc, out = ns.GoldToday()
    local plan = ns.PlanLeft()
    win.gold:SetText(Money(GetMoney()))
    win.info:SetText(string.format("Budget for deals %s%s     today %s%s", Money(ns.BudgetLeft()),
        plan > 0 and ("     plan " .. Money(plan)) or "", inc < out and "-" or "+", Money(math.abs(inc - out))))
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local status, part, busy = "Market scan: " .. ns.AgoText(m and m.time), 0, false
    if ns.marketBusy then
        status, part, busy = string.format("Reading the scan: %d%%", math.floor(ns.marketProgress * 100)), ns.marketProgress, true
    elseif ns.scanRequested then
        local waited = time() - ns.scanRequestedAt
        status, part, busy = string.format("Scan: waiting for the server %d s, keep the auction house open", waited), math.min(1, waited / ns.SCAN_WAIT), true
    elseif ns.quick then
        local r = ns.quick
        status, part, busy = string.format("Quick check: %d of %d, keep the auction house open", r.i, r.n), r.i / r.n, true
    elseif TsmOpen() then
        status = status .. ".  TSM opened its window too: press TSM's switch button once and it stops doing that."
    end
    win.status:SetText(status)
    win.progress:SetWidth(math.max(1, (W + SIDE) * part))
    if busy then win.progress:Show() else win.progress:Hide() end
    local cd = ns.MarketCooldown()
    win.scan.label:SetText(not busy and cd > 0 and string.format("Scan market (%d:%02d)", math.floor(cd / 60), cd % 60) or "Scan market")
    local off = busy or not ns.ahOpen
    if off then win.scan:Disable() else win.scan:Enable() end
    win.scan:SetAlpha(off and 0.45 or 1)
    win.quick.label:SetText(ns.quick and "Stop the check" or "Quick check")
    local can = ns.ahOpen and (ns.quick or not busy)
    if can then win.quick:Enable() else win.quick:Disable() end
    win.quick:SetAlpha(can and 1 or 0.45)
end

-- the size setting: everything in the window grows with it. Never larger than the screen
function ns.MaxSize(width)
    local sw, sh = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
    if sw <= 0 or sh <= 0 then return 200 end
    return math.max(50, math.min(200, math.floor(math.min(sw / (width or W + SIDE), sh / H) * 0.97 * 10) * 10))
end
function ns.UiScale() return math.min(tonumber(Settings().uiSize) or 100, ns.MaxSize()) / 100 end
function ns.ProfScale() return math.min(tonumber(Settings().profSize) or tonumber(Settings().uiSize) or 100, ns.MaxSize(W)) / 100 end
-- offsets count in the window's own scale: a place saved at another size is converted, so its corner stays put
-- key: the setting that holds its place; x, y: where it opens the first time
local function PlaceWindow(w, key, left, top)
    local scale, pos = key == "profPos" and ns.ProfScale() or ns.UiScale(), Settings()[key]
    w:SetScale(scale)
    w:ClearAllPoints()
    if type(pos) == "table" and pos[1] then
        local k = (pos[5] or 1) / scale
        w:SetPoint(pos[1], UIParent, pos[2], (pos[3] or 0) * k, (pos[4] or 0) * k)
    else w:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left / scale, top / scale) end
end
ns.PlaceWindow = PlaceWindow
-- the corner at the bottom right: drag it and the whole window grows or shrinks, its top left corner stays put.
-- size, pos: the settings that keep the size (%) and the place; width: the window's width at 100%
local LEAST = 60
function ns.AddGrip(w, size, pos, width)
    local g = CreateFrame("Button", nil, w)
    g:SetSize(18, 18)
    g:SetPoint("BOTTOMRIGHT", -1, 1)
    g:SetFrameLevel((w:GetFrameLevel() or 1) + 50)
    g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    g:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
        GameTooltip:SetText("Drag to change the size")
        GameTooltip:Show()
    end)
    g:SetScript("OnLeave", function() GameTooltip:Hide() end)
    local function Stop() g:SetScript("OnUpdate", nil) end
    g:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        if InCombatLockdown() then return print("Greedy Goblin: not in combat") end
        -- all in screen pixels: the cursor's distance from the top left corner decides
        local screen = UIParent:GetEffectiveScale()
        local from, eff = w:GetScale(), w:GetEffectiveScale()
        local left, top = w:GetLeft() * eff, w:GetTop() * eff
        local x, y = GetCursorPosition()
        local far = math.max(1, x - left + top - y)
        g:SetScript("OnUpdate", function()
            if InCombatLockdown() then return Stop() end
            local cx, cy = GetCursorPosition()
            local pct = math.floor(from * 100 * (cx - left + top - cy) / far + 0.5)
            pct = math.max(LEAST, math.min(pct, ns.MaxSize(width)))
            if pct == Settings()[size] then return end
            local scale = pct / 100
            Settings()[size] = pct
            Settings()[pos] = { "TOPLEFT", "BOTTOMLEFT", left / screen / scale, top / screen / scale, scale }
            PlaceWindow(w, pos, 0, 0)
        end)
    end)
    g:SetScript("OnMouseUp", function() Stop(); ns.TradeRefresh() end)
    g:SetScript("OnHide", Stop)
    w.grip = g
end
function ns.ApplySize() if win and not InCombatLockdown() then PlaceWindow(win, "ahPos", 36, -100) end end

local function CreateAHWindow()
    local w = CreateFrame("Frame", "GreedyGoblinAHFrame", UIParent)
    w:Hide()
    w:SetSize(W + SIDE, H)
    w:SetFrameStrata("HIGH")
    w:SetFrameLevel(1000)          -- above TSM's window, below the game's popups
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    local edge = w:CreateTexture(nil, "BACKGROUND", nil, -8)
    edge:SetPoint("TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", 1, -1)
    edge:SetColorTexture(unpack(C.line))
    Fill(w, C.bg)
    PlaceWindow(w, "ahPos", 36, -100)
    w:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
    w:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint(1)
        Settings().ahPos = { point, rel, x, y, self:GetScale() }
    end)

    local top = Box(w, C.bar, W + SIDE, 34)
    top:SetPoint("TOPLEFT", 0, 0)
    local title = Text(top, "GameFontNormal", 110)
    title:SetPoint("LEFT", 12, 0)
    title:SetText("Greedy Goblin")
    -- the sidebar: one tab per page, in the order the pages were added
    local side = Box(w, C.bar, SIDE, H - 80)
    side:SetPoint("TOPLEFT", 0, -35)
    w.tabs, w.pages = {}, {}
    local y = -8
    for _, t in ipairs(ns.tabList) do
        if t.head then
            local h = Text(side, "GameFontDisableSmall", SIDE - 20)
            h:SetPoint("TOPLEFT", 12, y - 6)
            h:SetText(t.head)
            y = y - 22
        end
        local b = FlatButton(side, t.label, SIDE - 12, 24, function() ns.SelectAHPage(t.key) end)
        b.label:SetJustifyH("LEFT")
        b:SetPoint("TOPLEFT", 6, y)
        b.text = t.label
        w.tabs[t.key] = b
        y = y - 26
    end
    w.close = FlatButton(top, "X", 24, 24, CloseAll, "Closes the auction house.", false, "Close")
    w.close:SetPoint("RIGHT", -6, 0)
    w.wow = FlatButton(top, "WoW UI", 70, 24, GoBlizzard,
        "The game's own auction house window: browse, search and sell by hand. The green Greedy Goblin button leads back.")
    w.wow:SetPoint("RIGHT", w.close, "LEFT", -4, 0)
    w.tsm = FlatButton(top, "TSM", 50, 24, GoTsm, "TSM's auction house window. The green Greedy Goblin button leads back.")
    w.tsm:SetPoint("RIGHT", w.wow, "LEFT", -4, 0)
    w.gold = Text(top, "GameFontHighlight", 200, "RIGHT")
    w.gold:SetPoint("RIGHT", w.tsm, "LEFT", -12, 0)

    local foot = Box(w, C.bar, W + SIDE, 44)
    foot:SetPoint("BOTTOMLEFT", 0, 0)
    w.progress = foot:CreateTexture(nil, "ARTWORK")
    w.progress:SetPoint("TOPLEFT", 0, 0)
    w.progress:SetSize(1, 3)
    w.progress:SetColorTexture(0.2, 0.8, 0.5, 1)
    w.info = Text(foot, "GameFontHighlightSmall", 560)
    w.info:SetPoint("TOPLEFT", 12, -8)
    w.status = Text(foot, "GameFontDisableSmall", 560)
    w.status:SetPoint("TOPLEFT", 12, -25)
    local save = FlatButton(foot, "Save + Reload", 110, 26, function() ns.SaveAndReload() end,
        "The game writes addon data to disk only on a reload or logout. Use it after a session, so nothing is lost if the game crashes.")
    save:SetPoint("RIGHT", -22, 0)      -- the corner is for the size
    ns.AddGrip(w, "uiSize", "ahPos", W + SIDE)
    w.scan = FlatButton(foot, "Scan market", 150, 26, function() ns.RequestMarketScan(); ns.TradeRefresh() end,
        "Full auction house scan (the server allows one every 15 min). Deals are found when it finishes.")
    w.scan:SetPoint("RIGHT", save, "LEFT", -6, 0)
    w.quick = FlatButton(foot, "Quick check", 120, 26, function() ns.QuickCheck(); ns.TradeRefresh() end,
        "Between two full scans: looks up the deals found last and the best selling items again, up to 80, live. About 2 minutes; press again to stop. It only looks, it never buys.")
    w.quick:SetPoint("RIGHT", w.scan, "LEFT", -6, 0)

    for _, t in ipairs(ns.tabList) do
        w.pages[t.key] = t.create(w)
        w.pages[t.key]:Hide()
    end
    local elapsed = 0
    w:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 0.5 then return end
        elapsed = 0
        if savedScale then PutAway() end     -- the game may have given its window a new scale in the meantime
        Footer()
    end)
    return w
end

-- called by Trade.lua whenever the queue changes
function ns.TradeRefresh()
    if not (win and win:IsShown()) then return end
    if TsmOpen() or TsmTab() then win.tsm:Show() else win.tsm:Hide() end
    win.pages[page].Refresh()
    if ns.TabCounts then ns.TabCounts(win.tabs) end
    Footer()
end

-- the way back to our window: above the game's window, or at the top of the screen while TSM's is open
local openerAt
local function PlaceOpener()
    local f = Blizzard()
    local at = f and not Away(f) and "game" or "screen"
    if openerAt == at then return end
    openerAt = at
    opener:ClearAllPoints()
    if at == "game" then opener:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 2) else opener:SetPoint("TOP", UIParent, "TOP", 0, -8) end
end
local function ShowOpener()
    if not opener then
        opener = FlatButton(UIParent, "Greedy Goblin", 110, 24, function() ShowOurs() end, "Opens Greedy Goblin's auction house window.", true)
        opener:SetFrameStrata("HIGH")
        opener:SetFrameLevel(1000)
        local elapsed = 0
        opener:SetScript("OnUpdate", function(_, dt)
            elapsed = elapsed + dt
            if elapsed >= 0.3 then elapsed = 0; PlaceOpener() end
        end)
    end
    PlaceOpener()
    opener:Show()
end

-- our window holds the secure Disenchant button, so it can't be shown or hidden in combat
function ShowOurs()
    if InCombatLockdown() then return print("Greedy Goblin: the window can't open in combat - press its button after the fight") end
    hideLater = false
    if not win then
        local ok, w = pcall(CreateAHWindow)
        if not ok then return print("|cffff4444Greedy Goblin|r could not build its auction house window: " .. tostring(w)) end
        win = w
    end
    win:Show()
    local ok, err = pcall(ns.SelectAHPage, page)
    if not ok then
        win:Hide()
        return print("|cffff4444Greedy Goblin|r auction house window error: " .. tostring(err))
    end
    if ns.ahOpen then PutAway() end
    if opener then opener:Hide() end
end
function HideOurs()
    BringBack()
    if win and win:IsShown() then
        if InCombatLockdown() then hideLater = true else win:Hide() end
    end
    if ns.ahOpen then ShowOpener() elseif opener then opener:Hide() end
end

-- /goblin ah
function ns.ToggleAHWindow()
    if win and win:IsShown() then HideOurs() else ShowOurs() end
end

---------------------------------------------------------------------------
-- Events (loaded after MarketScan.lua and Trade.lua: ns.ahOpen and the budget are set first)
---------------------------------------------------------------------------
ns.On("AUCTION_HOUSE_SHOW", function()
    -- a moment later: by then the game has opened its window, and TSM has put it away if TSM opens first
    C_Timer.After(0.1, function()
        if not ns.ahOpen then return end
        if Settings().openFirst then ShowOurs() end
        if not (win and win:IsShown()) then ShowOpener() end   -- switched off, in combat or failed: the usual window stays
    end)
end)
ns.On("AUCTION_HOUSE_CLOSED", function() HideOurs() end)
ns.On("PLAYER_REGEN_ENABLED", function()
    if hideLater then hideLater = false; win:Hide() end
    if not (win and win:IsShown()) then BringBack() end
end)
ns.On("OWNED_AUCTIONS_UPDATED", function() if page == "auctions" then pcall(ns.TradeRefresh) end end)
ns.On("AUCTION_CANCELED", function(_, auction)
    if win then pcall(win.pages.auctions.Canceled, auction) end
    if page == "auctions" and win and win:IsShown() then C_Timer.After(0.5, AskOwned) end
end)
ns.On("AUCTION_HOUSE_CLOSED", function() own.sel, own.wait, own.msg, own.gone = nil, nil, "", {} end)
-- names the game loads later
local function NamesLoaded() if page == "auctions" and win and win:IsShown() then ns.TradeRefresh() end end
ns.On("GET_ITEM_INFO_RECEIVED", function() if page == "auctions" then ns.Soon(NamesLoaded) end end)
