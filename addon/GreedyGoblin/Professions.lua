-- Greedy Goblin: known recipes, read when a profession window opens, or all at once by "Read my recipes" / /goblin update
local _, ns = ...
local Char = ns.Char

---------------------------------------------------------------------------
-- Professions
---------------------------------------------------------------------------
-- Modern profession window (WoW Forever uses this, like Mastercraft's ScanModern)
local DIFFICULTY = { [0] = "optimal", "medium", "easy", "trivial" }

local function ScanModern(quiet)
    local T = C_TradeSkillUI
    if T.IsNPCCrafting and T.IsNPCCrafting() then return end
    if (T.IsTradeSkillLinked and T.IsTradeSkillLinked()) or (T.IsTradeSkillGuild and T.IsTradeSkillGuild()) then return end
    local base = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
    local prof = base and base.professionName
    if not prof or prof == "" then return end
    local recipes, groups = {}, {}
    for _, id in ipairs(T.GetAllRecipeIDs() or {}) do
        local info = T.GetRecipeInfo(id)
        if info and info.name and info.learned then
            local r = { id = id, name = info.name, difficulty = DIFFICULTY[info.relativeDifficulty], reagents = {},
                        minMade = 1, maxMade = 1 }
            -- the heading the game lists it under
            local cat = info.categoryID
            if cat and groups[cat] == nil then
                local ok, c = pcall(T.GetCategoryInfo, cat)
                groups[cat] = ok and type(c) == "table" and c.name and { c.name, c.uiOrder } or false
            end
            if cat and groups[cat] then r.group, r.groupAt = groups[cat][1], groups[cat][2] end
            local schematic = T.GetRecipeSchematic and T.GetRecipeSchematic(id, false)
            if schematic then
                r.output = schematic.outputItemID
                if schematic.quantityMin and schematic.quantityMin > 0 then r.minMade = schematic.quantityMin end
                r.maxMade = (schematic.quantityMax and schematic.quantityMax > 0) and schematic.quantityMax or r.minMade
                for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
                    local basic = not Enum.CraftingReagentType or slot.reagentType == Enum.CraftingReagentType.Basic
                    local reagent = slot.reagents and slot.reagents[1]
                    if basic and reagent and reagent.itemID then
                        table.insert(r.reagents, { id = reagent.itemID, qty = slot.quantityRequired or 1 })
                    end
                end
            end
            if T.GetRecipeCooldown then
                local ok, cd = pcall(T.GetRecipeCooldown, id)
                if ok then r.cooldown = cd end
            end
            table.insert(recipes, r)
        end
    end
    if #recipes == 0 then return end
    -- skill level: the child profession line has it on modern clients
    local rank, maxRank = base.skillLevel, base.maxSkillLevel
    if T.GetChildProfessionInfo then
        local ok, child = pcall(T.GetChildProfessionInfo)
        if ok and child and child.skillLevel and child.skillLevel > 0 then rank, maxRank = child.skillLevel, child.maxSkillLevel end
    end
    local before = Char().professions[prof]
    Char().professions[prof] = { rank = rank, maxRank = maxRank, recipes = recipes, scanned = time() }
    if not quiet or not before or #before.recipes ~= #recipes then print(string.format("|cff33ff99Greedy Goblin|r scanned %s: %d recipes", prof, #recipes)) end
    pcall(ns.CountBankMaterials)
    if ns.CraftingChanged then ns.CraftingChanged() end
    return true
end

---------------------------------------------------------------------------
-- /goblin update: open every profession window in turn, scan it, close it,
-- then offer a reload so the game writes the data to disk.
-- (Bank and auction house need their NPC, so those can't be opened from here.)
---------------------------------------------------------------------------
local function ProfessionLines()
    local lines = {}
    if not (GetProfessions and GetProfessionInfo) then return lines end
    local idx = { GetProfessions() }
    for i = 1, 6 do
        if idx[i] then
            local name, _, _, _, _, _, line = GetProfessionInfo(idx[i])
            if line and line ~= 356 then -- 356 = Fishing, no recipe window
                table.insert(lines, { line = line, name = name })
            end
        end
    end
    return lines
end

ns.ProfessionLines = ProfessionLines
local tried = {}   -- profession = when it was last opened from here
local function FinishUpdate(scanned, missed)
    ns.updating = false
    pcall(ns.ScanInventory)
    pcall(ns.RefreshPrices)
    print(string.format("|cff33ff99Greedy Goblin|r update done: %d profession(s) scanned.", scanned))
    if missed and #missed > 0 then
        -- the game may open only one per click: the next press starts with these
        print("The game didn't open: " .. table.concat(missed, ", ") .. ". Press again, or open them yourself: they are read then.")
        return
    end
    StaticPopup_Show("GREEDYGOBLIN_SAVE")
end

function ns.UpdateAll()
    local T = C_TradeSkillUI
    if ns.updating then return print("Greedy Goblin: update already running") end
    if InCombatLockdown() then return print("Greedy Goblin: not in combat") end
    if not (T and T.OpenTradeSkill) then
        return print("Greedy Goblin: this client can't open professions from an addon - open them by hand")
    end
    local queue = ProfessionLines()
    -- never read, or longest ago, first
    local function Age(p)
        local known = Char().professions[p.name]
        return math.max(known and known.scanned or 0, tried[p.name] or 0)
    end
    table.sort(queue, function(a, b)
        local x, y = Age(a), Age(b)
        if x ~= y then return x < y end
        return a.line < b.line
    end)
    if #queue == 0 then FinishUpdate(0) return end
    ns.updating = true
    local scanned, i, missed = 0, 0, {}

    local function Next()
        i = i + 1
        ns.profIndex, ns.profTotal = math.min(i, #queue), #queue
        local p = queue[i]
        if not p then
            if T.CloseTradeSkill then pcall(T.CloseTradeSkill) end
            return FinishUpdate(scanned, missed)
        end
        if not pcall(T.OpenTradeSkill, p.line) then table.insert(missed, p.name) return Next() end
        local tries, opened = 0, false
        local function Wait()
            tries = tries + 1
            local base = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
            opened = opened or base and (base.professionID == p.line or base.professionName == p.name) or false
            local ready = opened and #(T.GetAllRecipeIDs() or {}) > 0
            if ready then
                local ok, res = pcall(ScanModern)
                if ok and res then scanned = scanned + 1 end
            end
            if ready or tries >= 16 then -- ~4 s max per profession (gathering ones have no recipes)
                if opened then tried[p.name] = time() else table.insert(missed, p.name) end
                if T.CloseTradeSkill then pcall(T.CloseTradeSkill) end
                C_Timer.After(0.3, Next)
            else
                C_Timer.After(0.25, Wait)
            end
        end
        C_Timer.After(0.25, Wait)
    end
    print("|cff33ff99Greedy Goblin|r updating " .. #queue .. " profession(s)...")
    Next()
end

-- a profession window was opened (the game's or another addon's), or a recipe learned: read it along
local lastRead, lastProf, waiting, again = 0, nil, false, false
local function ReadAlong(tries)
    local T = C_TradeSkillUI
    if ns.updating or not T then return end
    -- the window opens before its recipes are there: look again shortly
    local function Later()
        tries = (tries or 0) + 1
        if waiting or tries > 6 then return end
        waiting = true
        C_Timer.After(0.5, function() waiting = false; ReadAlong(tries) end)
    end
    if T.IsTradeSkillReady and not T.IsTradeSkillReady() or T.IsDataSourceChanging and T.IsDataSourceChanging() then return Later() end
    local base = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
    local prof = base and base.professionName
    if prof == lastProf and GetTime() - lastRead < 5 then      -- the list also changes after every craft: read once more when it calms down
        if not again then again = true; C_Timer.After(5, function() again = false; ReadAlong() end) end
        return
    end
    if #(T.GetAllRecipeIDs() or {}) == 0 then return Later() end
    local ok, read = pcall(ScanModern, true)
    if ok and read then lastRead, lastProf = GetTime(), prof end
end
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE" }) do ns.On(e, function() ns.Soon(ReadAlong) end) end

---------------------------------------------------------------------------
-- Professions not read here yet: TSM remembers the recipes of every character it saw (without skill colours and headings).
-- Reading the profession window replaces this.
---------------------------------------------------------------------------
local function FillFromTSM()
    local db = TradeSkillMasterDB
    if type(db) ~= "table" then return end
    local function Same(key, player) return key == player or key == player:match("^%S+") end   -- TSM adds the last name
    -- this character's faction and realm, the way TSM names them
    local here, ranks = nil, {}
    for key, list in pairs(db) do
        local player, scope = tostring(key):match("^s@(.-) %- (%a+ %- .+)@internalData@playerProfessions$")
        if player and type(list) == "table" then
            ranks[scope] = ranks[scope] or {}
            ranks[scope][player] = list
            if Same((ns.charKey:match("^[^-]+")), player) then here = scope end
        end
    end
    local crafts = here and db["f@" .. here .. "@internalData@crafts"]
    if type(crafts) ~= "table" then return end
    local found = {}
    for key, c in pairs(crafts) do
        local id, output = tonumber(tostring(key):match("^c:(%d+)$")), tonumber(tostring(c.itemString):match("^i:(%d+)"))
        if id and output and c.profession and c.name then
            local r = { id = id, name = c.name, output = output, minMade = c.numResult or 1, maxMade = c.numResult or 1, reagents = {} }
            for m, qty in pairs(c.mats or {}) do
                local item = tonumber(tostring(m):match("^i:(%d+)"))
                if not item then r = nil break end
                table.insert(r.reagents, { id = item, qty = qty })
            end
            if r then
                table.sort(r.reagents, function(a, b) return a.id < b.id end)
                for player in pairs(c.players or {}) do
                    found[player] = found[player] or {}
                    found[player][c.profession] = found[player][c.profession] or {}
                    table.insert(found[player][c.profession], r)
                end
            end
        end
    end
    for key, char in pairs(GreedyGoblinDB.chars) do
        char.professions = char.professions or {}
        for player, profs in pairs(found) do
            if Same((key:match("^[^-]+")), player) then
                for prof, recipes in pairs(profs) do
                    local old, rank = char.professions[prof], ranks[here][player] and ranks[here][player][prof] or {}
                    if not old or old.from == "TSM" then
                        table.sort(recipes, function(a, b) return a.id < b.id end)
                        char.professions[prof] = { rank = rank.level, maxRank = rank.maxLevel, recipes = recipes, scanned = 0, from = "TSM" }
                    end
                end
            end
        end
    end
end
-- the game's headings for recipes that came without one: from another character's reading, or from the game when it tells
function ns.FillHeadings()
    local T, known, missing = C_TradeSkillUI, {}, {}
    for _, c in pairs(GreedyGoblinDB.chars or {}) do
        for _, p in pairs(c.professions or {}) do
            for _, r in ipairs(p.recipes or {}) do
                if r.group then known[r.id] = r else table.insert(missing, r) end
            end
        end
    end
    for _, r in ipairs(missing) do
        local from = known[r.id]
        if from then r.group, r.groupAt = from.group, from.groupAt
        elseif T and T.GetRecipeInfo and T.GetCategoryInfo then
            local ok, info = pcall(T.GetRecipeInfo, r.id)
            local cat = ok and type(info) == "table" and info.categoryID
            local fine, c = pcall(T.GetCategoryInfo, cat or 0)
            if cat and fine and type(c) == "table" and c.name and c.name ~= "" then r.group, r.groupAt = c.name, c.uiOrder end
        end
    end
end
ns.On("PLAYER_LOGIN", function() pcall(FillFromTSM) end)
