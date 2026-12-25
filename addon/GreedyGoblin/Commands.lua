-- Greedy Goblin: /goblin slash commands (loads last: every module function exists by now)
local _, ns = ...

SLASH_GREEDYGOBLIN1 = "/goblin"
SLASH_GREEDYGOBLIN2 = "/greedy"
SlashCmdList.GREEDYGOBLIN = function(msg)
    msg = (msg or ""):lower()
    if msg == "" then
        ns.ToggleWindow()
    elseif msg == "update" or msg == "u" then
        ns.UpdateAll()
    elseif msg == "scan" then
        ns.RequestMarketScan()
    elseif msg == "refresh" then
        ns.RefreshMyItems()
    elseif msg == "save" then
        ns.SaveAndReload()
    elseif msg:match("^top") then
        ns.TopReport(tonumber(msg:match("%d+")) or 10)
    elseif msg == "ah" then
        ns.ToggleAHWindow()
    elseif msg == "next" then
        ns.TradeNext()
    elseif msg == "skip" then
        ns.TradeSkip()
    elseif msg == "plan" then
        ns.MakePlan()
    elseif msg == "deals" then
        ns.FindDeals()
    elseif msg == "quick" then
        ns.QuickCheck()
    elseif msg == "undercut" then
        ns.CheckUndercuts()
    elseif msg == "resell" then
        ns.QueueResell()
    elseif msg == "clear" then
        ns.TradeClear()
    elseif msg == "gold" then
        local inc, out = ns.GoldToday()
        print(string.format("|cff33ff99Greedy Goblin|r gold %s. Today: earned %s, spent %s. This session: earned %s, spent %s.", ns.Money(GetMoney()),
            ns.Money(inc), ns.Money(out), ns.Money(ns.session.inc), ns.Money(ns.session.out)))
    elseif msg == "minimap" then
        ns.ToggleMinimapIcon()
    elseif msg == "status" then
        print("|cff33ff99Greedy Goblin|r")
        for line in ns.StatusLines():gmatch("[^\n]+") do print(line) end
        pcall(ns.ScanLocation)
        print("Location: " .. ns.LocationText(ns.Char().location))
        print("Seller names: " .. (ns.TrackSellers() and "saved" or "not saved") .. ";  market scans kept: " .. ns.ScansToKeep())
    else
        print("|cff33ff99Greedy Goblin|r /goblin - open the window;  /goblin plan - make a plan;  /goblin status;  /goblin scan - full AH scan (at the AH);  /goblin refresh - live prices of your items (at the AH);  /goblin update - scan all professions + save;  " ..
            "/goblin next - trade queue: next action (bind a key: Key Bindings > AddOns > Greedy Goblin);  /goblin skip;  /goblin deals;  /goblin quick - check the best items again (at the AH);  /goblin undercut;  /goblin resell;  /goblin clear;  /goblin gold;  " ..
            "/goblin top [N] - best recipes now;  /goblin save - write data to disk (reload);  /goblin minimap - hide/show the icon")
    end
end
