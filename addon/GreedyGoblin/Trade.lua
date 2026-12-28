-- Greedy Goblin: trade queue at the auction house.
--
-- ONE press of Next (the button or its key binding) = ONE auction house action: buy, post or cancel.
-- WoW allows these protected calls only from a click / key press, one per press, and this file never
-- makes them any other way (no loops, no timers). Everything else (live searches, reading bags) is
-- ordinary addon work, done in between so that Next always has a checked action ready.
--
-- Steps (GreedyGoblinDB.queue.steps, kept across Reloads) come from:
--   plan     a plan from outside the game (Plan.lua, loaded on login / Reload)
--   snipe    listings far below market value in the last market scan (resold afterwards)
--   gap      the cheap chunk of a stackable item, when the next price up is well above it (resold at that price)
--   de       gear cheaper than its disenchant value (TSM "Destroy"), if this character can disenchant
--   vendor   listings cheaper than a merchant pays for them
--   undercut own auctions priced above market (cancel, then repost at market)
--   clear    buyouts of other players' listings below market, before a post (when feasible)
--   resell   items bought through the queue (and enchanting mats) to post
-- Nothing is ever undercut: posts go up at the market price. Listings below market are bought out first when
-- reselling them at market pays and the cost fits the budget; otherwise the post goes up at market anyway.
-- Before every action the item is searched live and the action is offered only if the live listing
-- still meets the step's limit (buy: at or below max; post: market not below the floor).
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local AH_CUT = ns.AH_CUT
local Settings = ns.Settings

local DISENCHANT = 13262
local SPACING = 1.5            -- seconds between two of our searches (shared AH request channel)
local SEARCH_TIMEOUT, SEARCH_TRIES, KEY_WAIT = 6, 3, 15
local ACTION_TIMEOUT = 8       -- seconds to wait for the server to confirm an action

local GetNumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
local GetSlotLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
local UseSlot = (C_Container and C_Container.UseContainerItem) or UseContainerItem

-- enchanting materials of the original game (dusts, essences, shards, Nexus Crystal): "Post resale items" includes them
local ENCHANT_MATS = {}
for _, id in ipairs({ 10940, 11083, 11137, 11176, 16204, 10938, 10939, 10998, 11082, 11134, 11135, 11174, 11175, 16202, 16203,
    10978, 11084, 11138, 11139, 11177, 11178, 14343, 14344, 20725 }) do ENCHANT_MATS[id] = true end

local function Money(c) return ns.Money(c and math.floor(c + 0.5)) end
local function Name(id) return (GetItemInfo(id)) or ("item " .. tostring(id)) end
local function StepName(s) return ns.FullName(s.id, s.var) end   -- with the ending (s.var, Endings.lua) when the step has one

---------------------------------------------------------------------------
-- Queue (saved)
---------------------------------------------------------------------------
local function Q()
    local q = GreedyGoblinDB.queue
    if type(q) ~= "table" then q = {}; GreedyGoblinDB.queue = q end
    q.steps = q.steps or {}
    q.resell = q.resell or {}   -- [id] = qty bought through the queue to resell on the AH
    q.vendor = q.vendor or {}   -- [id] = qty bought to sell to a merchant
    q.de = q.de or {}           -- [id] = qty bought to disenchant
    q.gap = q.gap or {}         -- [id] = time of a gap deal: its items are posted at the next price up, not at market
    q.cost = q.cost or {}       -- [id] = { qty, paid } bought through the queue (cost basis for floors)
    return q
end
ns.TradeQueue = Q

local function Remove(step)
    local steps = Q().steps
    for i, s in ipairs(steps) do if s == step then table.remove(steps, i); return end end
end
-- how many presses a step takes. Stackable items are bought in one go (press for the price, press to confirm) and posted in
-- one; everything else is one auction per item and press. nil while the game hasn't loaded the item
local function Stackable(id) local n = select(8, GetItemInfo(id)); if n then return n > 1 end end
function ns.Presses(s)
    if s.a == "cancel" then return 1 end
    local stack = Stackable(s.id)
    if stack == nil then return end
    return stack and (s.a == "buy" and 2 or 1) or (s.qty or 1)
end
local function PerPress() return tonumber(Settings().minPerPress) or 200 end
-- the profit a buy needs to be worth its clicks: { per unit (one by one), in all (stackable) }. What is resold is posted too,
-- what is disenchanted takes a click each, what a merchant buys is sold with one button
local function WorthClicks(id, use)
    if Stackable(id) == false then return PerPress() * (use == "vendor" and 1 or 2), 0 end
    return 0, PerPress() * (use == "vendor" and 2 or 3)
end

local BagCount
-- a post step waiting for items that come by mail (bought, or cancelled) is parked until they are in the bags
-- a post of items that come by mail (bought, or a cancelled auction) waits while none of them are in the bags;
-- with some in the bags it posts those and the rest waits
local function Parked(s) return s.a == "post" and s.mail and BagCount(s.id, s.var) == 0 end
local DEAL = { snipe = true, gap = true, de = true, vendor = true, ending = true }   -- the kinds of deal (step.src)
-- a post whose fee is more than your gold waits until there is enough; the queue goes on with the others
local function Waits(s) return s.a == "post" and s.needs and s.needs > GetMoney() end
-- the order a trip runs in: buys a post or a plan needs, cancels, posts of what is in the bags, and only then deals: they get
-- the gold and the bag room that is left. What came by mail is posted after one visit to the mailbox
local ORDER = { buy = 1, cancel = 2, post = 3 }
local function Rank(s) return s.a == "buy" and DEAL[s.src] and 4 or ORDER[s.a] or 9 end
local function Current()
    local best
    for _, s in ipairs(Q().steps) do
        if not Parked(s) and not Waits(s) and (not best or Rank(s) < Rank(best)) then best = s end
    end
    return best
end
-- the waiting posts: how many, the smallest fee, the first one
local function Waiting()
    local n, least, first = 0, nil, nil
    for _, s in ipairs(Q().steps) do
        if not Parked(s) and Waits(s) then n, least, first = n + 1, math.min(least or s.needs, s.needs), first or s end
    end
    return n, least, first
end
local function NumParked()
    local n = 0
    for _, s in ipairs(Q().steps) do if Parked(s) then n = n + 1 end end
    return n
end

---------------------------------------------------------------------------
-- Prices
---------------------------------------------------------------------------
local function Tsm(src, id) if ns.HasTSM() and ns.TsmPrice then return ns.TsmPrice(src, id) end end

-- market value of an item and where it came from: TSM market / historical, else the median of the last scan
function ns.ValueOf(id)
    local v = Tsm("DBMarket", id) or Tsm("DBHistorical", id)
    if v then return v, "TSM" end
    local m = GreedyGoblinDB.market
    local it = m and m.latest and m.latest.items and m.latest.items[id]
    if it and (it.q or 0) >= 10 and (it.n or 0) >= 3 and it.med then return it.med, "scan" end
end

