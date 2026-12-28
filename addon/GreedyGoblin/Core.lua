-- Greedy Goblin: collects inventory, known recipes and TSM/Auctionator prices
-- into GreedyGoblinDB (SavedVariables) so they can be analysed outside the game.
-- Data is written to disk by the game on /reload or logout.
--
-- Files (load order is the .toc order; a file may only use what earlier files put into ns at load time):
--   Core.lua         shared namespace, state, helpers, settings, event dispatcher
--   Inventory.lua    bags, bank, location, auction mails
--   Prices.lua       TSM/Auctionator prices, /goblin top
--   Endings.lua      gear with random endings ("of the Bear"): which one, what it is worth, good ones listed cheap
--   Professions.lua  recipe scans, /goblin update
--   MarketScan.lua   full AH scan (replicate)
--   LiveScan.lua     "Refresh my items" (live per-item searches)
--   AhLog.lua        log of the user's own AH / mailbox actions
--   Ledger.lua       gold ledger: every money change with where / what for
--   Plan.lua         a plan from outside the game (normally empty)
--   Trade.lua        trade queue at the AH: Next = one action (buy / post / cancel), deals, undercuts
--   Planner.lua      "Make a plan": what to do with every item in the bags, then the deals
--   UI.lua           save, status, minimap icon
--   ProfWindow.lua   the profession window with the Create buttons, on top of Crafting.lua
--   AHFrame.lua      the window: sidebar, trade queue, my auctions; at the AH in place of the game's
--   Pages.lua        the other tabs: dashboard, deals, my bags, sales, prices, settings
--   Crafting.lua     the Crafting tab: what a craft of any of your characters really earns
--   Recipes.lua      every recipe with its skill levels (made by tools/recipes.py)
--   Skillup.lua      the Skill-up tab: the cheapest way to a higher skill
--   Browse.lua       the Browse tab: search the auction house with filters and buy by hand
--   Auction.lua      the Auction tab: post by hand, any quantity at any price
--   Alerts.lua       a popup when an auction sells
--   BagMarks.lua     AH / V / DE letters on the items in the bags
--   Switch.lua       takes over from CraftAdvisor (its data, its key binding)
--   Commands.lua     /goblin slash commands

local ADDON, ns = ...
ns.ADDON = ADDON
ns.AH_CUT = 0.05

GreedyGoblinDB = GreedyGoblinDB or {}

---------------------------------------------------------------------------
-- Shared state. Scalars that change at runtime are always read as ns.x
-- (never copied into a file-level local); tables may be cached.
---------------------------------------------------------------------------
ns.dormant = false          -- CraftAdvisor is still on: do nothing (Switch.lua)
ns.charKey = nil            -- set on PLAYER_LOGIN
ns.ahOpen = false
ns.marketBusy = false       -- a full scan is being read
ns.scanRequested = false    -- our full-scan request is waiting for the server
ns.scanRequestedAt = 0
ns.marketProgress = 0       -- 0..1 while reading a full scan
ns.replicateBy = nil        -- who asked for the full scan being read: Greedy Goblin | Auctionator | Blackthornes | another addon
ns.updating = false         -- /goblin update running
ns.profIndex, ns.profTotal = 0, 0
ns.owned = {}               -- auctionID -> what we know about our own auction (filled on OWNED_AUCTIONS_UPDATED)

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function ns.ItemIDFromLink(link)
    if not link then return nil end
    local id = link:match("item:(%d+)")
    return id and tonumber(id)
end

function ns.NameFromLink(link) return type(link) == "string" and link:match("%[(.-)%]") or nil end

function ns.Char()
    GreedyGoblinDB.chars = GreedyGoblinDB.chars or {}
    local c = GreedyGoblinDB.chars[ns.charKey]
    if not c then
        c = { professions = {} }
        GreedyGoblinDB.chars[ns.charKey] = c
    end
    c.professions = c.professions or {}
    return c
end

function ns.Market()
    GreedyGoblinDB.market = GreedyGoblinDB.market or {}
    return GreedyGoblinDB.market
end

function ns.Money(c)
    if not c then return "?" end
    if c ~= c or c == math.huge or c == -math.huge then return "?" end
    if c < 0 then return "-" .. ns.Money(-c) end      -- the game's function raises an error for a negative amount
    c = math.floor(c)
    local coins = C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString or GetCoinTextureString
    if coins then
        local ok, text = pcall(coins, c)
        if ok and text then return text end           -- whatever it doesn't like: plain text below, never an error
    end
    local g, s = math.floor(c / 10000), math.floor(c / 100) % 100
    return (g > 0 and g .. "g " or "") .. ((g > 0 or s > 0) and s .. "s " or "") .. c % 100 .. "c"
