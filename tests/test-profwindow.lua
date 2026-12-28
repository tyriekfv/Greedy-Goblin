-- Tests for the profession window (ProfWindow.lua). Run from the repo root.
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
M.items[1] = { name = "Cloth", sell = 10, commodity = true }
M.items[3] = { name = "Bolt", sell = 20, commodity = true }
M.items[4] = { name = "Bag", sell = 100, classID = 1 }
M.items[8] = { name = "Dust", sell = 5, commodity = true }
local tsm = { DBMarket = { [1] = 20, [3] = 100, [4] = 1000, [8] = 50 }, DBRegionSaleRate = { [4] = 0.8 }, DBRegionSoldPerDay = { [4] = 40 } }
TSM_API = { GetCustomPriceValue = function(src, s)
    local id = tonumber(s:match("%d+")); local name, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[name or src] and tsm[name or src][id]
    return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }
local ns = M.Load("addon/GreedyGoblin", { "Core.lua", "Inventory.lua", "Prices.lua", "Endings.lua", "Professions.lua", "MarketScan.lua", "LiveScan.lua", "AhLog.lua",
    "Ledger.lua", "Plan.lua", "Limits.lua", "Trade.lua", "Planner.lua", "UI.lua", "AHFrame.lua", "Pages.lua", "Crafting.lua", "ProfWindow.lua", "Recipes.lua", "Skillup.lua", "Browse.lua", "Alerts.lua", "BagMarks.lua", "Tooltip.lua", "Switch.lua", "Commands.lua" })
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)

-- the game: its window, and a profession that can be opened
local function Frame(shown)
    local f = { shown = shown, scale = 0.9, alpha = 1, locked = false }
    function f:IsShown() return self.shown end
    function f:GetScale() return self.scale end
    function f:SetScale(s) self.scale = s end
    function f:GetAlpha() return self.alpha end
    function f:IsProtected() return self.locked end
    return f
end
ProfessionsFrame = Frame(true)
ProfessionsFrame.BookPage = Frame(false)
Enum.CraftingReagentType = { Basic = 1 }
local books = {
    Tailoring = { [101] = { "Bolt", 3, { { 1, 2 } } }, [102] = { "Bag", 4, { { 3, 3 } } } },
    Enchanting = { [106] = { "Enchant Boots", nil, { { 8, 2 } } } }, Skinning = { [109] = { "Skinning", nil, {} } } }
