-- Tests for the Skill-up tab (Skillup.lua) and the recipe list (Recipes.lua). Run from the repo root.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
for id, n in pairs({ "Cloth", "Thread", "Belt", "Hat", "Robe", "Pattern: Robe", "Cap" }) do M.items[id] = { name = n, sell = 1, commodity = id < 3 } end
local tsm = { DBMarket = { 100, 10, 50, 50, 50, 500, 50 }, DBMinBuyout = { 100, 10, 50, 50, 50, 500, 50 }, VendorBuy = {}, DBRegionSaleRate = { [5] = 0.9 }, DBRegionSoldPerDay = { [5] = 100 } }
TSM_API = { GetCustomPriceValue = function(src, s)
    local id = tonumber(s:match("%d+")); local name, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[name or src] and tsm[name or src][id]
    return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }
local ns = M.Load("addon/GreedyGoblin", { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Crafting.lua", "ProfWindow.lua", "Recipes.lua", "Skillup.lua", "Browse.lua", "Alerts.lua", "BagMarks.lua", "Tooltip.lua", "Switch.lua", "Commands.lua" })
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)

io.write("the recipe list\n")
local count, bad = 0, nil
for _, prof in ipairs({ "Alchemy", "Blacksmithing", "Cooking", "Enchanting", "Engineering", "First Aid", "Leatherworking", "Mining", "Tailoring" }) do
    for _, r in ipairs(ns.RecipeBook(prof) or {}) do
        count = count + 1
        if not r.id or r.name == "" or #r.reagents == 0 or r.grey < r.yellow or (r.source == "p") ~= (#r.patterns > 0) then bad = bad or r.name or "?" end
    end
end
check("every line can be read", count > 2000 and not bad, tostring(count) .. " " .. tostring(bad))
local by = {}; for _, r in ipairs(ns.RecipeBook("Leatherworking")) do by[r.id] = r end
check("a pattern a merchant sells", by[10509].patterns[1].price == 3500 and by[10509].Alliance:find("Feralas") and by[10509].learn == 180)
check("a trainer's recipe", by[10507].source == "t" and by[10507].learn == 180 and by[10507].yellow == 200 and by[10507].grey == 220)
check("a specialist's recipe is not suggested", by[10619].source == "-")
for _, r in ipairs(ns.RecipeBook("Tailoring")) do if r.id == 18560 then check("made once in some days: left out", r.source == "c") end end

io.write("the chance of a point\n")
local h = by[10507]
check("certain, falling, none", ns.SkillChance(h, 199) == 1 and ns.SkillChance(h, 200) == 1 and ns.SkillChance(h, 210) == 0.5 and ns.SkillChance(h, 220) == 0)

io.write("the plan\n")
ns.RecipeText.Knitting = table.concat({
    "1|Belt|3||1:1|1|20|40||t|||", "2|Hat|4||1:3|10|50|70||t|||", "3|Robe|5||1:1,2:1|20|60|80||p|6:20:0||",
    "4|Cap|7||99:1|1|90|100||t|||", "5|Secret|3||2:1|1|90|100||-|||", "6|Weekly|3||2:1|1|90|100||c|||" }, "\n")
local me = ns.charKey
local function R(id, out, mats) return { id = id, name = "r" .. id, output = out, reagents = mats, minMade = 1, maxMade = 1 } end
ns.Char().professions.Knitting = { rank = 10, maxRank = 75, scanned = 1, recipes = { R(1, 3, { { id = 1, qty = 1 } }) } }
local p = ns.SkillPlan(me, "Knitting", 50, true)
check("only what is known: belts until they are grey, then nothing", #p.steps == 2 and p.steps[1].r.id == 1 and p.steps[1].to == 40 and not p.steps[2].r and p.gap, #p.steps)
local want = 10; for s = 20, 39 do want = want + 20 / (40 - s) end
check("crafts: one a point, more when it is yellow", p.steps[1].n == math.ceil(want), p.steps[1].n)
check("materials for all of them", p.steps[1].cost == p.steps[1].n * 100, p.steps[1].cost)
p = ns.SkillPlan(me, "Knitting", 50)
local pat; for _, s in ipairs(p.steps) do if s.r.id == 3 then pat = pat or s end end
check("the pattern pays for itself", pat and pat.get and pat.get.ah and pat.get.cost == 500 and p.learn == 500 and not p.gap)
check("not before the skill it needs", pat.from >= 20, pat.from)
for _, s in ipairs(p.steps) do if s.r.id > 3 then bad = s.r.id end end
check("no unknown price, no secret, no weekly ones", not bad, bad)
tsm.DBMinBuyout[6] = 900000
p = ns.SkillPlan(me, "Knitting", 50); local dear; for _, s in ipairs(p.steps) do if s.r.id == 3 then dear = true end end
check("a pattern that costs more than it saves is left alone", not dear and p.trainer)
tsm.DBMinBuyout[6] = 500
check("already there", #ns.SkillPlan(me, "Knitting", 10).steps == 0)
p = ns.SkillPlan(me, "Knitting", 50)
check("results: only as many at the auction house as sell in a few days", p.back > 0 and p.back < p.crafts * 48, p.back)

io.write("the tab\n")
M.Fire("AUCTION_HOUSE_SHOW"); M.Run(1)
local win = GreedyGoblinAHFrame
if not win then for _, f in ipairs(M.frames) do if rawget(f, "pages") then win = f end end end
local ok, err = pcall(ns.SelectAHPage, "skillup"); check("opens", ok, err)
local t = win.pages.skillup
check("shows the way up to 300", t.plan and t.who.label:GetText():find("Knitting 10") and #t.list.data == #t.plan.steps, t.who.label:GetText())
t.to:Click(); check("the target can be picked", M.menu["To 50"] and M.menu["To 25"]); M.menu["To 50"]()
check("to 50", t.target == 50 and t.plan.target == 50 and t.plan.steps[#t.plan.steps].to == 50)
t.only:Click(); check("only what is known", t.known and not t.plan.steps[#t.plan.steps].r); t.only:Click()
local at; for i, s in ipairs(t.plan.steps) do if s.get and s.get.ah then at = i end end
t.list.rows[at]:Click(); check("a click marks a step", t.sel == at and t.title:GetText():find("Robe"), t.title:GetText())
t.queue:Click()
local q, ids = ns.TradeQueue(), {}; for _, s in ipairs(q.steps) do ids[s.id] = s.qty end
check("its materials and the pattern go into the queue", ids[6] == 1 and ids[1] == t.plan.steps[at].n and ids[2] == t.plan.steps[at].n, ids[1])
check("and the crafts into the craft queue", ns.Crafts(3) == t.plan.steps[at].n, ns.Crafts(3))
t.queue:Click(); check("pressed again: not twice", ns.Crafts(3) == t.plan.steps[at].n, ns.Crafts(3))
GetProfessions = function() return 1 end; GetProfessionInfo = function() return "Knitting", 0, 30, 75 end
t.Refresh(); check("skill went up: the plan starts there", t.plan.rank == 30 and t.plan.steps[1].from == 30)
ns.RecipeBook("Knitting")[2].output = nil
check("something that makes no item", ns.QueueStep({ who = me }, { n = 2, r = { id = 2, name = "x", minMade = 1, maxMade = 1, reagents = { { id = 1, qty = 1 } } } }) ~= nil)
ns.Char().professions = {}; GetProfessions = nil; t.pick = false; t.Refresh()
check("nothing known: says what to do", t.plan == false and t.list.empty:GetText():find("profession window"))

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