end

-- newer clients only have the C_Item version; other addons sometimes put the old name back, so never count on it
-- What the game answered once is remembered until the next reload: with the thousands of items of a market scan it can forget
-- some again, and deals with those items came and went between two looks at the same scan
local known, unpack = {}, unpack or table.unpack
local function Remember(id, ...)
    if (...) ~= nil then known[id] = { n = select("#", ...), ... } end
    return ...
end
-- Some items have a merchant price that no merchant pays ("The merchant doesn't want that item"): learned from the bags and
-- from refusals (Trade.lua), kept in GreedyGoblinDB.noVendor. Everywhere in the addon their merchant price is 0
local REFUSED = { [5530] = true }   -- Blinding Powder: 1s25c by the game, refused on 2026-12-25
function ns.NoVendor(id) return REFUSED[id] or GreedyGoblinDB and GreedyGoblinDB.noVendor and GreedyGoblinDB.noVendor[id] and true or false end
function ns.GetItemInfo(id)
    if not (id and known[id]) then Remember(id, (C_Item and C_Item.GetItemInfo or GetItemInfo)(id)) end
    local k = id and known[id]
    if not k then return end
    if (k[11] or 0) > 0 and ns.NoVendor(tonumber(id) or id) then k[11] = 0 end
    return unpack(k, 1, k.n)
end

function ns.AgoText(t)
    if not t then return "never" end
    local m = math.floor((time() - t) / 60)
    if m < 60 then return m .. " min ago" end
    if m < 2880 then return string.format("%dh%02d ago", math.floor(m / 60), m % 60) end
    return math.floor(m / 1440) .. " days ago"
end

-- run fn once, 0.5 s after the last of a burst of calls (pass the same function value to coalesce)
local pending = {}
function ns.Soon(fn)
    if pending[fn] then return end
    pending[fn] = true
    C_Timer.After(0.5, function() pending[fn] = nil; fn() end)
end

StaticPopupDialogs["GREEDYGOBLIN_SAVE"] = {
    text = "Greedy Goblin: data updated.\nReload the UI to write it to disk?",
    button1 = "Reload", button2 = CANCEL or "Cancel",
    OnAccept = function() ReloadUI() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}

---------------------------------------------------------------------------
-- Settings: changed in the Greedy Goblin window, stored in GreedyGoblinDB.settings
---------------------------------------------------------------------------
ns.MAX_SCANS = 3              -- upper limit of the scansToKeep setting
local DEFAULTS = {
    trackSellers = false, scansToKeep = 3,
    uiSize = 140,             -- size of our window, its text and the popups, in %
    openFirst = true,         -- our auction house window opens first (AHFrame.lua); false: only its button is shown
    -- trade queue (Trade.lua); money in copper
    minProfit = 500,         -- a snipe / disenchant deal must make at least this much (5s) ...
    minRoi = 15,
    minPerPress = 200,       -- ... and at least this much per press it takes, buying and posting (2s)
    minSaleRate = 10,        -- resale buys (snipes, buyouts) only for items TSM says sell: sale rate >= this % ...
    minSoldDay = 1,          -- ... and at least this many sold per day in the region             -- ... and at least this % of what it costs (deals compete by profit per gold anyway)
    vendorMinProfit = 50,    -- a below-vendor deal must make at least this much (50c; a merchant always pays)
    snipePct = 70,           -- snipe: buy at or below this % of the market value
    gapPct = 20,             -- gap deal: the next price up is at least this % above the average paid ...
    gapProfit = 500,         -- ... it must make at least this much (5s; set on the Gap flips tab) ...
    gapDay = 50,             -- ... for at most this % of a day of region sales
    maxBuyUnit = 0,          -- never buy a unit above this price (0 = no limit)
    maxDeals = 100,          -- deals queued from one scan (best profit per gold first, while the budget lasts)
    budgetPct = 90,          -- spend at most this % of your gold per AH visit (the rest: deposits, repairs) ...
    budget = 0,              -- ... or this fixed amount when above 0
    autoPlan = false,        -- every market scan also plans the bags, not only the deals
    saleAlert = true,        -- a popup when an auction sells (Alerts.lua) ...
    saleSound = true,        -- ... and a coin sound
    bagMarks = true,         -- AH / V / DE on the items in the bags (BagMarks.lua)
    tooltip = true,          -- prices in item tooltips (Tooltip.lua)
    giveUp = 3,              -- single items that came back unsold this often go to a merchant or are disenchanted (Limits.lua); 0 = never
    profWindow = true,       -- our profession window opens with a profession (ProfWindow.lua)
    postDuration = 3,        -- longest posting time: 1 = 2 h, 2 = 8 h, 3 = 24 h (8 h when 24 h costs a big deposit, Trade.lua)
}

