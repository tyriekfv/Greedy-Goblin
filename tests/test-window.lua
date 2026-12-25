-- Tests for the planner (Planner.lua), the tabs (Pages.lua) and the switch from CraftAdvisor (Switch.lua).
-- Run from the repo root: lua5.1 tests/test-window.lua
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
local FILES = { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Switch.lua", "Commands.lua" }
local DIR = "addon/GreedyGoblin"

M.items[2589] = { name = "Linen Cloth", sell = 13, commodity = true }
M.items[4306] = { name = "Silk Cloth", sell = 150, commodity = true }
M.items[118] = { name = "Minor Potion", sell = 40, commodity = true }
M.items[4865] = { name = "Ruined Pelt", sell = 5, quality = 0 }
M.items[9999] = { name = "Green Sword", sell = 500, classID = 2, quality = 2 }
M.items[6948] = { name = "Hearthstone" }
M.items[7010] = { name = "Some Writ", sell = 1 }
local tsm = { DBMarket = { [2589] = 100, [4306] = 2000, [118] = 30, [9999] = 300, [7010] = 5000, [6948] = 9 },
    DBRegionSaleRate = { [2589] = 0.5, [4306] = 0.5, [118] = 0.5, [7010] = 0.5 }, DBRegionSoldPerDay = { [2589] = 500, [4306] = 100, [118] = 50, [7010] = 20 } }
TSM_API = { GetCustomPriceValue = function(src, s)
    local id = tonumber(s:match("%d+")); local name, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[name or src] and tsm[name or src][id]
    return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }

io.write("while CraftAdvisor is on\n")
local loaded, disabled, bound = { CraftAdvisor = true }, nil, {}
C_AddOns = { IsAddOnLoaded = function(n) return loaded[n] or false end, DisableAddOn = function(n) disabled = n end, GetAddOnMetadata = function() return "0.1.0" end }
function GetBindingKey(n) return n == "CRAFTADVISOR_NEXT" and "F6" or nil end
function SetBinding(k, n) bound[k] = n end
function SaveBindings() end
function GetCurrentBindingSet() return 1 end
CraftAdvisorDB = { settings = { minProfit = 700 }, chars = { ["Tester"] = { professions = {} } }, queue = { steps = {}, cost = { [4306] = { qty = 1, paid = 5 } }, planMade = 9 } }
local ns = M.Load(DIR, FILES)
check("dormant", ns.dormant == true)
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.SetMoney(M.money + 5)
check("dormant: records nothing", GreedyGoblinDB.gold == nil and ns.charKey == nil)
for _, f in ipairs(M.frames) do if f._scripts and f._scripts.OnEvent and f ~= M.frames[2] then pcall(f._scripts.OnEvent, f, "PLAYER_LOGIN") end end
M.Run(5)
check("asks to switch", M.popup == "GREEDYGOBLIN_SWITCH", M.popup)
StaticPopupDialogs.GREEDYGOBLIN_SWITCH.OnAccept()
check("switch: the data came along, as a copy", GreedyGoblinDB.settings.minProfit == 700 and GreedyGoblinDB.queue.cost[4306].paid == 5 and GreedyGoblinDB.settings ~= CraftAdvisorDB.settings)
check("switch: CraftAdvisor off, key moved, reload", disabled == "CraftAdvisor" and bound.F6 == "GREEDYGOBLIN_NEXT" and M.reloaded)
check("CraftAdvisor's own data is untouched", CraftAdvisorDB.queue.planMade == 9 and CraftAdvisorDB.tookOver == nil)
GreedyGoblinDB.settings.minProfit = 800; ns.TakeOver()
check("a second switch never overwrites Greedy Goblin's data", GreedyGoblinDB.settings.minProfit == 800)

io.write("after the switch\n")
loaded.CraftAdvisor, M.frames, M.timers = nil, {}, {}
UIParent = CreateFrame()
ns = M.Load(DIR, FILES)
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)
local q = ns.TradeQueue()
check("awake, with the old data", not ns.dormant and ns.charKey ~= nil and ns.Settings().minProfit == 800)
ns.Settings().minProfit = 500

