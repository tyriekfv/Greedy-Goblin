-- Greedy Goblin: a popup when one of your auctions sells, and the list of your auctions it needs (also read by the desktop app).
-- The game only tells the item's name: how many sold and for how much is in the mail an hour later. The price comes from
-- the list, so for a stack the popup says "some or all of".
-- chars[..].listed = { t, list = { { auction, id, name, qty, unit } } }: rebuilt whenever the server sends your auctions,
-- kept up to date by posts and cancels in between
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local Settings, Money = ns.Settings, ns.Money

local function List()
    local c = ns.Char()
    if type(c.listed) ~= "table" then c.listed = { t = 0, list = {} } end
    return c.listed.list, c.listed
end

ns.On("OWNED_AUCTIONS_UPDATED", function()
    local out = {}
    for _, a in ipairs(ns.OwnAuctions()) do
        table.insert(out, { auction = a[1], id = a[2], name = ns.FullName(a[2], a[5]), qty = a[3], unit = a[4] })
    end
    ns.Char().listed = { t = time(), list = out }
end)
-- AhLog.lua: the server confirmed a post, whoever made it (e: its log entry)
function ns.NoteListed(e)
    local list, l = List()
    for _, a in ipairs(list) do if a.auction == e.auction then return end end
    table.insert(list, { auction = e.auction, id = e.id, name = e.item or (e.id and GetItemInfo(e.id)), qty = e.qty or 1, unit = e.unit })
    l.t = time()
end
ns.On("AUCTION_CANCELED", function(_, auction)
    local list = List()
    for i, a in ipairs(list) do if a.auction == auction then table.remove(list, i); return end end
end)

---------------------------------------------------------------------------
-- What sold
---------------------------------------------------------------------------
-- the text for a sale of an item with this name; takes a single item off the list (a stack may have sold only in part)
local function Describe(name)
    local list, found = List(), nil
    for i, a in ipairs(list) do   -- the cheapest one sells first
        if a.name == name and a.unit and (not found or a.unit < list[found].unit) then found = i end
    end
    local a = found and list[found]
    if not a then return nil, "The gold comes by mail in about an hour." end
    local each = a.unit * (1 - ns.AH_CUT)
    if a.qty > 1 then return a.id, string.format("Some or all of your %d, %s each after the cut. In your mail in about an hour.", a.qty, Money(each)) end
    table.remove(list, found)
    return a.id, string.format("%s after the cut. In your mail in about an hour.", Money(each)), each
end

---------------------------------------------------------------------------
-- The popup: up to 4 under each other, drag one to move them all
---------------------------------------------------------------------------
local MOST, STAY, W, H = 4, 8, 380, 44
local boxes, anchor = {}, nil
local function Place(box, i)
    box:ClearAllPoints()
    box:SetScale(ns.UiScale())
    box:SetPoint("TOP", anchor, "TOP", 0, -(i - 1) * (H + 4))
end
local function Anchor()
    if anchor then return end
    anchor = CreateFrame("Frame", nil, UIParent)
    anchor:SetSize(W, H)
    anchor:SetMovable(true)
    anchor:SetClampedToScreen(true)
    local p = Settings().alertPos
    if type(p) == "table" and p[1] then anchor:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else anchor:SetPoint("TOP", UIParent, "TOP", 0, -140) end
end
local function NewBox()
    local ui = ns.ui
    local b = CreateFrame("Button", nil, UIParent)
    b:SetSize(W, H)
    b:SetFrameStrata("DIALOG")
    ui.Fill(b, ui.C.bg)
    local edge = ui.Box(b, ui.C.go, 3, H)
    edge:SetPoint("LEFT", 0, 0)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(30, 30)
    b.icon:SetPoint("LEFT", 10, 0)
    b.title = ui.Text(b, "GameFontNormal", W - 60)
    b.title:SetPoint("TOPLEFT", 48, -7)
    b.text = ui.Text(b, "GameFontHighlightSmall", W - 56)
    b.text:SetPoint("TOPLEFT", 48, -25)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() anchor:StartMoving() end)
    b:SetScript("OnDragStop", function()
        anchor:StopMovingOrSizing()
        local point, _, rel, x, y = anchor:GetPoint(1)
        Settings().alertPos = { point, rel, x, y }
    end)
    b:SetScript("OnClick", function(self) self.ends = 0 end)
    b:SetScript("OnUpdate", function(self)
        local left = self.ends - GetTime()
        if left <= 0 then
            self:Hide()
            for i, x in ipairs(boxes) do if x == self then table.remove(boxes, i); table.insert(boxes, self); break end end
            local n = 0
            for _, x in ipairs(boxes) do if x:IsShown() then n = n + 1; Place(x, n) end end
        else self:SetAlpha(math.min(1, left)) end
    end)
    b:Hide()
    return b
end
local function Popup(name, id, text, each)
    Anchor()
    local box
    for _, b in ipairs(boxes) do if b:IsShown() and b.name == name then box = b end end
    if box then   -- several of the same: one popup that counts
        box.count, box.sum = box.count + 1, (box.sum and each) and box.sum + each or false
        if box.sum then text = string.format("%s in all after the cut. In your mail in about an hour.", Money(box.sum)) end
    else
        local shown = 0
        for _, b in ipairs(boxes) do if b:IsShown() then shown = shown + 1 end end
        if shown < MOST then
            box = boxes[shown + 1]
            if not box then box = NewBox(); boxes[shown + 1] = box end
            Place(box, shown + 1)
        else box = boxes[MOST] end
        box.name, box.count, box.sum = name, 1, each or false
    end
    local GetIcon = C_Item and C_Item.GetItemIconByID or GetItemIcon
    box.icon:SetTexture(id and GetIcon and GetIcon(id) or 133784)   -- a coin
    box.title:SetText("|cff5fd38dSold:|r " .. name .. (box.count > 1 and "  x" .. box.count or ""))
    box.text:SetText(text)
    box.ends = GetTime() + STAY
    box:SetAlpha(1)
    box:Show()
end
ns.alertBoxes = boxes

function ns.SaleAlert(name)
    local id, text, each = Describe(name)
    local st = Settings()
    if st.saleSound and PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.LOOT_WINDOW_COIN_SOUND or 120) end
    if st.saleAlert then Popup(name, id, text, each) end
end

---------------------------------------------------------------------------
-- The game's message: in the chat, at the auction house as an event of its own, and sometimes as both
---------------------------------------------------------------------------
local last = {}   -- [name] = { from, time }
local function Heard(name, from)
    local l = last[name]
    if l and l[1] ~= from and GetTime() - l[2] < 2 then last[name] = nil; return end   -- the same sale, told twice
    last[name] = { from, GetTime() }
    ns.SaleAlert(name)
end
local function Hidden(v) return issecretvalue and issecretvalue(v) end
local pattern
ns.On("CHAT_MSG_SYSTEM", function(_, msg)
    if Hidden(msg) or type(msg) ~= "string" or type(ERR_AUCTION_SOLD_S) ~= "string" then return end
    pattern = pattern or "^" .. ERR_AUCTION_SOLD_S:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", "(.+)") .. "$"
    local name = msg:match(pattern)
    if name then Heard(name:match("%[(.-)%]") or name, "chat") end
end)
ns.On("AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION", function(_, kind, name)
    if Hidden(kind) or Hidden(name) or type(name) ~= "string" then return end
    local N = Enum and Enum.AuctionHouseNotification
    if N and kind == N.AuctionSold then Heard(name:match("%[(.-)%]") or name, "ah") end
end)
