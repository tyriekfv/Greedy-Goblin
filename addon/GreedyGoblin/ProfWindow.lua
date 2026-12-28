-- Greedy Goblin: the profession window. Opens with a profession, in place of the game's window: the recipes and prices of the
-- Crafting tab (Crafting.lua) for the profession that is open, with Create buttons.
--
-- Like at the auction house the game's window must stay "shown" (hiding it closes the profession), so it is only scaled down to
-- nothing while ours is open. Left alone: when another addon has put it away already, in combat when it is locked, for
-- professions of other players, the guild or an NPC, and for those without recipes.
-- Crafting: one press = one request to the game (it makes as many as asked for), made in the click.
local _, ns = ...
local ui, Settings = ns.ui, ns.Settings
local C, W, H, Box, Text, FlatButton = ui.C, ui.W, ui.H, ui.Box, ui.Text, ui.FlatButton
local RED, GREY, GREEN = "|cffff8a65", "|cffaaaaaa", "|cff5fd38d"
local TINY = 0.001

local win, opener, p
local savedScale          -- the game's window is scaled down by us: its own scale
local others = false      -- another addon shows its own profession window
local stepped = false     -- "Other window" was pressed: stay away until the profession is closed

local function Game() return _G.ProfessionsFrame end
local function Locked(f) return InCombatLockdown() and f:IsProtected() end
local function BringBack()
    local f = Game()
    if not (f and savedScale) or Locked(f) then return end
    if (f:GetScale() or 1) < 0.01 then f:SetScale(savedScale) end
    savedScale = nil
end
local function PutAway()
    local f = Game()
    if not f then return end
    local scale = f:GetScale() or 1
    others = not savedScale and (scale < 0.01 or (f:GetAlpha() or 1) < 0.01)
    if others or scale < 0.01 or Locked(f) then return end
    savedScale = scale
    f:SetScale(TINY)
end
-- the game's overview of all professions is in the same window
local function BookOpen()
    local f = Game()
    return f and f.BookPage and f.BookPage:IsShown() or false
end

-- the open profession, when it is this character's own: name, skill, highest skill
local function Open()
    local T = C_TradeSkillUI
    if not (T and T.GetBaseProfessionInfo and T.CraftRecipe) then return end
    for _, no in ipairs({ "IsNPCCrafting", "IsTradeSkillLinked", "IsTradeSkillGuild" }) do if T[no] and T[no]() then return end end
    local base = T.GetBaseProfessionInfo()
    if not base or (base.professionName or "") == "" then return end
    local rank, most = base.skillLevel, base.maxSkillLevel
    local ok, child = pcall(T.GetChildProfessionInfo or error)
    if ok and type(child) == "table" and (child.skillLevel or 0) > 0 then rank, most = child.skillLevel, child.maxSkillLevel end
    return base.professionName, rank or 0, most or 0
end
-- read already, and nothing to craft in it (skinning, fishing...)
local function Empty(prof)
    local known = ns.Char().professions[prof]
    if not known then return false end
    for _, r in ipairs(known.recipes or {}) do if #r.reagents > 0 then return false end end
    return true
end

---------------------------------------------------------------------------
-- Crafting
---------------------------------------------------------------------------
local function Have(id)
    local Count = C_Item and C_Item.GetItemCount or GetItemCount
    return Count and Count(id, false, false, true) or 0
end
local function Info(id)
    local ok, info = pcall(C_TradeSkillUI.GetRecipeInfo, id)
    return ok and type(info) == "table" and info or {}
end
-- how many can be made now: the game's own count, else by what is in the bags
local function CanMake(r)
    local game = Info(r.id).numAvailable or 0
    if game > 0 then return game end
    local n
    for _, g in ipairs(r.reagents) do n = math.min(n or math.huge, math.floor(Have(g.id) / math.max(1, g.qty))) end
    return n or 0
end
local function IsEnchant(r) return not r.output or Info(r.id).isEnchantingRecipe == true end
-- why it can't be made now: a forge, a cooldown; nil = nothing in the way
local function Blocked(r)
    local T = C_TradeSkillUI
    local ok, list = pcall(T.GetRecipeRequirements or error, r.id)
    for _, q in ipairs(ok and type(list) == "table" and list or {}) do
        if q.met == false then return "You need: " .. tostring(q.name) end
    end
    local fine, cd = pcall(T.GetRecipeCooldown or error, r.id)
    if fine and type(cd) == "number" and cd > 0 then
        return "Ready again in " .. (cd >= 3600 and math.ceil(cd / 3600) .. " h" or math.ceil(cd / 60) .. " min")
    end