local open, crafts, bags, met, cd, linked, left = nil, {}, { [1] = 7, [8] = 4 }, true, nil, false, 0
C_Item = C_Item or {}
C_Item.GetItemCount = function(id) return bags[id] or 0 end
local T = {}
C_TradeSkillUI = T
T.IsTradeSkillReady = function() return true end
T.IsTradeSkillLinked = function() return linked end
T.GetBaseProfessionInfo = function() return open and { professionName = open, skillLevel = 130, maxSkillLevel = 150 } end
T.GetAllRecipeIDs = function() local o = {}; for id in pairs(books[open] or {}) do o[#o + 1] = id end; return o end
T.GetCategoryInfo = function() return { name = "Things", uiOrder = 1 } end
T.GetRecipeInfo = function(id) local r = books[open] and books[open][id]; return r and { categoryID = 1, name = r[1], learned = true, relativeDifficulty = 0, numAvailable = 0 } end
T.GetRecipeSchematic = function(id) local r = books[open][id]; local s = { outputItemID = r[2], quantityMin = 1, quantityMax = 1, reagentSlotSchematics = {} }
    for _, g in ipairs(r[3]) do table.insert(s.reagentSlotSchematics, { reagentType = 1, quantityRequired = g[2], reagents = { { itemID = g[1] } } }) end; return s end
T.GetRecipeRequirements = function() return { { name = "Loom", met = met } } end
T.GetRecipeCooldown = function() return cd end
T.GetRemainingRecasts = function() return left end
T.StopRecipeRepeat = function() left = 0 end
T.CraftRecipe = function(id, n) table.insert(crafts, { id, n }) end
T.CloseTradeSkill = function() open = nil; ProfessionsFrame.shown = false; M.Fire("TRADE_SKILL_CLOSE") end
GetProfessions = function() return 1, 2 end
GetProfessionInfo = function(i) return i == 1 and "Tailoring" or "Enchanting", 0, 130, 150, 0, 0, i == 1 and 197 or 333 end
local function Open(prof) open = prof; ProfessionsFrame.shown = true; M.Fire("TRADE_SKILL_SHOW"); M.Fire("TRADE_SKILL_LIST_UPDATE"); M.Run(2) end
T.OpenTradeSkill = function(line) Open(line == 197 and "Tailoring" or "Enchanting") end
local function Win() for _, f in ipairs(M.frames) do if rawget(f, "profs") then return f end end end
local function Shown() local w = Win(); return w and w:IsShown() or false end
local function Page() for _, f in ipairs(M.frames) do if rawget(f, "create") and rawget(f, "cardRecipe") then return f end end end
local function Pick(p, id) for _, r in ipairs(p.list.rows) do if type(r.entry) == "table" and r.entry.r and r.entry.r.id == id then r:Click() return true end end end

io.write("opening\n")
Open("Tailoring")
local w, p = Win(), Page()
check("opens with a profession", Shown() and p, M.printed[#M.printed])
check("the game's window is out of sight, still open", ProfessionsFrame.scale < 0.01 and ProfessionsFrame.shown)
check("name and skill", w.title:GetText():find("Tailoring") and w.title:GetText():find("130 / 150"), w.title:GetText())
check("your professions on top", w.profs[1]:IsShown() and w.profs[2]:IsShown() and not w.profs[3]:IsShown())
check("nothing is crafted by itself", #crafts == 0)

io.write("creating\n")
check("pick", Pick(p, 101) and p.title:GetText() == "Bolt", p.title:GetText())
check("7 cloth: 3 bolts", p.all.label:GetText() == "Create all (3)", p.all.label:GetText())
p.create:Click(); check("one press, one request", #crafts == 1 and crafts[1][1] == 101 and crafts[1][2] == 1)
check("it shows in the craft queue", ns.Crafts(101) == 1 and p.tabMine.label:GetText() == "Craft queue (1)", p.tabMine.label:GetText())
p.all:Click(); check("create all", #crafts == 2 and crafts[2][2] == 3 and ns.Crafts(101) == 3, ns.Crafts(101))
M.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 101); M.Fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "guid", 101); M.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 999)
check("every one made counts down", ns.Crafts(101) == 2, ns.Crafts(101))
M.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 101); M.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 101); M.Run(1); check("all made: off the queue", #ns.MyCrafts() == 0)
p.plus:Click(); check("+ is one more", p.n == 2 and p.count:GetText() == "2", p.n)
local function Type(t) p.count:SetText(t); p.count._scripts.OnTextChanged(p.count) end
Type("7"); check("any number can be typed", p.n == 7 and p.create.label:GetText() == "Create 7", p.create.label:GetText())
p.plus:Click(); check("and + goes on from there", p.n == 8 and p.count:GetText() == "8", p.n)
Type(""); check("empty while typing: the last one stays", p.n == 8); Type("0"); check("never none", p.n == 8)
IsShiftKeyDown = function() return true end; p.plus:Click(); check("Shift: ten more", p.n == 18, p.n); IsShiftKeyDown = nil
Type("5")
check("more than the materials allow: says so", p.n == 5 and p.note:GetText():find("enough for 3"), p.note:GetText())
p.create:Click(); check("and is not sent", #crafts == 2)
for _ = 1, 5 do p.less:Click() end
met = false; p.Refresh(); check("says what is needed", p.note:GetText():find("Loom"), p.note:GetText()); met = true
cd = 7200; p.Refresh(); check("cooldown", p.note:GetText():find("2 h"), p.note:GetText()); cd = nil
Pick(p, 102); check("no materials: points to the queue", p.note:GetText():find("to the queue"), p.note:GetText())
p.create:Click(); check("not sent either", #crafts == 2)
p.now:Click(); local n = 0; for _, x in ipairs(p.list.data) do if x.r then n = n + 1 end end
check("can make now", n == 1, n); p.now:Click()
bags[3] = 6; M.Fire("BAG_UPDATE_DELAYED"); M.Run(1); Pick(p, 102)
check("follows the bags", p.all.label:GetText() == "Create all (2)", p.all.label:GetText())
local function Tick() w._scripts.OnUpdate(w, 1) end
left = 2; Tick(); check("running: count and Stop", w.info:GetText():find("2 left") and p.stop:IsShown(), w.info:GetText())
p.stop:Click(); Tick(); check("stopped", left == 0 and not p.stop:IsShown())
ns.MyCrafts()[1] = nil

io.write("the craft queue\n")
ns.AddCraft(102, 5); ns.AddCraft(101, 2); p.tabMine:Click()
check("says what comes next", p.say:GetText():find("Next: 2 x Bag"), p.say:GetText())
local before = #crafts
p.next:Click(); check("create next: as many as the materials allow, one request", #crafts == before + 1 and crafts[#crafts][1] == 102 and crafts[#crafts][2] == 2 and ns.Crafts(102) == 5)
left = 2; Tick(); p.next:Click(); check("not while something is being made", #crafts == before + 1 and p.halt:IsShown() and not p.clear:IsShown())
p.mine[2]:Click(); check("a click on a line shows its recipe", p.side == "recipe" and p.title:GetText() == "2 x Bolt" and p.create.label:GetText() == "Queue 2", p.title:GetText())
p.create:Click(); check("create while crafting: it waits in the queue", #crafts == before + 1 and ns.Crafts(101) == 4, ns.Crafts(101))
left = 0; Tick(); check("then Create again", p.create.label:GetText() == "Create 2", p.create.label:GetText())
bags[3] = 0; M.Fire("BAG_UPDATE_DELAYED"); M.Run(1); p.tabMine:Click(); check("skips what can't be made", p.say:GetText():find("Bolt"), p.say:GetText())
T.CloseTradeSkill(); p.side = "recipe"; w.prof = false; Open("Tailoring"); check("opens on the queue when something waits", p.side == "mine")
p.clear:Click(); p.tabRecipe:Click(); p.n = 1; p.Refresh()
io.write("size\n")
do
    local at, mx, my = nil, 1000, 100
    UIParent.GetEffectiveScale = function() return 1 end
    UIParent.GetWidth, UIParent.GetHeight = function() return 1920 end, function() return 1080 end
    w.GetEffectiveScale = function(self) return self._scale end
    w.GetLeft, w.GetTop = function() return 100 / w._scale end, function() return 1000 / w._scale end
    GetCursorPosition = function() return mx, my end
    rawset(w, "SetPoint", function(_, point, _, rel, x, y) at = { point, rel, x, y } end)
    w._scale = 1
    w.grip._scripts.OnMouseDown(w.grip, "LeftButton"); mx, my = 1180, -80; w.grip._scripts.OnUpdate(w.grip)
    check("dragging the corner: 20% further, 20% larger", w:GetScale() == 1.2 and ns.Settings().profSize == 120, w:GetScale())
    check("the top left corner stays", at[1] == "TOPLEFT" and math.abs(at[3] * 1.2 - 100) < 0.01 and math.abs(at[4] * 1.2 - 1000) < 0.01, at[3])
    mx, my = 5000, -4000; w.grip._scripts.OnUpdate(w.grip); check("never larger than the screen", w:GetScale() == 1.7, w:GetScale())
    mx, my = 110, 990; w.grip._scripts.OnUpdate(w.grip); check("nor too small to read", w:GetScale() == 0.6, w:GetScale())
    w.grip._scripts.OnMouseUp(w.grip); check("let go: it stops", w.grip._scripts.OnUpdate == nil)
    check("the main window keeps its own size", ns.UiScale() == 1.4 and ns.Settings().uiSize ~= 60, ns.UiScale())
    M.combat = true; w.grip._scripts.OnMouseDown(w.grip, "LeftButton"); check("not in combat", w.grip._scripts.OnUpdate == nil); M.combat = false
    rawset(w, "SetPoint", nil)
end
io.write("enchants\n")
w.profs[2]:Click(); M.Run(2)
check("the other profession", w.title:GetText():find("Enchanting") and p.title:GetText() == "Enchant Boots", p.title:GetText())
check("an enchant: the button says so, no Create all", p.create.label:GetText() == "Enchant" and not p.all:IsShown())
p.create:Click(); check("then the item is clicked", crafts[#crafts][1] == 106 and crafts[#crafts][2] == 1 and p.note:GetText():find("click the item"), p.note:GetText())
p.add:Click(); p.tabMine:Click()
check("an enchant in my crafts", p.mine[1].name:GetText() == "1 x Enchant Boots" and p.shop[1]:IsShown(), p.mine[1].name:GetText())
p.clear:Click(); p.tabRecipe:Click()
local ok, err = pcall(ns.CraftList, 1, "profit")
check("the Crafting tab still leaves enchants out", ok and select(2, ns.CraftList(1, "profit")) == 2, err)

io.write("the ways out\n")
w.other:Click(); check("other window: the game's is back", not Shown() and ProfessionsFrame.scale == 0.9, ProfessionsFrame.scale)
Open("Enchanting"); check("and stays while the profession is open", not Shown())
T.CloseTradeSkill(); Open("Tailoring"); check("the next time ours opens again", Shown())
w.close:Click(); check("X closes the profession", open == nil and not Shown() and ProfessionsFrame.scale == 0.9)
Open("Skinning"); check("nothing to craft: the game's window", not Shown() and ProfessionsFrame.scale == 0.9); T.CloseTradeSkill()
linked = true; Open("Tailoring"); check("another player's: the game's window", not Shown()); linked = false; T.CloseTradeSkill()
ns.updating = true; Open("Tailoring"); check("not while Read recipes opens them", not Shown()); ns.updating = false; T.CloseTradeSkill()
ns.Settings().profWindow = false; Open("Tailoring"); check("switched off", not Shown() and ProfessionsFrame.scale == 0.9); T.CloseTradeSkill(); ns.Settings().profWindow = true
ProfessionsFrame.alpha = 0; Open("Tailoring"); Tick()
check("another addon's window: said, and its hiding is left alone", Shown() and ProfessionsFrame.scale == 0.9 and w.hint:GetText():find("Another addon"), w.hint:GetText())
T.CloseTradeSkill(); ProfessionsFrame.alpha = 1
Open("Tailoring"); ProfessionsFrame.scale = 1; Tick(); check("the game sets its scale again: put away again", ProfessionsFrame.scale < 0.01)
ProfessionsFrame.BookPage.shown = true; Tick(); check("the game's overview of professions: ours steps aside", not Shown() and ProfessionsFrame.scale > 0.5, ProfessionsFrame.scale)
ProfessionsFrame.BookPage.shown = false; T.CloseTradeSkill(); ProfessionsFrame.scale = 0.9
ProfessionsFrame.locked, M.combat = true, true; Open("Tailoring"); check("locked in combat: the game's window", not Shown() and ProfessionsFrame.scale == 0.9); T.CloseTradeSkill()
M.combat = false; Open("Tailoring"); M.combat = true; T.CloseTradeSkill()
check("closed in combat: can't be put back yet", ProfessionsFrame.scale < 0.01)
M.combat = false; M.Fire("PLAYER_REGEN_ENABLED"); check("after the fight it is", ProfessionsFrame.scale == 0.9, ProfessionsFrame.scale)

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