ns.DEFAULTS = DEFAULTS

function ns.Settings()
    local s = GreedyGoblinDB.settings
    if type(s) ~= "table" then s = {}; GreedyGoblinDB.settings = s end
    -- settings saved by older versions kept their old defaults: move those to the new ones once
    if (s.tradeV or 0) < 2 then
        if s.minProfit == 5000 then s.minProfit = nil end
        if s.vendorMinProfit == 200 then s.vendorMinProfit = nil end
        if s.budgetPct == 25 then s.budgetPct = nil end
        if s.maxDeals == 30 then s.maxDeals = nil end
        s.tradeV = 2
    end
    -- 2 was saved as "24 h", but in this game it means 8 h
    if s.tradeV < 3 then
        if s.postDuration == 2 then s.postDuration = nil end
        s.tradeV = 3
    end
    for k, v in pairs(DEFAULTS) do if s[k] == nil then s[k] = v end end
    if type(s.keep) ~= "table" then s.keep = {} end         -- [id] = true: never posted or sold by a plan
    if type(s.minimap) ~= "table" then s.minimap = {} end   -- LibDBIcon position / hidden
    return s
end
function ns.TrackSellers() return ns.Settings().trackSellers == true end
function ns.ScansToKeep()
    return math.max(1, math.min(ns.MAX_SCANS, math.floor(tonumber(ns.Settings().scansToKeep) or ns.MAX_SCANS)))
end

---------------------------------------------------------------------------
-- Events: each file registers its own handlers with ns.On(event, fn(event, arg1, arg2)).
-- Handlers of one event run in load order. Before PLAYER_LOGIN (no character yet) only
-- ADDON_LOADED (for this addon) and PLAYER_LOGIN reach the handlers.
-- A failing handler is reported through the game's error handler and doesn't stop the others.
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
local handlers = {}

function ns.On(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        pcall(frame.RegisterEvent, frame, event)   -- some events may not exist on this client
    end
    table.insert(handlers[event], fn)
end

frame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
    elseif event ~= "PLAYER_LOGIN" and not ns.charKey then
        return
    end
    local list = handlers[event]
    if not list or ns.dormant then return end
    for _, fn in ipairs(list) do
        xpcall(function() fn(event, arg1, arg2, arg3) end, geterrorhandler())
    end
end)

ns.On("ADDON_LOADED", function()
    GreedyGoblinDB = GreedyGoblinDB or {}
    GreedyGoblinDB.version = 1
    -- which addon build the game actually loaded (scripts compare it with the skill's .toc)
    local meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    GreedyGoblinDB.addonVersion = meta and meta(ADDON, "Version") or "?"
    GreedyGoblinDB.addonLoaded = time()
    ns.Settings()
    GreedyGoblinDB.noVendor = GreedyGoblinDB.noVendor or {}
    for id in pairs(REFUSED) do GreedyGoblinDB.noVendor[id] = true end   -- the desktop app reads it there
    -- before 1.3 the addon kept per-item price history in the file; the scripts keep it now
    if GreedyGoblinDB.market then GreedyGoblinDB.market.history = nil; GreedyGoblinDB.market.sellerHistory = nil end
end)

-- runs before every other PLAYER_LOGIN handler (Core.lua loads first)
ns.On("PLAYER_LOGIN", function()
    local realm = GetRealmName()
    ns.charKey = UnitName("player") .. ((realm and realm ~= "") and ("-" .. realm) or "")
    -- Forever has rulesets instead of realms, so the realm can be empty: migrate the old "Name-" key
    local old = GreedyGoblinDB.chars and GreedyGoblinDB.chars[UnitName("player") .. "-"]
    if old and old ~= GreedyGoblinDB.chars[ns.charKey] then
        GreedyGoblinDB.chars[ns.charKey] = old
        GreedyGoblinDB.chars[UnitName("player") .. "-"] = nil
    end
    ns.Char().class = select(2, UnitClass("player"))
    ns.Char().level = UnitLevel("player")
end)