end
-- crafts left of the running series, the one being made included; 0 = nothing is being made
local function Running()
    local fine, casting = pcall(function() return UnitCastingInfo("player") ~= nil end)
    casting = fine and casting
    local ok, n = pcall(C_TradeSkillUI.GetRemainingRecasts or error)
    n = ok and tonumber(n) or 0
    return math.max(n, casting and 1 or 0)
end

-- what is made here is in the craft queue too, and counts down there; what a Stop leaves over stays in it
local function Craft(r, n)
    if n < 1 or CanMake(r) < n then return end
    local enchant = IsEnchant(r)
    if Running() > 0 then                     -- the game makes one thing at a time
        ns.AddCraft(r.id, n)
        p.msg = string.format("Still crafting: %d x %s waits in the craft queue.", n, r.name)
        return p.Refresh()
    end
    p.msg = enchant and "Now click the item you want to enchant." or false
    local ok, err = pcall(C_TradeSkillUI.CraftRecipe, r.id, n)
    if not ok then p.msg = RED .. "The game refused: " .. tostring(err) .. "|r"
    elseif not enchant then ns.SetCraft(r.id, math.max(n, ns.Crafts(r.id))) end
    p.Refresh()
end
local function CraftShown(n)
    local e = p.shown
    if e and Open() == e.prof then Craft(e.r, n) end
end
-- the first in the craft queue that this profession can make now: recipe, how many
local function NextInQueue()
    local prof = Open()
    local known, mine = {}, 0
    for _, r in ipairs(prof and ns.Char().professions[prof] and ns.Char().professions[prof].recipes or {}) do known[r.id] = r end
    for _, x in ipairs(ns.MyCrafts()) do
        local r = known[x.id]
        if r then
            mine = mine + 1
            local n = math.min(x.n, CanMake(r))
            if n > 0 and not Blocked(r) then return r, IsEnchant(r) and 1 or n, mine end
        end
    end
    return nil, 0, mine
end

local function Usable(b, on) if on then b:Enable() else b:Disable() end; b:SetAlpha(on and 1 or 0.4) end
local function AfterDraw(e)
    p.create:Show()
    if not e then for _, b in ipairs({ p.create, p.all, p.stop }) do b:Hide() end return end
    local can, why, enchant = CanMake(e.r), Blocked(e.r), IsEnchant(e.r)
    p.create.label:SetText(Running() > 0 and "Queue " .. (enchant and 1 or p.n) or enchant and "Enchant" or "Create " .. p.n)
    Usable(p.create, not why and can >= (enchant and 1 or p.n))
    p.all.label:SetText(string.format("Create all (%d)", can))
    Usable(p.all, not why and can > 0)
    if enchant then p.all:Hide() else p.all:Show() end
    if Running() > 0 and C_TradeSkillUI.StopRecipeRepeat then p.stop:Show() else p.stop:Hide() end
    p.note:SetText(why and RED .. why .. "|r" or p.msg or can == 0 and GREY .. "You don't have the materials. Add it to the queue to buy them.|r"
        or can < p.n and not enchant and GREY .. "Your materials are enough for " .. can .. ".|r" or "")
end

local function AfterMine()
    local r, n, mine = NextInQueue()
    local run = Running() > 0
    Usable(p.next, r and not run)
    if run then p.halt:Show(); p.clear:Hide() else p.halt:Hide() end
    if p.msg then return end
    if r then p.say:SetText(run and "" or string.format("Next: %d x %s.", n, r.name))
    elseif mine > 0 then p.say:SetText(GREY .. "The materials (or a tool) for the next craft are missing.|r") end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local ShowOurs, HideOurs
local function Header()
    local prof, rank, most = Open()
    if not prof then return end
    if win.prof ~= prof then
        win.prof, p.msg, p.sel, p.list.offset = prof, false, false, 0
        p.side = select(3, NextInQueue()) > 0 and "mine" or "recipe"     -- something waits for this profession: show it
    end
    win.title:SetText(prof .. "  " .. GREY .. rank .. " / " .. most .. "|r")
    win.skill:SetWidth(math.max(1, W * math.min(1, most > 0 and rank / most or 0)))
    local lines = ns.ProfessionLines()
    for i = #lines, 1, -1 do if Empty(lines[i].name) then table.remove(lines, i) end end      -- skinning: nothing to craft
    for i, b in ipairs(win.profs) do
        local x = lines[i]
        b.line = x and x.line or false
        if x then
            b.label:SetText(x.name)
            b.on = x.name == prof
            b.fill:SetColorTexture(unpack(b.on and C.hover or C.btn))
            b:Show()
        else b:Hide() end
    end
