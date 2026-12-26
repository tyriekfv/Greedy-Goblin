-- Tests for the Browse tab (Browse.lua): searching, filters, buying by hand.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
local FILES = { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Browse.lua", "Alerts.lua", "BagMarks.lua", "Switch.lua", "Commands.lua" }
C_AddOns = { IsAddOnLoaded = function() return false end, GetAddOnMetadata = function() return "0" end }

M.items[4306] = { name = "Silk Cloth", commodity = true }
M.items[101] = { name = "Cloth Robe", classID = 4, sub = 1, quality = 2, ilvl = 30, need = 25, slot = 20 }
M.items[102] = { name = "Plate Chest", classID = 4, sub = 4, quality = 3, ilvl = 50, need = 45, slot = 5 }
M.items[103] = { name = "Oak Staff", classID = 2, sub = 10, quality = 2, ilvl = 35, need = 30, slot = 17 }
M.items[104] = { name = "Iron Axe", classID = 2, sub = 0, quality = 1, ilvl = 20, need = 15, slot = 13 }
M.items[105] = { name = "Cloth Boots", classID = 4, sub = 1, quality = 2, ilvl = 32, need = 27, slot = 8 }
local market = { [4306] = 100, [101] = 5000, [102] = 20000, [103] = 3000, [104] = 500 }
TSM_API = { GetCustomPriceValue = function(src, s) return src == "DBMarket" and market[tonumber(s:match("%d+"))] or nil end }
local function Shelf()
    M.shelf = {}
    for _, r in ipairs({ { 4306, 90, 60 }, { 101, 4000, 1 }, { 102, 30000, 2 }, { 103, 1500, 1 }, { 104, 600, 3 }, { 105, 0, 1 } }) do
        table.insert(M.shelf, { itemKey = { itemID = r[1], itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0 }, minPrice = r[2], totalQuantity = r[3] })
    end
    table.insert(M.shelf, { itemKey = { itemID = 103, itemLevel = 36, itemSuffix = 7, battlePetSpeciesID = 0 }, minPrice = 2000, totalQuantity = 1 })
end
Shelf()
AuctionCategories = {
    { name = "Weapons", filters = { { classID = 2 } }, subCategories = { { name = "Staves", filters = { { classID = 2, subClassID = 10 } } } } },
    { name = "Armor", filters = { { classID = 4 } }, subCategories = { { name = "Chest", filters = { { classID = 4, subClassID = 1, inventoryType = 5 }, { classID = 4, subClassID = 4, inventoryType = 5 } } } } },
    { name = "WoW Token", filters = {}, HasFlag = function() return true end }, { name = "Odd", implicitFilter = 1 },
}

local ns = M.Load("addon/GreedyGoblin", FILES)
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(3)
local win = _G.GreedyGoblinAHFrame
win.tabs.browse:Click()
local p, B = win.pages.browse, ns.browse
local function Type(box, text) box:SetText(text); if box._scripts.OnTextChanged then box._scripts.OnTextChanged(box) end end
local function Ids() local o = {}; for _, e in ipairs(p.list.data) do o[#o + 1] = e.id end; table.sort(o); return table.concat(o, " ") end
local function Pick(button, text) button:Click(); M.menu[text](); M.Run(5) end
local function RowOf(id) for _, r in ipairs(p.list.rows) do if r.entry and r.entry.id == id and r:IsShown() then return r end end end

io.write("searching\n")
check("nothing is asked before Search", M.queries == nil)
Type(p.name, "cl"); p.name._scripts.OnEnterPressed(p.name); M.Run(5)
check("the name goes to the server, with every quality", M.query.searchString == "cl" and #M.query.filters == 7 and #M.query.itemClassFilters == 0)
check("all results shown", #p.list.data == 7, #p.list.data)
check("cheapest first, bid only last", p.list.data[1].id == 4306 and p.list.data[7].id == 105)
check("market value, but none for a version with an ending", RowOf(101).entry.market == 5000 and p.list.data[4].varies and p.list.data[4].market == nil)
p.heads.ilvl:Click(); p.heads.ilvl:Click()
check("column title sorts, twice: downwards", p.list.data[1].id == 102 and p.list.data[2].ilvl == 36)
p.heads.min:Click()
check("the list button stays off when all is loaded", not p.more:IsShown())

io.write("filters\n")
Pick(p.cat, "Staves")
check("category: only staves, though the server sent everything", M.query.itemClassFilters[1].subClassID == 10 and Ids() == "103 103", Ids())
Pick(p.cat, "Chest")
check("category with a slot: robes are chests, boots aren't", Ids() == "101 102", Ids())
p.cat:Click()
check("no token and no category the server can't search", M.menu["WoW Token"] == nil and M.menu["Odd"] == nil)
Pick(p.cat, "All categories"); Pick(p.class, "Mage")
check("class: gear a mage can use, nothing else", Ids() == "101 103 103 105", Ids())
Pick(p.class, "Warrior")
check("class: warrior", Ids() == "101 102 103 103 104 105", Ids())
Pick(p.class, "Any class"); Pick(p.quality, "|cffffffffRare|r")
check("quality", #M.query.filters == 1 and M.query.filters[1] == 8 and Ids() == "102", Ids())
Pick(p.quality, "|cffffffffRare|r")
local asked = M.queries
Type(p.boxes.ilvlLow, "31"); Type(p.boxes.ilvlHigh, "36")
check("item level: at once, without a new search", Ids() == "103 103 105" and M.queries == asked, Ids())
Type(p.boxes.ilvlLow, ""); Type(p.boxes.ilvlHigh, ""); Type(p.boxes.most, "0.2")
check("price up to 20s: leaves out bid only", Ids() == "103 103 104 4306", Ids())
Type(p.boxes.most, ""); p.below:Click()
check("below market", Ids() == "101 103 4306", Ids())
p.below:Click()
Type(p.boxes.needLow, "20"); Type(p.boxes.needHigh, "40"); p.usable:Click(); M.Run(5)
check("needed level and usable go to the server", M.query.minLevel == 20 and M.query.maxLevel == 40 and M.query.filters[8] == 3)
p.reset:Click()
check("reset", not B.f.usable and not B.f.needLow and not B.f.cat and p.boxes.needLow:GetText() == "" and #p.list.data == 7)

io.write("many results\n")
for i = 1, 1200 do M.items[20000 + i] = { name = "Thing " .. i }; M.shelf[#M.shelf + 1] = { itemKey = { itemID = 20000 + i }, minPrice = 10 + i, totalQuantity = 1 } end
p.go:Click(); M.Run(60)
check("loads 500, then stops", #B.raw == 500 and p.more:IsShown(), #B.raw)
check("and says so", p.status:GetText():find("first 500"), p.status:GetText())
p.more:Click(); M.Run(60)
check("load more: 500 more", #B.raw == 1000, #B.raw)
M.deaf = true; asked = M.queries; p.go:Click(); M.Run(60)
check("no answer: asks 3 times, then says so", M.queries == asked + 3 and B.status:find("Press Search"), M.queries - asked)
M.deaf = false; p.go:Click(); M.Run(0.1); M.Fire("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED"); M.Run(10)
check("dropped as too fast: sent again", #B.raw > 0)
Shelf(); p.go:Click(); M.Run(5)

io.write("buying stackable items\n")
M.listings[4306] = { { 90, 20 }, { 95, 10, nil, own = true }, { 100, 40 } }
local calls = #M.calls
RowOf(4306):Click(); M.Run(5)
check("a click shows the auctions and buys nothing", #p.auctions.data == 3 and #M.calls == calls)
p.auctions.rows[3]:Click()
check("click a price: everything up to it, without your own", p.qty:GetText() == "60", p.qty:GetText())
Type(p.qty, "25")
check("the button says what it costs", p.buy.label:GetText() == "Buy 25 for 2300", p.buy.label:GetText())
p.buy:Click()
check("press 1: asks for the price", #M.calls == calls + 1 and M.Last()[1] == "StartCommoditiesPurchase" and M.Last()[3] == 25)
p.buy:Click(); check("pressing again before the answer does nothing", #M.calls == calls + 1)
ns.TradeNext(); check("the trade queue waits meanwhile", M.Printed("Browse tab"))
M.Fire("COMMODITY_PRICE_UPDATED", 92, 2300)
check("nothing is bought by itself", #M.calls == calls + 1 and p.buy.label:GetText() == "Confirm: 2300", p.buy.label:GetText())
p.buy:Click()
check("press 2: buys", M.Last()[1] == "ConfirmCommoditiesPurchase" and M.Last()[3] == 25)
M.SetMoney(M.money - 2300); M.Fire("COMMODITY_PURCHASE_SUCCEEDED"); M.Run(4)
check("the price paid is remembered", ns.TradeQueue().cost[4306].paid == 2300 and ns.TradeQueue().cost[4306].qty == 25 and not ns.BrowseBusy())
local log = GreedyGoblinDB.gold.log
check("the gold log knows what it was for", log[#log].tag == "browse" and log[#log].id == 4306, log[#log].tag)
Type(p.qty, "10"); p.buy:Click(); M.Fire("COMMODITY_PRICE_UPDATED", 95, 950)
check("the price went up: called off", M.Last()[1] == "CancelCommoditiesPurchase" and B.msg:find("went up") and not ns.BrowseBusy(), B.msg)
M.Run(4)
p.buy:Click(); M.Fire("COMMODITY_PRICE_UPDATED", 90, 900); Type(p.qty, "11")
check("another quantity: the old price is called off", M.Last()[1] == "CancelCommoditiesPurchase" and not ns.BrowseBusy())
p.buy:Click(); M.Fire("COMMODITY_PRICE_UPDATED", 90, 990); M.Run(20)
check("a price left lying is called off", M.Last()[1] == "CancelCommoditiesPurchase" and not ns.BrowseBusy())
calls = #M.calls
local gold = M.money; M.money = 500; p.buy:Click()
check("not enough gold: no call", #M.calls == calls and B.msg:find("Not enough"), B.msg)
M.money = gold
p.keep:Click(); check("keep it: plans leave it alone", ns.Settings().keep[4306] == true and p.keep.label:GetText() == "Kept")
p.keep:Click(); M.Run(3)

io.write("buying gear\n")
M.listings[103] = { { 1500, 1, 11 }, { 1800, 1, 12, own = true }, { 0, 1, 13 }, { 1700, 1, 14 } }
RowOf(103):Click(); M.Run(5)
calls = #M.calls
local a = p.auctions.rows
check("cheapest first, bid only last; no Buy on your own or bid only", p.auctions.data[2].auction == 14 and a[1].buy:IsShown() and not a[3].buy:IsShown() and not a[4].buy:IsShown())
check("no quantity box for gear", not p.buy:IsShown())
a[1].buy:Click(); check("press 1: asks", #M.calls == calls and a[1].buy.label:GetText() == "Sure?")
a[2].buy:Click(); check("another auction: asks for that one", #M.calls == calls and a[1].buy.label:GetText() == "Buy" and a[2].buy.label:GetText() == "Sure?")
a[2].buy:Click()
check("press 2: buys exactly that auction at its price", #M.calls == calls + 1 and M.Last()[1] == "PlaceBid" and M.Last()[2] == 14 and M.Last()[3] == 1700)
a[1].buy:Click(); a[1].buy:Click()
check("one at a time", #M.calls == calls + 1)
table.remove(M.listings[103], 4)
M.SetMoney(M.money - 1700); M.Fire("AUCTION_HOUSE_PURCHASE_COMPLETED", 14)
a[1].buy:Click(); a[1].buy:Click()
check("the old list can't be bought from", #M.calls == calls + 1)
M.Run(4)
check("bought: remembered, and the list is fresh", ns.TradeQueue().cost[103].paid == 1700 and #p.auctions.data == 3)
a[1].buy:Click(); a[1].buy:Click(); M.Run(12)
check("no confirmation: free again, with a word of warning", not ns.BrowseBusy() and B.msg:find("confirm"), B.msg)
M.listings[103] = {}; RowOf(103):Click(); M.Run(5)
check("all gone: says so", #p.auctions.data == 0 and p.auctions.empty:GetText():find("Nothing left") and RowOf(103) ~= nil)

io.write("while the trade queue is buying\n")
M.listings[4306] = { { 90, 20 } }
RowOf(4306):Click(); M.Run(5); calls = #M.calls
ns.trade.phase = "wait"; p.buy:Click()
check("no purchase on top of the queue's", #M.calls == calls)
ns.trade.phase = "idle"
M.Fire("AUCTION_HOUSE_CLOSED"); M.Run(1)
SlashCmdList.GREEDYGOBLIN(""); win.tabs.browse:Click(); p.go:Click(); p.buy:Click(); M.Run(5)
check("away from the auction house: nothing happens", #M.calls == calls and #p.list.data == 0 and B.status:find("at the auction house"))

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
