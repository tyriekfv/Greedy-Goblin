-- Tests for the Crafting tab (Crafting.lua) and reading recipes (Professions.lua). Run from the repo root.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
local I = { cloth = 1, thread = 2, bolt = 3, bag = 4, cloak = 5, vest = 6, robe = 7, odd = 8 }
M.items[1] = { name = "Cloth", sell = 10, commodity = true }
M.items[2] = { name = "Thread", sell = 2, commodity = true }
M.items[3] = { name = "Bolt", sell = 20, commodity = true }
M.items[4] = { name = "Bag", sell = 100, classID = 1 }
M.items[5] = { name = "Cloak", sell = 11, classID = 4 }
M.items[6] = { name = "Vest", sell = 900, classID = 4 }
M.items[7] = { name = "Robe", sell = 50, classID = 4, bind = 1 }
M.items[8] = { name = "Odd", sell = 5, commodity = true }
local tsm = { DBMarket = { [1] = 20, [2] = 90, [3] = 100, [4] = 1000, [5] = 30, [6] = 500, [7] = 9000 }, VendorBuy = { [2] = 10 },
    DBRegionSaleRate = { [4] = 0.8, [5] = 0.3, [6] = 0.5 }, DBRegionSoldPerDay = { [4] = 40, [5] = 3, [6] = 10 } }
TSM_API = { GetCustomPriceValue = function(src, s)
    local id = tonumber(s:match("%d+")); local name, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[name or src] and tsm[name or src][id]
    return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }
