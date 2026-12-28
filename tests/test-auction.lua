-- Tests for the Auction tab (Auction.lua): posting by hand, any quantity at any price.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
C_AddOns = { IsAddOnLoaded = function() return false end, GetAddOnMetadata = function() return "0" end }
M.items[4306] = { name = "Silk Cloth", sell = 150, commodity = true }
M.items[7001] = { name = "Wildheart Gloves", sell = 5000, classID = 4, quality = 3 }
M.items[7002] = { name = "Forest Vest", sell = 100, classID = 4, quality = 2 }
M.items[7010] = { name = "Odd Thing", sell = 0 }
M.items[6948] = { name = "Hearthstone" }
local market = { [4306] = 2000, [7001] = 130000, [7002] = 1000 }
TSM_API = { GetCustomPriceValue = function(src, s) return src == "DBMarket" and market[tonumber(s:match("%d+"))] or nil end }
local function Link(ending, name) return "|Hitem:7002::::::::44:1488:::1:" .. ending .. ":::::|h[Forest Vest " .. name .. "]|h" end
local bear, whale = Link("12001", "of the Bear"), Link("12002", "of the Whale")

local ns = M.Load("addon/GreedyGoblin", { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Browse.lua", "Auction.lua", "Alerts.lua", "BagMarks.lua", "Switch.lua", "Commands.lua" })
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)
M.bags[0][1], M.bags[0][2], M.bags[0][3] = { 4306, 20 }, { 4306, 20 }, { 6948, 1, true }
M.bags[1][1], M.bags[1][2] = { 7001, 1 }, { 7001, 1 }
M.bags[2][1], M.bags[2][2], M.bags[2][3], M.bags[2][4] = { 7002, 1, true, whale }, { 7002, 1, false, whale }, { 7002, 1, false, bear }, { 7010, 3 }
M.listings[4306] = { { 1900, 50 }, { 2000, 30 }, { 2000, 10 }, { 2600, 5 } }
M.listings[7001] = { { 110000, 1, 1 }, { 125000, 1, 2 }, { 130000, 1, 3, own = true }, { 160000, 1, 4 } }
M.listings[7002] = { { 1500, 1, 5, link = bear }, { 700, 1, 6, link = whale } }
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(3)
local win = _G.GreedyGoblinAHFrame
win.tabs.auction:Click()
local p = win.pages.auction
local function Row(name) for _, r in ipairs(p.list.rows) do if r:IsShown() and r.entry.name == name then return r end end end
local function Price(g, s, c) p.gold:SetText(g); p.silver:SetText(s); p.copper:SetText(c); p.gold._scripts.OnTextChanged(p.gold) end
local function Qty(n) p.qty:SetText(n); p.qty._scripts.OnTextChanged(p.qty) end
local function Label() return p.post.label:GetText() end
local function Info() return p.info:GetText() end

io.write("the list\n")
check("what can be sold, a line per ending", #p.list.data == 5 and Row("Forest Vest of the Bear") and Row("Forest Vest of the Whale"), #p.list.data)
check("a soulbound one doesn't count", Row("Forest Vest of the Whale").entry.qty == 1 and not Row("Hearthstone"))
check("two stacks together", Row("Silk Cloth").entry.qty == 40)

io.write("a stackable item\n")
Row("Silk Cloth"):Click()
check("filled in: all of them at the realm's price", p.qty:GetText() == "40" and p.gold:GetText() == "0" and p.silver:GetText() == "20" and p.copper:GetText() == "0", p.silver:GetText())
check("not before the live prices are there", Label() == "Checking prices...")
local calls = #M.calls
p.post:Click(); check("... pressing does nothing yet", #M.calls == calls)
M.Run(5)
check("what others ask, the same price on one line", p.rows[1].unit == 1900 and p.rows[2].unit == 2000 and p.rows[2].qty:GetText() == "x 40" and p.rows[3].unit == 2600 and not p.rows[4]:IsShown())
check("the gap price is marked", p.gap.price == 2600 and p.rows[3].note:GetText() == "gap price" and p.rows[2].note:GetText() == "")
Qty("7"); Price("0", "33", "5")
check("any number, any price", Label() == "Post 7" and Info():find("23135 in all", 1, true), Info())
p.post:Click()
check("one press posts exactly that", #M.calls == calls + 1 and M.Last()[1] == "PostCommodity" and M.Last()[5] == 7 and M.Last()[6] == 3305, M.Last()[6])
check("24 h, the deposit is small", M.Last()[4] == 3)
p.post:Click(); check("a double click posts once", #M.calls == calls + 1)
M.bags[0][1] = { 4306, 13 }; M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 1)
check("says so, 33 left, ready for the next", p.msg:GetText():find("Posted 7 x Silk Cloth", 1, true) and Row("Silk Cloth").entry.qty == 33 and Label() == "Post 7", Label())
p.times[1]:Click(); p.post:Click(); check("the time you pick", M.Last()[4] == 1); M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 2)
p.times[3]:Click()
Qty("500"); check("more than you have: all of them", Label() == "Post 33", Label())
Qty(""); calls = #M.calls; p.post:Click(); check("no quantity: nothing", Label() == "Type a quantity" and #M.calls == calls)
p.all:Click(); Price("", "", ""); p.post:Click(); check("no price: nothing", Label() == "Type a price" and #M.calls == calls)
p.rows[1]:Click(); check("a line fills in its price", p.silver:GetText() == "19" and Label() == "Post 33")
p.gap:Click(); check("and so does the gap price", p.silver:GetText() == "26")

io.write("a price that looks like a mistake\n")
Price("0", "1", "0"); check("says what is wrong", Info():find("A merchant pays more", 1, true), Info())
p.post:Click(); check("the first press only asks", #M.calls == calls and Label() == "Sure? Press again", Label())
Price("0", "9", "0"); check("another price asks anew", Info():find("less than half", 1, true) and Label() == "Post 33", Label())
p.post:Click(); p.post:Click(); check("the second press posts it", #M.calls == calls + 1 and M.Last()[6] == 900)
M.bags[0][1], M.bags[0][2] = nil, nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 3)
check("none left: the line is gone, the message stays", not Row("Silk Cloth") and p.name:GetText():find("Posted 33", 1, true), p.name:GetText())

io.write("gear\n")
Row("Wildheart Gloves"):Click(); M.Run(5)
check("your own auction is left out", p.rows[3].unit == 160000 and not p.rows[4]:IsShown())
check("worth 13g, the next price up is 16g", p.gap.price == 160000, p.gap.price)
p.gap:Click(); check("one piece per press", Label() == "Post 1 of 2" and p.gold:GetText() == "16", Label())
p.post:Click(); check("posted at 16g", M.Last()[1] == "PostItem" and M.Last()[5] == 1 and M.Last()[6] == 160000, M.Last()[6])
M.bags[1][1] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 4)
check("the next one keeps the price", Label() == "Post" and p.qty:GetText() == "1" and p.gold:GetText() == "16", Label())
Row("Forest Vest of the Bear"):Click(); M.Run(5)
check("only listings with the same ending", p.rows[1].unit == 1500 and not p.rows[2]:IsShown())
Price("1", "0", "0"); p.post:Click(); check("the right one from the bags", M.Last()[2] == 2 and M.Last()[3] == 3 and M.Last()[6] == 10000, M.Last()[3])
M.Run(10); check("no answer from the server: says so", p.msg:GetText():find("didn't confirm", 1, true), p.msg:GetText())
Row("Odd Thing"):Click(); check("no price known: empty", p.gold:GetText() == "" and Label() == "Checking prices..."); M.Run(5)
check("nobody sells it: still any price", p.hint:GetText() == "Nobody else is selling this." and Label() == "Type a price")
Price("5", "0", "0"); C_AuctionHouse.IsSellItemValid = function() return false end; calls = #M.calls; p.post:Click()
check("what the auction house refuses", #M.calls == calls and p.msg:GetText():find("doesn't take", 1, true)); C_AuctionHouse.IsSellItemValid = nil
M.deposit8 = 9e9; p.post:Click(); check("a deposit you can't pay", #M.calls == calls and p.msg:GetText():find("The deposit is", 1, true), p.msg:GetText()); M.deposit8 = 50

io.write("the time and the deposit\n")
local deposit = M.Deposit
M.bags[3] = M.bags[3] or {}
M.bags[3][1], M.bags[3][2], M.bags[3][3] = { 7001, 1 }, { 7001, 1 }, { 7010, 1 }
M.Deposit = function(d) return ({ 1000, 4000, 12000 })[d] end
M.Fire("BAG_UPDATE_DELAYED"); M.Run(1)
Row("Wildheart Gloves"):Click(); M.Run(8)
check("a big deposit for 24 h: 8 h is picked", p.times[2].on and not p.times[3].on and not Info():find("|cffff8a65Deposit", 1, true), Info())
p.times[3]:Click()
check("24 h by hand: the deposit turns orange", p.times[3].on and Info():find("|cffff8a65Deposit", 1, true), Info())
p.post:Click(); check("... and is what gets posted", M.Last()[1] == "PostItem" and M.Last()[4] == 3, M.Last()[4])
M.bags[3][1] = nil; M.Fire("AUCTION_HOUSE_AUCTION_CREATED", 90); M.Run(1)
check("the second one of the same item keeps it", p.times[3].on)
Row("Odd Thing"):Click(); M.Run(8); Row("Wildheart Gloves"):Click(); M.Run(8)
check("another item: back to our pick", p.times[2].on and not p.times[3].on)
M.Deposit = deposit

io.write("the gap price\n")
local function Gap(worth, ...) local r = {}; for _, v in ipairs({ ... }) do r[#r + 1] = { v, 1 } end; return ns.GapPrice(r, worth) end
check("no jump: none", Gap(100, 95, 100, 110) == nil)
check("a junk listing below is no gap", Gap(100, 20, 85, 100, 130) == 130, Gap(100, 20, 85, 100, 130))
check("nobody near its worth: the cheapest one", Gap(100, 150, 160) == 150)
check("a joke price is none", Gap(100, 95, 900) == nil)
check("worth not known", Gap(nil, 50, 70) == 70 and Gap(nil) == nil)

io.write("with the other tabs\n")
local q = ns.TradeQueue()
q.steps = { { a = "post", id = 7001, qty = 1, src = "bags" } }
win.tabs.queue:Click(); ns.TradePrepare(); M.Run(5)
win.pages.queue.list.rows[1]:Click(); M.Run(5)
check("a post in the queue opens here", p:IsShown() and p.name:GetText():find("Wildheart Gloves", 1, true) and #q.steps == 1)
win.tabs.bags:Click()
for _, r in ipairs(win.pages.bags.list.rows) do if r:IsShown() and r.entry.id == 7010 then r:Click(); break end end
check("an item in My bags too", p:IsShown() and p.name:GetText():find("Odd Thing", 1, true), p.name:GetText())
M.Run(5); ns.TradePrepare(); Row("Wildheart Gloves"):Click(); M.Run(8)
check("a price check of the queue makes way and doesn't hang", ns.trade.phase == "idle" and p.rows[1]:IsShown(), ns.trade.phase)
ns.TradeNext(); M.Run(5); check("Next goes on after it", ns.trade.phase == "ready", ns.trade.phase)
M.owned = { { 50, 7001, 1, 160000 }, { 51, 7001, 1, 170000 } }
q.steps = {}; ns.CheckUndercuts(); M.Run(20)
local cancels = {}; for _, s in ipairs(q.steps) do if s.a == "cancel" then cancels[#cancels + 1] = s.auction end end
check("your own price is not up for cancelling, others are", table.concat(cancels, " ") == "51", table.concat(cancels, " "))
M.Fire("AUCTION_HOUSE_CLOSED"); SlashCmdList.GREEDYGOBLIN(""); win.tabs.auction:Click(); calls = #M.calls
Row("Wildheart Gloves"):Click(); p.post:Click()
check("away from the auction house: looks, never posts", #M.calls == calls and Label() == "Open the auction house", Label())

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
