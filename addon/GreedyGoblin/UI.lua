-- Greedy Goblin: save, status text and the minimap icon.
local ADDON, ns = ...
local Char, Settings, ScansToKeep, AgoText = ns.Char, ns.Settings, ns.ScansToKeep, ns.AgoText

function ns.SaveAndReload()
    pcall(ns.ScanInventory)
    pcall(ns.ScanLocation)
    pcall(ns.RefreshPrices)
    ReloadUI()
end

-- also printed by /goblin status
function ns.StatusLines()
    local lines = {}
    table.insert(lines, "v" .. tostring(GreedyGoblinDB.addonVersion) .. "   " ..
        (ns.PriceSourceName() and ("|cff33ff99" .. ns.PriceSourceName() .. " OK|r") or "|cffff4444TSM / Auctionator not found|r"))
    local profs = {}
    for name, p in pairs(Char().professions or {}) do
        table.insert(profs, string.format("%s %s/%s", name, p.rank or "?", p.maxRank or "?"))
    end
    table.insert(lines, "Professions: " .. (#profs > 0 and table.concat(profs, ", ") or "none scanned yet"))
    table.insert(lines, "Bags: scanned " .. AgoText(Char().bagsScanned))
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    table.insert(lines, "Market scan: " .. (m and string.format("%s, %d items%s", AgoText(m.time), m.itemCount or 0, (m.by and m.by ~= "Greedy Goblin") and (" (by " .. m.by .. ")") or "") or "none yet") ..
        string.format("  (%d/%d kept)", ns.ScansHeld(), ScansToKeep()))
    local lv = GreedyGoblinDB.market and GreedyGoblinDB.market.live
    local nLive = 0
    for _ in pairs(lv and lv.items or {}) do nLive = nLive + 1 end
    table.insert(lines, "My items refresh: " .. (lv and lv.time and string.format("%s, %d items", AgoText(lv.time), nLive) or "never"))
    table.insert(lines, string.format("Logged: %d auction mails, %d AH actions", #(GreedyGoblinDB.mySales or {}), #(GreedyGoblinDB.ahLog or {})))
    return table.concat(lines, "\n")
end

function ns.ToggleWindow() ns.ToggleAHWindow() end

---------------------------------------------------------------------------
-- Minimap icon through LibDBIcon (the same round button as Questie and most other addons)
---------------------------------------------------------------------------
local function SetupMinimap()
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    local icon = LibStub and LibStub("LibDBIcon-1.0", true)
    if not (ldb and icon) or icon:IsRegistered(ADDON) then return end
    local obj = ldb:NewDataObject(ADDON, {
        type = "launcher",
        text = "Greedy Goblin",
        icon = "Interface\\Icons\\INV_Misc_Coin_01",
        OnClick = function() ns.ToggleWindow() end,
        OnTooltipShow = function(tt)
            tt:AddLine("Greedy Goblin")
            local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
            tt:AddLine("Market scan: " .. (m and AgoText(m.time) or "none yet"), 1, 1, 1)
            tt:AddLine("Bags: " .. AgoText(Char().bagsScanned), 1, 1, 1)
            tt:AddLine("Click: open the window. Drag: move the icon.", 0.6, 0.6, 0.6)
        end,
    })
    icon:Register(ADDON, obj, Settings().minimap)
end

-- /goblin minimap
function ns.ToggleMinimapIcon()
    local s, icon = Settings(), LibStub and LibStub("LibDBIcon-1.0", true)
    s.minimap.hide = not s.minimap.hide
    if icon then if s.minimap.hide then icon:Hide(ADDON) else icon:Show(ADDON) end end
    print("Greedy Goblin: minimap icon " .. (s.minimap.hide and "hidden (/goblin minimap to show it again)" or "shown"))
end

ns.On("PLAYER_LOGIN", function() pcall(SetupMinimap) end)
