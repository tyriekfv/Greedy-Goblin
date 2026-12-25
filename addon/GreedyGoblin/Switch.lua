-- Greedy Goblin: takes over from CraftAdvisor, the addon it grew out of. While CraftAdvisor is on, Greedy Goblin does nothing
-- at all (two copies would both record gold and both take the auction house window). One question at login: switch now?
-- Yes: CraftAdvisor's data (history, purchases, settings, queue) becomes ours, its key binding too, and it is switched off.
-- Its own saved file is left as it is, so switching back stays possible.
-- CraftAdvisor already off: the game doesn't load its data then. We offer to switch it on for one reload to fetch it.
-- What Greedy Goblin recorded by itself in the meantime is kept: the two are merged.
local _, ns = ...
local OLD = "CraftAdvisor"
local AddOns = C_AddOns or {}
local IsLoaded = AddOns.IsAddOnLoaded or IsAddOnLoaded
local Disable = AddOns.DisableAddOn or DisableAddOn
local function Installed()
    if AddOns.DoesAddOnExist then return AddOns.DoesAddOnExist(OLD) end
    local Info = AddOns.GetAddOnInfo or GetAddOnInfo
    return Info and select(5, Info(OLD)) ~= "MISSING"
end

local function Copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

-- everything new lacks comes from old, at any depth
local function Fill(new, old)
    for k, v in pairs(old) do
        if new[k] == nil then new[k] = Copy(v)
        elseif type(new[k]) == "table" and type(v) == "table" then Fill(new[k], v) end
    end
end
local function Join(old, new)   -- two logs, oldest first
    local all = {}
    for _, e in ipairs(old or {}) do table.insert(all, Copy(e)) end
    for _, e in ipairs(new or {}) do table.insert(all, e) end
    local at = {}
    for i, e in ipairs(all) do at[e] = i end
    table.sort(all, function(x, y)
        if (x.t or 0) ~= (y.t or 0) then return (x.t or 0) < (y.t or 0) end
        return at[x] < at[y]
    end)
    return all
end

function ns.MergeOld(db, old)
    local fresh = next(db.chars or {}) == nil   -- we never ran by ourselves
    -- settings: ours only where the player changed them
    local mine, s = db.settings or {}, Copy(old.settings or {})
    for k, v in pairs(mine) do
        if s[k] == nil or (ns.DEFAULTS[k] ~= nil and v ~= ns.DEFAULTS[k]) or type(v) == "table" then s[k] = v end
    end
    db.settings = s
    db.mySales, db.ahLog = Join(old.mySales, db.mySales), Join(old.ahLog, db.ahLog)
    if old.gold then
        local g, o = db.gold or {}, old.gold
        g.days, g.last = g.days or {}, g.last or {}
        -- ours may be repaired already: its offline changes are out of the days. Repair both apart, then join
        o = Copy(o); o.log, o.days, o.last = o.log or {}, o.days or {}, o.last or {}
        if o.v ~= 2 then ns.RepairGold(o) end
        g.log = g.log or {}
        if g.v ~= 2 then ns.RepairGold(g) end
        g.log = Join(o.log, g.log)
        for k, d in pairs(o.days) do
            local m = g.days[k]
            if m then m.inc, m.out = m.inc + d.inc, m.out + d.out else g.days[k] = d end
        end
        for char, bal in pairs(o.last) do if (g.last[char] or 0) == 0 then g.last[char] = bal end end
        db.gold = g
    end
    local q, oq = db.queue or {}, old.queue or {}
    db.queue = q
    for _, k in ipairs({ "cost", "gap", "resell", "de" }) do q[k] = q[k] or {}; Fill(q[k], oq[k] or {}) end
    if fresh then q.steps, q.vendor = Copy(oq.steps), Copy(oq.vendor) end   -- else: old marks for things long gone
    -- characters: whatever was read last. A bag that is really empty must not be filled from the old data
    db.chars = db.chars or {}
    for key, c in pairs(old.chars or {}) do
        local n = db.chars[key]
        if not n then db.chars[key] = Copy(c) else for k, v in pairs(c) do if n[k] == nil then n[k] = Copy(v) end end end
    end
    db.items = db.items or {}
    for id, i in pairs(old.items or {}) do if not db.items[id] then db.items[id] = Copy(i) end end
    if not (db.market and db.market.latest) then db.market = Copy(old.market) end
    for k, v in pairs(old) do if db[k] == nil then db[k] = Copy(v) end end
end

function ns.TakeOver()
    GreedyGoblinDB = GreedyGoblinDB or {}
    if type(CraftAdvisorDB) == "table" and not GreedyGoblinDB.tookOver then ns.MergeOld(GreedyGoblinDB, CraftAdvisorDB) end
    GreedyGoblinDB.tookOver = time()
    pcall(function()
        for old, new in pairs({ CRAFTADVISOR_NEXT = "GREEDYGOBLIN_NEXT", ["CLICK CraftAdvisorDEButton:LeftButton"] = "CLICK GreedyGoblinDEButton:LeftButton" }) do
            local key = GetBindingKey(old)
            if key then SetBinding(key, new) end
        end
        SaveBindings(GetCurrentBindingSet())
    end)
    Disable(OLD)
    ReloadUI()
end

StaticPopupDialogs["GREEDYGOBLIN_SWITCH"] = {
    text = "Greedy Goblin is ready to replace CraftAdvisor.\n\nYour history, settings and queue move over. CraftAdvisor is switched off, not deleted.",
    button1 = "Switch now", button2 = "Not yet",
    OnAccept = function() ns.TakeOver() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

StaticPopupDialogs["GREEDYGOBLIN_FETCH"] = {
    text = "Greedy Goblin can bring over your CraftAdvisor history (sales, gold, market scans).\n\nCraftAdvisor has to be on for a moment: the game reloads, then asks you to switch.",
    button1 = "Bring it over", button2 = "Not now",
    OnAccept = function() (AddOns.EnableAddOn or EnableAddOn)(OLD); ReloadUI() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

-- our own frame: the shared event dispatcher is silent while dormant
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    if ns.dormant then C_Timer.After(3, function() StaticPopup_Show("GREEDYGOBLIN_SWITCH") end)
    elseif not GreedyGoblinDB.tookOver and Installed() then C_Timer.After(3, function() StaticPopup_Show("GREEDYGOBLIN_FETCH") end) end
end)
-- OptionalDeps loads CraftAdvisor before us, so this is known while our files load
ns.dormant = IsLoaded and IsLoaded(OLD) and true or false
