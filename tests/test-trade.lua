-- Tests for the trade queue (Trade.lua) and gold ledger (Ledger.lua) against a fake client.
-- Run: lua5.1 tests/test-trade.lua   (from the repo root). Exit code 0 = all passed.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local ADDON = "addon/GreedyGoblin"
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info and ("  (" .. tostring(info) .. ")") or "", "\n") end
end

-- items: 2589 Linen Cloth (commodity, vendor 13c), 2318 Light Leather (commodity), 9999 Green Sword (gear, DE),
--        4306 Silk (commodity), 10940 Strange Dust (enchanting mat)
M.items[2589] = { name = "Linen Cloth", sell = 13, commodity = true }
M.items[2318] = { name = "Light Leather", sell = 15, commodity = true }
M.items[9999] = { name = "Green Sword", sell = 500, classID = 2, quality = 2 }
M.items[4306] = { name = "Silk Cloth", sell = 150, commodity = true }
M.items[10940] = { name = "Strange Dust", sell = 0, commodity = true }

-- TSM present: market values and disenchant value
-- sales: Silk sells (50%, 100 a day), Strange Dust sells badly (3%)
local tsm = { DBMarket = { [2318] = 10000, [4306] = 2000, [9999] = 12000, [10940] = 3000 }, Destroy = { [9999] = 15000 },
    DBRegionSaleRate = { [4306] = 0.5, [10940] = 0.03, [2318] = 0.4 }, DBRegionSoldPerDay = { [4306] = 100, [10940] = 40, [2318] = 50 } }
TSM_API = { GetCustomPriceValue = function(src, s)
    local id = tonumber(s:match("%d+"))
    local name, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[name or src] and tsm[name or src][id]
    -- TSM rounds price values to whole numbers
    return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }

-- a plan Claude wrote
GreedyGoblinPlan = { made = 1799999000, note = "test plan", budget = 500000, steps = {
    { a = "buy", id = 2318, qty = 20, max = 6000, use = "resell", value = 10000, why = "cheap leather" },
    { a = "bogus", id = 1 },
    { a = "vendor", id = 2589, qty = 5, why = "merchant pays more" },
} }

local ns = M.Load(ADDON, { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua",
    "AhLog.lua", "Ledger.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Switch.lua", "BagMarks.lua", "Commands.lua" })
M.Fire("ADDON_LOADED", "GreedyGoblin")
M.Fire("PLAYER_LOGIN")
M.Run(1)