io.write("my bags\n")
M.bags[0][1] = { 2589, 20 }; M.bags[0][2] = { 4306, 10 }; M.bags[0][3] = { 118, 5 }; M.bags[0][4] = { 4865, 3 }
M.bags[0][5] = { 9999, 1 }; M.bags[0][6] = { 6948, 1, true }
local function Row(id) for _, e in ipairs(ns.BagPlan()) do if e.id == id then return e end end end
check("cloth: post", Row(4306).act == "post" and Row(4306).each == 2000)
check("a merchant pays more: merchant", Row(118).act == "vendor" and Row(118).each == 40)
check("grey: merchant", Row(4865).act == "vendor")
check("gear not worth posting is left alone, not sold", Row(9999).act == "none")
check("soulbound: left alone", Row(6948).act == "none" and Row(6948).why == "soulbound")
check("best value first", ns.BagPlan()[1].id == 4306)

io.write("make a plan\n")
local now = time()
GreedyGoblinDB.market = { latest = { time = now - 60, itemCount = 1, items = { [7010] = { name = "Some Writ", ladder = "100:3,5000:5", q = 8, n = 8, min = 100, med = 5000 } } } }
M.listings[7010] = { { 100, 1, 1 }, { 5000, 5, 2 } }; M.listings[4306] = { { 2100, 50 } }; M.listings[2589] = { { 110, 50 } }
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(2)
local calls = #M.calls
ns.MakePlan(); M.Run(5)
local kinds = {}
for _, s in ipairs(q.steps) do kinds[s.src .. ":" .. s.id] = s end
check("posts for both cloths, a buy for the cheap writ", #q.steps == 3 and kinds["bags:4306"] and kinds["bags:2589"] and kinds["snipe:7010"], #q.steps)
check("the potion is marked for the merchant, junk and gear are not", q.vendor[118] == 5 and not q.vendor[4865] and not q.vendor[9999])
check("a plan makes no auction house action by itself", #M.calls == calls)
check("buys come first", ns.TradeCurrent().a == "buy")
ns.MakePlan(); M.Run(5)
check("planning again doesn't double anything", #q.steps == 3 and q.vendor[118] == 5, #q.steps .. "/" .. tostring(q.vendor[118]))
ns.ToggleKeep(118); ns.ToggleKeep(4306); M.Run(3)
check("keep: out of the queue and off the merchant's list", #q.steps == 2 and q.vendor[118] == nil and Row(4306).kept, #q.steps)
ns.BuildPlan(); M.Run(3)
check("keep: the next plan leaves it alone", not ns.PostQueued(4306) and q.vendor[118] == nil)
ns.ToggleKeep(118); ns.ToggleKeep(4306); M.Run(3)
q.vendor[2589] = 20; ns.BuildPlan(); M.Run(3)
check("bought for a merchant: not posted", Row(2589).act == "vendor" and not ns.PostQueued(2589) and q.vendor[2589] == 20)
q.vendor[2589] = nil
GreedyGoblinDB.market.latest.time = now - 5 * 3600; q.steps = {}
ns.BuildPlan(); M.Run(3)
check("a scan 5 hours old: no deals, and it says so", not ns.QueuedDeal({ id = 7010, src = "snipe" }) and ns.planMsg:find("too old"), ns.planMsg)
M.replicate = { { "Some Writ", 1, 100, "A", 7010, "|Hitem:7010|h[Some Writ]|h" }, { "Some Writ", 1, 5000, "B", 7010, "|Hitem:7010|h[Some Writ]|h" } }
q.steps, ns.planMsg = {}, nil
ns.MakePlan()
check("an old scan: a new one first", ns.planWanted == true and ns.scanRequested == true)
M.Run(60)
check("the plan follows by itself when the scan is read", not ns.planWanted and ns.planMsg ~= nil and GreedyGoblinDB.market.latest.time >= now and ns.QueuedDeal({ id = 7010, src = "snipe" }) ~= nil, ns.planMsg)

io.write("tabs\n")
local win = _G.GreedyGoblinAHFrame
local ok, bad = true, nil
for _, t in ipairs(ns.tabList) do
    M.printed = {}
    local fine, err = pcall(function() win.tabs[t.key]:Click() end)
    if not fine or not win.pages[t.key]:IsShown() then ok, bad = false, t.key .. ": " .. tostring(err) end
end
check("all " .. #ns.tabList .. " tabs open", ok, bad)
local order = {}
for _, t in ipairs(ns.tabList) do order[#order + 1] = t.key end
check("order", table.concat(order, " ") == "home queue snipe gap ending de vendor bags auctions sales prices settings", table.concat(order, " "))
win.tabs.snipe:Click()
local r = win.pages.snipe.list.rows[1]
check("snipes tab: the writ, already queued", r.entry and r.entry.id == 7010 and r.add.label:GetText() == "Queued", r.add.label:GetText())
r.add:Click(); M.Run(3)
check("press: out of the queue", not ns.QueuedDeal(r.entry) and r.add.label:GetText() == "Add")
r.add:Click(); M.Run(3)
check("press again: back in", ns.QueuedDeal(r.entry) ~= nil and ns.QueuedDeal(r.entry) ~= r.entry)
win.tabs.bags:Click()
r = win.pages.bags.list.rows[1]
check("bags tab: silk first, queued", r.entry.id == 4306 and r.post.label:GetText() == "Queued", r.post.label:GetText())
r.keep:Click(); M.Run(3)
check("bags tab: Keep works", ns.Settings().keep[4306] == true and r.keep.label:GetText() == "Kept")
r.keep:Click(); M.Run(3)
win.tabs.prices:Click()
win.pages.prices.box:SetText("wri"); win.pages.prices.Refresh()
check("prices: found by part of the name", win.pages.prices.list.data[1] and win.pages.prices.list.data[1].id == 7010 and #win.pages.prices.list.data == 1)
win.tabs.settings:Click()
win.pages.settings.nums.gapPct.plus:Click()
check("settings: + changes the value", ns.Settings().gapPct == 25)
for _ = 1, 30 do win.pages.settings.nums.gapPct.minus:Click() end
check("settings: stops at the lowest", ns.Settings().gapPct == 10)
win.pages.settings.switches.autoPlan:Click()
check("settings: switch", ns.Settings().autoPlan == true)
ns.Settings().autoPlan = false

io.write("sales\n")
local t = time()
GreedyGoblinDB.items = { [4306] = { name = "Silk Cloth" } }
GreedyGoblinDB.mySales = {
    { kind = "sold", item = "Silk Cloth", qty = 39, price = 39, net = 14675, cut = 698, t = t },     -- a stack: price holds the quantity
    { kind = "sold", item = "Wildheart Gloves", qty = 1, price = 74000, net = 72000, cut = 3700, t = t },
    { kind = "bought", item = "Wildheart Gloves", qty = 1, price = 48000, t = t - 20 * 86400 },
    { kind = "bought", item = "Silk Cloth", qty = 40, price = 40, t = t },
    { kind = "expired", item = "Silk Cloth (8)", qty = 8, t = t },
}
GreedyGoblinDB.ahLog = { { kind = "bought", ok = true, id = 4306, qty = 40, unit = 200, price = 8000, t = t }, { kind = "bought", id = 4306, qty = 40, price = 8000, t = t } }
local rows, total = ns.SalesRows(7)
local by = {}; for _, x in ipairs(rows) do by[x.name] = x end
check("a stack sale from its cut, without the returned deposit", by["Silk Cloth"].got == 698 * 19, by["Silk Cloth"].got)
check("a stack bought: once, only when confirmed", by["Silk Cloth"].bought == 40 and by["Silk Cloth"].cost == 8000, by["Silk Cloth"].bought)
check("profit against the average paid", math.abs(by["Silk Cloth"].profit - (13262 - 39 * 200)) < 1, by["Silk Cloth"].profit)
check("bought before the range: its cost still counts", math.abs(by["Wildheart Gloves"].profit - (74000 * 0.95 - 48000)) < 1, by["Wildheart Gloves"].profit)
check("total", math.abs(total - (13262 - 7800 + 22300)) < 1, total)
win.tabs.sales:Click(); win.tabs.home:Click()
check("dashboard shows the profit", tostring(win.pages.home.cards[3]:GetText()):find("27762") ~= nil, win.pages.home.cards[3]:GetText())

io.write("away from the auction house\n")
M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(1)
check("closes with the auction house", not win:IsShown())
SlashCmdList.GREEDYGOBLIN("")
check("/goblin opens it anywhere", win:IsShown())
calls = #M.calls
for _, tab in ipairs(ns.tabList) do win.tabs[tab.key]:Click() end
ns.TradeNext(); M.Run(3)
check("no auction house action away from it", #M.calls == calls)
win.close:Click()
check("X closes it", not win:IsShown())

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
