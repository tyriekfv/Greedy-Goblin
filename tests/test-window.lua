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
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Crafting.lua", "ProfWindow.lua", "Recipes.lua", "Skillup.lua", "Browse.lua", "Auction.lua", "Alerts.lua", "BagMarks.lua", "Tooltip.lua", "Switch.lua", "Commands.lua" }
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
check("posts come first, deals after them", ns.TradeCurrent().a == "post")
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
check("order", table.concat(order, " ") == "home queue browse auction snipe gap ending de vendor bags auctions sales crafting skillup prices settings", table.concat(order, " "))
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
local before, beforeAt = ns.found, ns.foundAt
ns.found, ns.foundAt = { { a = "buy", src = "vendor", id = 987654, name = "Powder", qty = 2541, max = 120, cost = 304003, value = 119, profit = 13622 } }, time()
ns.SelectAHPage("vendor")
local cells = win.pages.vendor.list.rows[1].cells
check("to merchant: what the merchant pays, not the market value; the saved name", cells[4]:GetText() == ns.Money(125) and cells[1]:GetText() == "Powder", cells[4]:GetText() .. " " .. cells[1]:GetText())
ns.found = { { a = "buy", src = "de", id = 987655, name = "Helm", qty = 31, max = 540000, cost = 16229583, value = 713531, profit = 4783904, mats = 52, mat = "Nexus Crystal", sells = 0.45 } }
ns.SelectAHPage("de")
cells = win.pages.de.list.rows[1].cells
check("disenchant: what all of them bring next to what all of them cost, and the crystals", cells[4]:GetText() == ns.Money(16229583 + 4783904) and cells[1]:GetText():find("52 Nexus Crystal"), cells[4]:GetText())
ns.found, ns.foundAt = before, beforeAt
ns.SelectAHPage("gap")
win.pages.gap.more:Click(); check("gap flips: + raises the least profit", ns.Settings().gapProfit == 1000 and win.pages.gap.least:GetText() == ns.Money(1000))
win.pages.gap.less:Click(); win.pages.gap.less:Click(); check("gap flips: - lowers it, to 5s at most", ns.Settings().gapProfit == 500)
ns.SelectAHPage("settings")
check("size: 140% to start with", win:GetScale() == 1.4 and win.pages.settings.nums.uiSize.text:GetText() == "140%", win:GetScale())
win.pages.settings.nums.uiSize.plus:Click()
check("size: + makes the whole window larger at once", win:GetScale() == 1.5, win:GetScale())
do
    local at
    rawset(win, "SetPoint", function(_, _, _, _, x, y) at = { x, y } end)
    ns.Settings().ahPos = { "TOPLEFT", "TOPLEFT", 150, -300 }
    ns.ApplySize()
    check("size: a place saved at 100% stays the same place", at[1] == 100 and at[2] == -200, at[1])
    rawset(UIParent, "GetWidth", function() return 1300 end); rawset(UIParent, "GetHeight", function() return 768 end)
    ns.ApplySize()
    check("size: never larger than the screen", win:GetScale() == 1.2, win:GetScale())
    win.pages.settings.nums.uiSize.minus:Click()
    check("size: - works at once from there", win:GetScale() == 1.1, win:GetScale())
    rawset(UIParent, "GetWidth", nil); rawset(UIParent, "GetHeight", nil); rawset(win, "SetPoint", nil)
    ns.Settings().ahPos, ns.Settings().uiSize = nil, nil
    ns.ApplySize()
end
win.pages.settings.nums.gapPct.plus:Click()
check("settings: + changes the value", ns.Settings().gapPct == 25)
for _ = 1, 30 do win.pages.settings.nums.gapPct.minus:Click() end
check("settings: stops at the lowest", ns.Settings().gapPct == 10)
win.pages.settings.switches.autoPlan:Click()
check("settings: switch", ns.Settings().autoPlan == true)
ns.Settings().autoPlan = false

io.write("my auctions\n")
M.owned = { { 71, 7010, 1, 1500, left = 14400 }, { 72, 7010, 1, 1500, left = 72000 }, { 73, 7010, 1, 1600, left = 1200, bidder = "Someone", bid = 900 },
    { 74, 4306, 9, 2000, left = 15000 }, { 75, 7010, 1, 1700, left = 3420, sold = true } }