print = print  -- (mock print collects output in M.printed)
io.write("plan import\n")
local q = GreedyGoblinDB.queue
check("plan: valid step imported, bogus one dropped", #q.steps == 1 and q.steps[1].id == 2318 and q.steps[1].src == "plan", #q.steps)
M.Fire("PLAYER_LOGIN"); M.Run(1)
check("plan: vendor step marks the items for the merchant button", q.vendor[2589] == 5, q.vendor[2589])
check("plan: the same plan is not imported twice", #q.steps == 1 and q.vendor[2589] == 5)
M.bags[2][1] = { 6948, 1, true }; M.items[6948] = { name = "Hearthstone" }
ns.ScanInventory()
local me = GreedyGoblinDB.chars[ns.charKey or "Tester-"] or select(2, next(GreedyGoblinDB.chars))
check("inventory: soulbound items recorded", me and me.bound and me.bound[6948] == true, me and me.bound and next(me.bound))
M.bags[2][1] = nil; ns.ScanInventory()

io.write("commodity buy (two presses: start, confirm)\n")
M.listings[2318] = { { 5000, 8 }, { 5500, 6, own = true }, { 5900, 10 }, { 7000, 50 } }
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(5)
check("budget is 90% of gold", ns.budget == 900000, ns.budget)
check("plan budget loaded from the plan", q.planBudget == 500000, q.planBudget)
check("buy: ready, own listing ignored, stops at max", ns.trade.phase == "ready" and ns.trade.text:find("BUY 18 x Light Leather"), ns.trade.text)
local n0 = #M.calls
check("nothing protected was called before the press", n0 == 0, n0)
ns.TradeNext()
check("press 1 starts the purchase of 18", M.Last()[1] == "StartCommoditiesPurchase" and M.Last()[3] == 18)
M.Fire("COMMODITY_PRICE_UPDATED", 5450, 5450 * 18); M.Run(0.1)
check("quote within max: waits for a confirm press", ns.trade.phase == "confirm", ns.trade.phase)
check("no confirm without a press", M.Last()[1] == "StartCommoditiesPurchase")
ns.TradeNext()
check("press 2 confirms", M.Last()[1] == "ConfirmCommoditiesPurchase" and M.Last()[3] == 18)
M.SetMoney(M.money - 5450 * 18)
M.Fire("COMMODITY_PURCHASE_SUCCEEDED"); M.Run(0.1)
check("bought: plan step has 2 left", q.steps[1] and q.steps[1].qty == 2, q.steps[1] and q.steps[1].qty)
check("bought for resale: a post step was queued", q.steps[2] and q.steps[2].a == "post" and q.steps[2].id == 2318 and q.steps[2].qty == 18)
check("cost basis recorded", q.cost[2318] and q.cost[2318].qty == 18 and q.cost[2318].paid == 98100)
check("spent counted against the plan budget, not the deals budget", q.planSpent == 98100 and ns.spent == 0, q.planSpent)
local last = GreedyGoblinDB.gold.log[#GreedyGoblinDB.gold.log]
check("ledger: the money change is tagged as a plan buy at the AH", last.d == -98100 and last.ctx == "ah" and last.tag == "plan" and last.id == 2318)

io.write("price rises between check and quote\n")
M.listings[2318] = { { 5900, 10 } }
M.Run(5)
check("remaining 2 ready", ns.trade.phase == "ready" and ns.trade.text:find("BUY 2 x"), ns.trade.text)
ns.TradeNext()
M.Fire("COMMODITY_PRICE_UPDATED", 6500, 13000); M.Run(0.1)
check("quote above max: purchase cancelled, nothing confirmed", M.Last()[1] == "CancelCommoditiesPurchase")
M.listings[2318] = { { 6500, 10 } }
M.Run(5)
check("nothing at or below max now: step dropped", #q.steps == 1 and q.steps[1].a == "post", #q.steps)
check("the resale post waits for the mailbox instead of being dropped", ns.trade.text:find("Go to the mailbox and press Collect all"), ns.trade.text)

io.write("posting at market: cheaper listings bought out first when that pays\n")
M.bags[0][1] = { 2318, 18 }   -- taken from the mailbox
M.listings[2318] = { { 6500, 10 }, { 6400, 3, own = true } }
ns.TradeNext(); M.Run(5)
check("10 below market (1g) by others: a buyout step comes first", q.steps[1].a == "buy" and q.steps[1].src == "clear" and q.steps[1].qty == 10 and q.steps[1].max == 6500, q.steps[1].src)
check("buyout ready", ns.trade.phase == "ready" and ns.trade.text:find("BUY 10 x Light Leather"), ns.trade.text)
ns.TradeNext(); M.Fire("COMMODITY_PRICE_UPDATED", 6500, 65000); M.Run(0.1); ns.TradeNext()
check("buyout confirmed", M.Last()[1] == "ConfirmCommoditiesPurchase" and M.Last()[3] == 10)
M.SetMoney(M.money - 65000)
M.listings[2318] = { { 6400, 3, own = true } }
M.Fire("COMMODITY_PURCHASE_SUCCEEDED"); M.Run(5)
check("the buyout used the deals budget", ns.spent == 65000, ns.spent)
check("post ready at the market price, not undercut", ns.trade.text:find("POST 18 x Light Leather") and ns.trade.text:find("market 10000"), ns.trade.text)
ns.TradeNext()
local c = M.Last()
check("PostCommodity with 18 at 1g, 24 h", c[1] == "PostCommodity" and c[5] == 18 and c[6] == 10000 and c[4] == 3, c[4])
M.bags[0][1] = nil
M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 555); M.Run(1)
check("posted: the 10 bought out wait in the mail to be posted", #q.steps == 1 and q.steps[1].qty == 10 and ns.trade.text:find("mailbox"), #q.steps)
q.steps = {}

io.write("buyout not feasible: post at market anyway\n")
M.bags[0][2] = { 4306, 20 }
table.insert(q.steps, { a = "post", id = 4306, qty = 20, src = "resell" })
M.listings[4306] = { { 1900, 500 }, { 2100, 40 } }   -- 500 x 19s = 95g, more than the budget left
ns.TradePrepare(); M.Run(5)
check("500 cheaper is more than a day of sales: post at market 20s, with the reason", ns.trade.text:find("POST 20 x Silk Cloth") and ns.trade.text:find("market 2000")
    and ns.trade.text:find("not bought out: 500 is more than a day of sales"), ns.trade.text)
check("no buy step added", #q.steps == 1 and q.steps[1].a == "post")
M.deposit8 = 3000   -- 24 h would cost 90s of a 4g post
ns.TradePrepare(); M.Run(5)
check("a big deposit: 8 h, and the window says so", ns.trade.text:find("for 8 h, deposit 3000") ~= nil, ns.trade.text)
M.deposit8 = 50; ns.TradePrepare(); M.Run(5)
check("a small deposit: 24 h", ns.trade.text:find("for 24 h, deposit 150") ~= nil, ns.trade.text)
M.listings[4306] = { { 900, 100 }, { 1900, 50 }, { 2100, 40 } }
ns.TradePrepare(); M.Run(5)
check("a day of sales below half of market, no more: still posted", ns.trade.text:find("POST 20 x Silk Cloth") ~= nil, ns.trade.text)
M.listings[4306] = { { 900, 101 }, { 2100, 40 } }
ns.TradePrepare(); M.Run(5)
check("prices dropped: matches the lowest listing instead of market 20s", #q.steps == 1 and ns.trade.text:find("the lowest listing, 900 each") ~= nil, ns.trade.text)
local function Post() ns.TradePrepare(); M.Run(5); return ns.trade.text end
tsm.SmartAvgBuy = { [4306] = 1000 }
check("... but never below what was paid plus the cut: at the realm price", Post():find("market 2000 each") and Post():find("below what you paid"), ns.trade.text)
tsm.SmartAvgBuy[4306] = 3000
check("market below what was paid: still listed, at paid plus the cut", Post():find("what you paid plus the AH cut, 3158 each"), ns.trade.text)
tsm.SmartAvgBuy = nil
M.listings[4306] = { { 900, 2 }, { 950, 120 }, { 2100, 40 } }
check("two cheap ones don't set the price, the next ones do", Post():find("the lowest listing, 950 each"), ns.trade.text)
M.listings[4306] = { { 700, 150 }, { 2100, 40 } }
check("junk far below what buyers pay is ignored", Post():find("market 2000 each"), ns.trade.text)
M.listings[4306] = { { 1400, 150 }, { 2100, 40 } }
check("a bit below market is no drop", Post():find("market 2000 each"), ns.trade.text)
q.cost[4306] = { qty = 1, paid = 1500 }; M.listings[4306] = { { 900, 101 }, { 2100, 40 } }
check("without TSM's purchases the queue's own cost counts", Post():find("market 2000 each") and Post():find("below what you paid"), ns.trade.text)
q.cost[4306] = nil
q.steps = {}
GreedyGoblinDB.settings.tradeV, GreedyGoblinDB.settings.postDuration = 2, 2
check("the saved old posting time moves to 24 h once", ns.Settings().postDuration == 3)
GreedyGoblinDB.settings.postDuration = 2
check("... a later choice of 8 h stays", ns.Settings().postDuration == 2)
GreedyGoblinDB.settings.postDuration = 3
table.insert(q.steps, { a = "post", id = 4306, qty = 20, src = "resell" })
M.listings[4306] = { { 1, 1 }, { 2100, 40 } }
ns.TradePrepare(); M.Run(5)
check("a 1c troll listing is bought out, not followed down", q.steps[1].a == "buy" and q.steps[1].max == 1, q.steps[1].a)
q.steps = { { a = "post", id = 4306, qty = 20, src = "resell" } }
tsm.DBHistorical = { [4306] = 1000 }
M.listings[4306] = { { 1400, 10 }, { 2100, 40 } }   -- pays at market 20s, loses at the usual 10s
ns.TradePrepare(); M.Run(5)
check("buyout that only pays at an inflated market: not bought, still posted at market", #q.steps == 1 and ns.trade.text:find("POST 20 x Silk Cloth")
    and ns.trade.text:find("market 2000") and ns.trade.text:find("usual realm price"), ns.trade.text)
M.listings[4306] = { { 500, 10 }, { 2100, 40 } }
ns.TradePrepare(); M.Run(5)
check("cheaper than the usual realm price: bought out, to resell at market", q.steps[1].a == "buy" and q.steps[1].max == 500 and q.steps[1].value == 2000, q.steps[1].a)
tsm.DBHistorical = nil
q.steps = {}; M.bags[0][2] = nil

io.write("the plan can always be completed: its later buys are reserved\n")
q.planBudget, q.planSpent = 100000, 0
M.bags[0][2] = { 4306, 20 }
q.steps = { { a = "post", id = 4306, qty = 20, src = "plan", plan = true },
            { a = "buy", id = 2318, qty = 8, max = 10000, src = "plan", plan = true, use = "keep" } }   -- reserves 80000
M.listings[4306] = { { 1500, 30 }, { 2100, 40 } }   -- buyout would cost 45000 > 100000 - 80000
M.listings[2318] = { { 9000, 10 } }
ns.TradePrepare(); M.Run(5)
check("every buy runs before any post: the plan buy is first", ns.trade.text:find("BUY 8 x Light Leather"), ns.trade.text)
q.steps = { { a = "buy", id = 4306, qty = 30, max = 1500, src = "snipe", use = "resell" },
            { a = "buy", id = 2318, qty = 8, max = 10000, src = "plan", plan = true, use = "keep" } }
local savedBudget = ns.budget; ns.budget = 1000000; ns.spent = 0
M.money = 100000
ns.TradePrepare(); M.Run(5)
check("the plan's buy comes before the deal", ns.trade.text:find("BUY 8 x Light Leather"), ns.trade.text)
check("a deal cannot spend gold the plan needs either", ns.BudgetLeft() == 20000, ns.BudgetLeft())
ns.budget = savedBudget; M.money = 1000000 - 98100 - 65000
q.steps = {}; M.bags[0][2] = nil; q.planBudget = 0

io.write("deals from the market scan\n")
M.spells[13262] = true   -- can disenchant
GreedyGoblinDB.market = { latest = { time = M.now, items = {
    [2589] = { ladder = "5:60,20:100", q = 160, n = 10, med = 12 },          -- 5c < vendor 13c: 60 x 8c = 4s80c profit, 2 presses
    [9999] = { ladder = "9000:1,25000:3", q = 4, n = 4, med = 25000 },         -- DE 15000*0.95 - 9000 = 5250 profit
    [4306] = { ladder = "900:30,2100:200", q = 230, n = 20, med = 2100 },      -- snipe: 900 <= 70% of 2000, profit 1000/u * 30
} } }
ns.FindDeals()
local srcs = {}
for _, s in ipairs(q.steps) do srcs[s.src] = s end
check("vendor deal: 60 Linen at max 5c", srcs.vendor and srcs.vendor.id == 2589 and srcs.vendor.qty == 60 and srcs.vendor.max == 5)
check("disenchant deal: 1 Green Sword at max 90s", srcs.de and srcs.de.id == 9999 and srcs.de.qty == 1 and srcs.de.max == 9000)
check("snipe deal: 30 Silk at max 9s, to resell", srcs.snipe and srcs.snipe.id == 4306 and srcs.snipe.qty == 30 and srcs.snipe.use == "resell")
check("deals sorted by profit per gold (vendor 160% first, then snipe, then DE)",
    q.steps[1].src == "vendor" and q.steps[2].src == "snipe" and q.steps[3].src == "de", q.steps[1].src)
local function Found(src) for _, d in ipairs(ns.found) do if d.src == src then return d end end end
local rate = tsm.DBRegionSoldPerDay
local savedRate = rate[4306]
rate[4306] = 60; ns.FindDeals(true)
check("sells in: 30 at 60 a day is half a day", math.abs(Found("snipe").sells - 0.5) < 0.01 and ns.SellText(0.5) == "12 hours", Found("snipe").sells)
check("sells in: a merchant buys at once", Found("vendor").sells == 0 and ns.SellText(0) == "at once")
M.items[9998], M.items[20725] = { name = "War Helm", sell = 500, classID = 4, quality = 4, ilvl = 63 }, { name = "Nexus Crystal", commodity = true, quality = 4 }
tsm.DBMarket[20725], tsm.Destroy[9998], rate[20725], tsm.DBRegionSaleRate[20725] = 9000, 14994, 5, 0.5
local di = GreedyGoblinDB.market.latest.items
di[9998] = { ladder = "9000:26", q = 26, n = 26, med = 9000 }
local function Helm() ns.FindDeals(true); for _, d in ipairs(ns.found) do if d.id == 9998 then return d end end end
local d = Helm()
check("disenchant: 26 at 1.67 crystals each, on average 43", d and d.mats == 43 and d.mat == "Nexus Crystal", d and d.mats)
check("disenchant: the crystals' sales count, not the gear's", d and math.abs(d.sells - 43.3 / 5) < 0.05 and d.why:find("sells in about 8.7 days"), d and d.sells)
di[20725] = { ladder = "8000:10,9500:3", q = 13, n = 2, med = 8000 }; d = Helm()
check("disenchant: 10 cheaper crystals sell before yours", math.abs(d.sells - 53.3 / 5) < 0.05, d.sells)
di[20725], di[9998], rate[4306] = nil, nil, savedRate
ns.FindDeals(true)
local sb, ss = ns.budget, ns.spent
ns.budget, ns.spent = 30000, 0     -- room for the vendor (2s) and snipe (2g70s) deals, not the 90s DE buy as well
ns.FindDeals(true)
local got = {}
for _, s in ipairs(q.steps) do got[#got + 1] = s.src end
check("budget filled by best return: vendor + snipe, DE left out", table.concat(got, ",") == "vendor,snipe", table.concat(got, ","))
ns.budget, ns.spent = sb, ss
ns.FindDeals(true)
M.spells[13262] = false
ns.FindDeals(true)
local hasDE = false
for _, s in ipairs(q.steps) do if s.src == "de" then hasDE = true end end
check("no Disenchant spell: no disenchant deals", not hasDE)
GreedyGoblinDB.market.latest.items[10940] = { ladder = "1000:50", q = 50, n = 5, med = 3000 }   -- 33% of market, but rarely sells
GreedyGoblinDB.market.latest.items[4306] = { ladder = "900:150,2100:200", q = 350, n = 20, med = 2100 }
ns.FindDeals(true)
local dust, silk
for _, s in ipairs(q.steps) do if s.id == 10940 then dust = s end; if s.id == 4306 then silk = s end end
check("a slow seller (3% sale rate) is not sniped", not dust)
check("more than a day of sales below market (150, 100 a day): not a snipe", not silk, silk and silk.qty)
local function Silk(ladder, qty)
    GreedyGoblinDB.market.latest.items[4306] = { ladder = ladder, q = qty, n = 20, med = 2100 }
    ns.FindDeals(true)
    for _, s in ipairs(q.steps) do if s.id == 4306 and s.src == "snipe" then return s end end
end
check("cheap ones under a wall still below market: not a snipe", not Silk("900:30,1900:90,2100:5", 125))
check("the 8 cheapest prices are all below market: the rest counts too", not Silk("900:30,1900:10", 300))
check("few left below market: sniped", (Silk("900:30,1900:60,2100:5", 95) or {}).qty == 30)
tsm.DBHistorical = { [4306] = 1000 }
check("market 20s but buyers pay 10s: 9s is not a snipe", not Silk("900:30,2100:200", 230))
check("... 5s is, with the profit at the price really paid", math.abs(((Silk("500:30,2100:200", 230) or {}).profit or 0) - 30 * 450) < 1)
tsm.DBHistorical = nil
tsm.DBRegionSaleAvg = { [4306] = 100 }
check("the region's price never counts, only the realm's", math.abs(((Silk("900:30,2100:200", 230) or {}).profit or 0) - 30 * 1000) < 1)
tsm.DBRegionSaleAvg, tsm.DBHistorical = nil, { [4306] = 1500 }
check("market a third over its realm history: still the market", math.abs(((Silk("900:30,2100:200", 230) or {}).profit or 0) - 30 * 1000) < 1)
tsm.DBHistorical = nil
check("sales data saved for the plan", ns.SalesOf(4306) == 0.5 and select(2, ns.SalesOf(4306)) == 100)

io.write("deals must be worth their clicks; an old plan is checked against a new scan\n")
M.items[7010] = { name = "Cheap Writ", sell = 1 }
tsm.DBMarket[7010], tsm.DBRegionSaleRate[7010], tsm.DBRegionSoldPerDay[7010] = 600, 0.5, 20
local scan, oldItems = GreedyGoblinDB.market.latest, GreedyGoblinDB.market.latest.items
local function Writ(ladder)
    q.steps = {}; scan.items = { [7010] = { ladder = ladder, q = 9, n = 9, med = 600 } }
    ns.FindDeals(true); return q.steps[1]
end
check("one by one: 1s70c each for two presses is not worth it", not Writ("400:9"))
local w = Writ("50:5,175:2,180:2")
check("one by one: only the ones that earn 2s a press", w and w.qty == 5 and w.max == 50, w and w.qty)
check("presses: 5 for the writs, 2 for a stack of 441, 1 to post it", ns.Presses(w) == 5 and ns.Presses({ a = "buy", id = 2318, qty = 441 }) == 2
    and ns.Presses({ a = "post", id = 2318, qty = 441 }) == 1)
scan.items = { [2589] = { ladder = "5:40,20:100", q = 140, n = 10, med = 12 } }; q.steps = {}; ns.FindDeals(true)
check("a stack for 3s20c in two presses: left out", #q.steps == 0, #q.steps)
local function Plan(id, qty, max, use) return { a = "buy", id = id, qty = qty, max = max, use = use, value = 2000, src = "plan", plan = true } end
local made, T0 = q.planMade, ns.trade.phase
scan.items = { [4306] = { ladder = "900:30,2100:200", q = 230, n = 20, med = 2100 }, [2318] = { ladder = "9470:10,12000:5", q = 15, n = 3, med = 9470 },
    [7010] = { ladder = "50:30,700:5", q = 35, n = 35, med = 50 } }
local function Steps() return { Plan(4306, 80, 900, "resell"), Plan(2318, 10, 9470, "resell"), Plan(9999, 1, 9000, "resell"), Plan(7010, 5, 50, "resell"), Plan(10940, 5, 100, "keep") } end
q.steps, q.planMade = Steps(), scan.time - 60
ns.trade.phase = "idle"; ns.FindDeals(true)
check("old plan: what pays shrinks to what is listed, no deal for it twice; the rest goes, buys to keep stay",
    #q.steps == 2 and q.steps[1].id == 4306 and q.steps[1].qty == 30 and q.steps[1].src == "plan" and q.steps[2].id == 10940, #q.steps)
check("old plan: the chat says why", M.Printed("none listed at or below") and M.Printed("no longer pays") and M.Printed("too many are listed below market"))
q.steps, q.planMade = Steps(), scan.time + 60
ns.FindDeals(true)
check("a plan newer than the scan is left alone", #q.steps >= 5 and q.steps[1].qty == 80, #q.steps)
scan.items, q.planMade, q.steps = oldItems, made, {}
M.Run(10)

io.write("what is held counts against the day of sales\n")
scan.items, q.planMade = { [7010] = { ladder = "50:30,700:5", q = 35, n = 35, med = 50 } }, scan.time + 60
tsm.DBRegionSoldPerDay[7010] = 40
local function Again() q.steps = {}; ns.FindDeals(true); return q.steps[1] and q.steps[1].qty or 0 end
M.owned = {}; M.Fire("OWNED_AUCTIONS_UPDATED")
check("nothing held: all 30", Again() == 30, Again())
M.owned = { { 811, 7010, 1, 700 }, { 812, 7010, 14, 700 } }; M.Fire("OWNED_AUCTIONS_UPDATED")
check("15 listed: 25 more, and saved for the plan", Again() == 25 and ns.Char().auctions.items[7010] == 15, Again())
q.resell[7010] = 20; M.bags[4][1] = { 7010, 12 }
check("20 bought, 12 of them in the bags: not counted twice", Again() == 5, Again())
q.resell[7010] = 25
check("a full day held: none", Again() == 0, Again())
q.steps = { Plan(7010, 5, 50, "resell") }; q.planMade = scan.time - 60
ns.FindDeals(true)
check("an older plan's buy of it goes too", #q.steps == 0 and M.Printed("you already have 40 to sell"), #q.steps)
q.resell[7010], M.bags[4][1], M.owned = nil, nil, {}; M.Fire("OWNED_AUCTIONS_UPDATED")
scan.items, q.planMade, q.steps = oldItems, made, {}
M.owned = { { 813, 4306, 80, 2000 } }; M.Fire("OWNED_AUCTIONS_UPDATED"); M.owned = {}
M.bags[0][2] = { 4306, 20 }; M.listings[4306] = { { 900, 30 }, { 2100, 40 } }
q.steps = { { a = "post", id = 4306, qty = 20, src = "resell" } }
ns.TradePrepare(); M.Run(5)
check("a buyout counts what is listed: 30 + 80 is over 100 a day", #q.steps == 1 and ns.trade.text:find("30 with your 80 listed") ~= nil, ns.trade.text)
M.Fire("OWNED_AUCTIONS_UPDATED"); q.steps = {}

io.write("a dropped search is sent again soon\n")
M.bags[0][2] = { 4306, 20 }; M.listings[4306] = { { 2100, 40 } }
q.steps = { { a = "post", id = 4306, qty = 20, src = "resell" } }
local realSearch, dropped = M.Search, 0
M.Search = function(key) if dropped < 1 then dropped = dropped + 1; M.Fire("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED") else realSearch(key) end end
ns.TradePrepare(); M.Run(5)
check("dropped once: ready within 5 s, not 12", dropped == 1 and ns.trade.phase == "ready", ns.trade.text)
M.Search = function() dropped = dropped + 1; M.Fire("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED") end
local d0 = dropped
ns.TradePrepare(); M.Run(60)
check("dropped again and again: it slows down to one try in 10 s", dropped - d0 >= 5 and dropped - d0 <= 9, dropped - d0)
M.Search = realSearch; M.Run(15)
check("... and goes on when the AH answers", ns.trade.phase == "ready", ns.trade.text)
q.steps = {}; M.bags[0][2] = nil

io.write("gear buyout (one press, confirmed by the money leaving)\n")
q.steps = { { a = "buy", id = 9999, qty = 1, max = 9000, src = "de", use = "de" } }
M.listings[9999] = { { 8000, 2, 70 }, { 8800, 1, 71 }, { 8500, 1, 72, own = true } }
ns.TradePrepare(); M.Run(5)
check("cheapest auction offered, one of a row of two", ns.trade.text:find("BUY Green Sword") and ns.trade.text:find("8000"), ns.trade.text)
ns.TradeNext()
check("PlaceBid on that auction for the price of one", M.Last()[1] == "PlaceBid" and M.Last()[2] == 70 and M.Last()[3] == 8000)
M.SetMoney(M.money - 8000); M.Run(1)
check("bought for disenchanting", q.de[9999] == 1 and #q.steps == 0)

io.write("budget\n")
ns.spent = ns.budget - 100
q.steps = { { a = "buy", id = 2318, qty = 5, max = 6000, src = "plan", use = "keep" } }
M.listings[2318] = { { 5000, 10 } }
ns.TradePrepare(); M.Run(5)
check("over budget: no action offered", ns.trade.phase == "idle" and ns.trade.text:find("Over budget"), ns.trade.text)
ns.spent = 0

io.write("checking my auctions\n")
M.owned = { { 801, 4306, 20, 3000 } }   -- 30s each, market is 20s
M.listings[4306] = { { 2500, 10 }, { 3000, 20, own = true } }
q.steps = {}
ns.CheckUndercuts(); M.Run(10)
check("own auction above market: cancel queued", q.steps[1] and q.steps[1].a == "cancel" and q.steps[1].auction == 801, q.steps[1] and q.steps[1].a)
M.Run(3)
check("cancel ready", ns.trade.phase == "ready" and ns.trade.text:find("CANCEL"), ns.trade.text)
M.Fire("OWNED_AUCTIONS_UPDATED")
local listedBefore = ns.Char().auctions.items[4306]
ns.TradeNext()
check("CancelAuction 801", M.Last()[1] == "CancelAuction" and M.Last()[2] == 801)
M.owned = {}
M.Fire("AUCTION_CANCELED", 801); M.Run(0.5)
check("cancelled: no longer counted as listed", listedBefore == 20 and not ns.Char().auctions.items[4306], listedBefore)
check("cancelled: repost at market queued", q.steps[1] and q.steps[1].a == "post" and q.steps[1].qty == 20 and q.steps[1].price == 2000, q.steps[1] and q.steps[1].price)
q.steps = {}
M.owned = { { 804, 4306, 20, 3000 } }; tsm.SmartAvgBuy = { [4306] = 2850 }; M.listings[4306] = { { 2500, 10 } }
ns.CheckUndercuts(); M.Run(10)
check("own auction at what was paid plus the cut: not cancelled, though above market", #q.steps == 0, #q.steps)
tsm.SmartAvgBuy = nil; q.steps = {}
M.owned = { { 802, 4306, 20, 2000 } }   -- at market
M.listings[4306] = { { 1800, 5 }, { 2000, 20, own = true } }
ns.CheckUndercuts(); M.Run(10)
check("own auction at market, 5 cheaper: buy them out, no cancel", #q.steps == 1 and q.steps[1].a == "buy" and q.steps[1].qty == 5 and q.steps[1].max == 1800, q.steps[1] and q.steps[1].a)
q.steps = {}; M.owned = {}

io.write("vendor flips at a merchant\n")
M.Fire("AUCTION_HOUSE_CLOSED")
q.vendor = { [2589] = 40 }
M.items[4865] = { name = "Ruined Pelt", sell = 5, quality = 0 }
M.bags[1][1] = { 2589, 20 }; M.bags[1][2] = { 2589, 20 }; M.bags[1][3] = { 2589, 50 }; M.bags[1][4] = { 4865, 3 }
M.used = {}
M.Fire("MERCHANT_SHOW")
ns.SellToVendor()
check("sells the two 20-stacks bought and the grey junk, not the player's own 50", #M.used == 3 and q.vendor[2589] == nil, #M.used)
do
    local cloth = ns.GetItemInfo and select(11, ns.GetItemInfo(2589))
    M.Run(6)
    check("no refusal: nothing learned, though the slots look the same", not ns.NoVendor(2589) and not ns.NoVendor(4865) and cloth == 13)
    M.items[7030] = { name = "Odd Powder", sell = 125, commodity = true }
    local b2, b3 = M.bags[2][2], M.bags[2][3]
    M.bags[2][2] = { 7030, 20 }; q.cost[7030] = { qty = 20, paid = 2400 }; q.vendor[7030] = 20
    C_Container.UseContainerItem(2, 2)   -- right-clicked by the player
    M.Fire("UI_ERROR_MESSAGE", 1, "The merchant doesn't want that item."); M.Run(5)
    check("refused by the merchant: learned, its merchant price counts as 0", ns.NoVendor(7030) and select(11, ns.GetItemInfo(7030)) == 0)
    check("... and what was bought goes to the auction house instead", not q.vendor[7030] and q.resell[7030] == 20, q.resell[7030])
    local found = ns.found
    ns.found = { { a = "buy", src = "vendor", id = 7030, qty = 1, max = 1, cost = 1, profit = 1 } }
    check("... and its merchant deals are gone", #ns.FoundDeals() == 0, #ns.FoundDeals())
    ns.found = found
    check("Blinding Powder is known from the start", ns.NoVendor(5530) and GreedyGoblinDB.noVendor[5530])
    M.bags[2][2], q.cost[7030], q.resell[7030] = b2, nil, nil
end
do
    M.items[7040] = { name = "White Flower", sell = 2, commodity = true }
    tsm.DBMarket[7040] = 100
    M.bags[5], M.bags[6] = { { 7040, 20 }, { 7040, 20 } }, { { 7040, 7 } }
    local e
    for _, x in ipairs(ns.BagPlan()) do if x.id == 7040 then e = x end end
    check("the reagent bag counts: 40 flowers to post", e and e.qty == 40 and e.act == "post", e and e.qty)
    M.Fire("BANKFRAME_OPENED"); M.Run(2)
    check("the bank is read by its tabs, without the reagent bag", ns.Char().bank and ns.Char().bank[7040] == 7, ns.Char().bank and ns.Char().bank[7040])
    M.Fire("AUCTION_HOUSE_SHOW"); M.Run(1)
    local steps = q.steps
    M.listings[7040] = { { 100, 500 } }
    q.steps = { { a = "post", id = 7040, qty = 40, src = "bags" } }
    ns.TradePrepare(); M.Run(5); ns.TradeNext()
    check("posted from the reagent bag", M.Last()[1] == "PostCommodity" and M.Last()[2] == 5 and M.Last()[5] == 40, table.concat({ tostring(M.Last()[1]), tostring(M.Last()[2]), tostring(M.Last()[5]) }, " "))
    M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 950); M.bags[5], M.bags[6], M.listings[7040] = nil, nil, nil; M.Run(3)
    q.steps = steps
    M.Fire("AUCTION_HOUSE_CLOSED")
end
M.bags[1][4] = nil
M.SetMoney(M.money + 520)
last = GreedyGoblinDB.gold.log[#GreedyGoblinDB.gold.log]
check("ledger: vendor income recorded", last.d == 520 and last.ctx == "vendor")
M.Fire("MERCHANT_CLOSED")
local inc, out = ns.GoldToday()
check("today's totals", inc == 520 and out == 98100 + 65000 + 8000, inc .. "/" .. out)

io.write("mailbox: collect all\n")
local m0 = M.money
M.inbox = { { 12500, 0, 0 }, { 0, 0, 2 }, { 0, 5000, 1 }, { 300, 0, 0 } }   -- sale gold, items, a COD mail, gold
M.Fire("MAIL_SHOW")
ns.CollectMail(); M.Run(10)
check("collects every mail but the cash-on-delivery one", #M.looted == 3 and #M.inbox == 1 and M.inbox[1][2] == 5000, #M.looted)
check("the gold arrived", M.money - m0 == 12800, M.money - m0)
check("reports what it did", M.Printed("mail collected") and M.Printed("cash%-on%-delivery"))
M.inbox, M.looted = { { 100, 0, 0 }, { 100, 0, 0 } }, {}
ns.CollectMail(); ns.CollectMail(); M.Run(10)
check("pressing again stops it", #M.looted == 1, #M.looted)
M.Fire("MAIL_CLOSED"); M.inbox = {}

io.write("no protected call happens outside a press\n")
local before = #M.calls
q.steps = { { a = "buy", id = 2318, qty = 5, max = 6000, src = "plan", use = "keep" } }
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(30)
check("AH open, step ready, 30 s pass: still no call", #M.calls == before and ns.trade.phase == "ready")

-- optional: write the saved data like the game does, for the PowerShell tests (gold.ps1)
io.write("gear endings\n")
local function Link(id, name, key) return "|Hitem:" .. id .. "::::::::25:1488::1:1:" .. key .. ":1:28:5237:::::|h[" .. name .. "]|h" end
M.items[7001] = { name = "Ring Gloves", sell = 300, classID = 4, sub = 3, quality = 2 }    -- mail
M.items[7002] = { name = "Soft Pants", sell = 300, classID = 4, sub = 2, quality = 2 }     -- leather
tsm.DBMarket[7001], tsm.DBMarket[7002] = 4000, 2000                                        -- blended values
tsm.DBRegionSaleRate[7001], tsm.DBRegionSaleRate[7002] = 0.5, 0.5
tsm.DBRegionSoldPerDay[7001], tsm.DBRegionSoldPerDay[7002] = 6, 6
local BEAR, WHALE, TIGER = "12001", "12002", "12003"
local bear, whale, tiger = Link(7001, "Ring Gloves of the Bear", BEAR), Link(7001, "Ring Gloves of the Whale", WHALE), Link(7002, "Soft Pants of the Tiger", TIGER)
check("ending read from a real link", ns.EndingOf("|Hitem:14179::::::::25:1485::1:1:12727:1:28:5237:::::|h[Watcher's Cape of the Tiger]|h") == "12727")
check("no ending: none", ns.EndingOf("|Hitem:13079::::::::35:1488:::::::::|h[Shield of Thorsen]|h") == nil)
check("ending named", ns.EndingOf(bear) == BEAR and ns.FullName(7001, BEAR) == "Ring Gloves of the Bear", ns.FullName(7001, BEAR))
local function R(price, id, link, late) table.insert(M.replicate, { "", 1, price, "", id, link, late = late }) end
for _, p in ipairs({ 350, 9000, 9800, 9900, 12000 }) do R(p, 7001, bear, p == 9900) end
for _, p in ipairs({ 320, 900, 900, 950 }) do R(p, 7001, whale) end
for _, p in ipairs({ 310, 4000, 4100, 4200 }) do R(p, 7002, tiger) end     -- Tiger is not for leather
ns.TradeClear(); M.Run(5); M.Fire("AUCTION_HOUSE_SHOW"); M.Run(2)
M.now = M.now + 3600
ns.RequestMarketScan(); M.Run(20)
local scan = GreedyGoblinDB.market.latest
check("scan: an ending read for every gear listing, late ones too", scan.ends and scan.ends.gear == 13 and scan.ends.read == 13, scan.ends and scan.ends.read)
check("scan: prices kept per ending", scan.items[7001].v and scan.items[7001].v[BEAR] == "350:1,9000:1,9800:1,9900:1,12000:1", scan.items[7001].v and scan.items[7001].v[BEAR])
check("value: Bear 90s, Whale 9s, not the 25s blend", ns.EndingValue(7001, BEAR) == 9000 and ns.EndingValue(7001, WHALE) == 900)
local found = {}
for _, s in ipairs(q.steps) do if s.id == 7001 or s.id == 7002 then found[#found + 1] = s end end
check("deal: only the cheap Bear gloves", #found == 1 and found[1].var == BEAR and found[1].src == "ending" and found[1].max == 350 and found[1].qty == 1, #found)

local function Only(step) for i = #q.steps, 1, -1 do q.steps[i] = nil end; q.steps[1] = step; ns.trade.phase = "idle"; ns.TradePrepare(); M.Run(10) end
M.listings[7001] = { { 310, 1, 701, link = whale }, { 350, 1, 702, link = bear }, { 9000, 1, 703, link = bear }, { 9800, 1, 704, link = bear },
    { 900, 1, 705, link = whale }, { 900, 1, 706, link = whale }, { 950, 1, 707, link = whale } }
Only(found[1]); ns.TradeNext()
check("buy: the Bear auction, not the cheaper Whale", M.Last()[1] == "PlaceBid" and M.Last()[2] == 702 and M.Last()[3] == 350, M.Last()[2])
M.SetMoney(M.money - 350); M.Run(5)
local post
for _, s in ipairs(q.steps) do if s.a == "post" and s.id == 7001 then post = s end end
check("bought: the post step keeps the ending", post and post.var == BEAR)
M.listings[7001] = { { 310, 1, 701, link = whale }, { 9000, 1, 703, link = bear }, { 9800, 1, 704, link = bear }, { 9900, 1, 708, link = bear } }
local before = #M.calls
Only({ a = "buy", id = 7001, qty = 1, max = 400, use = "resell", value = 2500, src = "plan", plan = true })
check("a resale buy without an ending is refused", #q.steps == 0 and #M.calls == before and M.Printed("depends on the ending"))

M.bags[3][1], M.bags[3][2] = { 7001, 1, false, whale }, { 7001, 1, false, bear }
M.listings[7001] = { { 900, 1, 705, link = whale }, { 900, 1, 706, link = whale }, { 950, 1, 707, link = whale },
    { 9000, 1, 703, link = bear }, { 9800, 1, 704, link = bear }, { 9900, 1, 708, link = bear } }
Only({ a = "post", id = 7001, qty = 2, price = 2500, src = "plan", plan = true })
check("post: one step per ending", #q.steps == 2 and q.steps[1].var == BEAR and q.steps[2].var == WHALE, #q.steps)
ns.TradeNext()
local c = M.Last()
check("gear: 24 h when the deposit is small", c[4] == 3, c[4])
check("post: the Bear gloves at 90s from their own slot", c[1] == "PostItem" and c[2] == 3 and c[3] == 2 and c[6] == 9000, c[6])
M.bags[3][2] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED"); M.Run(10); ns.TradeNext()
c = M.Last()
check("gear: 8 h when 24 h costs over 5% of the price", c[4] == 2, c[4])
check("post: the Whale gloves at 9s", c[1] == "PostItem" and c[3] == 1 and c[6] == 900, c[6])
M.bags[3][1] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED"); M.Run(5)

M.bags[3][1] = { 7002, 1, false, Link(7002, "Soft Pants of the Owl", "12009") }
M.listings[7002] = { { 310, 1, 720, link = tiger } }
before = #M.calls
Only({ a = "post", id = 7002, qty = 1, price = 2000, src = "plan", plan = true })
check("post: an ending nobody lists is kept, not sold at the blend", #q.steps == 0 and #M.calls == before and M.Printed("too few listings with this ending"))
M.bags[3][1] = nil
M.owned = { { 903, 7001, 5, 9000, bear } }
ns.FindDeals(true)
local again = false
for _, s in ipairs(q.steps) do if s.src == "ending" then again = true end end
check("five of one ending held: no more bought", not again)
M.owned = {}
-- as on 2026-12-18: 3 identical auctions in one row, our own apart
M.items[7003] = { name = "Some Writ", sell = 1, classID = 0, quality = 3 }
ns.spent = 0
M.listings[7003] = { { 49, 3, 731 }, { 1049, 1, 732 } }
Only({ a = "buy", id = 7003, qty = 2, max = 49, use = "resell", value = 844, src = "snipe" })
ns.TradeNext()
check("grouped identical auctions: buys one at the price of one", M.Last()[1] == "PlaceBid" and M.Last()[2] == 731 and M.Last()[3] == 49, tostring(ns.trade.text) .. "|" .. tostring(ns.trade.phase) .. "|" .. tostring(ns.ahOpen))
M.SetMoney(M.money - 49); M.listings[7003] = {}; M.Run(0.9); M.listings[7003] = { { 49, 2, 733 }, { 1049, 1, 732 } }; M.Run(8)
ns.TradeNext()
check("grouped: the second one too, also when the list was empty for a moment", M.Last()[2] == 733, M.Last()[2])
M.SetMoney(M.money - 49); M.Run(5); M.listings[7003] = nil
M.listings[7001] = { { 350, 1, 741, link = bear }, { 9000, 3, 742, link = bear } }
Only({ a = "buy", id = 7001, var = BEAR, qty = 1, max = 350, use = "resell", value = 9000, src = "ending" })
ns.TradeNext()
check("gear: every ending is searched, three grouped ones count as three", M.Last()[2] == 741, M.Last()[2])
ns.TradeClear(); M.Run(5)
-- as on 2026-12-18: others ask 4.4 times the average sale price
tsm.DBMarket[7001] = 2000
M.bags[3][1] = { 7001, 1, false, bear }
M.listings[7001] = { { 9000, 3, 751, link = bear } }
Only({ a = "post", id = 7001, var = BEAR, qty = 1, price = 9000, src = "resell" })
check("limit: the window says why it is below the others", (ns.trade.text or ""):find("others ask") ~= nil, ns.trade.text)
ns.TradeNext()
check("limit: posted at 2.5 times the average sale, not at 90s", M.Last()[1] == "PostItem" and M.Last()[6] == 5000, M.Last()[6])
M.bags[3][1] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED"); M.Run(5); ns.TradeClear(); M.Run(5)
M.listings[7001], M.listings[7002] = nil, nil
ns.TradeClear(); M.Run(5)

io.write("auction house window\n")
M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(1)
local ah, ca = CreateFrame("Frame", "AuctionHouseFrame"), nil
local function Open() M.Fire("AUCTION_HOUSE_SHOW"); M.Run(1); ca = _G.GreedyGoblinAHFrame end
local function Close() M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(1) end
ah:SetScale(0.9)
ca = _G.GreedyGoblinAHFrame
Open()
check("opens first, the game's window is out of sight", ca and ca:IsShown() and ah:GetScale() < 0.01)
ca.wow:Click()
check("WoW UI: the game's window is back at its own scale", not ca:IsShown() and ah:GetScale() == 0.9 and ns.ahOpen)
SlashCmdList.GREEDYGOBLIN("ah")
check("/goblin ah: back to ours", ca:IsShown() and ah:GetScale() < 0.01)
ah:SetScale(0.8); ca._scripts.OnUpdate(ca, 1)
check("the game rescales its window: put away again", ah:GetScale() < 0.01)
Close()
check("AH closed: ours hidden, the new scale restored", not ca:IsShown() and ah:GetScale() == 0.8)
Open(); ca.close:Click()
check("X ends the visit and restores the game's window", not ca:IsShown() and not ns.ahOpen and ah:GetScale() == 0.8)

M.owned = { { 901, 2318, 10, 10000 }, { 902, 4306, 5, 2500 } }
Open()
ca.tabs.auctions:Click()
local rows, before = ca.pages.auctions.list.rows, #M.calls
check("my auctions: both listed", rows[1].entry and rows[1].entry.auction == 901 and rows[2].entry.auction == 902)
M.Run(2)
ns.trade.phase = "idle"
rows[2]:Click()
check("cancel: picking a line does nothing yet", #M.calls == before)
ca.pages.auctions.cancel:Click()
check("cancel: the press cancels that auction", #M.calls == before + 1 and M.Last()[1] == "CancelAuction" and M.Last()[2] == 902)
table.insert(q.steps, { a = "buy", id = 2589, qty = 1, max = 5, src = "vendor", use = "vendor" })   -- something to show in the window
ca.tabs.queue:Click()
check("queue page: the first step is listed", #ns.TradeQueue().steps > 0 and (ca.pages.queue.list.rows[1].entry or nil) == ns.TradeQueue().steps[1])
Close()

-- TSM opens its window: the game's one is already away
ah:SetScale(0.001); Open()
check("over TSM: ours on top", ca:IsShown())
Close()
check("over TSM: the game's window is left to TSM", ah:GetScale() == 0.001)
ah:SetScale(1)
local clickedAt
local tab = CreateFrame("Button"); tab:SetScript("OnClick", function() clickedAt = ah:GetScale() end)
LibStub = function(name) return name == "LibAHTab-1-0" and { DoesIDExist = function(_, id) return id == "TSM_AH_TAB" end, GetButton = function() return tab end } or nil end
Open(); ca.tsm:Click()
check("TSM button: the scale is restored before TSM opens", clickedAt == 1 and not ca:IsShown())
Close(); LibStub = nil

M.combat = true; Open()
check("in combat: the game's window stays", not ca:IsShown() and ah:GetScale() == 1)
M.combat = false; Close()
Open(); M.combat = true; Close()
check("AH closed in combat: the game's window is back at once", ah:GetScale() == 1)
M.combat = false; M.Fire("PLAYER_REGEN_ENABLED")
check("... and ours is hidden after the fight", not ca:IsShown())
GreedyGoblinDB.settings.openFirst = false; Open()
check("openFirst off: the game's window stays", not ca:IsShown() and ah:GetScale() == 1)
GreedyGoblinDB.settings.openFirst = true; Close()
local real = ns.TradeCurrent
ns.TradeCurrent = function() error("boom") end; Open()
check("an error in ours: the game's window stays", not ca:IsShown() and ah:GetScale() == 1 and M.Printed("boom"))
ns.TradeCurrent = real; Close()
M.owned = {}

do
io.write("as on 2026-12-26: gold gone before posting, bags full of writs\n")
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(5)
local scan = GreedyGoblinDB.market.latest
local items, bags, money, budget, spent, sales = scan.items, M.bags, M.money, ns.budget, ns.spent, GreedyGoblinDB.mySales
M.bags = { [0] = {}, {}, {}, {}, {} }; M.owned = {}; M.Fire("OWNED_AUCTIONS_UPDATED")
q.resell, q.cost, q.vendor, q.de, q.gap = {}, {}, {}, {}, {}
GreedyGoblinDB.mySales = {}
M.items[8831] = { name = "Purple Lotus", sell = 300, commodity = true }
M.items[8832] = { name = "Small Herb", sell = 1, commodity = true }
M.items[18361] = { name = "The Greatest Race of Hunters", sell = 0 }
M.items[7050] = { name = "Silk Sash", sell = 8137, classID = 4, quality = 2 }
for id, v in pairs({ [8831] = 414, [8832] = 100, [18361] = 20000, [7050] = 124261 }) do tsm.DBMarket[id] = v end
for id, v in pairs({ [8831] = 0.7, [8832] = 0.7, [18361] = 0.3, [7050] = 0.035 }) do tsm.DBRegionSaleRate[id] = v end
for id, v in pairs({ [8831] = 1430, [8832] = 1000, [18361] = 7, [7050] = 0.05 }) do tsm.DBRegionSoldPerDay[id] = v end
local function Go(...) q.steps = { ... }; ns.trade.phase = "idle"; ns.TradePrepare(); M.Run(8); return ns.trade.text end
local function Deal(id, qty, max, src) return { a = "buy", id = id, qty = qty, max = max, value = ns.ValueOf(id), src = src or "snipe", use = src == "vendor" and "vendor" or "resell" } end
M.money, ns.budget, ns.spent = 100000, 90000, 0
scan.items = { [4306] = { ladder = "900:30,2100:200", q = 230, n = 20, med = 2100 } }
M.listings[4306] = { { 900, 30 }, { 2100, 200 } }; M.listings[8831] = { { 414, 500 } }; M.listings[8832] = { { 100, 500 } }
M.bags[0][1], M.bags[0][2] = { 8831, 180 }, { 8832, 20 }
local lotus, herb = { a = "post", id = 8831, qty = 180, src = "bags" }, { a = "post", id = 8832, qty = 20, src = "bags" }
check("posts what is in the bags before it buys a deal", Go(Deal(4306, 30, 900), lotus, herb):find("POST 180 x Purple Lotus"), ns.trade.text)
check("the fee of 180 lotus: 1g8s, like the game", ns.PostFee(8831, 414, 180) == 10800, ns.PostFee(8831, 414, 180))
M.money = 30000; q.steps = { lotus, herb }
check("what waits to be posted keeps its fees back", ns.BudgetLeft() == 30000 - 10800 - 12, ns.BudgetLeft())

M.money, M.deposit8 = 4691, 10800
local cost8 = M.Deposit
M.Deposit = function(d) return ns.trade.text:find("Small Herb") and 4 or cost8(d) end
check("a fee of 1g8s with 47s left: goes on with the next post", Go(lotus, herb):find("POST 20 x Small Herb") and lotus.needs == 10800, ns.trade.text)
local calls = #M.calls
ns.TradeNext(); M.bags[0][2] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 990); M.Run(5)
check("only the dear one left: says what it needs, nothing is pressed for you", ns.trade.text:find("1 post%(s%) wait for gold: the smallest fee is 10800 and you have 4691") and #M.calls == calls + 1, ns.trade.text)
M.money = 60000; ns.TradePrepare(); M.Run(5)
check("gold again: the waiting post is ready", ns.trade.text:find("POST 180 x Purple Lotus") and not lotus.needs, ns.trade.text)
M.money = 4691; Go(lotus); ns.TradeSkip()
check("Skip drops a waiting post", #q.steps == 0, #q.steps)
M.Deposit, M.deposit8 = cost8, 50
M.money, M.bags[0][1] = 20000, nil
check("a deal dearer than the free gold is skipped, the queue goes on", Go(Deal(4306, 30, 900)) and #q.steps == 0 and M.Printed("posting fees are kept back"), #q.steps)

M.money, ns.budget = 1000000, 900000
local function Find() q.steps = {}; ns.FindDeals(true); return q.steps[1] end
check("a sound deal is still found", (Find() or {}).id == 4306, #q.steps)
tsm.DBHistorical = { [4306] = 17000 }
check("a crashing price (20s, usually 1g70s) is no deal", not Find() and #ns.found == 0, #ns.found)
check("... also when it was queued before", Go(Deal(4306, 30, 900)) and #q.steps == 0 and M.Printed("its price is crashing"), #q.steps)
tsm.DBHistorical = nil
scan.items[4306].q = 701
check("more than a week of sales listed is no deal", not Find() and ns.NoResale(4306):find("far too many"), #q.steps)
scan.items[4306].q = 230

local function Mail(kind, item, ago, id) table.insert(GreedyGoblinDB.mySales, { kind = kind, item = item, id = id, t = time() - ago * 3600 }) end
Mail("expired", "Silk Cloth (20)", 10, 4306); Mail("expired", "Silk Cloth (20)", 9, nil)
check("came back unsold: one round, not bought again", ns.CameBack(4306) == 1 and not Find(), ns.CameBack(4306))
Mail("sold", "Silk Cloth (5)", 2)
check("sold since: a deal again", ns.CameBack(4306) == 0 and Find(), ns.CameBack(4306))
GreedyGoblinDB.mySales = {}; Mail("expired", "Silk Cloth (20)", 24 * 8, 4306)
check("a week later it is forgotten", ns.CameBack(4306) == 0)

for b = 0, 4 do for i = 1, 16 do M.bags[b][i] = { 6948, 1, true } end end
check("full bags: nothing is queued", not Find() and #ns.found == 1, #q.steps)
M.bags[4][16] = nil
check("one free slot: 30 cloth need two", not Find(), #q.steps)
M.bags[4][15] = { 8832, 20 }
q.steps = { { a = "post", id = 8832, qty = 20, src = "bags" } }; ns.FindDeals(true)
check("a post that leaves the bags makes room", #q.steps == 2, #q.steps)
M.bags[4][15], M.bags[4][14] = { 6948, 1, true }, nil; q.vendor[2589] = 20
check("what is bought and still in the mail needs its slot", ns.BagRoom() == 1, ns.BagRoom())
q.vendor = {}
M.bags[4][14] = { 6948, 1, true }
check("no room at the auction house: skipped", Go(Deal(4306, 30, 900)) and #q.steps == 0 and M.Printed("no room in your bags"), #q.steps)
M.bags = { [0] = {}, {}, {}, {}, {} }

scan.items = { [18361] = { ladder = "4500:4,21000:3", q = 7, n = 7, med = 21000 } }
local hunt = Find()
check("unique: only one of four is bought", hunt and hunt.qty == 1 and hunt.cost == 4500, hunt and hunt.qty)
M.bags[0][1] = { 18361, 1 }
check("unique: none when you have one", not Find() and ns.CarryRoom(18361) == 0, #q.steps)
M.bags[0][1] = nil
C_TooltipInfo = { GetItemByID = function(id) return { lines = { { leftText = "x" }, { leftText = id == 7051 and "Unique (3)" or id == 7052 and "Unique" or "Soulbound" } } } end }
check("an item newer than the list: its tooltip is read", ns.CarryMax(7051) == 3 and ns.CarryMax(7052) == 1 and ns.CarryMax(7053) == nil)
C_TooltipInfo = nil

local function Bag(id) for _, e in ipairs(ns.BagPlan()) do if e.id == id then return e end end end
scan.items = {}
M.bags[0][1], M.bags[0][2] = { 8831, 180 }, { 7050, 1 }
check("lotus: posted at first", Bag(8831).act == "post", Bag(8831).act)
for _, h in ipairs({ 60, 30, 6 }) do Mail("expired", "Purple Lotus (308)", h, 8831) end
for _, h in ipairs({ 30, 6 }) do Mail("expired", "Silk Sash", h, 7050) end
check("came back three times, the fees eat the rest: to the merchant", Bag(8831).act == "vendor" and Bag(8831).why:find("came back unsold 3 times"), Bag(8831).why)
for _, h in ipairs({ 100, 80 }) do Mail("expired", "Purple Lotus (308)", h, 8831) end
M.items[8833], M.bags[0][3] = { name = "Peacebloom", sell = 10, commodity = true }, { 8833, 40 }
tsm.DBMarket[8833], tsm.DBRegionSaleRate[8833], tsm.DBRegionSoldPerDay[8833] = 18, 0.6, 4000
for _, h in ipairs({ 100, 80, 60, 40, 20, 6 }) do Mail("expired", "Peacebloom (200)", h, 8833) end
check("herbs that came back six times are still posted", ns.CameBack(8833) == 6 and Bag(8833).act == "post", Bag(8833).why)

io.write("single items that keep coming back\n")
check("two tries: posted again", ns.CameBack(7050) == 2 and Bag(7050).act == "post", Bag(7050).why)
Mail("expired", "Silk Sash", 60, 7050)
check("three tries: to the merchant", Bag(7050).act == "vendor" and Bag(7050).each == 8137 and Bag(7050).why:find("came back unsold 3 times: a merchant pays 8137"), Bag(7050).why)
check("... the bag letter and the tooltip say the same", ns.BestUse(7050) == "V")
tsm.Destroy = { [7050] = 12589 }
check("this character can't disenchant: still the merchant", Bag(7050).act == "vendor")
M.spells[13262] = true
check("disenchanting brings more: that", Bag(7050).act == "de" and Bag(7050).each == 11959 and ns.BestUse(7050) == "DE", Bag(7050).act)
q.steps, q.vendor, q.de = {}, {}, {}
ns.BuildPlan()
check("the plan marks it, no post, and the button has it", q.de[7050] == 1 and not ns.PostQueued(7050) and ns.NextToDisenchant() == 7050, q.de[7050])
ns.BuildPlan(); check("a second plan doesn't count it twice", q.de[7050] == 1 and Bag(7050).act == "de", q.de[7050])
q.de[7050] = 2; ns.BuildPlan(); check("one bought to disenchant stays marked", q.de[7050] == 1 and q.bagDe[7050] == nil and Bag(7050).why == "bought to disenchant", q.de[7050])
q.de, q.bagDe = {}, {}; ns.BuildPlan()
ns.ToggleKeep(7050); check("Keep: hands off", q.de[7050] == nil and Bag(7050).act == "none")
ns.ToggleKeep(7050)
ns.Settings().giveUp = 0; check("setting Never: posted", Bag(7050).act == "post"); ns.Settings().giveUp = 4
check("setting 4 tries: posted", Bag(7050).act == "post"); ns.Settings().giveUp = nil
M.items[7054], M.bags[0][4], tsm.DBMarket[7054] = { name = "Epic Sash", sell = 9000, classID = 4, quality = 4 }, { 7054, 1 }, 124261
for _, h in ipairs({ 60, 30, 6 }) do Mail("expired", "Epic Sash", h, 7054) end
check("epics are left to you", ns.CameBack(7054) == 3 and Bag(7054).act == "post", Bag(7054).act); M.bags[0][4], tsm.DBMarket[7054] = nil, nil
tsm.DBMarket[7050] = 300000; check("next to nothing against its price: posted", Bag(7050).act == "post"); tsm.DBMarket[7050] = 124261
Mail("sold", "Silk Sash", 1); check("one sold: starts from zero", Bag(7050).act == "post"); table.remove(GreedyGoblinDB.mySales)
local function Ended(key, name) return "|Hitem:7050:0:0:0:0:0:" .. key .. ":0|h[Silk Sash " .. name .. "]|h" end
M.bags[0][2] = { 7050, 1, false, Ended(841, "of the Bear") }
check("another ending than the one that came back: gets its own tries", Bag(7050).act == "post", Bag(7050).why)
for _, h in ipairs({ 60, 30, 6 }) do Mail("expired", "Silk Sash of the Bear", h, 7050) end
check("that ending came back three times too", Bag(7050).act == "de", Bag(7050).act .. " " .. Bag(7050).why)
M.bags[0][4] = { 7050, 1, false, Ended(842, "of the Owl") }
M.bags[0][4], q.steps = nil, {}; ns.BuildPlan()
M.bags[0][1], M.bags[0][5] = { 7050, 1, false, Ended(842, "of the Owl") }, nil
local _, slot = ns.NextToDisenchant()
check("one with a new ending drops after the plan: the button leaves it alone", slot and slot[1] == 0 and slot[2] == 2, slot and slot[2])
M.bags[0][4], M.bags[0][1] = M.bags[0][1], nil
check("a new ending next to it: none is disenchanted", Bag(7050).act == "post", Bag(7050).act)
do  -- a real vest: 1g 3s for the blend of all endings, 3g 35s asked for "of the Beast"
    M.items[7060] = { name = "Wild Vest", sell = 8002, classID = 4, quality = 2 }
    local hist, rate, day = tsm.DBHistorical, tsm.DBRegionSaleRate, tsm.DBRegionSoldPerDay
    tsm.DBHistorical, tsm.DBRegionSaleRate, tsm.DBRegionSoldPerDay = { [7060] = 10686 }, { [7060] = 0.318 }, { [7060] = 6.8 }
    tsm.DBMarket[7060] = 10326
    local function Vest(key, name) return "|Hitem:7060:0:0:0:0:0:" .. key .. ":0|h[Wild Vest " .. name .. "]|h" end
    local beast, whale2 = Vest(851, "of the Beast"), Vest(852, "of the Whale")
    local kb, kw = ns.EndingOf(beast), ns.EndingOf(whale2)
    GreedyGoblinDB.endings.seen[7060] = { [kb] = { v = 33500, n = 15, t = time() }, [kw] = { v = 9849, n = 3, t = time() } }
    local use, each = ns.BestUse(7060, kb)
    check("an ending worth over twice the blend: post it", use == "AH" and each > 20000, tostring(use) .. " " .. tostring(each))
    check("a cheap ending of the same vest: the merchant", ns.BestUse(7060, kw) == "V")
    local was = M.bags[0]
    M.bags[0] = { { 7060, 1, false, whale2 }, { 7060, 1, false, beast }, { 7060, 1, false, beast } }
    check("the plan posts the good ones", Bag(7060).act == "post" and Bag(7060).why:find("2 of 3"), Bag(7060).why)
    q.steps = {}; ns.BuildPlan()
    local n, var = 0, nil; for _, x in ipairs(q.steps) do if x.id == 7060 then n, var = n + x.qty, x.var end end
    check("and only those", n == 2 and var == kb, n)
    M.bags[0] = { { 7060, 1, false, whale2 } }
    check("only cheap ones: left to you", Bag(7060).act == "none", Bag(7060).act)
    M.bags[0], q.steps = was, {}
    tsm.DBHistorical, tsm.DBRegionSaleRate, tsm.DBRegionSoldPerDay, tsm.DBMarket[7060] = hist, rate, day, nil
end
M.items[7050].commodity, M.bags[0][2], M.bags[0][4], M.spells[13262], tsm.Destroy = nil, nil, nil, nil, nil
tsm.DBMarket[8833], q.de, q.bagDe, q.vendor, q.bagVendor = nil, {}, nil, {}, nil
for _, id in ipairs({ 8831, 8832, 18361, 7050 }) do tsm.DBMarket[id] = nil; M.listings[id] = nil end
scan.items, M.bags, M.money, ns.budget, ns.spent, GreedyGoblinDB.mySales = items, bags, money, budget, spent, sales
q.steps = {}; M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(2)
end

do
io.write("gap deals: buy the cheap chunk, post at the next price up\n")
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(5)
M.bags[0][2], M.owned, q.resell[4306], q.cost[4306] = nil, {}, nil, nil; M.Fire("OWNED_AUCTIONS_UPDATED")
local gapScan = GreedyGoblinDB.market.latest; local gapItems = gapScan.items
local function Gap(ladder) q.steps = {}; gapScan.items = { [4306] = { ladder = ladder, q = 600, n = 20, med = 2000 } }; ns.FindDeals(true)
    return q.steps[1] and q.steps[1].src == "gap" and q.steps[1] or nil end
local g = Gap("1000:20,1100:20,1600:100,1700:300")
check("gap: both cheap prices, 40 units, to post at 16s", g and g.qty == 40 and g.max == 1100 and g.value == 1600 and g.use == "resell", g and g.qty)
check("gap: profit after the cut", g and math.abs(g.profit - (40 * 1600 * 0.95 - 42000)) < 1, g and g.profit)
check("more than half a day of sales (50) is too many", not Gap("1000:51,1600:100,1700:300"))
check("less than 20% up is no gap", not Gap("1400:30,1600:100,1700:300"))
check("3 units are no wall: the next price counts", (Gap("1000:30,1300:3,1700:300") or {}).value == 1700)
check("never planned above market", (Gap("1000:30,2500:300") or { value = 2000 }).value == 2000)
tsm.DBHistorical = { [4306] = 1000 }
check("usual realm price 10s: no gap to 16s", not Gap("1000:30,1600:100,1700:300"))
tsm.DBHistorical = nil
local sb2, ss2 = ns.budget, ns.spent
ns.budget, ns.spent = 25000, 0
check("a purse of 2g50s buys no part of a 3g chunk", not Gap("1000:30,1600:100,1700:300"))
ns.budget, ns.spent = sb2, ss2
g = Gap("1000:20,1100:20,1600:100,1700:300")
M.listings[4306] = { { 1500, 40 }, { 1600, 100 } }
ns.TradePrepare(); M.Run(5)
check("the gap closed before the buy: not bought", #q.steps == 0 and M.Printed("the gap has closed"), #q.steps)
g = Gap("1000:20,1100:20,1600:100,1700:300")
M.listings[4306] = { { 1000, 10 }, { 1500, 100 }, { 1700, 300 } }
ns.TradePrepare(); M.Run(5)
check("the chunk shrank: measured again live", ns.trade.text:find("BUY 10 x Silk Cloth") and ns.trade.text:find("next price up, 1500"), ns.trade.text)
ns.TradeNext(); M.Fire("COMMODITY_PRICE_UPDATED", 1000, 10000); M.Run(0.1)
ns.TradeNext(); M.SetMoney(M.money - 10000); M.Fire("COMMODITY_PURCHASE_SUCCEEDED"); M.Run(0.1)
check("bought: a post step waits for the mail", #q.steps == 1 and q.steps[1].a == "post" and q.steps[1].qty == 10 and q.gap[4306] ~= nil, #q.steps)
M.bags[0][2] = { 4306, 10 }; M.listings[4306] = { { 1500, 100 }, { 1700, 300 } }
ns.TradePrepare(); M.Run(5)
check("posted at the next price up, matched", ns.trade.text:find("the next price up, 1500 each"), ns.trade.text)
M.listings[4306] = { { 1010, 200 }, { 1500, 100 } }
ns.TradePrepare(); M.Run(5)
check("many relisted cheap: not followed below what was paid", ns.trade.text:find("the next price up, 1500 each"), ns.trade.text)
M.listings[4306] = { { 2600, 100 } }
ns.TradePrepare(); M.Run(5)
check("everything above market: the cheapest one is matched, not undercut", ns.trade.text:find("the lowest listing, 2600 each"), ns.trade.text)
M.listings[4306] = { { 90000, 1 } }
ns.TradePrepare(); M.Run(5)
check("a single joke price is followed only up to 2.5 times market", ns.trade.text:find("2.5x market, 5000 each"), ns.trade.text)
do   -- as on 2026-12-25: a writ worth 4s35c, the cheapest of 33 at 41s97c
    local steps, bag, own = q.steps, M.bags[2][1], M.owned
    M.items[7020] = { name = "Quiver Writ", sell = 1, classID = 0, quality = 3 }
    tsm.DBMarket[7020] = 435
    M.bags[2][1] = { 7020, 1 }
    M.listings[7020] = { { 4197, 3, 901 }, { 4500, 30, 902 } }
    q.steps = { { a = "post", id = 7020, qty = 1, src = "bags" } }
    ns.TradePrepare(); M.Run(5)
    check("writ: 41s97c, and the window says why", ns.trade.text:find("the lowest listing, 4197 for") and ns.trade.text:find("nobody sells below 4197"), ns.trade.text)
    check("writ: the queue list shows that price, the market value stays the market value", q.steps[1].shown == 4197 and q.steps[1].price == nil, q.steps[1].shown)
    local items = GreedyGoblinDB.market.latest.items
    items[7020] = { ladder = "4197:3,4500:30", q = 33, n = 33, min = 4197, med = 4500 }
    local e
    for _, x in ipairs(ns.BagPlan()) do if x.id == 7020 then e = x end end
    check("writ: My bags shows 41s97c each", e and e.act == "post" and e.each == 4197 and e.market == 435, e and e.each)
    items[7020] = nil
    ns.TradeNext()
    check("writ: posted at 41s97c", M.Last()[1] == "PostItem" and M.Last()[6] == 4197, M.Last()[6])
    M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 903); M.bags[2][1] = nil; M.Run(3)
    M.owned = { { 903, 7020, 3, 4197 } }
    ns.CheckUndercuts(); M.Run(10)
    check("writ: not cancelled afterwards for being above market", #q.steps == 0, q.steps[1] and (q.steps[1].a .. " " .. tostring(q.steps[1].id) .. " " .. tostring(q.steps[1].why)))
    M.bags[2][1], M.owned, M.listings[7020] = bag, own, nil
    q.steps = steps
end
q.gap[4306] = time() - 4 * 86400; M.listings[4306] = { { 1500, 100 }, { 1700, 300 } }
ns.TradePrepare(); M.Run(5)
check("days later: the normal market price again", ns.trade.text:find("market 2000 each"), ns.trade.text)
q.gap[4306], q.resell[4306], q.cost[4306] = nil, nil, nil; M.bags[0][2] = nil
g = Gap("1000:20,1600:100,1700:300")
M.listings[4306] = { { 1000, 20 }, { 1600, 100 } }
ns.TradePrepare(); M.Run(5); ns.TradeNext(); M.Fire("COMMODITY_PRICE_UPDATED", 1000, 20000); M.Run(0.1)
check("the quote still leaves a gap: confirm", ns.trade.phase == "confirm", ns.trade.phase)
ns.trade.pending = { kind = "quote", step = q.steps[1], n = 20 }; q.steps[1].max = 1500
M.Fire("COMMODITY_PRICE_UPDATED", 1400, 28000); M.Run(0.1)
check("a quote that eats the gap is refused", M.Printed("too close to 1600"), ns.trade.text)
M.Run(5); q.steps = {}
local list = {}; for i = 1, 30 do list[i] = { i * 100, 1 } end
check("a scan can keep 20 prices", select(2, ns.PriceStats(list, 20).ladder:gsub(":", "")) == 20 and select(2, ns.PriceStats(list).ladder:gsub(":", "")) == 8)
Gap("1000:30,1100:10,1600:100,1700:300")
local made = q.steps[1].profit
ns.SetGapProfit(made + 1)
check("least profit raised: hidden and out of the queue", #q.steps == 0 and #ns.FoundDeals() == 0 and #ns.found == 1, #q.steps)
Gap("1000:30,1100:10,1600:100,1700:300"); check("a new scan doesn't queue it, but remembers it", #q.steps == 0 and #ns.found == 1)
ns.SetGapProfit(500); check("lowered: shown again without a scan, not queued by itself", #ns.FoundDeals() == 1 and #q.steps == 0)
gapScan.items, q.steps = gapItems, {}
end

io.write("quick check\n")
do
local gapScan = GreedyGoblinDB.market.latest
local keep, keepFound = gapScan.items, ns.found
local function Fresh() gapScan.items = { [4306] = ns.PriceStats({ { 2000, 100 } }, 20), [2318] = ns.PriceStats({ { 10000, 50 } }, 20), [10940] = ns.PriceStats({ { 3000, 9 } }) }; ns.found = {}; q.steps = {} end
q.gap[4306], q.resell[4306], q.cost[4306], M.bags[0][2] = nil, nil, nil, nil
if me.auctions then me.auctions.items = {} end
M.money = 1000000; Fresh()
M.listings[4306] = { { 1000, 40 }, { 1600, 100 }, { 1700, 300 } }; M.listings[2318] = {}
M.searches = {}
local calls = #M.calls
ns.QuickCheck(); M.Run(0.1)
check("quick check: running, the queue waits", ns.quick and ns.trade.phase == "job", ns.trade.phase)
ns.TradeNext(); ns.TradeSkip()
check("Next and Skip do nothing meanwhile", ns.quick and #M.calls == calls)
M.Run(60)
local s = {}; for _, id in ipairs(M.searches) do s[id] = true end
check("looks up what sells, not what doesn't", s[4306] and s[2318] and not s[10940])
check("a new deal is found and queued", q.steps[1] and q.steps[1].id == 4306 and M.Printed("1 new deal"), q.steps[1] and q.steps[1].src)
check("nothing listed any more: out of the scan", gapScan.items[2318] == nil and gapScan.items[4306].t == time())
check("no auction house action by itself", #M.calls == calls)
check("finished: the queue goes on", not ns.quick and ns.trade.phase == "ready", ns.trade.phase)
ns.TradeSkip(); M.Run(5)
ns.QuickCheck(); M.Run(60)
check("a skipped deal is found again but not queued again", #ns.FoundDeals() == 1 and #q.steps == 0, #q.steps)
ns.ToggleDeal(ns.found[1]); M.Run(5); ns.FindDeals(true); M.Run(5)
check("Add puts it back for good", #q.steps == 1, #q.steps)
Fresh(); M.listings[2318] = { { 10000, 5 } }
ns.QuickCheck(); M.Run(0.1); ns.QuickCheck(); M.Run(10)
check("a second press stops it", not ns.quick and M.Printed("1 of 2 items"), ns.trade.msg)
Fresh(); ns.QuickCheck(); M.Run(0.1); M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(10)
check("closing the auction house ends it", not ns.quick and ns.trade.phase == "idle")
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(5)
Fresh(); ns.QuickCheck(); M.Run(5); M.Run(20)
check("works again afterwards", not ns.quick and #ns.FoundDeals() == 1, #ns.FoundDeals())
gapScan.items, ns.found, q.steps = keep, keepFound, {}
end

local out = os.getenv("WF_SAVEDVARS")
if out then
    local function ser(v, ind)
        if type(v) == "table" then
            local parts = {}
            for k, x in pairs(v) do
                if type(x) ~= "function" then
                    local key = type(k) == "number" and ("[" .. k .. "]") or ("[\"" .. tostring(k) .. "\"]")
                    table.insert(parts, ind .. "\t" .. key .. " = " .. ser(x, ind .. "\t") .. ",")
                end
            end
            return "{\n" .. table.concat(parts, "\n") .. "\n" .. ind .. "}"
        elseif type(v) == "string" then return string.format("%q", v)
        else return tostring(v) end
    end
    local f = assert(io.open(out, "w")); f:write("\nGreedyGoblinDB = " .. ser(GreedyGoblinDB, "") .. "\n"); f:close()
end

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
