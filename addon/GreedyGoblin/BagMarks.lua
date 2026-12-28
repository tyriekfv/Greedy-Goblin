-- Greedy Goblin: letters on the items in your bags and bank: what to do with each one.
--   AH  post it        V  sell it to a merchant        DE  disenchant it (when one of your characters can)
-- By the same prices as "Make a plan": what is left after the cut and the deposits, against what a merchant pays.
-- No letter: you keep it, nothing is known about it, or it is worth nothing. Drawn through EllesmereUI Bags' overlay API.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local Settings = ns.Settings
local LOOK = { AH = "|cff5fd38dAH|r", V = "|cffffd100V|r", DE = "|cffc58cffDE|r" }

local AnyoneDisenchants
function ns.AnyoneDisenchants()
    if ns.CanDisenchant() then return true end
    for _, c in pairs(GreedyGoblinDB.chars or {}) do if c.canDE then return true end end
    return false
end
AnyoneDisenchants = ns.AnyoneDisenchants

-- "AH" | "V" | "DE" | nil, and what it brings per item
function ns.BestUse(id, key, bound)
    local name, _, quality, _, _, _, _, _, _, _, sell, class = GetItemInfo(id)
    if not name or Settings().keep[id] or ns.ForCrafting and ns.ForCrafting(id) then return nil end
    sell = sell or 0
    if not bound then   -- came back unsold too often
        local up, brings = ns.GivenUp(id, key)
        if up then return up == "de" and "DE" or "V", brings end
    end
    local use, best = nil, 0
    if sell > 0 then use, best = "V", sell end
    if quality == 0 then return use, best end
    if (class == 2 or class == 4) and quality and quality >= 2 and quality <= 4 and ns.HasTSM() and (bound and ns.CanDisenchant() or not bound and AnyoneDisenchants()) then
        local de = ns.TsmPrice("Destroy", id)
        if de and de * (1 - ns.AH_CUT) > best then use, best = "DE", de * (1 - ns.AH_CUT) end
    end
    if not bound then
        local market   -- gear with an ending: the price of that very ending
        if key then market = ns.EndingValue(id, key) else market = ns.PostPrice(id, ns.ValueOf(id)) end
        local net = market and ns.PostNet(id, 1, sell, market, key)
        if net and net > best then use, best = "AH", net end
    end
    return use, best
end

local cache, cachedAt = {}, 0
local function Mark(link, bound)
    if GetTime() - cachedAt > 60 then cache, cachedAt = {}, GetTime() end
    local k = link .. (bound and "b" or "")
    local m = cache[k]
    if m == nil then
        local id = ns.ItemIDFromLink(link)
        m = id and LOOK[ns.BestUse(id, ns.PricedEnding(link), bound) or ""] or ""
        if id and not GetItemInfo(id) then return "" end   -- not loaded yet: asked again at the next look
        cache[k] = m
    end
    return m
end

-- Forever Profiteer marks items in the same corner: ours stay away while its letters are on ("/fp badges" switches them)
local function OthersMark()
    local db = _G.ForeverProfiteerDB
    return type(db) == "table" and db.bagBadges == true and C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("ForeverProfiteer") or false
end

local drawn = setmetatable({}, { __mode = "k" })   -- button -> { text, link, bound }: nothing is written on the button itself
local function Paint(button, d)
    d.text:SetText(d.link and Settings().bagMarks and not OthersMark() and Mark(d.link, d.bound) or "")
end
-- EllesmereUI calls this for every slot it draws
function ns.PaintBagSlot(button, data)
    local d = drawn[button]
    local link = data and data.itemLink
    if not d then
        if not link or not button._textOverlay then return end
        d = { text = button._textOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmallOutline") }
        d.text:SetPoint("TOPRIGHT", button._textOverlay, "TOPRIGHT", -1, -1)
        drawn[button] = d
    end
    d.link, d.bound = link, data and data.info and data.info.isBound or false
    Paint(button, d)
end
-- prices, a setting or a kept item changed
function ns.RepaintBags()
    cache = {}
    for button, d in pairs(drawn) do Paint(button, d) end
end

ns.On("PLAYER_LOGIN", function()
    local E = _G.EUI_Bags
    if type(E) == "table" and type(E.RegisterItemOverlayIcon) == "function" then E.RegisterItemOverlayIcon("GreedyGoblin", ns.PaintBagSlot) end
end)