win.tabs.auctions:Click()
local ap = win.pages.auctions
local al = ap.list
local function Ids() local t = {}; for i, e in ipairs(al.data) do t[i] = e.auction end; return table.concat(t, " ") end
check("one line per auction, sold on top, then by name", Ids() == "75 74 71 72 73", Ids())
check("totals: sold and posted apart, a stack counts in full", ap.sum:GetText():find("1|r sold: 1700 ") and ap.sum:GetText():find("4|r posted: 22600"), ap.sum:GetText())
check("the time left and Sold", al.rows[1].cells[3]:GetText():find("57m") and al.rows[1].cells[7]:GetText():find("Sold") and al.rows[4].cells[3]:GetText():find("20h"))
M.owned[6] = { 76, 4306, 2, 3000, left = 2640, sold = true }; ns.TradeRefresh()
check("a sold stack: the server gives its whole price", al.data[1].auction == 76 and al.data[1].unit == 1500 and ap.sum:GetText():find("2|r sold: 4700 "), ap.sum:GetText())
M.owned[6] = nil; ns.TradeRefresh()
ap.heads.unit:Click(); check("a column title sorts", Ids() == "75 71 72 73 74", Ids())
ap.heads.unit:Click(); check("again: the other way round", Ids() == "75 74 73 71 72", Ids())
ap.heads.name:Click()
ap.checks.noBids:Click(); check("hide auctions with bids", Ids() == "75 74 71 72", Ids())
ap.checks.bids:Click(); check("only with bids: takes the other one off", Ids() == "73", Ids())
ap.checks.bids:Click(); ap.checks.sold:Click(); check("only sold", Ids() == "75", Ids())
ap.clear:Click(); check("clear filters", #al.data == 5)
ap.left:Click(); M.menu["2 to 12 hours"](); check("by time left", Ids() == "74 71", Ids())
ap.clear:Click()
ap.text:SetText("SILK"); ap.text._scripts.OnTextChanged(ap.text); check("by name", Ids() == "74", Ids())
ap.text:SetText(""); ap.text._scripts.OnTextChanged(ap.text)
calls = #M.calls
ns.trade.phase = "idle"
ap.cancel:Click(); check("nothing picked: Cancel does nothing", #M.calls == calls)
al.rows[1]:Click(); ap.cancel:Click(); check("a sold one can't be picked", #M.calls == calls)
al.rows[3]:Click(); ap.cancel:Click(); check("one press, one cancel", #M.calls == calls + 1 and M.Last()[1] == "CancelAuction" and M.Last()[2] == 71)
ap.cancel:Click(); ap.skip:Click(); check("nothing more until the server confirms", #M.calls == calls + 1)
M.Fire("AUCTION_CANCELED", 71); check("confirmed: off the list, the next one is picked", Ids() == "75 74 72 73" and ap.info:GetText():find("Cancel 1 x"), Ids())
ap.skip:Click()
C_AuctionHouse.GetCancelCost = function() return 45 end
ns.TradeRefresh(); check("skip: the next one, and a bid on it costs a fee", ap.info:GetText():find("fee 45"), ap.info:GetText())
local gold = M.money; M.money = 10
ap.cancel:Click(); check("not enough gold for the fee", #M.calls == calls + 1 and ap.info:GetText():find("Not enough"))
M.money = gold
ap.cancel:Click(); check("skip: cancels that one", #M.calls == calls + 2 and M.Last()[2] == 73)
M.Run(10); check("no confirmation: it stays and says so", Ids() == "75 74 72 73" and ap.info:GetText():find("didn't confirm"), ap.info:GetText())
C_AuctionHouse.GetCancelCost = nil
for i = 1, 40 do M.owned[i] = { 100 + i, 7010, 1, 1500 + i } end
ns.TradeRefresh(); al.rows[18]:Click(); ap.skip:Click()
check("skip scrolls along", al.offset == 1 and al.rows[18].entry.auction == 119, al.offset)
M.owned = {}

io.write("items the game hasn't loaded\n")
tsm.DBMarket[7011], tsm.DBRegionSaleRate[7011], tsm.DBRegionSoldPerDay[7011] = 5000, 0.5, 20
for i, p in ipairs({ 100, 5000 }) do table.insert(M.replicate, { "Late Writ", 1, p, "A" .. i, 7011, "|Hitem:7011|h[Late Writ]|h" }) end
local LATE = { id = 7011, src = "snipe" }
q.steps = {}
local function Rescan() GreedyGoblinDB.market.lastRequest, GreedyGoblinDB.market.latest.time = 0, 0; M.now = M.now + 60; ns.RequestMarketScan() end
Rescan(); M.Run(3)
check("the deals wait for them", ns.marketBusy and not ns.QueuedDeal(LATE))
M.Run(30)
check("one that never loads doesn't block", not ns.marketBusy and not ns.QueuedDeal(LATE))
Rescan(); M.Run(3)
M.items[7011] = { name = "Late Writ", sell = 1 }; M.Run(3)
check("loaded late: the deal is found", not ns.marketBusy and ns.QueuedDeal(LATE) ~= nil)
M.items[7011] = nil; ns.FindDeals(true); M.Run(3)
check("forgotten by the game: the deal stays", ns.QueuedDeal(LATE) ~= nil)
q.steps = {}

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

io.write("logout and CraftAdvisor's history\n")
local bank, logs = M.money, #GreedyGoblinDB.gold.log
local bags = ns.Char().bags
local real = M.money
M.money = 0; M.Fire("PLAYER_LOGOUT")   -- the game answers 0 while a character logs out
check("logout: the zero is not saved", GreedyGoblinDB.gold.last[ns.charKey] ~= 0 and ns.Char().money == real and ns.Char().bags == bags)
M.money = real; M.Fire("PLAYER_LOGOUT")
check("reload: the balance is saved", GreedyGoblinDB.gold.last[ns.charKey] == real)
local d1, d2 = time() - 86400, time()
local k1, k2 = date("%Y-%m-%d", d1), date("%Y-%m-%d", d2)
local old = { settings = { minProfit = 900, gapPct = 30 }, mySales = { { item = "old", t = d1 } }, ahLog = {}, items = { [1] = { name = "x" } },
    market = { latest = { time = d1 } }, endings = { seen = {} }, chars = { A = { bags = { [5] = 1 }, bank = { [6] = 1 } }, B = {} },
    queue = { steps = { { a = "post", id = 1 } }, cost = { [7] = { qty = 1, paid = 9 } }, vendor = { [8] = 1 } },
    gold = { last = { A = 0 }, days = { ["A|" .. k1] = { inc = 1500, out = 0 }, ["A|" .. k2] = { inc = 1050, out = 0 } }, log = {
        { char = "A", t = d1, d = 500, bal = 1000, ctx = "ah" }, { char = "A", t = d1 + 1, d = 1000, bal = 1000, ctx = "offline" },
        { char = "A", t = d2, d = 1050, bal = 1050, ctx = "offline" } } } }
local db = { settings = { minProfit = 500, gapPct = 40, keep = { [3] = true } }, mySales = { { item = "new", t = d2 } }, chars = { A = { bags = {} } }, queue = { steps = {}, cost = {} },
    gold = { last = { A = 0 }, days = { ["A|" .. k2] = { inc = 1190, out = 20 } }, log = { { char = "A", t = d2 + 5, d = 1100, bal = 1100, ctx = "offline" }, { char = "A", t = d2 + 6, d = 90, bal = 1190, ctx = "ah" }, { char = "A", t = d2 + 7, d = -20, bal = 1170, ctx = "ah" } } } }
ns.MergeOld(db, old)
check("merge: phantom earnings are gone from the days", db.gold.days["A|" .. k1].inc == 500 and db.gold.days["A|" .. k2].inc == 90 and db.gold.days["A|" .. k2].out == 20,
    db.gold.days["A|" .. k1].inc .. "/" .. db.gold.days["A|" .. k2].inc)
check("merge: the last balance is ours", db.gold.last.A == 1170, db.gold.last.A)
check("merge: both logs, in order", #db.mySales == 2 and db.mySales[1].item == "old" and db.mySales[2].item == "new")
check("merge: old settings, but not over the player's own", db.settings.minProfit == 900 and db.settings.gapPct == 40 and db.settings.keep[3])
check("merge: scans, costs and missing parts come along, stale marks and an emptied bag don't", db.market.latest and db.endings and db.queue.cost[7].paid == 9 and #db.queue.steps == 0
    and not (db.queue.vendor or {})[8] and next(db.chars.A.bags) == nil and db.chars.A.bank[6] == 1 and db.chars.B)
check("money without the game's coin function", (function() local c = C_CurrencyInfo; C_CurrencyInfo = nil; local s = ns.Money(85004); C_CurrencyInfo = c; return s end)() == "8g 50s 4c")
check("money: a loss or nonsense never raises an error", ns.Money(-85) == "-85" and ns.Money(0/0) == "?" and ns.Money(math.huge) == "?" and ns.Money(2^60) ~= nil)
local gi = GetItemInfo; GetItemInfo = nil; C_Item.GetItemInfo = gi
check("a client without the old GetItemInfo", pcall(ns.BuildPlan) and Row(4306).name == "Silk Cloth")
GetItemInfo = gi
-- CraftAdvisor installed but off at the first login
local on
C_AddOns.DoesAddOnExist = function() return true end; C_AddOns.EnableAddOn = function(n) on = n end
GreedyGoblinDB.tookOver, M.popup, M.reloaded = nil, nil, false
for _, f in ipairs(M.frames) do if f._scripts and f._scripts.OnEvent then pcall(f._scripts.OnEvent, f, "PLAYER_LOGIN") end end
M.Run(5)
check("CraftAdvisor off: offers to fetch its history", M.popup == "GREEDYGOBLIN_FETCH", M.popup)
StaticPopupDialogs.GREEDYGOBLIN_FETCH.OnAccept()
check("fetch: CraftAdvisor on, reload", on == "CraftAdvisor" and M.reloaded)
GreedyGoblinDB.tookOver = 1; M.Run(5)

io.write("prices in tooltips\n")
do
local hook, lines
TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) hook = fn end }
Enum.TooltipDataType = { Item = 0 }
issecretvalue = function(v) return v == "secret" end
GameTooltip = GameTooltip or CreateFrame()
GameTooltip.AddLine = function(_, t) table.insert(lines, t) end
GameTooltip.AddDoubleLine = function(_, a, b) table.insert(lines, a .. "=" .. b) end
for _, f in ipairs(M.frames) do if f._scripts and f._scripts.OnEvent then pcall(f._scripts.OnEvent, f, "PLAYER_LOGIN") end end
local function Tip(data, tip) lines = {}; M.clock = M.clock + 10; hook(tip or GameTooltip, data); return table.concat(lines, "|") end
local m = GreedyGoblinDB.market or {}; GreedyGoblinDB.market = m
local old = m.latest
m.latest = { time = time() - 600, items = { [4306] = ns.PriceStats({ { 1500, 10 }, { 2100, 40 } }) } }
ns.Settings().keep[4306] = nil
local t = Tip({ id = 4306, hyperlink = "|Hitem:4306|h[x]|h" })
check("market, lowest, sales and best use", t:find("your realm=2000", 1, true) and t:find("Lowest, .-=1500") and t:find("region=100", 1, true) and t:find("Best use: Post it", 1, true), t)
t = Tip({ id = 118, hyperlink = "|Hitem:118|h[x]|h" })
check("nothing listed; a merchant pays more", t:find("none listed", 1, true) and t:find("Sell to a merchant=40", 1, true), t)
m.latest.time = time() - 90000; tsm.DBMinBuyout = { [4306] = 1700 }
t = Tip({ id = 4306 }); check("old scan: TSM's lowest", t:find("from TSM=1700", 1, true), t)
t = Tip({ id = 4306, hyperlink = "|Hitem:4306::::::::60:::1:1:9999|h[Silk Cloth]|h" })
check("a crafted item's link: still the normal price", t:find("your realm=2000", 1, true) and t:find("Post it", 1, true), t)
local held, wasID = 118, C_Item.GetItemID
C_Item.GetItemID = function() return held end
C_Item.GetItemLocation, C_Item.DoesItemExist, C_Item.IsBound = function() return {} end, function() return true end, function() return true end
t = Tip({ id = 4306, guid = "x" }); check("another item's soulbound state doesn't count", t:find("Market", 1, true), t)
held, M.items[7777], tsm.DBMarket[7777] = 7777, { name = "Bound Cloak", sell = 150, bind = 2, classID = 4 }, 2000
t = Tip({ id = 7777 }); check("not soulbound yet: its market value", t:find("your realm=2000", 1, true), t)
t = Tip({ id = 7777, guid = "x" }); check("soulbound: no auction prices", not t:find("Market", 1, true) and t:find("Sell to a merchant", 1, true), t)
C_Item.IsBound = function() return false end
local vest, plain = "|Hitem:7777::::::::44:1488:::1:12743:::::Player-1-0A:|h[Bound Cloak of Nature Protection]|h", "|Hitem:7777::::::::44:1488:::::::::|h[Bound Cloak]|h"
GreedyGoblinDB.endings = GreedyGoblinDB.endings or {}; ns.EndingOf(vest); GreedyGoblinDB.endings.seen = { [7777] = { ["12743"] = { v = 4100, n = 5, t = time() } } }
local chat = Tip({ id = 7777, hyperlink = vest }); check("an ending has its own price", chat:find("your realm=4100", 1, true), chat)
C_Item.GetItemLinkByGUID = function() return vest end
t = Tip({ id = 7777, guid = "x", hyperlink = plain }); check("in the bags the ending is missing in the link: the same price as in chat", t == chat, t)
t = Tip({ id = 7777, guid = "x" }); check("no link at all: the same", t == chat, t)
C_Item.GetItemLinkByGUID = function() return "secret" end
t = Tip({ id = 7777, guid = "x", hyperlink = plain }); check("no ending to be found: the plain price", t:find("your realm=2000", 1, true), t)
C_Item.GetItemLinkByGUID = nil
C_Item.GetItemID = wasID
check("values the game hides are left alone", Tip({ id = "secret" }) == "")
check("an item the game doesn't know yet", Tip({ id = 424242 }) == "")
check("other tooltips stay as they are", Tip({ id = 4306 }, CreateFrame()) == "")
ns.Settings().tooltip = false; check("can be switched off", Tip({ id = 4306 }) == ""); ns.Settings().tooltip = true
m.latest = old
end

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