local ns = M.Load("addon/GreedyGoblin", { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Crafting.lua", "ProfWindow.lua", "Recipes.lua", "Skillup.lua", "Browse.lua", "Alerts.lua", "BagMarks.lua", "Tooltip.lua", "Switch.lua", "Commands.lua" })
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)

io.write("reading recipes\n")
local known = {
    [101] = { "Bolt", 3, { { 1, 2 } } }, [102] = { "Bag", 4, { { 3, 3 }, { 2, 3 } } }, [103] = { "Cloak", 5, { { 3, 1 }, { 2, 1 } } },
    [104] = { "Vest", 6, { { 3, 2 } } }, [105] = { "Robe", 7, { { 3, 1 } } }, [106] = { "Enchant Boots", nil, { { 8, 1 } } }, [107] = { "Not learned", 4, { { 1, 1 } } } }
Enum.CraftingReagentType = { Basic = 1 }
C_TradeSkillUI = {
    IsTradeSkillReady = function() return true end, GetBaseProfessionInfo = function() return { professionName = "Tailoring", skillLevel = 130, maxSkillLevel = 150 } end,
    GetAllRecipeIDs = function() local o = {}; for id in pairs(known) do o[#o + 1] = id end; return o end,
    GetCategoryInfo = function(c) return { name = c == 1 and "Reagents" or "Things", uiOrder = c } end,
    GetRecipeInfo = function(id) return { categoryID = id == 101 and 1 or 2, name = known[id][1], learned = id ~= 107, relativeDifficulty = 0 } end,
    GetRecipeSchematic = function(id) local s = { outputItemID = known[id][2], quantityMin = 1, quantityMax = 1, reagentSlotSchematics = {} }
        for _, r in ipairs(known[id][3]) do table.insert(s.reagentSlotSchematics, { reagentType = 1, quantityRequired = r[2], reagents = { { itemID = r[1] } } }) end; return s end,
}
M.Fire("TRADE_SKILL_SHOW"); M.Fire("TRADE_SKILL_LIST_UPDATE"); M.Run(2)
local t = ns.Char().professions.Tailoring
check("opening a profession window reads it", t and #t.recipes == 6 and t.rank == 130, t and #t.recipes)
local printed = #M.printed
M.Run(10); M.Fire("TRADE_SKILL_LIST_UPDATE"); M.Run(2)
check("reading the same again says nothing", #M.printed == printed)
C_TradeSkillUI.IsTradeSkillLinked = function() return true end
known[102][1] = "Someone else's"; M.Run(10); M.Fire("TRADE_SKILL_SHOW"); M.Run(2)
check("another player's linked profession is not read", not t.recipes[1].name:find("Someone") and #ns.Char().professions.Tailoring.recipes == 6)
C_TradeSkillUI.IsTradeSkillLinked, known[102][1] = nil, "Bag"
local R = {}; for _, r in ipairs(ns.Char().professions.Tailoring.recipes) do R[r.id] = r end

ns.Char().bank = { [99] = 5 }
M.Fire("PLAYERBANKSLOTS_CHANGED"); M.Run(1)
check("a bank update while the bank is closed doesn't wipe it", ns.Char().bank[99] == 5)
local real, realC = GetItemCount, C_Item and C_Item.GetItemCount
GetItemCount = function(id, bank) return id == 2 and (bank and 129 or 7) or 0 end
if C_Item then C_Item.GetItemCount = GetItemCount end
ns.ScanInventory()
check("materials in the bank are counted without a visit", ns.Char().bank[2] == 122, ns.Char().bank[2])
GetItemCount = real; if C_Item then C_Item.GetItemCount = realC end
ns.Char().bank = {}

io.write("what a craft costs and brings\n")
local function L(...) return ns.PriceStats({ ... }, 20) end
GreedyGoblinDB.market = { latest = { time = time() - 60, items = {
    [1] = L({ 40, 1000 }), [2] = L({ 50, 100 }), [3] = L({ 60, 3 }, { 90, 100 }), [4] = L({ 1000, 10 }), [5] = L({ 350, 40 }), [6] = L({ 480, 10 }) } } }
local e = ns.CraftValue(R[102], 1)
check("cost: 3 bolts at 60, thread from the merchant at 10", e.cost == 3 * 60 + 3 * 10, e.cost)
e = ns.CraftValue(R[102], 3)
check("three crafts: only 3 bolts are cheap, making the rest is not mixed in", e.cost == 9 * 80 + 90, e.cost)   -- 9 bolts: bought 180+540=720, made 18 cloth x 40 = 720
GreedyGoblinDB.market.latest.items[1] = L({ 20, 1000 })
e = ns.CraftValue(R[102], 3)
check("cheap cloth: the bolts are made, not bought", e.cost == 18 * 20 + 90 and e.parts[1].make == R[101] and e.parts[1].times == 9, e.cost)
GreedyGoblinDB.market.latest.items[1] = L({ 40, 1000 })
e = ns.CraftValue(R[102], 1)
check("bag: market value after the cut and deposit", e.income.use == "ah" and e.income.net == 950 - 20 * 0.25 and e.profit == math.floor(e.income.net - 210 + 0.5), e.income.net)
check("bag: pays and sells: a good one", e.good and e.income.sells < 1, e.income.sells)
e = ns.CraftValue(R[103], 1)
check("cloak: a dear listing is not its price", e.income.net < 30 and e.profit < 0 and not e.good, e.income.net)
e = ns.CraftValue(R[104], 1)
check("vest: a merchant pays more", e.income.use == "vendor" and e.income.net == 900 and e.income.sells == 0 and e.good, e.income.use)
e = ns.CraftValue(R[105], 1)
check("binds when picked up: never priced at the auction house", e.income.use == "vendor" and e.income.net == 50, e.income.net)
tsm.DBMarket[8] = nil
known[108] = { "Odd Bag", 4, { { 8, 1 } } }
e = ns.CraftValue({ id = 108, name = "Odd Bag", output = 4, reagents = { { id = 8, qty = 1 } }, minMade = 1, maxMade = 1 }, 1)
check("a material without a price: no made up profit", e.cost == nil and e.profit == nil and not e.good)
M.items[9] = { name = "Dear", sell = 1, commodity = true }; tsm.DBMarket[9] = 900
e = ns.CraftValue({ id = 110, name = "x", output = 4, reagents = { { id = 9, qty = 1 } }, minMade = 1, maxMade = 1 }, 1)
check("a tiny profit is not a good one", e.profit > 0 and not e.good, e.profit)
e = ns.CraftValue({ id = 109, name = "x", output = 4, reagents = { { id = 4, qty = 1 } }, minMade = 1, maxMade = 1 }, 1)
check("a recipe that eats its own product doesn't loop", e.cost == 1000, e.cost)
tsm.DBMarket[4] = 2000
e = ns.CraftValue(R[102], 1)
check("prices fell, TSM is behind: what is really asked counts", e.income.each == 1000, e.income.each)
tsm.DBMarket[4] = 1000
local best, gain = ns.CraftMost(R[102])
check("how many: half a day of sales at most", best == 20 and gain > 0, best)
check("how many of a losing craft: none", ns.CraftMost(R[103]) == 0)
local list, n = ns.CraftList(1, "profit")
check("the list: enchants left out, good ones first", n == 5 and #list == 5 and list[1].good and not list[5].good, n)
check("best profit first", list[1].profit >= list[2].profit)
check("only good ones", #ns.CraftList(1, "profit", true) < 5)
GreedyGoblinDB.market.latest.time = time() - 90000
e = ns.CraftValue(R[102], 1)
check("an old scan is not used", e.cost == math.min(300, 3 * 2 * 20) + 30, e.cost)
GreedyGoblinDB.market.latest.time = time() - 60

io.write("queue the materials\n")
local q = ns.TradeQueue()
M.bags[0][1] = { 3, 1 }
local calls = #M.calls
local say = ns.QueueMaterials({ { r = R[102], n = 1 } })
check("only what is missing, the merchant's part is named", #q.steps == 1 and q.steps[1].id == 3 and q.steps[1].qty == 2 and say:find("merchant: 3 Thread", 1, true), say)
check("a little above the last price at most", q.steps[1].max == 63, q.steps[1].max)
ns.QueueMaterials({ { r = R[102], n = 1 } }); check("pressed again: not queued twice", #q.steps == 1, #q.steps)
check("nothing is bought by itself", #M.calls == calls)
local s = ns.CraftShopping({ { r = R[102], n = 1 }, { r = R[104], n = 1 } })
check("two crafts, one shopping trip: 5 bolts, 1 owned, 2 cheap ones left of 3", s.rows[1].id == 3 and s.rows[1].need == 5 and s.rows[1].have == 1 and s.rows[1].cost == math.min(3 * 60 + 90, 8 * 40), s.rows[1].cost)
s = ns.CraftShopping({ { r = R[101], n = 3 }, { r = R[102], n = 1 } })
local bolts; for _, x in ipairs(s.rows) do if x.id == 3 then bolts = x end end
check("bolts made by the list itself are not bought", bolts.buy == 0 and bolts.have == 3, bolts.buy)
local plan; for _, b in ipairs(ns.BagPlan()) do if b.id == 3 then plan = b end end
check("a plan leaves the materials alone", plan and plan.act == "none" and plan.why:find("craft"), plan and plan.why)
check("no bag letter on them", ns.BestUse(3) == nil)
M.listings[3] = { { 60, 3 }, { 90, 100 } }
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(5)
check("the queue offers the buy", ns.trade.phase == "ready" and ns.trade.text:find("BUY 2 x Bolt"), ns.trade.text)
ns.TradeNext(); M.Fire("COMMODITY_PRICE_UPDATED", 60, 120); M.Run(0.1); ns.TradeNext()
M.SetMoney(M.money - 120); M.Fire("COMMODITY_PURCHASE_SUCCEEDED"); M.Run(1)
check("bought: done, no post step for materials", #q.steps == 0 and M.Printed("bought 2 x Bolt"), #q.steps)
M.now = M.now + 90000; check("after a day they are ordinary items again", ns.BestUse(3) ~= nil); M.now = M.now - 90000

io.write("the tab\n")
local win = GreedyGoblinAHFrame
if not win then for _, f in ipairs(M.frames) do if rawget(f, "pages") then win = f end end end
local ok, err = pcall(ns.SelectAHPage, "crafting")
check("opens", ok, err)
local p = win.pages.crafting
local function Rows() local n = 0; for _, x in ipairs(p.list.data) do if x.r then n = n + 1 end end; return n end
local function Pick(id) for _, r in ipairs(p.list.rows) do if type(r.entry) == "table" and r.entry.r and r.entry.r.id == id then r:Click() return end end end
check("shows the recipes under the game's headings", Rows() == 5 and p.list.data[1].label == "Tailoring (5)" and p.list.data[2].label == "Reagents" and p.list.data[3].r.id == 101 and p.list.data[4].label == "Things", Rows())
check("a heading has no numbers, a recipe has no heading", p.list.rows[2].heading:GetText():find("Reagents") and p.list.rows[2].cells[1]:GetText() == "" and p.list.rows[3].cells[1]:GetText():find("Bolt"))
p.list.rows[4]:Click(); check("a category folds", Rows() == 1, Rows()); p.list.rows[4]:Click()
p.list.rows[1]:Click(); check("a profession folds", Rows() == 0 and #p.list.data == 1, Rows()); p.list.rows[1]:Click(); check("and opens again", Rows() == 5)
p.search:SetText("ba"); p.Refresh(); check("search", Rows() == 1 and p.title:GetText() ~= "", Rows()); p.search:SetText(""); p.Refresh()
Pick(102); check("a click picks a recipe", p.title:GetText() == "Bag", p.title:GetText())
p.plus:Click(); check("+: two crafts", p.n == 2 and p.title:GetText() == "2 x Bag", p.title:GetText())
p.only:Click(); check("good ones only", Rows() < 5 and Rows() > 0); p.only:Click()
p.by:Click(); check("order: profit, no headings", p.by.label:GetText() == "Most profit" and #p.list.data == 5)
p.by:Click(); check("order: margin", p.by.label:GetText() == "Best margin")
Pick(102); p.most:Click(); check("set to the best number", p.n == 20, p.n)
p.add:Click(); Pick(104); p.add:Click(); p.tabMine:Click()
check("my crafts: two lines", #ns.MyCrafts() == 2 and p.mine[1].name:GetText() == "20 x Bag" and p.tabMine.label:GetText() == "Craft queue (2)", p.mine[1].name:GetText())
p.mine[2][1]:Click(); check("- takes one off", ns.MyCrafts()[2].n == 19)
p.mine[2][3]:Click(); check("x takes it off the list", #ns.MyCrafts() == 1)
p.queue:Click(); check("queue materials from the tab", #q.steps >= 1 and (p.say:GetText() or ""):find("trade queue"), p.say:GetText())
p.clear:Click(); check("clear", #ns.MyCrafts() == 0)
io.write("another character\n")
local mine, me = ns.Char(), ns.charKey
ns.charKey = "Buyer"
GreedyGoblinDB.chars.Buyer = { professions = {}, bags = {}, bank = {} }
mine.bags = { [3] = 1 }
M.Run(25); p.Refresh()
check("sees the recipes of the crafter", Rows() == 5 and p.skill:GetText():find(me, 1, true), p.skill:GetText())
ns.AddCraft(102, 1); p.tabMine:Click()
check("whose craft it is", p.mine[1].name:GetText():find(me, 1, true), p.mine[1].name:GetText())
M.bags[0][1] = nil
p.queue:Click()
local step; for _, x in ipairs(q.steps) do if x.id == 3 then step = x end end
check("what the crafter holds counts, and where to mail it", step and step.qty == 2 and M.Printed("Mail the materials to " .. me), step and step.qty)
p.char:Click(); check("only one character's", p.who == me and p.char.label:GetText() == me and Rows() == 5, p.char.label:GetText())
p.char:Click(); check("everyone again", p.who == false and p.char.label:GetText() == "Everyone")
GreedyGoblinDB.chars.Buyer.professions = { Tailoring = { scanned = 1, recipes = { { id = 201, name = "Scarf", output = 5, reagents = { { id = 1, qty = 1 } }, minMade = 1, maxMade = 1 } } } }
p.by:Click(); M.Run(25); p.Refresh()
check("two crafters: headings say whose", p.view == "group" and Rows() == 6 and p.list.data[1].group:find(": "), p.list.data[1].group)
GreedyGoblinDB.chars.Buyer = nil; ns.charKey = me; p.clear:Click()
io.write("one profession at a time\n")
p.tabRecipe:Click()
local real = ns.Char().professions
real.Cooking = { rank = 225, maxRank = 300, scanned = time(), recipes = { { id = 301, name = "Stew", output = 8, reagents = { { id = 1, qty = 1 } }, minMade = 1, maxMade = 1 } } }
M.Run(25); p.Refresh()
check("all professions: headings say which", Rows() == 6 and p.pick.label:GetText() == "All professions" and p.list.data[1].label == "Cooking (1)" and p.list.data[4].label == "Tailoring (5)", p.list.data[4].label)
p.pick:Click(); check("the menu lists them with their number", M.menu["Cooking (1)"] and M.menu["Tailoring (5)"] and M.menu["All professions (6)"])
M.menu["Cooking (1)"](); check("cooking only", Rows() == 1 and p.pick.label:GetText() == "Cooking" and p.title:GetText():find("Stew") and p.skill:GetText():find("Cooking"), Rows())
GreedyGoblinDB.chars.Alt = { bags = {}, bank = {}, professions = { Tailoring = { rank = 10, scanned = 1, recipes = { R[102] } } } }
for _ = 1, 3 do if p.who ~= "Alt" then p.char:Click() end end
check("a character without it: all of that character's, shared recipes too", p.who == "Alt" and p.prof == false and #ns.CraftList(1, "profit", false, "Alt") >= 0 and select(2, ns.CraftList(1, "profit", false, "Alt")) == 1)
p.who = false; ns.charKey = "Nobody"; GreedyGoblinDB.chars.Nobody = { professions = {}, bags = {}, bank = {} }
local whose; for _, x in ipairs((ns.CraftList(1, "profit"))) do if x.r.id == 102 then whose = x.who end end
check("known by two: the better skilled one makes it", whose == me, whose)
GreedyGoblinDB.chars.Alt, GreedyGoblinDB.chars.Nobody, ns.charKey = nil, nil, me
io.write("reading all of them\n")
local open, ready, calls = "Tailoring", false, 0
local T = C_TradeSkillUI
T.GetBaseProfessionInfo = function() return { professionName = open, skillLevel = 50, maxSkillLevel = 75 } end
local ids = T.GetAllRecipeIDs
T.GetAllRecipeIDs = function() return ready and ids() or {} end
open = "First Aid"; M.Run(10); M.Fire("TRADE_SKILL_SHOW"); M.Run(0.6)
check("window open, recipes not there yet", not real["First Aid"])
ready = true; M.Run(1)
check("read as soon as they are, without another event", real["First Aid"] and #real["First Aid"].recipes == 7)
real["First Aid"] = nil
GetProfessions = function() return 1, nil, nil, 4, 5, 6 end
local lines = { [1] = { "Tailoring", 197 }, [4] = { "Fishing", 356 }, [5] = { "Cooking", 185 }, [6] = { "First Aid", 129 } }
GetProfessionInfo = function(i) return lines[i][1], 0, 1, 75, 0, 0, lines[i][2] end
T.OpenTradeSkill = function(line) calls = calls + 1; if calls == 1 then for _, l in pairs(lines) do if l[2] == line then open = l[1] end end end end
T.CloseTradeSkill = function() open = "" end
ns.UpdateAll(); M.Run(30)
check("the game opens only one per press: the one never read comes first, the rest is named", real["First Aid"] and M.Printed("didn't open: .*Cooking"), calls)
calls = 0; real.Cooking.scanned = 1; real.Tailoring.scanned = time() + 5; ns.UpdateAll(); M.Run(30)
check("the next press reads the next one", #real.Cooking.recipes == 7)
io.write("from TSM\n")
local function Craft(prof, who) return { profession = prof, name = "R", itemString = "i:4", numResult = 2, mats = { ["i:2"] = 3, ["i:1"] = 1 }, players = who } end
local first = me:match("^[^-]+")
TradeSkillMasterDB = {
    ["s@" .. first .. " Lastname - Alliance - Normal@internalData@playerProfessions"] = { Poisons = { level = 5, maxLevel = 75 } },
    ["f@Alliance - Normal@internalData@crafts"] = { ["c:900"] = Craft("Poisons", { [first .. " Lastname"] = {} }), ["c:901"] = Craft("Cooking", { [first .. " Lastname"] = {} }), ["c:902"] = Craft("Cooking", { ["Stranger X"] = {} }) },
    ["f@Horde - Hardcore@internalData@crafts"] = { ["c:903"] = Craft("Alchemy", { [first .. " Lastname"] = {} }) } }
M.Fire("PLAYER_LOGIN"); M.Run(1)
real = ns.Char().professions
local x = real.Poisons
check("a profession not read yet comes from TSM", x and x.rank == 5 and x.recipes[1].output == 4 and x.recipes[1].reagents[1].id == 1 and x.recipes[1].maxMade == 2)
check("its heading comes from another character's reading or the game", (function()
    GreedyGoblinDB.chars.Alt = { professions = { Poisons = { recipes = { { id = 900, name = "R", reagents = {}, group = "Vials", groupAt = 7 } } } } }
    T.GetRecipeInfo = function() end
    ns.FillHeadings(); GreedyGoblinDB.chars.Alt = nil
    return x.recipes[1].group == "Vials" and x.recipes[1].groupAt == 7 end)())
check("what was read stays, other realms and strangers are left out", #real.Cooking.recipes == 7 and not real.Alchemy)
ns.Char().professions = {}; p.Refresh()
M.Run(25); p.Refresh()
check("no recipes known: says what to do", #p.list.data == 0 and p.list.empty:GetText():find("profession window"))

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
