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

local function FinishUpdate(scanned)
    ns.updating = false
    pcall(ns.ScanInventory)
    pcall(ns.RefreshPrices)
    print(string.format("|cff33ff99Greedy Goblin|r update done: %d profession(s) scanned.", scanned))
    print("Bank / AH prices: open the bank and do an Auctionator scan yourself if they are stale.")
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
    if #queue == 0 then FinishUpdate(0) return end
    ns.updating = true
    local scanned, i = 0, 0

    local function Next()
        i = i + 1
        ns.profIndex, ns.profTotal = math.min(i, #queue), #queue
        local p = queue[i]
        if not p then
            if T.CloseTradeSkill then pcall(T.CloseTradeSkill) end
            return FinishUpdate(scanned)
        end
        if not pcall(T.OpenTradeSkill, p.line) then return Next() end
        local tries = 0
        local function Wait()
            tries = tries + 1
            local base = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
            local ready = base and (base.professionID == p.line or base.professionName == p.name)
                and #(T.GetAllRecipeIDs() or {}) > 0
            if ready then
                local ok, res = pcall(ScanModern)
                if ok and res then scanned = scanned + 1 end
            end
            if ready or tries >= 16 then -- ~4 s max per profession (gathering ones have no recipes)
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
local lastRead, lastProf = 0, nil
local function ReadAlong()
    local T = C_TradeSkillUI
    if ns.updating or not T or (T.IsTradeSkillReady and not T.IsTradeSkillReady()) then return end
    local base = T.GetBaseProfessionInfo and T.GetBaseProfessionInfo()
    local prof = base and base.professionName
    if prof == lastProf and GetTime() - lastRead < 5 then return end   -- the list also changes after every craft
    lastRead, lastProf = GetTime(), prof
    pcall(ScanModern, true)
end
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE" }) do ns.On(e, function() ns.Soon(ReadAlong) end) end