local function VendorSell(id) return select(11, GetItemInfo(id)) or 0 end
-- a resale buy needs an item that actually sells: TSM sale rate >= minSaleRate % and at least one sold a day
-- (no TSM sales data = not a snipe; disenchant and merchant buys don't depend on sales)
local function SellsWell(id)
    local st = GreedyGoblinDB.settings or {}
    if not ns.SalesOf then return false end
    local r, d = ns.SalesOf(id)
    return r and r >= (tonumber(st.minSaleRate) or 10) / 100 and (d or 0) >= (tonumber(st.minSoldDay) or 1), d
end
-- what this character already has for sale, saved for plan.ps1: chars[..].auctions = { t, items = { [id] = qty } }. Filled
-- when the server sends the list (asked for at every visit), and kept up to date by our own posts and cancels in between
local function Listed(id)
    local a = ns.charKey and ns.Char().auctions
    return a and time() - (a.t or 0) < 86400 and a.items[id] or 0
end
local function AddListed(id, n)
    local c = ns.Char()
    if not c.auctions or time() - (c.auctions.t or 0) >= 86400 then c.auctions = { t = time(), items = {} } end
    local items = c.auctions.items
    items[id] = math.max(0, (items[id] or 0) + n)
    if items[id] == 0 then items[id] = nil end
end
-- how many we hold to sell: in the bags or bought to resell (perhaps still in the mail), and listed
local function Holding(id) return math.max(BagCount(id), Q().resell[id] or 0) + Listed(id) end
ns.Holding = function(id) return Holding(id) end
local function CanDisenchant() return (IsPlayerSpell and IsPlayerSpell(DISENCHANT)) or (IsSpellKnown and IsSpellKnown(DISENCHANT)) or false end

-- what was paid for one, plus the AH cut: no post goes below it. TSM knows every purchase (also those made in its own
-- window); without TSM what the queue bought. nil = not bought at the AH as far as we know
local function PaidFloor(id)
    local paid = Tsm("SmartAvgBuy", id)
    if not paid then
        local c = Q().cost[id]
        paid = c and c.qty > 0 and c.paid / c.qty or nil
    end
    return paid and math.ceil(paid / (1 - AH_CUT)) or nil
end
ns.PaidFor = function(id) local f = PaidFloor(id); return f and math.floor(f * (1 - AH_CUT)) end   -- what one cost on average
-- never less than a merchant pays either
local function Floor(id, given)
    local f = math.ceil(VendorSell(id) / (1 - AH_CUT))
    return math.max(f, given or 0, PaidFloor(id) or 0)
end

---------------------------------------------------------------------------
-- Bags
---------------------------------------------------------------------------
local function IsBound(bag, slot)
    local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
    return info and info.isBound or false
end
local function SlotCount(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        return info and info.stackCount or 0
    end
    local _, count = GetContainerItemInfo(bag, slot)
    return count or 0
end
-- every bag slot holding the item: { {bag, slot, count, link}, ... }. With var only the ones with that ending ("" = none)
-- that can be sold (not soulbound)
local function Slots(id, var)
    local out = {}
    for _, bag in ipairs(ns.BagList()) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            local link = GetSlotLink(bag, slot)
            if ns.ItemIDFromLink(link) == id and (var == nil or ((ns.EndingOf(link) or "") == var and not IsBound(bag, slot))) then
                table.insert(out, { bag, slot, SlotCount(bag, slot), link })
            end
        end
    end
    return out
end
-- the ones that can be sold: not soulbound
function ns.SellSlots(id, var)
    local out = {}
    for _, s in ipairs(Slots(id, var)) do if not IsBound(s[1], s[2]) then table.insert(out, s) end end
    return out
end
BagCount = function(id, var)
    local n = 0
    for _, s in ipairs(Slots(id, var)) do n = n + s[3] end
    return n
end
ns.BagCount = BagCount
-- { [ending key] = count } of the sellable ones in the bags, "" = without an ending; and whether any has an ending
local function BagEndings(id)
    local out, any = {}, false
    for _, s in ipairs(Slots(id)) do
        if not IsBound(s[1], s[2]) then
            local key = ns.EndingOf(s[4]) or ""
            out[key] = (out[key] or 0) + s[3]
            if key ~= "" then any = true end
        end
    end
    return out, any
end
ns.BagEndings = BagEndings

---------------------------------------------------------------------------
-- Live search of one item (not a protected call; paced, retried like LiveScan.lua)
-- cb(res, err): res = { commodity = bool, rows = { { unit, qty, auctionID?, ending? } } } of OTHER players' listings, cheapest first
---------------------------------------------------------------------------
local S = { cur = nil, lastSend = 0, backoff = 0 }
local ORDER = Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price or 0

-- every search goes through here: runs fn as soon as our own gap, a back-off and the game's throttle allow it.
-- alive() is asked before each try: false = forget it, "later" = not yet. fail(err) when it can't be sent
function ns.AHSend(alive, fn, fail)
    local AH = C_AuctionHouse
    local function try()
        local go = alive()
        if not go then return end
        if not ns.ahOpen then return fail("AH closed") end
        local now = GetTime()
        if go == "later" or now - S.lastSend < SPACING or now < S.backoff or (AH.IsThrottledMessageSystemReady and not AH.IsThrottledMessageSystemReady()) then
            return C_Timer.After(0.2, try)
        end
        S.lastSend = now
        local ok, err = pcall(fn)
        if not ok then fail(tostring(err)) end
    end
    try()
end

local function Search(id, cb)
    local AH = C_AuctionHouse
    local c = { id = id, key = AH.MakeItemKey(id), started = GetTime(), tries = 0, gear = ns.IsGear(id) }
    -- gear: a normal search finds only the plain item. The sell search with level and suffix 0 finds every ending of it
    if c.gear then c.key.itemLevel, c.key.itemSuffix = 0, 0 end
    S.cur = c
    c.finish = function(res, err) if S.cur == c then S.cur = nil; cb(res, err) end end
    local function gate(fn)
        ns.AHSend(function() return S.cur == c end, fn, function(err) c.finish(nil, err) end)
    end
    c.send = function()
        if S.cur ~= c then return end
        c.turn = (c.turn or 0) + 1   -- timeouts of earlier sends don't count any more
        local turn = c.turn
        if not ns.ahOpen then return c.finish(nil, "AH closed") end
        -- the server ignores searches for an item whose key info isn't cached yet; asking starts the loading
        if not AH.GetItemKeyInfo(c.key) then
            if GetTime() - c.started > KEY_WAIT then return c.finish(nil, "no item info") end
            return C_Timer.After(0.2, c.send)
        end
        gate(function()
            if c.turn ~= turn then return end
            c.sent = true
            -- true: our own auctions get their own rows, so they never hide other players' at the same price
            local query = c.gear and not c.again and AH.SendSellSearchQuery or AH.SendSearchQuery
            query(c.key, { { sortOrder = ORDER, reverseSort = false } }, true)
            C_Timer.After(SEARCH_TIMEOUT, function() if S.cur == c and c.turn == turn and not c.got then c.retry() end end)
        end)
    end
    c.retry = function()
        c.tries = c.tries + 1
        if c.tries >= SEARCH_TRIES then return c.finish(nil, "no answer from the AH") end
        c.sent = false
        c.send()
    end
    c.send()
end

-- the AH dropped a message as "too fast" (often the search right after a purchase): wait 2 s, twice as long each time it
-- happens again (10 s at most), and send our search again at once instead of waiting for its timeout
local function OnDropped()
    S.drops = math.min((S.drops or 0) + 1, 4)
    S.backoff = GetTime() + math.min(10, 2 ^ S.drops)
    local c = S.cur
    if c and c.sent and not c.got then c.sent = false; c.send() end
end

local function OnSearchResults(isCommodity, ref)
    local c = S.cur
    if not (c and c.sent) then return end
    local AH = C_AuctionHouse
    local id = isCommodity and ref or (type(ref) == "table" and ref.itemID)
    if id ~= c.id then return end
    local has = AH.HasSearchResults(c.key)
    local full = isCommodity and AH.HasFullCommoditySearchResults(id) or (not isCommodity and AH.HasFullItemSearchResults(c.key))
    local n = (isCommodity and AH.GetNumCommoditySearchResults(id) or AH.GetNumItemSearchResults(c.key)) or 0
    if not has or (not full and n == 0) then return c.retry() end
    -- an empty list can come right after a purchase: look once more before saying there are none (gear: with the normal search)
    if not isCommodity and n == 0 and not c.again then
        c.again, c.sent = true, false
        return C_Timer.After(0.5, c.send)
    end
    local rows = {}
    for i = 1, n do
        if isCommodity then
            local r = AH.GetCommoditySearchResultInfo(id, i)
            if r and r.unitPrice and (r.quantity or 0) > 0 then
                local qty = r.quantity - (r.numOwnerItems or 0)   -- a price row can hold some of our own units
                if qty > 0 then table.insert(rows, { r.unitPrice, qty }) end
            end
        else
            -- non-commodity: a row is `quantity` identical auctions of one item each; buyoutAmount is the price of ONE, and
            -- auctionID is one of them (TSM reads it the same way). Rows without a buyout are bid-only
            local r = AH.GetItemSearchResultInfo(c.key, i)
            if r and r.buyoutAmount and r.buyoutAmount > 0 and (r.quantity or 0) > 0 and not r.containsOwnerItem then
                table.insert(rows, { r.buyoutAmount, r.quantity, r.auctionID, ns.EndingOf(r.itemLink) or "" })
            end
        end
    end
    table.sort(rows, function(x, y) return x[1] < y[1] end)
    c.got, S.drops = true, 0
    c.finish({ commodity = isCommodity, rows = rows })
end

-- the listings with one ending, and their unit prices
local function WithEnding(rows, var)
    local out, prices = {}, {}
    for _, r in ipairs(rows) do if r[4] == var then table.insert(out, r); for _ = 1, math.min(r[2], 50) do table.insert(prices, r[1]) end end end
    return out, prices
end
local function HasEndings(rows)
    for _, r in ipairs(rows) do if r[4] and r[4] ~= "" then return true end end
    return false
end

---------------------------------------------------------------------------
-- Executor state. UI reads T.phase / T.text / T.msg.
--   idle     nothing ready (press Next to (re)check the current step)
--   search   checking the current step on the AH
--   ready    an action is ready: Next does it
--   quote    commodity purchase started, waiting for the server's price
--   confirm  price OK: Next confirms the purchase
--   wait     action sent, waiting for the server
--   job      the undercut check is running
---------------------------------------------------------------------------
local T = { phase = "idle", text = "", msg = "", fn = nil, pending = nil }
ns.trade = T
ns.spent, ns.budget = 0, 0
local Refresh = function() if ns.TradeRefresh then pcall(ns.TradeRefresh) end end
local Prepare

local function Say(text, phase) T.text = text; T.phase = phase or T.phase; Refresh() end
local function Ready(text, fn) T.fn = fn; Say(text, "ready") end
local function Note(msg) T.msg = msg; print("|cff33ff99Greedy Goblin|r " .. msg); Refresh() end
local function PrepareSoon(delay) C_Timer.After(delay or 0.3, function() if T.phase ~= "job" then Prepare() end end) end

-- drop the current step with a reason and go on with the next one
local function Drop(step, why)
    Remove(step)
    Note(StepName(step) .. ": " .. why .. " - skipped.")
    PrepareSoon()
end

-- money the plan's own buy steps still need: nothing else may spend it, so the plan can always be completed
local function PlanReserved()
    local r = 0
    for _, s in ipairs(Q().steps) do
        if s.plan and s.a == "buy" and s.src == "plan" then r = r + (s.max or 0) * (s.qty or 0) end
    end
    return r
end
-- what a buy step may spend now. Plan buys: the plan's budget (checked against your gold by plan.ps1).
-- Buyouts a plan post needs: the plan budget minus what its later buys need. Everything else (deals):
-- the per-visit budget, minus what the plan needs.
local function BudgetLeft(step)
    local q = Q()
    if step and step.plan then
        local left = (q.planBudget or 0) - (q.planSpent or 0)
        if step.src ~= "plan" then left = left - PlanReserved() end
        return math.max(0, math.min(left, GetMoney()))
    end
    -- the fees of what waits to be posted stay in the purse, and the fee to post what this step buys
    local fees = ns.FeesDue() + (step and step.use == "resell" and ns.PostFee(step.id, step.value, step.qty) or 0)
    return math.max(0, math.min(ns.budget - ns.spent, GetMoney() - PlanReserved() - fees))
end

-- an action ran out of time without a server answer: check the step again
local function ArmTimeout(p)
    C_Timer.After(ACTION_TIMEOUT, function()
        if T.pending == p then
            T.pending = nil
            Note("no confirmation from the server for " .. StepName(p.step) .. " - checking again")
            Prepare()
        end
    end)
end

-- remembers what was paid, so a post never goes below it
function ns.NoteCost(id, n, paid)
    local q = Q()
    local c = q.cost[id]
    -- none left: the earlier ones are sold, a new cost basis (unless they were bought just now and are still in the mail)
    if not c or (Holding(id) == 0 and time() - (c.t or 0) > 3600) then c = { qty = 0, paid = 0 } end
    c.qty, c.paid, c.t = c.qty + n, c.paid + paid, time()
    q.cost[id] = c
end

local function Bought(step, n, paid)
    local q, id = Q(), step.id
    if step.plan then q.planSpent = (q.planSpent or 0) + paid else ns.spent = ns.spent + paid end
    ns.NoteCost(id, n, paid)
    local use = step.use or "keep"
    if use == "craft" then ns.KeepForCrafting(id)
    elseif use == "vendor" then q.vendor[id] = (q.vendor[id] or 0) + n
    elseif use == "de" then q.de[id] = (q.de[id] or 0) + n
    elseif use == "resell" then
        q.resell[id] = (q.resell[id] or 0) + n
        if step.src == "gap" then q.gap[id] = time() elseif step.src ~= "clear" then q.gap[id] = nil end
        -- resell it: one post step per item, at the end of the queue
        local post
        for _, s in ipairs(q.steps) do if s.a == "post" and s.id == id and s.var == step.var and s.src == "resell" then post = s end end
        if post then
            post.qty, post.mail, post.t = post.qty + n, true, time()
            if step.src ~= "clear" and not step.var then post.price = step.value end
        else table.insert(q.steps, { a = "post", id = id, var = step.var, qty = n, price = step.value, src = "resell", mail = true, t = time(),
            why = "resell (bought at " .. Money(paid / n) .. ")" }) end
    end
    step.qty = step.qty - n
    Note(string.format("bought %d x %s for %s.", n, StepName(step), Money(paid)))
    if step.qty <= 0 then Remove(step) end
end

---------------------------------------------------------------------------
-- Gap deals: buy every unit up to a jump in the price, post at the price after the jump (matching it, never above
-- market). tiers = { { price, qty }, ... } cheapest first. The whole cheap chunk must fit in half a day of region sales
-- (gapDay, with what is held) and in the purse; the price after it needs 5 units (a wall, not a stray listing) and must
-- be gapPct % above the average paid. Profit is counted at the usual realm price when a few listings pulled the market value far up.
-- any: whatever the least profit of the settings (the tab shows more of them when it is lowered, without a new scan).
-- Returns { qty, cost, max, value (the price to post at), profit } of the most profitable chunk, or nil
---------------------------------------------------------------------------
local GAP_WALL, GAP_KEEP = 5, 3 * 86400
local function GapPct() return 1 + (tonumber(Settings().gapPct) or 20) / 100 end
local function Wall(tiers, from, least)
    local n = 0
    for i = from, #tiers do
        if tiers[i][1] >= least then
            n = n + tiers[i][2]
            if n >= GAP_WALL then return tiers[i][1] end
        end
    end
end
local function GapLeast() return tonumber(Settings().gapProfit) or 500 end
local function GapIn(id, tiers, market, purse, any)
    if not market or not Stackable(id) then return end
    local sells, perDay = SellsWell(id)
    if not sells then return end
    local st = Settings()
    local real, room = ns.ResaleValue(id, market), math.floor(perDay * (tonumber(st.gapDay) or 50) / 100) - Holding(id)
    local maxUnit, _, clicks = tonumber(st.maxBuyUnit) or 0, WorthClicks(id, "gap")
    local least, roi = math.max(any and 0 or GapLeast(), clicks), (tonumber(st.minRoi) or 15) / 100
    local best, qty, cost = nil, 0, 0
    for i, t in ipairs(tiers) do
        local p = t[1]
        qty, cost = qty + t[2], cost + p * t[2]
        if qty > room or cost > purse or p >= real * (1 - AH_CUT) or (maxUnit > 0 and p > maxUnit) then break end
        local wall = Wall(tiers, i + 1, 0)
        if not wall then break end
        local sell = math.min(wall, real)
        local profit = sell * (1 - AH_CUT) * qty - cost
        if sell >= cost / qty * GapPct() and p <= sell * (1 - AH_CUT) and profit >= least and profit >= cost * roi
            and (not best or profit > best.profit) then
            best = { qty = qty, cost = cost, max = p, value = math.floor(math.min(wall, market)), profit = profit }
        end
    end
    return best
end
local function IsGap(id) local t = Q().gap[id]; return t and time() - t < GAP_KEEP end

---------------------------------------------------------------------------
-- Buying
---------------------------------------------------------------------------
-- deals only: too dear for the gold that is free now = skipped, the queue goes on
local function TooDear(s, cost)
    local left = BudgetLeft(s)
    if cost <= left then return false end
    if DEAL[s.src] then Drop(s, string.format("costs %s, only %s is free (posting fees are kept back)", Money(cost), Money(left)))
    else Say("Over budget: " .. Money(cost) .. " needed, " .. Money(left) .. " left. Skip it or raise the budget.", "idle") end
    return true
end
local function PrepareBuy(s, res)
    local rows = res.rows
    if s.use == "resell" and DEAL[s.src] then
        local why = ns.NoResale(s.id, s.var)
        if why then return Drop(s, why) end
    end
    local carry = ns.CarryRoom(s.id)
    if carry and carry < s.qty then
        if carry == 0 or s.src == "gap" then return Drop(s, "you can carry only " .. ns.CarryMax(s.id) .. " of it") end
        s.qty = carry
    end
    if s.var then
        -- only listings with this very ending; and it must still pay at what the others ask now
        local prices
        rows, prices = WithEnding(rows, s.var)
        local value = s.use == "resell" and (ns.EndingValue(s.id, s.var, prices) or 0)
        if value and rows[1] and rows[1][1] >= value * (1 - AH_CUT) then return Drop(s, "no longer cheap for its ending") end
    elseif s.use == "resell" and HasEndings(rows) then
        return Drop(s, "its price depends on the ending (of the Bear, of the Whale...), and this step doesn't name one")
    end
    if s.src == "gap" then   -- prices move fast: the gap must still be there, and is measured again
        local g = res.commodity and GapIn(s.id, rows, ns.ValueOf(s.id), BudgetLeft(s))
        if not g then return Drop(s, "the gap has closed (or no longer fits your budget)") end
        s.qty, s.max, s.value = g.qty, g.max, g.value
    end
    if DEAL[s.src] and ns.SlotsFor(s.id, Stackable(s.id) and s.qty or 1) > ns.BagRoom() then
        return Drop(s, "no room in your bags for it")
    end
    if res.commodity then
        local n, cost = 0, 0
        for _, r in ipairs(rows) do
            if r[1] > s.max then break end
            local take = math.min(r[2], s.qty - n)
            n, cost = n + take, cost + take * r[1]
            if n >= s.qty then break end
        end
        if n == 0 then return Drop(s, "none at or below " .. Money(s.max) .. " now (cheapest " .. (rows[1] and Money(rows[1][1]) or "none") .. ")") end
        if TooDear(s, cost) then return end
        Ready(string.format("BUY %d x %s, all at once: press, then confirm\nfor %s (%s each, max %s)%s", n, StepName(s), Money(cost), Money(cost / n), Money(s.max),
            s.src == "gap" and "\nto post at the next price up, " .. Money(s.value) or ""), function()
            ns.LedgerTag(s.src, s.id, 30)
            T.pending = { kind = "quote", step = s, n = n }
            ArmTimeout(T.pending)
            C_AuctionHouse.StartCommoditiesPurchase(s.id, n)
            Say("Waiting for the server's price...", "quote")
        end)
    else
        local pick
        for _, r in ipairs(rows) do
            if r[1] > s.max then break end
            if r[3] then pick = r; break end   -- one auction per press; the next press searches again
        end
        if not pick then return Drop(s, "no listing at or below " .. Money(s.max) .. " now (cheapest " .. (rows[1] and Money(rows[1][1]) or "none") .. ")") end
        if TooDear(s, pick[1]) then return end
        Ready(string.format("BUY %s%s\nfor %s (max %s)", StepName(s), s.qty > 1 and string.format(" (%d to go, one per press)", s.qty) or "", Money(pick[1]), Money(s.max)), function()
            ns.LedgerTag(s.src, s.id)
            T.pending = { kind = "itembuy", step = s, price = pick[1] }
            ArmTimeout(T.pending)
            C_AuctionHouse.PlaceBid(pick[3], pick[1])
            Say("Buying...", "wait")
        end)
    end
end

-- commodity purchase: the server quotes the real price before we confirm
local function OnQuote(unit, total)
    local p = T.pending
    if not (p and p.kind == "quote") then return end
    local s = p.step
    if (unit or 0) > s.max then
        T.pending = nil
        pcall(C_AuctionHouse.CancelCommoditiesPurchase)
        Note(string.format("%s: price went up to %s each (max %s) - not bought.", StepName(s), Money(unit), Money(s.max)))
        return PrepareSoon(1)
    end
    if s.src == "gap" and (unit or 0) * GapPct() > s.value then
        T.pending = nil
        pcall(C_AuctionHouse.CancelCommoditiesPurchase)
        Note(string.format("%s: the price went up to %s each, too close to %s - not bought.", StepName(s), Money(unit), Money(s.value)))
        return PrepareSoon(1)
    end
    T.pending = { kind = "confirmwait", step = s, n = p.n, total = total }
    Ready(string.format("CONFIRM: buy %d x %s\nfor %s (%s each)", p.n, StepName(s), Money(total), Money(unit)), function()
        local c = T.pending
        if not (c and c.kind == "confirmwait") then return Prepare() end
        c.kind = "confirm"
        ArmTimeout(c)
        ns.LedgerTag(s.src, s.id)
        C_AuctionHouse.ConfirmCommoditiesPurchase(s.id, c.n)
        Say("Buying...", "wait")
    end)
    T.phase = "confirm"
end

---------------------------------------------------------------------------
-- Posting
---------------------------------------------------------------------------
local HOURS = { 2, 8, 24 }     -- what the game's posting times 1, 2, 3 mean
local MAX_DEPOSIT = 0.05      -- 24 h only while its deposit is at most this share of the price, else 8 h

-- how long to post, and the deposit for it. A deposit comes back when the item sells and is lost when it doesn't:
-- cheap ones get the full day, items with a big deposit (gear) only 8 h. calc(duration) asks the game for the deposit.
local function Duration(total, calc)
    local function Dep(d) local ok, v = pcall(calc, d); return ok and tonumber(v) or nil end
    local dur = math.max(1, math.min(3, math.floor(tonumber(Settings().postDuration) or 3)))
    local dep = Dep(dur)
    if dur == 3 and (not dep or dep > total * MAX_DEPOSIT or dep > GetMoney()) then dur = 2; dep = Dep(dur) end
    return dur, dep
end
-- more than your gold: this post waits, the next one is prepared
local function CantPay(s, dep)
    s.needs = dep and dep > GetMoney() and dep or nil
    if not s.needs then return false end
    Note(string.format("%s: posting costs %s and you have %s. It waits, going on with the next one.", StepName(s), Money(dep), Money(GetMoney())))
    PrepareSoon()
    return true
end

-- TSM's market value lags behind when prices fall. When it is over 1.5 times the lowest reasonable listing, a post
-- matches that listing (never below it). Reasonable: at least 3 units and a tenth of all listed at or below it, and no
-- junk: listings under 40% of the usual realm price are passed over. Returns that price, or nil (no such drop)
local DROP, JUNK = 1.5, 0.4
local function DroppedTo(id, rows, market)
    local least = ns.ResaleValue(id, market) * JUNK
    local all, n = 0, 0
    for _, r in ipairs(rows) do all = all + r[2] end
    for _, r in ipairs(rows) do
        if r[1] * DROP >= market then return nil end
        if r[1] >= least then
            n = n + r[2]
            if n >= math.max(3, all * 0.1) then return r[1] end
        end
    end
end
ns.DroppedTo = DroppedTo   -- also for the Crafting tab

-- Never undercut: when every other listing is above the market value, a post matches the cheapest one. One or two units
-- can be a joke price: those count up to 2.5 times the market value. Returns that price, or nil
local function LiftedTo(rows, market)
    if not rows[1] or rows[1][1] <= market or HasEndings(rows) then return nil end
    local all = 0
    for _, r in ipairs(rows) do all = all + r[2] end
    return all >= 3 and rows[1][1] or math.min(rows[1][1], math.floor(market * ns.ENDING_MAX))
end

-- the same before the live check, from the last market scan: what a post is likely to be priced at (for the lists)
function ns.PostPrice(id, market)
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local it = m and time() - (m.time or 0) < 3 * 3600 and m.items and m.items[id]
    if not (market and it) or it.v then return market end   -- v: gear with endings
    local rows = {}
    for p, q in tostring(it.ladder or ""):gmatch("(%d+):(%d+)") do table.insert(rows, { tonumber(p), tonumber(q) }) end
    return LiftedTo(rows, market) or market
end

-- Other players' listings below the market price: one buy step that clears them all, or nil and why not.
-- Worth it when every one can be bought (gear: one item per auction), reselling them all still pays after the AH
-- cut (at ns.ResaleValue: the realm's market value, or its longer history when that was pulled far up), and the
-- whole cost fits the budget. What is bought is still posted at market.
local function ClearStep(id, rows, market, isCommodity, plan, var)
    local qty, cost, gain, top = 0, 0, 0, 0
    local real = var and market or ns.ResaleValue(id, market)   -- TSM's history is a blend of all endings
    for _, r in ipairs(rows) do
        if r[1] >= market then break end
        if not isCommodity and not r[3] then return nil, "some cannot be bought one by one", 0 end
        qty, cost, top = qty + r[2], cost + r[1] * r[2], r[1]
        gain = gain + (real * (1 - AH_CUT) - r[1]) * r[2]
    end
    if qty == 0 then return nil, nil, 0 end
    local step = { a = "buy", id = id, var = var, qty = qty, max = top, use = "resell", value = market, src = "clear", plan = plan,
        why = string.format("buy out %d below market %s (cost %s, resale gain %s)", qty, Money(market), Money(cost), Money(gain)) }
    if gain < 0 then return nil, string.format("reselling them %s would lose %s", real < market and "at the usual realm price " .. Money(real) or "at market", Money(-gain)), qty end
    -- they must actually sell: no buyouts of slow sellers, nor of more than about a day of region sales
    local sells, perDay = SellsWell(id)
    if not sells then return nil, perDay and "it sells slowly (TSM sale rate / sold per day)" or "no TSM sales data for it", qty end
    local bad = ns.NoResale(id, var)
    if bad then return nil, bad, qty end
    local carry = ns.CarryRoom(id)
    if carry and carry < qty then return nil, "you can carry only " .. ns.CarryMax(id), qty end
    if ns.SlotsFor(id, qty) > ns.BagRoom() then return nil, "no room in your bags for them", qty end
    local listed = Listed(id)
    if qty + listed > math.max(1, math.floor(perDay)) then
        return nil, string.format("%d%s is more than a day of sales (about %d)", qty, listed > 0 and string.format(" with your %d listed", listed) or "", math.floor(perDay)), qty
    end
    if cost > BudgetLeft(step) then return nil, string.format("buying them costs %s, only %s available", Money(cost), Money(BudgetLeft(step))), qty end
    return step, nil, qty
end

local function IndexOf(step)
    for i, s in ipairs(Q().steps) do if s == step then return i end end
end

-- a post step of gear that doesn't say which ending: one step per ending in the bags, each with its own price
local function SplitByEnding(s)
    local have, any = BagEndings(s.id)
    if not any then return false end
    local keys, left, at = {}, s.qty, IndexOf(s) or 1
    for key in pairs(have) do table.insert(keys, key) end
    table.sort(keys)
    Remove(s)
    for _, key in ipairs(keys) do
        local n = math.min(have[key], left)
        if n > 0 then
            table.insert(Q().steps, at, { a = "post", id = s.id, var = key, qty = n, floor = s.floor, src = s.src, plan = s.plan, clear = s.clear,
                why = "priced by its ending" })
            at, left = at + 1, left - n
        end
    end
    return true
end

local function PreparePost(s, res)
    if not s.var and not res.commodity and SplitByEnding(s) then return PrepareSoon(0) end
    local rows, prices = res.rows, nil
    if s.var then rows, prices = WithEnding(rows, s.var) end
    local inBags = BagCount(s.id, s.var)
    if inBags == 0 then return Drop(s, "not in your bags (bought or cancelled items arrive by mail)") end
    -- the price is the market: the plan's price, else TSM market value (else the scan median). Never undercut.
    -- gear with an ending: what others ask for that very ending, never the blended value of the item
    local market, asked
    if s.var then
        market, asked = ns.EndingValue(s.id, s.var, prices)
        if not market then return Drop(s, "too few listings with this ending to know its price: kept in your bags") end
        s.price = math.floor(market)
    else market = s.price or ns.ValueOf(s.id) end
    if not market then return Drop(s, "no market value known (TSM has none, and no scan median)") end
    market = math.floor(market)
    local floor = Floor(s.id, s.floor)
    -- bought items are always listed, at what they cost if need be; for others the merchant pays more than the AH
    local paid = PaidFloor(s.id)
    if market < floor and not paid then return Drop(s, string.format("market %s is below what a merchant pays (floor %s): kept", Money(market), Money(floor))) end
    local gap = not s.var and res.commodity and IsGap(s.id)
    local realm = market
    if not s.var and Q().gap[s.id] and s.src == "resell" then market = math.floor(ns.ValueOf(s.id) or market); realm = market end
    if gap then   -- a gap deal: at the next price up that covers what was paid, never above market
        realm = math.floor(ns.ValueOf(s.id) or market)
        market = math.min(Wall(rows, 1, floor) or realm, realm)
    end
    local note = asked and string.format("\nothers ask %s, but that is over %sx its average sale price", Money(asked), ns.ENDING_MAX) or ""
    local clear, why, below = ClearStep(s.id, rows, market, res.commodity, s.plan, s.var)
    if clear and s.clear ~= false and (s.clears or 0) < 2 then
        s.clears = (s.clears or 0) + 1   -- at most twice per post: new cheap listings could otherwise keep it buying
        table.insert(Q().steps, IndexOf(s) or 1, clear)
        Note(string.format("%s: %d listed below market - buying them out first, then posting at %s.", StepName(s), below, Money(market)))
        return PrepareSoon(0)
    elseif below > 0 then
        note = note .. string.format("\n%d listed below market by others; not bought out: %s.", below,
            s.clear == false and "the plan says not to" or (s.clears or 0) >= 2 and "already bought out twice" or why)
    end
    local price, label = market, gap and market < realm and "the next price up," or "market"
    local low = not s.var and not gap and DroppedTo(s.id, rows, market)
    if low and low >= floor then
        price, label = low, "the lowest listing,"
        note = string.format("\nprices dropped: market value is still %s. Not below others%s.", Money(market), paid and ", and not below what you paid plus the AH cut" or "") .. note
    elseif low then
        note = string.format("\nothers ask %s, below %s (%s): listed at the realm price.", Money(low), paid == floor and "what you paid plus the AH cut" or "what a merchant pays", Money(floor)) .. note
    end
    local lifted = not s.var and LiftedTo(rows, price)
    if lifted then
        note = string.format("\nmarket value is only %s, but nobody sells below %s.", Money(price), Money(rows[1][1])) .. note
        price, label = lifted, lifted == rows[1][1] and "the lowest listing," or ns.ENDING_MAX .. "x market,"
    end
    if price < floor then
        price, label = floor, paid == floor and "what you paid plus the AH cut," or "what a merchant pays plus the AH cut,"
        note = string.format("\nmarket is only %s.", Money(market)) .. note
    end
    s.shown = price   -- for the list: the price it is posted at (s.price stays the market value)
    if res.commodity then
        local n = math.min(s.qty, inBags)
        local dur, dep = Duration(price * n, function(d) return C_AuctionHouse.CalculateCommodityDeposit(s.id, d, n) end)
        if CantPay(s, dep) then return end
        Ready(string.format("POST %d x %s\nat %s %s each (%s total) for %d h, deposit %s%s", n, StepName(s), label, Money(price), Money(price * n),
            HOURS[dur], dep and Money(dep) or "?", note), function()
            local slot = Slots(s.id)[1]
            if not slot then return Prepare() end
            local loc = ItemLocation:CreateFromBagAndSlot(slot[1], slot[2])
            ns.LedgerTag("deposit", s.id)
            T.pending = { kind = "post", step = s, n = n, price = price }
            ArmTimeout(T.pending)
            C_AuctionHouse.PostCommodity(loc, dur, n, price)
            Say("Posting...", "wait")
        end)
    else
        -- gear and other non-commodities: one item per auction, one per press
        local at = Slots(s.id, s.var)[1]
        local dur, dep = Duration(price, function(d)
            return C_AuctionHouse.CalculateItemDeposit(ItemLocation:CreateFromBagAndSlot(at[1], at[2]), d, 1) end)
        if CantPay(s, dep) then return end
        Ready(string.format("POST %s\nat %s %s for %d h, deposit %s%s", StepName(s), label, Money(price), HOURS[dur], dep and Money(dep) or "?", note), function()
            local slot = Slots(s.id, s.var)[1]
            if not slot then return Prepare() end
            local loc = ItemLocation:CreateFromBagAndSlot(slot[1], slot[2])
            ns.LedgerTag("deposit", s.id)
            T.pending = { kind = "post", step = s, n = 1, price = price }
            ArmTimeout(T.pending)
            C_AuctionHouse.PostItem(loc, dur, 1, nil, price)
            Say("Posting...", "wait")
        end)
    end
end

---------------------------------------------------------------------------
-- Posting by hand (Auction.lua): the player's own price and quantity, none of the queue's price rules
---------------------------------------------------------------------------
-- what others ask for an item now: cb(res, err, prices), see Search. A price check of the queue makes way for it
function ns.LookUp(id, var, cb)
    if not ns.ahOpen then return cb(nil, "the auction house is closed") end
    if ns.live.busy or ns.marketBusy then return cb(nil, "a scan is running, try again when it is done") end
    if ns.TradeBusy() then return cb(nil, "the trade queue is busy") end
    if T.phase == "search" then T.fn = nil; Say("Press Next to go on.", "idle") end
    Search(id, function(res, err)
        local prices
        if res and var then res.rows, prices = WithEnding(res.rows, var) end
        cb(res, err, prices)
    end)
end
-- the posting time (dur, or what the queue would take) and its deposit
function ns.PostTerms(id, var, commodity, n, price, dur)
    local at = ns.SellSlots(id, var)[1]
    if not at then return dur end
    local function calc(d)
        if commodity then return C_AuctionHouse.CalculateCommodityDeposit(id, d, n) end
        return C_AuctionHouse.CalculateItemDeposit(ItemLocation:CreateFromBagAndSlot(at[1], at[2]), d, 1)
    end
    if not dur then return Duration(price * n, calc) end
    local ok, dep = pcall(calc, dur)
    return dur, ok and tonumber(dep) or nil
end
-- one auction; only ever called inside the player's click. done() runs when the server confirms it. Returns true, or false and why not
function ns.PostByHand(id, var, commodity, n, price, dur, done)
    if not ns.ahOpen then return false, "Open the auction house first." end
    if ns.TradeBusy() or ns.BrowseBusy and ns.BrowseBusy() then return false, "Wait until the current action is done." end
    local at = ns.SellSlots(id, var)[1]
    if not at then return false, "It is not in your bags any more." end
    local loc = ItemLocation:CreateFromBagAndSlot(at[1], at[2])
    if C_AuctionHouse.IsSellItemValid and not C_AuctionHouse.IsSellItemValid(loc, false) then return false, "The auction house doesn't take this item." end
    local dep
    dur, dep = ns.PostTerms(id, var, commodity, n, price, dur)
    if dep and dep > GetMoney() then return false, "The deposit is " .. Money(dep) .. ", you have " .. Money(GetMoney()) .. "." end
    S.cur, T.fn = nil, nil
    ns.LedgerTag("deposit", id)
    T.pending = { kind = "post", step = { a = "post", id = id, var = var, qty = n }, n = n, price = price, done = done }
    ArmTimeout(T.pending)
    local ok, err
    if commodity then ok, err = pcall(C_AuctionHouse.PostCommodity, loc, dur, n, price)
    else ok, err = pcall(C_AuctionHouse.PostItem, loc, dur, 1, nil, price) end
    if not ok then T.pending = nil; Say("Press Next to go on.", "idle"); return false, tostring(err) end
    Say("Posting...", "wait")
    return true
end
-- prices the player chose: "Check my auctions" leaves those auctions alone
local function HandKey(id, var, price) return id .. ":" .. (var or "") .. ":" .. price end
local function ByHand(id, var, price) return (Q().byHand or {})[HandKey(id, var, price)] ~= nil end
local function NoteByHand(id, var, price)
    local q = Q()
    q.byHand = q.byHand or {}
    for k, t in pairs(q.byHand) do if time() - t > 3 * 86400 then q.byHand[k] = nil end end
    q.byHand[HandKey(id, var, price)] = time()
end

local function Posted()
    local p = T.pending
    if not (p and p.kind == "post") then return end
    T.pending = nil
    local s, q = p.step, Q()
    s.qty = s.qty - p.n
    AddListed(s.id, p.n)
    if q.resell[s.id] then q.resell[s.id] = math.max(0, q.resell[s.id] - p.n); if q.resell[s.id] == 0 then q.resell[s.id] = nil end end
    if s.qty <= 0 then Remove(s) end   -- otherwise the next check drops it when none are left in the bags
    if p.done then   -- by hand: the queue waits for its own button
        NoteByHand(s.id, s.var, p.price)
        T.text, T.phase = "Press Next to go on.", "idle"
        p.done()
        return Note(string.format("posted %d x %s at %s.", p.n, StepName(s), Money(p.price)))
    end
    Note(string.format("posted %d x %s at %s.", p.n, StepName(s), Money(p.price)))
    PrepareSoon(0.8)
end

---------------------------------------------------------------------------
-- Own auctions: cancelling undercut ones
---------------------------------------------------------------------------
-- active own auctions: { { auctionID, id, qty, unit, ending? } }
local function OwnAuctions()
    local out, AH = {}, C_AuctionHouse
    if not (AH and AH.GetNumOwnedAuctions) then return out end
    local active = Enum and Enum.AuctionStatus and Enum.AuctionStatus.Active or 0
    for i = 1, (AH.GetNumOwnedAuctions() or 0) do
        local a = AH.GetOwnedAuctionInfo(i)
        if a and a.auctionID and (a.status == nil or a.status == active) and a.itemKey then
            table.insert(out, { a.auctionID, a.itemKey.itemID, a.quantity or 1, a.buyoutAmount,
                ns.EndingOf(a.itemLink) or ((a.itemKey.itemSuffix or 0) ~= 0 and "?" or nil) })
        end
    end
    return out
end

local function PrepareCancel(s)
    local target
    for _, a in ipairs(OwnAuctions()) do
        if (s.auction and a[1] == s.auction) or (not s.auction and a[2] == s.id) then target = a; break end
    end
    if not target then return Drop(s, "no active auction of yours to cancel (sold or expired?)") end
    Ready(string.format("CANCEL your %d x %s at %s\n%s\nThe deposit is lost; the item comes back by mail.", target[3], StepName(s),
        Money(target[4]), s.why or ""), function()
        T.pending = { kind = "cancel", step = s, auction = target[1], qty = target[3] }
        ArmTimeout(T.pending)
        C_AuctionHouse.CancelAuction(target[1])
        Say("Cancelling...", "wait")
    end)
end

local function Cancelled(auctionID)
    local p = T.pending
    if not (p and p.kind == "cancel" and p.auction == auctionID) then return end
    T.pending = nil
    local s = p.step
    s.qty = (s.qty or 1) - 1
    AddListed(s.id, -(p.qty or 1))
    if s.auction or s.qty <= 0 then Remove(s) end
    if s.repost ~= false then
        table.insert(Q().steps, { a = "post", id = s.id, var = s.var, qty = p.qty, price = s.price, floor = s.floor, src = "undercut", mail = true, t = time(),
            why = "repost after cancel" })
    end
    Note("cancelled " .. StepName(s) .. ".")
    PrepareSoon(0.8)
end

-- search every item of an active own auction. Someone cheaper than you and below market: buy them out if that
-- pays and fits the budget (your auction stays). Your own auction above market (> 5%): cancel it and repost at market.
function ns.CheckUndercuts()
    if not ns.ahOpen then return print("Greedy Goblin: open the auction house first") end
    if T.phase == "job" or ns.live.busy or ns.marketBusy then return print("Greedy Goblin: wait until the current check / scan is done") end
    local AH = C_AuctionHouse
    S.cur = nil
    Say("Reading your auctions...", "job")
    pcall(AH.QueryOwnedAuctions, {})
    C_Timer.After(2, function()
        local own, items = OwnAuctions(), {}
        local byItem = {}
        for _, a in ipairs(own) do
            local key = a[2] .. ":" .. (a[5] or "")   -- every ending on its own
            if not byItem[key] then byItem[key] = {}; table.insert(items, key) end
            table.insert(byItem[key], a)
        end
        if #items == 0 then Note("no active auctions of yours."); T.phase = "idle"; return Prepare() end
        local steps, cancels, clears, kept, i = Q().steps, 0, 0, 0, 0
        for j = #steps, 1, -1 do
            local st = steps[j]
            if (st.src == "undercut" and st.a == "cancel") or (st.src == "clear" and not st.plan and j > 1) then table.remove(steps, j) end
        end
        local function nextItem()
            i = i + 1
            local mine = byItem[items[i] or ""]
            if not mine or not ns.ahOpen then
                T.phase = "idle"
                Note(string.format("my auctions: %d buyout(s) of cheaper listings, %d above market to cancel and repost, %d left as they are.", clears, cancels, kept))
                return Prepare()
            end
            local id, var = mine[1][2], mine[1][5]
            Say(string.format("Checking your auctions %d/%d: %s", i, #items, ns.FullName(id, var)), "job")
            Search(id, function(res)
                local rows, prices = res and res.rows or {}, nil
                if var then rows, prices = WithEnding(rows, var) end
                local market
                if var then market = ns.EndingValue(id, var, prices) elseif not HasEndings(rows) then market = ns.ValueOf(id) end
                local low = rows[1] and rows[1][1]
                if res and market then
                    local myLow = nil
                    -- a listing at our cost floor is as low as it goes: never cancelled for being above market
                    local price = math.floor(not var and LiftedTo(rows, market) or market)   -- what it would be posted at now
                    local top = math.max(price, PaidFloor(id) or 0)
                    for _, a in ipairs(mine) do
                        local unit = a[4]
                        if unit and ByHand(id, var, unit) then kept = kept + 1
                        elseif unit and unit > top * 1.05 and unit * a[3] >= 10000 then
                            table.insert(steps, { a = "cancel", id = id, var = var, auction = a[1], qty = 1, price = math.floor(market), src = "undercut",
                                why = string.format("your price %s is above %s %s: repost at that", Money(unit), price > market and "the lowest listing" or "market", Money(price)) })
                            cancels = cancels + 1
                        elseif unit then myLow = math.min(myLow or unit, unit) end
                    end
                    if myLow and low and low < myLow then
                        local clear = ClearStep(id, rows, math.min(myLow, math.floor(market)), res.commodity, false, var)
                        if clear then table.insert(steps, clear); clears = clears + 1 else kept = kept + 1 end
                    end
                end
                nextItem()
            end)
        end
        nextItem()
    end)
end

---------------------------------------------------------------------------
-- Deals in the last market scan: snipe / disenchant / below vendor price
---------------------------------------------------------------------------
local function Ladder(s)
    local out = {}
    for p, q in tostring(s or ""):gmatch("(%d+):(%d+)") do table.insert(out, { tonumber(p), tonumber(q) }) end
    return out
end
ns.Ladder = Ladder

-- units listed below the market value, the ones a snipe would buy included. The ladder has only the 8 cheapest
-- prices: when all of them are below market, the units beyond it count as below market too
local function BelowMarket(it, ladder, market)
    local below, all, last = 0, 0, 0
    for _, t in ipairs(ladder) do
        all, last = all + t[2], t[1]
        if t[1] < market then below = below + t[2] end
    end
    if last < market and (it.q or 0) > all then below = below + it.q - all end
    return below
end

-- a new scan against an older plan: buys that no longer pay go, the others shrink to what is still listed.
-- Buys to keep stay (they are wanted for something else), and so does everything whose value isn't known now
ns.BelowMarket = BelowMarket
local function CheckPlanBuys(scan)
    local q, gone = Q(), 0
    if (q.planMade or 0) >= (scan.time or 0) then return 0 end
    local T = ns.trade
    local current = Current()
    for j = #q.steps, 1, -1 do
        local s = q.steps[j]
        local busy = s == current and (T.phase == "quote" or T.phase == "confirm" or T.phase == "wait")
        if s.a == "buy" and s.src == "plan" and (s.use == "resell" or s.use == "vendor" or s.use == "de") and not busy then
            local it = scan.items[s.id]
            local ladder = Ladder(it and (s.var and it.v and it.v[s.var] or not s.var and it.ladder))
            local market = s.use == "resell" and (s.var and ns.EndingValue(s.id, s.var) or not s.var and ns.ValueOf(s.id)) or nil
            local net
            if s.use == "vendor" then net = select(11, GetItemInfo(s.id))
            elseif s.use == "de" then net = Tsm("Destroy", s.id); net = net and net * (1 - AH_CUT)
            elseif market then net = (s.var and market or ns.ResaleValue(s.id, market)) * (1 - AH_CUT) end
            local each, all = WorthClicks(s.id, s.use)
            local listed, n, profit = 0, 0, 0
            for _, t in ipairs(ladder) do
                if t[1] > s.max then break end
                listed = listed + t[2]
                if net and net - t[1] > 0 and net - t[1] >= each then
                    local take = math.min(t[2], s.qty - n)
                    n, profit = n + take, profit + take * (net - t[1])
                end
            end
            -- all of the 8 cheapest prices saved are within the limit: more may be listed than we know
            local more = ladder[1] and ladder[#ladder][1] <= s.max
            local why
            if listed == 0 then why = "none listed at or below " .. Money(s.max) .. " any more"
            elseif net and (n == 0 or (profit < all and not more)) then why = "it no longer pays"
            elseif market and not s.var then
                local ok, perDay = SellsWell(s.id)
                local day = ok and math.max(1, math.floor(perDay))
                local room = day and day - Holding(s.id)
                if day and BelowMarket(it, ladder, market) > day then why = "too many are listed below market now"
                elseif room and room <= 0 then why = "you already have " .. Holding(s.id) .. " to sell, about a day of sales or more"
                elseif room and room < s.qty then s.qty, n = room, math.min(n, room) end
            end
            if why then
                if s == current then S.cur, T.fn, T.phase = nil, nil, "idle" end
                table.remove(q.steps, j); gone = gone + 1
                print("|cff33ff99Greedy Goblin|r old plan step removed: buy " .. s.qty .. " x " .. StepName(s) .. " - " .. why .. ".")
            elseif net and not more and n < s.qty then
                s.qty, s.why = n, "resell: " .. n .. " still listed cheap enough, profit about " .. Money(profit)
                if s.use ~= "resell" then s.why = n .. " still listed cheap enough, profit about " .. Money(profit) end
                if s == current then S.cur, T.fn, T.phase = nil, nil, "idle" end
            end
        end
    end
    return gone
end

---------------------------------------------------------------------------
-- How long a deal takes to sell: what is listed cheaper + what you bring, against the units sold per day (TSM, region).
-- Disenchant deals count the dust, essences, shards or crystals that come out, not the gear
---------------------------------------------------------------------------
-- the main material by item level (up to, green armor, green weapon, blue); epics give the blue's shard, from 56 Nexus Crystal
local MATS = {
    { 15, 10940, 10938, 10978 }, { 25, 10940, 10939, 10978 }, { 30, 11083, 10939, 11084 }, { 35, 11083, 11134, 11138 }, { 40, 11137, 11135, 11139 },
    { 45, 11137, 11174, 11177 }, { 50, 11176, 11175, 11178 }, { 55, 11176, 16202, 14343 }, { 9999, 16204, 16203, 14344 },
}
local NEXUS = 20725
-- the material's item id, and about how many of it one item gives
local function Material(id)
    local _, _, quality, level, _, _, _, _, _, _, _, class = GetItemInfo(id)
    if not (quality and level) then return end
    local mat
    for _, m in ipairs(MATS) do
        if level <= m[1] then mat = quality >= 3 and m[4] or class == 2 and m[3] or m[2]; break end
    end
    if quality == 4 and level >= 56 then mat = NEXUS end
    local worth, price = Tsm("Destroy", id), Tsm("DBMarket", mat)
    return mat, worth and price and price > 0 and worth / price or nil
end
-- fills in d.sells (days), and d.mat, d.mats for disenchant deals; nothing when the sales aren't known
local function AddSellTime(d, scan)
    if d.src == "vendor" then d.sells = 0; return end
    local id, n, it = d.id, d.qty, scan.items[d.id]
    local ahead = 0
    if d.src == "de" then
        local mat, each = Material(id)
        if not each then return end
        id, n = mat, each * d.qty
        local known = GreedyGoblinDB.items and GreedyGoblinDB.items[mat]
        d.mat, d.mats = GetItemInfo(mat) or known and known.name, math.floor(n + 0.5)
        local listed, value = scan.items[mat], ns.ValueOf(mat)
        if listed and value then ahead = BelowMarket(listed, Ladder(listed.ladder), value) end
    elseif d.src == "snipe" and it and d.value then
        ahead = math.max(0, BelowMarket(it, Ladder(it.ladder), d.value) - d.qty)
    end
    local _, perDay = ns.SalesOf(id)
    if d.var and perDay and it and it.v and (it.n or 0) > 0 then   -- the sales are those of all endings: this one's part of them
        local part = 0
        for _, t in ipairs(Ladder(it.v[d.var])) do part = part + t[2] end
        perDay = perDay * math.min(1, math.max(part, 1) / it.n)
    end
    if perDay and perDay > 0 then d.sells = (ahead + n) / perDay end
end
function ns.SellText(days)
    if not days then return "?" end
    if days == 0 then return "at once" end
    local h = days * 24
    if h < 1.5 then return "1 hour" end
    if h < 36 then return string.format("%d hours", math.floor(h + 0.5)) end
    return string.format(days < 10 and "%.1f days" or "%.0f days", days)
end

-- deals the player skipped or took out stay out of the queue until the next full scan (Add on their tab puts them back)
local function SkipKey(d) return (d.src or "") .. ":" .. d.id .. ":" .. (d.var or "") end
local function Skipped()
    local m, q = GreedyGoblinDB.market, Q()
    local t = m and m.latest and m.latest.time or 0
    if not q.skipped or q.skipped.t ~= t then q.skipped = { t = t, deals = {} } end
    return q.skipped.deals
end

function ns.FindDeals(quiet)
    local m = GreedyGoblinDB.market
    local scan = m and m.latest
    if not (scan and scan.items) then return print("Greedy Goblin: no market scan yet - press Scan market at the AH first") end
    local st = Settings()
    local minProfit, vendorMin = tonumber(st.minProfit) or 500, tonumber(st.vendorMinProfit) or 50
    local minRoi = (tonumber(st.minRoi) or 15) / 100
    local snipePct, maxUnit = (tonumber(st.snipePct) or 70) / 100, tonumber(st.maxBuyUnit) or 0
    local canDE = CanDisenchant()
    local deals, small, purse = {}, {}, BudgetLeft()
    for id, it in pairs(scan.items) do
        local name, _, quality, _, _, _, _, _, _, _, sellPrice, classID = GetItemInfo(id)
        if name then
            local value = ns.ValueOf(id)
            local real = ns.ResaleValue(id, value)
            local bad, carry   -- asked only when there is a deal: why not to resell it, and how many more you may carry
            local function Bad() if bad == nil then bad = ns.NoResale(id) or false end; return bad end
            -- green gear may have random endings: the scan says so (it.v); a scan made before addon 1.11.0 doesn't know
            local blended = it.v ~= nil or (not scan.ends and quality == 2 and (classID == 2 or classID == 4))
            local de = canDE and (classID == 2 or classID == 4) and quality and quality >= 2 and quality <= 4 and Tsm("Destroy", id)
            -- profit per unit of each use at price p (nil = not a deal for that use)
            local uses = {
                vendor = sellPrice and sellPrice > 0 and function(p) return sellPrice - p end,
                de = de and function(p) return de * (1 - AH_CUT) - p end,
                -- (gear with random endings is no snipe at the blended price: see EndingDeals below)
                snipe = value and not blended and SellsWell(id) and function(p) return p <= real * snipePct and real * (1 - AH_CUT) - p end,
            }
            -- each use on its own: every cheap tier that pays for that use, then the best use that clears its threshold
            local best
            for use, f in pairs(uses) do
                if f then
                    local a = { use = use, qty = 0, profit = 0, max = 0, cost = 0 }
                    local each, all = WorthClicks(id, use)
                    -- a resale buy takes no more than about a day of region sales: the rest would sit unsold
                    -- and what we already hold counts too, or every scan would buy another day's worth
                    local cap = use == "snipe" and math.max(1, math.floor(select(2, SellsWell(id)) or 1)) or nil
                    local room = cap and cap - Holding(id)
                    local ladder = Ladder(it.ladder)
                    for _, t in ipairs(ladder) do
                        local p, qty = t[1], t[2]
                        if maxUnit > 0 and p > maxUnit then break end
                        if room then if a.qty >= room then break end; qty = math.min(qty, room - a.qty) end
                        local pu = f(p)
                        if not pu or pu <= 0 or pu < each then break end   -- tiers are cheapest first: the rest pay even less
                        a.qty, a.profit, a.max, a.cost = a.qty + qty, a.profit + pu * qty, p, a.cost + p * qty
                    end
                    local enough = use == "vendor" and a.profit >= vendorMin or (a.profit >= minProfit and a.profit >= a.cost * minRoi)
                    if a.profit < all then enough = false end   -- not worth the clicking
                    -- posted at market (never undercut), it sells only after everything that stays listed below market:
                    -- more than a day of sales there = not a snipe
                    if cap and a.qty > 0 and BelowMarket(it, ladder, value) > cap then enough = false end
                    if a.qty > 0 and enough and not (use == "snipe" and Bad()) then
                        carry = carry or ns.CarryRoom(id) or math.huge
                        if a.qty > carry then   -- unique: only the cheapest, and only when that still pays
                            a.qty, a.max, a.cost = 1, ladder[1][1], ladder[1][1]
                            a.profit = f(a.max)
                            enough = carry >= 1 and a.profit >= (use == "vendor" and vendorMin or math.max(minProfit, a.cost * minRoi))
                        end
                        if enough and (not best or a.profit > best.profit) then best = a end
                    end
                end
            end
            local g = GapIn(id, Ladder(it.ladder), value, purse, true)
            if g and (Bad() or g.qty > (ns.CarryRoom(id) or math.huge)) then g = nil end
            local little = g and g.profit < GapLeast()   -- only for the tab, never queued by itself
            if g and not (little and best) and (not best or g.profit > best.profit) then best = g; g.use = "gap" end
            if best then
                local use = best.use
                local why = use == "vendor" and ("merchant pays " .. Money(sellPrice))
                    or use == "de" and ("disenchants to about " .. Money(de))
                    or use == "gap" and ("next price up " .. Money(best.value))
                    or ("market " .. Money(value))
                table.insert(best == g and little and small or deals, { a = "buy", id = id, qty = best.qty, max = best.max, src = use, use = (use == "snipe" or use == "gap") and "resell" or use,
                    value = best.value or value, profit = best.profit, cost = best.cost, why = why .. ", profit about " .. Money(best.profit) })
            end
        end
    end
    local good = ns.EndingDeals(scan, minProfit, minRoi, SellsWell)
    for i = #good, 1, -1 do
        if ns.NoResale(good[i].id, true) or good[i].qty > (ns.CarryRoom(good[i].id) or math.huge) then table.remove(good, i) end
    end
    scan.endingDeals = good   -- plan.ps1 reads them
    for _, d in ipairs(good) do if d.profit >= d.qty * 2 * PerPress() then table.insert(deals, d) end end
    CheckPlanBuys(scan)
    -- every deal found, for the deal tabs (Pages.lua): copies, the queue changes its own steps
    ns.found, ns.foundAt = {}, scan.time
    for _, l in ipairs({ deals, small }) do
        for _, d in ipairs(l) do
            AddSellTime(d, scan)
            if d.mats then d.why = d.why .. ", about " .. d.mats .. " " .. (d.mat or "materials") .. " in all" end
            if d.sells and d.sells > 0 then d.why = d.why .. ", sells in about " .. ns.SellText(d.sells) end
            local c = {}; for k, v in pairs(d) do c[k] = v end; table.insert(ns.found, c)
        end
    end
    table.sort(ns.found, function(x, y) return x.profit > y.profit end)
    for _, d in ipairs(ns.found) do d.name = d.name or GetItemInfo(d.id) end   -- the desktop app has only what is saved
    GreedyGoblinDB.found = { t = scan.time, list = ns.found }   -- still there after a reload
    local steps = Q().steps
    -- what the plan buys already is not bought a second time
    for j = #deals, 1, -1 do
        for _, s in ipairs(steps) do
            if s.plan and s.a == "buy" and s.id == deals[j].id and s.var == deals[j].var then table.remove(deals, j); break end
        end
    end
    for j = #steps, 1, -1 do
        local s = steps[j]
        -- the old deals go (the scan is newer); the first one stays only while it is being bought right now
        local busy = j == 1 and ns.trade and ns.trade.phase ~= "idle"
        if s.a == "buy" and DEAL[s.src] and not busy then table.remove(steps, j) end
    end
    local kept = steps[1]
    if kept and kept.a == "buy" then
        for j = #deals, 1, -1 do if deals[j].id == kept.id and deals[j].var == kept.var and deals[j].src == kept.src then table.remove(deals, j) end end
    end
    -- the most profitable use of the gold: every kind of deal competes, best profit per gold spent first,
    -- taken while the budget lasts (a deal that doesn't fit is passed over for smaller ones)
    table.sort(deals, function(x, y) return x.profit / math.max(1, x.cost) > y.profit / math.max(1, y.cost) end)
    local left, limit, queued, profit = BudgetLeft(), tonumber(st.maxDeals) or 100, 0, 0
    local skipped, room, full = Skipped(), ns.BagRoom(true), 0
    local free = left
    for _, d in ipairs(deals) do
        if queued >= limit then break end
        local need = d.cost + (d.use == "resell" and ns.PostFee(d.id, d.value, d.qty) or 0)
        if need <= left and not skipped[SkipKey(d)] then
            local slots = ns.SlotsFor(d.id, d.qty)
            if slots <= room then
                table.insert(steps, d)
                left, room, queued, profit = left - need, room - slots, queued + 1, profit + d.profit
            else full = full + 1 end
        end
    end
    if not quiet or #deals > 0 then
        Note(string.format("deals in the scan of %s: %d found, %d queued for %s, profit about %s%s.", ns.AgoText(scan.time), #deals, queued,
            Money(free - left), Money(profit), (full > 0 and string.format(" (%d left out: no room in your bags)", full) or "") .. (canDE and "" or " (no Disenchant on this character: disenchant deals off)")))
    end
    if T.phase == "idle" then Prepare() end
end

---------------------------------------------------------------------------
-- Quick check: a full scan is allowed only every 15 minutes, good deals are gone sooner. One press looks up the deals
-- found last and the stackable items with the most gold changing hands, live and one by one, puts the new listings into
-- the last scan and looks for deals again. Only searches: it never buys. A second press stops it
---------------------------------------------------------------------------
local QUICK_ITEMS, QUICK_DEALS = 80, 40
local function QuickList(scan)
    local list, seen, rest = {}, {}, {}
    local function Add(id) if not seen[id] then seen[id] = true; table.insert(list, id) end end
    for _, d in ipairs(ns.found or {}) do if #list < QUICK_DEALS then Add(d.id) end end   -- best profit first
    for id in pairs(scan.items) do
        if not seen[id] and Stackable(id) then
            local sells, perDay = SellsWell(id)
            local value = sells and ns.ValueOf(id)
            if value then table.insert(rest, { id, value * perDay }) end
        end
    end
    table.sort(rest, function(x, y) if x[2] ~= y[2] then return x[2] > y[2] end; return x[1] < y[1] end)
    for _, r in ipairs(rest) do if #list >= QUICK_ITEMS then break end; Add(r[1]) end
    return list
end
-- one item's live listings in the form of a scan
local function QuickSave(scan, id, rows)
    if not rows[1] then scan.items[id] = nil; return end
    local old = scan.items[id] or {}
    local it = ns.PriceStats(rows, Stackable(id) and 20 or nil)
    it.name, it.n, it.s, it.t = old.name or Name(id), #rows, old.s, time()
    if HasEndings(rows) then
        local by = {}
        for _, r in ipairs(rows) do by[r[4]] = by[r[4]] or {}; table.insert(by[r[4]], r) end
        it.v = {}
        for key, l in pairs(by) do it.v[key] = ns.PriceStats(l).ladder end
    end
    scan.items[id] = it
end
local function DealKey(d) return d.src .. ":" .. d.id .. ":" .. (d.var or "") end

function ns.QuickCheck()
    if ns.quick then ns.quick.stop = true; return end
    if not ns.ahOpen then return print("Greedy Goblin: open the auction house first") end
    if ns.live.busy or ns.marketBusy or ns.scanRequested then return print("Greedy Goblin: wait until the current scan is done") end
    if ns.BrowseBusy and ns.BrowseBusy() then return print("Greedy Goblin: wait until the purchase in the Browse tab is done") end
    if ns.TradeBusy() then return end
    local m = GreedyGoblinDB.market
    local scan = m and m.latest
    if not (scan and scan.items) then return print("Greedy Goblin: press Scan market once first, the quick check builds on it") end
    local known, list = {}, QuickList(scan)
    for _, d in ipairs(ns.FoundDeals()) do known[DealKey(d)] = true end
    if #list == 0 then return print("Greedy Goblin: nothing to check - it needs TSM's sales data") end
    local run = { n = #list, i = 0, ok = 0 }
    ns.quick, S.cur, T.fn = run, nil, nil
    local function nextItem()
        if ns.quick ~= run then return end   -- the auction house closed, or the queue was cleared
        if run.stop or run.i >= run.n or m.latest ~= scan then
            ns.quick, T.phase = nil, "idle"
            ns.FindDeals(true)
            local new = 0
            for _, d in ipairs(ns.FoundDeals()) do if not known[DealKey(d)] then new = new + 1 end end
            return Note(string.format("quick check: %d of %d items checked, %d new deal(s), %d in all.", run.ok, run.n, new, #ns.FoundDeals()))
        end
        run.i = run.i + 1
        local id = list[run.i]
        Say(string.format("Quick check %d/%d: %s", run.i, run.n, Name(id)), "job")
        Search(id, function(res)
            if res and ns.quick == run then
                run.ok = run.ok + 1
                QuickSave(scan, id, res.rows)
            end
            nextItem()
        end)
    end
    nextItem()
end

-- the deals to show: gap flips only from the least profit chosen on their tab
function ns.FoundDeals()
    local out = {}
    for _, d in ipairs(ns.found or {}) do if (d.src ~= "gap" or d.profit >= GapLeast()) and (d.src ~= "vendor" or not ns.NoVendor(d.id)) then table.insert(out, d) end end
    return out
end
-- the least profit of gap flips was changed: the ones below it leave the queue (not the one being bought right now)
function ns.SetGapProfit(copper)
    Settings().gapProfit = copper
    local steps, p = Q().steps, T.phase
    local busy = not (p == "idle" or p == "ready" or p == "search")
    local gone = false
    for j = #steps, 1, -1 do
        local s = steps[j]
        if s.a == "buy" and s.src == "gap" and (s.profit or 0) < copper and not (busy and j == 1) then table.remove(steps, j); gone = true end
    end
    if gone and not busy then Prepare() end
end

-- a purchase, post or cancel is under way: the queue must not change now (a price check may be started over)
function ns.TradeBusy()
    local p = T.phase
    if p == "idle" or p == "ready" or p == "search" then return false end
    print("Greedy Goblin: wait until the trade queue's current action is done")
    return true
end
-- one deal from the tabs: into the queue, or out of it when it is there already
function ns.QueuedDeal(d)
    for _, s in ipairs(Q().steps) do if s.a == "buy" and s.id == d.id and s.var == d.var and s.src == d.src then return s end end
end
function ns.ToggleDeal(d)
    local s = ns.QueuedDeal(d)
    if ns.TradeBusy() then return end
    if DEAL[d.src] then Skipped()[SkipKey(d)] = s and true or nil end
    if s then Remove(s) else
        local c = {}; for k, v in pairs(d) do c[k] = v end
        table.insert(Q().steps, c)
    end
    Prepare()
end

-- items bought to resell, plus enchanting mats in the bags: one post step each
function ns.QueueResell()
    local q, have, added = Q(), {}, 0
    for _, s in ipairs(q.steps) do if s.a == "post" then have[s.id] = true end end
    local want = {}
    for id, n in pairs(q.resell) do if n > 0 then want[id] = true end end
    for _, bag in ipairs(ns.BagList()) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            local id = ns.ItemIDFromLink(GetSlotLink(bag, slot))
            if id and ENCHANT_MATS[id] then want[id] = true end
        end
    end
    for id in pairs(want) do
        local n = BagCount(id)
        if n > 0 and not have[id] and not ns.GivenUp(id) then
            table.insert(q.steps, { a = "post", id = id, qty = n, price = ns.ValueOf(id), src = "resell", why = "resell" })
            added = added + 1
        end
    end
    Note(added .. " item(s) queued to post.")
    if T.phase == "idle" then Prepare() end
end

---------------------------------------------------------------------------
-- A plan from outside the game (Plan.lua)
---------------------------------------------------------------------------
local function ImportPlan()
    local p = GreedyGoblinPlan
    if type(p) ~= "table" or type(p.steps) ~= "table" or not p.made then return end
    local q = Q()
    if q.planMade == p.made then return end
    -- the plan replaces the old plan and the deals found in game: it already weighed them against everything else.
    -- Gap deals stay (the plan doesn't look for them), unless it buys the same item; they get only gold it leaves over
    local buys = {}
    for _, st in ipairs(p.steps) do if st.a == "buy" and tonumber(st.id) then buys[tonumber(st.id)] = true end end
    for j = #q.steps, 1, -1 do
        local s = q.steps[j]
        if s.plan or (s.a == "buy" and DEAL[s.src] and (s.src ~= "gap" or buys[s.id])) then table.remove(q.steps, j) end
    end
    local added, pos = 0, 1
    for _, st in ipairs(p.steps) do
        local a, id, qty = st.a, tonumber(st.id), tonumber(st.qty) or 1
        local ok = id and qty > 0 and ((a == "buy" and tonumber(st.max)) or a == "post" or a == "cancel")
        if a == "vendor" and id and qty > 0 then   -- not an AH step: the merchant button sells it
            q.vendor[id] = (q.vendor[id] or 0) + qty
            added = added + 1
        elseif ok then
            table.insert(q.steps, pos, { a = a, id = id, var = type(st.var) == "string" and st.var or nil, qty = qty, max = tonumber(st.max), price = tonumber(st.price), floor = tonumber(st.floor),
                use = st.use or (a == "buy" and "keep" or nil), value = tonumber(st.value), src = "plan", plan = true,
                clear = st.clear, why = st.why })
            pos, added = pos + 1, added + 1
        end
    end
    q.planMade = p.made
    q.planBudget, q.planSpent = tonumber(p.budget) or 0, 0
    print(string.format("|cff33ff99Greedy Goblin|r plan from %s loaded: %d step(s), budget %s%s.", date("%d.%m %H:%M", p.made), added,
        Money(q.planBudget), p.note and (" - " .. p.note) or ""))
    if q.planBudget > GetMoney() then print("|cffff4444Greedy Goblin|r you have less gold than the plan was made for - it may not complete.") end
end

---------------------------------------------------------------------------
-- Next / Skip / Clear
---------------------------------------------------------------------------
Prepare = function()
    T.fn = nil
    if T.phase == "job" then return end
    local s = Current()
    if not s then
        local parked, short, least = NumParked(), Waiting()
        if short > 0 then
            return Say(string.format("%d post(s) wait for gold: the smallest fee is %s and you have %s.\nSell something to a merchant%s, then press Next. Skip drops one.",
                short, Money(least), Money(GetMoney()), parked > 0 and " or collect your mail" or ""), "idle")
        end
        if parked > 0 then return Say(string.format("Buys done. Go to the mailbox and press Collect all, then come back and press Next: %d post(s) wait for those items.", parked), "idle") end
        return Say("Nothing to do. Press Make a plan.", "idle")
    end
    if not ns.ahOpen then return Say("Open the auction house.", "idle") end
    if ns.live.busy or ns.marketBusy then return Say("Wait: a scan is running. Press Next when it is done.", "idle") end
    if s.a == "cancel" then
        pcall(C_AuctionHouse.QueryOwnedAuctions, {})
        Say("Reading your auctions...", "search")
        return C_Timer.After(1.5, function() if Current() == s then PrepareCancel(s) end end)
    end
    if s.a == "post" and BagCount(s.id, s.var) == 0 then return Drop(s, "not in your bags (bought or cancelled items arrive by mail)") end
    Say("Checking " .. StepName(s) .. " on the AH...", "search")
    Search(s.id, function(res, err)
        if Current() ~= s then return end
        if not res then return Say("Search failed (" .. tostring(err) .. "). Next: try again, Skip: drop it.", "idle") end
        local ok, e = pcall(s.a == "buy" and PrepareBuy or PreparePost, s, res)
        if not ok then Say("Error: " .. tostring(e), "idle") end
    end)
end
ns.TradePrepare = function() if T.phase ~= "job" then Prepare() end end

-- the ONLY place a protected AH call is made: directly inside the user's click / key press
function ns.TradeNext()
    if not ns.ahOpen then return print("Greedy Goblin: open the auction house first") end
    if ns.BrowseBusy and ns.BrowseBusy() then return print("Greedy Goblin: wait until the purchase in the Browse tab is done") end
    if (T.phase == "ready" or T.phase == "confirm") and T.fn then
        local fn = T.fn
        T.fn = nil
        local ok, err = pcall(fn)
        if not ok then T.pending = nil; Say("Error: " .. tostring(err) .. "\nNext: check again.", "idle") end
    elseif T.phase == "search" or T.phase == "wait" or T.phase == "quote" or T.phase == "job" then
        print("Greedy Goblin: wait - " .. (T.text or ""):gsub("\n", " "))
    else
        Prepare()
    end
end
function GreedyGoblin_TradeNext() ns.TradeNext() end   -- key binding (Bindings.xml)
BINDING_HEADER_GREEDYGOBLIN = "Greedy Goblin"
BINDING_NAME_GREEDYGOBLIN_NEXT = "Trade queue: next action (at the AH)"
_G["BINDING_NAME_CLICK GreedyGoblinDEButton:LeftButton"] = "Disenchant the next item bought for it"

function ns.TradeSkip()
    if T.phase == "job" then return print("Greedy Goblin: wait until the check is done") end
    local s = Current()
    if not s then s = select(3, Waiting()) end
    if not s then return end
    if T.pending and T.pending.kind == "confirmwait" then pcall(C_AuctionHouse.CancelCommoditiesPurchase) end
    T.pending, S.cur = nil, nil
    if s.a == "buy" and DEAL[s.src] then Skipped()[SkipKey(s)] = true end
    Remove(s)
    T.phase = "idle"
    Prepare()
end

StaticPopupDialogs["GREEDYGOBLIN_CLEAR"] = {
    text = "Greedy Goblin: remove every step from the trade queue?",
    button1 = YES or "Yes", button2 = NO or "No",
    OnAccept = function() Q().steps = {}; ns.quick = nil; T.pending, S.cur = nil, nil; T.phase = "idle"; Prepare() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}
function ns.TradeClear() StaticPopup_Show("GREEDYGOBLIN_CLEAR") end

---------------------------------------------------------------------------
-- At a merchant: sell grey junk and what is marked for the vendor (bought below what a merchant pays, or a
-- merchant pays more than the AH would after its cut). Only profitable sales. Not an AH action: one click sells them all.
---------------------------------------------------------------------------
-- gear a plan gave up on because it kept coming back: asked again for the very piece, as one with another ending may have dropped since
local function StillGivenUp(marks, id, bag, slot)
    local m = Q()[marks]
    if not (m and (m[id] or 0) > 0 and ns.IsGear(id)) then return true end
    return ns.GivenUp(id, ns.PricedEnding(GetSlotLink(bag, slot))) ~= nil
end
local function VendorPlan()   -- { {bag, slot, id, count} } of what the merchant button sells now
    local q, out, left = Q(), {}, {}
    for id, n in pairs(q.vendor) do left[id] = n end
    for _, bag in ipairs(ns.BagList()) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            local id = ns.ItemIDFromLink(GetSlotLink(bag, slot))
            if id then
                local n = SlotCount(bag, slot)
                local _, _, quality, _, _, _, _, _, _, _, sell = GetItemInfo(id)
                if quality == 0 and (sell or 0) > 0 then
                    table.insert(out, { bag, slot, id, n })   -- grey junk: always worth selling
                elseif left[id] and left[id] > 0 and n <= left[id] and (sell or 0) > 0 and StillGivenUp("bagVendor", id, bag, slot) then
                    -- never a stack bigger than what is marked: the rest may be the player's own
                    table.insert(out, { bag, slot, id, n }); left[id] = left[id] - n
                end
            end
        end
    end
    return out
end

-- a merchant refuses this item, whatever its price says: no merchant deals with it any more. What was bought for a
-- merchant is posted at the auction house instead (held: how many are in the bags)
function ns.RefusedByMerchant(id, held)
    local _, _, _, _, _, _, _, _, _, _, sell = GetItemInfo(id)
    if (sell or 0) == 0 then return end   -- known already, or never had a price
    GreedyGoblinDB.noVendor = GreedyGoblinDB.noVendor or {}
    GreedyGoblinDB.noVendor[id] = true
    local q = Q()
    local bought = held or q.vendor[id] or 0
    q.vendor[id] = nil
    if q.bagVendor then q.bagVendor[id] = nil end
    if bought > 0 and q.cost[id] then q.resell[id] = (q.resell[id] or 0) + bought end
    if T.phase == "idle" or T.phase == "ready" or T.phase == "search" then
        for j = #q.steps, 1, -1 do if q.steps[j].id == id and q.steps[j].use == "vendor" then table.remove(q.steps, j) end end
    end
    if ns.RepaintBags then ns.RepaintBags() end
    print(string.format("|cff33ff99Greedy Goblin|r merchants don't buy %s, though the game shows a price of %s: remembered, no more merchant deals with it.",
        Name(id), Money(sell)))
end

-- what was offered to the merchant lately. A refusal doesn't say which item it was: it is what is still in its slot
-- afterwards, and nothing is learned when more is left than was refused (a slow server)
local tries, refusals = {}, 0
local merchantOpen = false
local function Offered(bag, slot)
    local id = ns.ItemIDFromLink(GetSlotLink(bag, slot))
    if merchantOpen and id then table.insert(tries, { bag, slot, id, SlotCount(bag, slot), GetTime() }) end
end
local function LearnRefusals()
    local left, held, seen = 0, {}, {}
    for _, t in ipairs(tries) do
        local slot = t[1] .. ":" .. t[2]   -- clicked twice: still one stack
        if not seen[slot] and ns.ItemIDFromLink(GetSlotLink(t[1], t[2])) == t[3] and SlotCount(t[1], t[2]) == t[4] then
            if not held[t[3]] then left = left + 1 end
            held[t[3]], seen[slot] = (held[t[3]] or 0) + t[4], true
        end
    end
    if left <= refusals then for id, n in pairs(held) do ns.RefusedByMerchant(id, n) end end
    tries, refusals = {}, 0
end
ns.On("MERCHANT_SHOW", function() merchantOpen, tries, refusals = true, {}, 0 end)
ns.On("MERCHANT_CLOSED", function() merchantOpen = false end)
ns.On("UI_ERROR_MESSAGE", function(_, _, msg)
    if #tries == 0 or msg ~= (ERR_VENDOR_DOESNT_BUY or "The merchant doesn't want that item.") then return end
    for i = #tries, 1, -1 do if GetTime() - tries[i][5] > 5 then table.remove(tries, i) end end
    refusals = refusals + 1
    if refusals == 1 then C_Timer.After(2, LearnRefusals) end
end)
ns.On("PLAYER_LOGIN", function()   -- items the player sells by hand (right-click)
    if C_Container and C_Container.UseContainerItem then hooksecurefunc(C_Container, "UseContainerItem", function(bag, slot) pcall(Offered, bag, slot) end) end
end)

function ns.SellToVendor()
    local q, sold, gold = Q(), 0, 0
    for _, e in ipairs(VendorPlan()) do
        Offered(e[1], e[2])
        UseSlot(e[1], e[2])
        if q.vendor[e[3]] then
            q.vendor[e[3]] = q.vendor[e[3]] - e[4]
            if q.vendor[e[3]] <= 0 then q.vendor[e[3]] = nil end
            if q.bagVendor and q.bagVendor[e[3]] then q.bagVendor[e[3]] = math.min(q.bagVendor[e[3]], q.vendor[e[3]] or 0) end
        end
        sold, gold = sold + e[4], gold + e[4] * VendorSell(e[3])
    end
    print(string.format("|cff33ff99Greedy Goblin|r sold %d item(s) to the merchant for about %s.", sold, Money(gold)))
end
ns.SellVendorFlips = ns.SellToVendor

local function VendorValueInBags()
    local gold = 0
    for _, e in ipairs(VendorPlan()) do gold = gold + e[4] * VendorSell(e[3]) end
    return gold
end

---------------------------------------------------------------------------
-- At the mailbox: take the gold and items of every mail (AH sales, purchases, cancelled / expired auctions).
-- Cash-on-delivery mails are never taken (they cost gold). Not an AH action: one click, then paced like Postal.
---------------------------------------------------------------------------
local mail = { busy = false }
local function FreeSlots()
    local n = 0
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local free = (C_Container and C_Container.GetContainerNumFreeSlots or GetContainerNumFreeSlots)(bag)
        n = n + (free or 0)
    end
    return n
end
ns.FreeSlots = FreeSlots
function ns.CollectMail()
    if mail.busy then mail.busy = false; return end   -- the button doubles as Stop
    mail.busy, mail.gold, mail.items, mail.skipped = true, 0, 0, 0
    local i = (GetInboxNumItems() or 0)
    local startMoney = GetMoney()
    local function step()
        if not mail.busy or not mail.open then mail.busy = false; return end
        if i < 1 then
            mail.busy = false; Q().mailVisit = time()
            print(string.format("|cff33ff99Greedy Goblin|r mail collected: %s gold, %d item(s)%s.", Money(GetMoney() - startMoney), mail.items,
                mail.skipped > 0 and string.format(", %d cash-on-delivery mail(s) left alone", mail.skipped) or ""))
            return Refresh()
        end
        local _, _, _, _, money, cod, _, itemCount = GetInboxHeaderInfo(i)
        if (cod or 0) > 0 then mail.skipped = mail.skipped + 1; i = i - 1; return C_Timer.After(0, step) end
        if (itemCount or 0) > 0 and FreeSlots() == 0 then
            mail.busy = false
            print("|cffff4444Greedy Goblin|r bags full - sell to a merchant or post, then press Collect all again.")
            return
        end
        if (money or 0) > 0 or (itemCount or 0) > 0 then
            mail.items = mail.items + (itemCount or 0)
            if AutoLootMailItem then AutoLootMailItem(i)
            else
                if (money or 0) > 0 then TakeInboxMoney(i) end
                for a = 1, (ATTACHMENTS_MAX_RECEIVE or 16) do if GetInboxItemLink(i, a) then TakeInboxItem(i, a); break end end
            end
        end
        i = i - 1
        C_Timer.After(0.6, step)   -- the server needs a moment per mail
    end
    step()
end

---------------------------------------------------------------------------
-- Disenchanting what was bought for it: a secure button, one cast per click
---------------------------------------------------------------------------
local function NextToDisenchant()
    for id, left in pairs(Q().de) do
        if left > 0 then
            for _, slot in ipairs(Slots(id)) do if StillGivenUp("bagDe", id, slot[1], slot[2]) then return id, slot end end
        end
    end
end

local deTarget, deBefore
local function SetupDisenchantButton(parent)
    local b = CreateFrame("Button", "GreedyGoblinDEButton", parent, "SecureActionButtonTemplate,UIPanelButtonTemplate")
    b:SetSize(272, 22)
    b:RegisterForClicks("AnyUp")
    -- the game's secure button casts Disenchant and then targets the bag slot, and it touches the item ONLY
    -- while a spell is waiting for an item target (so a failed cast never uses or equips it)
    b:SetAttribute("type", "spell")
    b:SetAttribute("spell", DISENCHANT)
    -- the target is set just before the click (only outside combat: secure attributes are locked in combat)
    b:SetScript("PreClick", function(self)
        if InCombatLockdown() then return end
        local id, slot = NextToDisenchant()
        deTarget, deBefore = id, id and BagCount(id)
        self:SetAttribute("target-bag", slot and slot[1] or nil)
        self:SetAttribute("target-slot", slot and slot[2] or nil)
    end)
    return b
end

---------------------------------------------------------------------------
-- What the auction house window (AHFrame.lua) shows and calls
---------------------------------------------------------------------------
ns.StepName = StepName
ns.ItemName, ns.TradeCurrent, ns.TradeParked, ns.OwnAuctions = Name, Current, Parked, OwnAuctions
ns.NextToDisenchant, ns.CanDisenchant, ns.SetupDisenchantButton = NextToDisenchant, CanDisenchant, SetupDisenchantButton
function ns.BudgetLeft() return BudgetLeft() end
function ns.PlanLeft()   -- gold the plan may still spend; 0 when it has no buys left
    local q = Q()
    return PlanReserved() > 0 and math.max(0, (q.planBudget or 0) - (q.planSpent or 0)) or 0
end

---------------------------------------------------------------------------
-- Buttons at the merchant and the mailbox
---------------------------------------------------------------------------
local function PanelButton(parent, text, w, onClick, tip)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w, 22)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    if tip then
        b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(text); GameTooltip:AddLine(tip, 1, 1, 1, true); GameTooltip:Show() end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return b
end

local merchantBtn, mailBtn
local function ShowMerchantButton()
    if not MerchantFrame then return end
    if not merchantBtn then
        merchantBtn = PanelButton(MerchantFrame, "Sell junk + vendor items", 180, function() ns.SellToVendor(); merchantBtn:Hide() end,
            "Sells grey junk, items bought on the AH below what a merchant pays, and items a merchant pays more for than the AH. Only profitable sales.")
        merchantBtn:SetPoint("TOPRIGHT", MerchantFrame, "BOTTOMRIGHT", 0, -2)
    end
    local gold = VendorValueInBags()
    if gold > 0 then merchantBtn:SetText("Sell junk + vendor items (" .. Money(gold) .. ")"); merchantBtn:Show() else merchantBtn:Hide() end
end
local function ShowMailButton()
    if not MailFrame then return end
    if not mailBtn then
        mailBtn = PanelButton(MailFrame, "Collect all", 120, function() ns.CollectMail() end,
            "Takes the gold and items of every mail: AH sales, purchases, cancelled and expired auctions. Cash-on-delivery mail is left alone. Click again to stop.")
        mailBtn:SetPoint("TOPRIGHT", MailFrame, "BOTTOMRIGHT", 0, -2)
    end
    mailBtn:Show()
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
ns.On("PLAYER_LOGIN", function() pcall(ImportPlan) end)
ns.On("AUCTION_HOUSE_SHOW", function()
    local st = Settings()
    ns.spent = 0
    ns.budget = (tonumber(st.budget) or 0) > 0 and tonumber(st.budget) or math.floor(GetMoney() * (tonumber(st.budgetPct) or 25) / 100)
    T.msg = ""
    T.phase = "idle"
    C_Timer.After(0.5, Prepare)
end)
-- our auctions: asked for at every visit, so deals and plans know what is listed already. A long list comes in parts
local ownedSeen = 0
ns.On("AUCTION_HOUSE_SHOW", function()
    ownedSeen = 0
    C_Timer.After(1, function() if ns.ahOpen then pcall(C_AuctionHouse.QueryOwnedAuctions, {}) end end)
end)
ns.On("OWNED_AUCTIONS_UPDATED", function()
    local AH = C_AuctionHouse
    local n = AH.GetNumOwnedAuctions and AH.GetNumOwnedAuctions() or 0
    if ns.ahOpen and n > ownedSeen and AH.HasFullOwnedAuctionResults and AH.RequestMoreOwnedAuctions and not AH.HasFullOwnedAuctionResults() then
        ownedSeen = n
        C_Timer.After(1, function() if ns.ahOpen then pcall(AH.RequestMoreOwnedAuctions) end end)
    end
    local items = {}
    for _, a in ipairs(OwnAuctions()) do items[a[2]] = (items[a[2]] or 0) + a[3] end
    ns.Char().auctions = { t = time(), items = items }
end)
ns.On("AUCTION_HOUSE_CLOSED", function()
    T.pending, T.fn, S.cur, ns.quick = nil, nil, nil, nil
    T.phase = "idle"
end)
for _, e in ipairs({ "COMMODITY_SEARCH_RESULTS_UPDATED", "COMMODITY_SEARCH_RESULTS_ADDED" }) do
    ns.On(e, function(_, arg1) if S.cur then pcall(OnSearchResults, true, arg1) end end)
end
for _, e in ipairs({ "ITEM_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_ADDED" }) do
    ns.On(e, function(_, arg1) if S.cur then pcall(OnSearchResults, false, arg1) end end)
end
ns.On("AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED", OnDropped)
ns.On("COMMODITY_PRICE_UPDATED", function(_, unit, total) pcall(OnQuote, unit, total) end)
ns.On("COMMODITY_PRICE_UNAVAILABLE", function()
    if T.pending and (T.pending.kind == "quote" or T.pending.kind == "confirmwait") then T.pending = nil; Note("the AH could not quote a price - checking again"); PrepareSoon(1) end
end)
ns.On("COMMODITY_PURCHASE_SUCCEEDED", function()
    local p = T.pending
    if p and p.kind == "confirm" then T.pending = nil; Bought(p.step, p.n, p.total or 0); PrepareSoon(0.8) end
end)
ns.On("COMMODITY_PURCHASE_FAILED", function()
    local p = T.pending
    if p and (p.kind == "confirm" or p.kind == "quote") then T.pending = nil; Note("purchase failed (someone was faster?) - checking again"); PrepareSoon(1) end
end)
-- gear buyouts: the money leaving is the confirmation (Ledger.lua calls this for every money change)
function ns.OnMoneyRecorded(e)
    local p = T.pending
    if p and p.kind == "itembuy" and e.d < 0 and -e.d >= p.price * 0.99 then
        T.pending = nil
        Bought(p.step, 1, -e.d)
        PrepareSoon(0.8)
    end
    Refresh()
end
ns.On("AUCTION_HOUSE_AUCTION_CREATED", function() pcall(Posted) end)
ns.On("AUCTION_CANCELED", function(_, auctionID) pcall(Cancelled, auctionID) end)
ns.On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _)
    -- arg2 is the cast GUID; the spell ID is the 3rd argument, which the dispatcher doesn't pass: check the target instead
    -- (bought items may still be in the mailbox, so count down by what left the bags, never set it to the bag count)
    if unit == "player" and deTarget then
        local id, before = deTarget, deBefore
        C_Timer.After(0.5, function()
            local q = Q()
            if q.de[id] and before and BagCount(id) < before then
                q.de[id] = q.de[id] - (before - BagCount(id))
                if q.de[id] <= 0 then q.de[id] = nil end
                if q.bagDe and q.bagDe[id] then q.bagDe[id] = math.min(q.bagDe[id], q.de[id] or 0) end
                deTarget, deBefore = nil, nil
            end
            Refresh()
        end)
    end
end)
ns.On("MERCHANT_SHOW", function() pcall(ShowMerchantButton) end)
ns.On("MAIL_SHOW", function() mail.open = true; pcall(ShowMailButton) end)
ns.On("MAIL_CLOSED", function() mail.open, mail.busy = false, false; Q().mailVisit = time(); Refresh(); if mailBtn then mailBtn:Hide() end end)
ns.On("MERCHANT_CLOSED", function() if merchantBtn then merchantBtn:Hide() end end)
ns.On("BAG_UPDATE_DELAYED", Refresh)