end
local function Status()
    local n, m = Running(), GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    win.info:SetText(n > 0 and GREEN .. "Crafting: " .. n .. " left|r" or "Prices from your market scan, " .. ns.AgoText(m and m.time))
    win.hint:SetText(others and "Another addon opens its profession window too. Turn that off in its settings to see only this one." or "")
    if n ~= win.running then win.running = n; p.Refresh() end
end
local function Refresh()
    if not (win and win:IsShown()) or not Open() then return end
    Header()
    p.Refresh()
    Status()
end

local function Create()
    local w = CreateFrame("Frame", "GreedyGoblinProfFrame", UIParent)
    w:Hide()
    w:SetSize(W, H)
    w:SetFrameStrata("HIGH")
    w:SetFrameLevel(1500)          -- above our auction house window
    w:SetToplevel(true)            -- a click brings it in front of other windows
    w:SetClampedToScreen(true)
    w:EnableMouse(true)
    w:SetMovable(true)
    w:RegisterForDrag("LeftButton")
    local edge = w:CreateTexture(nil, "BACKGROUND", nil, -8)
    edge:SetPoint("TOPLEFT", -1, 1)
    edge:SetPoint("BOTTOMRIGHT", 1, -1)
    edge:SetColorTexture(unpack(C.line))
    ui.Fill(w, C.bg)
    w:SetScript("OnDragStart", function(self) self:StartMoving() end)
    w:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint(1)
        Settings().profPos = { point, rel, x, y, self:GetScale() }
    end)

    local top = Box(w, C.bar, W, 34)
    top:SetPoint("TOPLEFT", 0, 0)
    w.title = Text(top, "GameFontNormal", 210)
    w.title:SetPoint("LEFT", 12, 0)
    w.skill = top:CreateTexture(nil, "ARTWORK")
    w.skill:SetPoint("BOTTOMLEFT", 0, 0)
    w.skill:SetSize(1, 2)
    w.skill:SetColorTexture(0.2, 0.8, 0.5, 1)
    w.profs = {}
    for i = 1, 5 do
        local b = FlatButton(top, "", 92, 22, function(self) if self.line then pcall(C_TradeSkillUI.OpenTradeSkill, self.line) end end)
        b:SetPoint("LEFT", 226 + (i - 1) * 96, 0)
        w.profs[i] = b
    end
    w.close = FlatButton(top, "X", 24, 24, function() HideOurs(); pcall(C_TradeSkillUI.CloseTradeSkill or error) end, "Closes the profession.", false, "Close")
    w.close:SetPoint("RIGHT", -6, 0)
    w.other = FlatButton(top, "Other window", 96, 24, function() stepped = true; HideOurs() end,
        "The game's own profession window, or that of another addon. The green Greedy Goblin button leads back.")
    w.other:SetPoint("RIGHT", w.close, "LEFT", -4, 0)

    local foot = Box(w, C.bar, W, 44)
    foot:SetPoint("BOTTOMLEFT", 0, 0)
    w.info = Text(foot, "GameFontHighlightSmall", 640)
    w.info:SetPoint("TOPLEFT", 12, -8)
    w.hint = Text(foot, "GameFontDisableSmall", 640)
    w.hint:SetPoint("TOPLEFT", 12, -25)
    local ah = FlatButton(foot, "Open Greedy Goblin", 150, 26, function() ns.ToggleAHWindow() end, "The main window with all tabs: trade queue, bags, sales...")
    ah:SetPoint("RIGHT", -22, 0)
    ns.AddGrip(w, "profSize", "profPos", W)

    p = ns.CreateCraftPage(w, { prof = Open, count = CanMake, have = Have, after = AfterDraw, mine = AfterMine })
    p:ClearAllPoints()
    p:SetPoint("TOPLEFT", 12, -44)
    local card = p.cardRecipe
    p.create = FlatButton(card, "", 130, 26, function() local e = p.shown; if e then CraftShown(IsEnchant(e.r) and 1 or p.n) end end,
        "Makes this many, one after the other.", true, "Create")
    p.create:SetPoint("BOTTOMRIGHT", -10, 10)
    p.all = FlatButton(card, "", 120, 26, function() local e = p.shown; if e then CraftShown(CanMake(e.r)) end end, "As many as your materials are enough for.", false, "Create all")
    p.all:SetPoint("RIGHT", p.create, "LEFT", -6, 0)
    p.stop = FlatButton(card, "Stop", 60, 26, function() pcall(C_TradeSkillUI.StopRecipeRepeat); Status() end, "Finishes the one being made, then stops.")
    p.stop:SetPoint("BOTTOMLEFT", 10, 10)
    p.next = FlatButton(p.cardMine, "Create next", 118, 24, function()
        local r, n = NextInQueue()
        if r and Running() == 0 then Craft(r, n) end
    end, "Makes the first craft of the queue that you have the materials for, as many as wanted. Press it again for the one after that.", true)
    p.next:SetPoint("BOTTOMLEFT", 98, 10)
    p.halt = FlatButton(p.cardMine, "Stop", 80, 24, function() pcall(C_TradeSkillUI.StopRecipeRepeat); Status() end, "Finishes the one being made, then stops. The rest stays in the queue.")
    p.halt:SetPoint("BOTTOMLEFT", 10, 10)
    p:Show()

    w.running, w.prof = 0, false
    local elapsed = 0
    w:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        if elapsed < 0.4 then return end
        elapsed = 0
        if BookOpen() then return HideOurs() end
        PutAway()                    -- the game or an addon may have given its window a new scale in the meantime
        Status()
    end)
    return w
