-- Greedy Goblin: takes over from CraftAdvisor, the addon it grew out of. While CraftAdvisor is on, Greedy Goblin does nothing
-- at all (two copies would both record gold and both take the auction house window). One question at login: switch now?
-- Yes: CraftAdvisor's data (history, purchases, settings, queue) becomes ours, its key binding too, and it is switched off.
-- Its own saved file is left as it is, so switching back stays possible.
local _, ns = ...
local OLD = "CraftAdvisor"
local AddOns = C_AddOns or {}
local IsLoaded = AddOns.IsAddOnLoaded or IsAddOnLoaded
local Disable = AddOns.DisableAddOn or DisableAddOn

local function Copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

function ns.TakeOver()
    if type(CraftAdvisorDB) == "table" and not (GreedyGoblinDB and GreedyGoblinDB.tookOver) then
        GreedyGoblinDB = Copy(CraftAdvisorDB)
        if type(GreedyGoblinDB.queue) == "table" then GreedyGoblinDB.queue.planMade = nil end
    end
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

-- our own frame: the shared event dispatcher is silent while dormant
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    if ns.dormant then C_Timer.After(3, function() StaticPopup_Show("GREEDYGOBLIN_SWITCH") end) end
end)
-- OptionalDeps loads CraftAdvisor before us, so this is known while our files load
ns.dormant = IsLoaded and IsLoaded(OLD) and true or false