end

local function Place() if win then ns.PlaceWindow(win, "profPos", 120, -120) end end
local size = ns.ApplySize
function ns.ApplySize() size(); Place() end

local function ShowOpener()
    local f = Game()
    if not (f and f:IsShown()) or BookOpen() then if opener then opener:Hide() end return end
    if not opener then
        opener = FlatButton(UIParent, "Greedy Goblin", 110, 24, function() stepped = false; ShowOurs(true) end, "Opens Greedy Goblin's profession window.", true)
        opener:SetFrameStrata("HIGH")
        opener:SetFrameLevel(1000)
    end
    opener:ClearAllPoints()
    opener:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 2)
    opener:Show()
end

-- asked: the button was pressed, whatever the setting says
function ShowOurs(asked)
    local prof = Open()
    if ns.updating or not prof or Empty(prof) or BookOpen() then return HideOurs() end
    if not asked and (stepped or not Settings().profWindow) then return ShowOpener() end
    local f = Game()
    if f and Locked(f) and not (win and win:IsShown()) then return end   -- in combat the game's window can't be put away
    if not win then
        local ok, w = pcall(Create)
        if not ok then return print("|cffff4444Greedy Goblin|r could not build its profession window: " .. tostring(w)) end
        win = w
    end
    if not win:IsShown() then Place(); p.msg = false end
    win:Show()
    local ok, err = pcall(Refresh)
    if not ok then
        HideOurs()
        return print("|cffff4444Greedy Goblin|r profession window error: " .. tostring(err))
    end
    PutAway()
    if opener then opener:Hide() end
end
function HideOurs()
    if win then win:Hide() end
    BringBack()
    if Open() and not ns.updating then ShowOpener() elseif opener then opener:Hide() end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
-- a moment later: by then the game has opened its window, and another addon has put it away if it does that
ns.On("TRADE_SKILL_SHOW", function() C_Timer.After(0.1, function() ShowOurs() end) end)
ns.On("TRADE_SKILL_CLOSE", function()
    stepped, others = false, false
    if win then win:Hide() end
    if opener then opener:Hide() end
    BringBack()
end)
ns.On("PLAYER_REGEN_ENABLED", function() if not (win and win:IsShown()) then BringBack() end end)
local function Changed() if win and win:IsShown() then pcall(Refresh) end end
for _, e in ipairs({ "TRADE_SKILL_LIST_UPDATE", "BAG_UPDATE_DELAYED" }) do ns.On(e, function() if win and win:IsShown() then ns.Soon(Changed) end end) end
-- something was made, here or in another window: the craft queue counts down
ns.On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spell)
    if unit ~= "player" or issecretvalue and issecretvalue(spell) or type(spell) ~= "number" or ns.Crafts(spell) == 0 then return end
    ns.AddCraft(spell, -1)
    ns.Soon(Changed)
    ns.Soon(ns.TradeRefresh)
end)
-- recipes just read, or names the game loads later
local function Loaded()
    if not (win and win:IsShown()) then return end
    p.loaded = p.loaded + 1
    local prof = Open()
    if prof and Empty(prof) then return HideOurs() end
    Changed()
end
local read = ns.CraftingChanged
function ns.CraftingChanged() read(); Loaded() end
ns.On("GET_ITEM_INFO_RECEIVED", function() if win and win:IsShown() then ns.Soon(Loaded) end end)
