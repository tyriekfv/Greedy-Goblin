-- Greedy Goblin: what holds the trade queue back from buying. Fees for everything that still has to be posted, room in the
-- bags, items you may carry only one of, and resale buys that would sit unsold: prices that are crashing, far too many
-- listed, or the same item came back unsold lately.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local DAY = 86400

---------------------------------------------------------------------------
-- Items with a carry limit ("Unique" in the tooltip) that can be traded. From the game's own item table (build 1.60.1);
-- newer items are looked up in their tooltip
---------------------------------------------------------------------------
local ONE = "1077 1189 1253 1255 1258 1352 1357 1403 1462 1470 1544 1623 1854 1912 1914 2194 2236 2478 2804 2919 2920 2921 2922 2923 " ..
    "2948 3001 3002 3003 3004 3005 3006 3233 3350 3351 3362 3368 3503 3707 3711 3788 3789 3790 3791 3878 4030 4031 4032 4033 " ..
    "4056 4098 4486 4620 4639 4839 4882 5020 5052 5223 5227 5228 5229 5264 5400 5401 5402 5403 5406 5407 5509 5510 5511 5512 " ..
    "5791 5826 5839 6207 6208 6209 6210 6276 6277 6278 6279 6280 6437 6489 6490 6491 6492 6493 6494 6495 6496 6498 6499 6500 " ..
    "6501 6620 6827 7740 8493 8546 8685 9249 9327 9360 9361 9421 9700 9701 9702 10460 10839 10840 11108 11111 11115 11197 " ..
    "11242 11602 11732 11733 11734 11736 11737 11818 12219 12284 12286 12445 12526 12801 12973 13607 13608 18258 18332 18333 " ..
    "18334 18356 18357 18358 18359 18360 18361 18362 18363 18364 18401 18592 18665 18688 18704 18769 18770 18771 18779 18780 " ..
    "18781 18782 18783 18784 19004 19005 19006 19007 19008 19009 19010 19011 19012 19013 19291 19450 19813 19814 19815 19816 " ..
    "19817 19818 19819 19820 19821 19960 20371 20721 20769 21025 21142 21267 21939 22114 22780 22781 23197 23199 23203 204906 " ..
    "204907 205943 205961 206975 207590 207973 208005 208007 208085 208086 208140 208192 208608 208749 208764 208767 209059 " ..
    "211471 216879 216880 227727 232344 266144 266145 266146 266147 266149 266150 269504 270312 270313 272124 274077 275682 " ..
    "277533 279277 282416 282418 282419 282420 282421 282422 282423 283389 288927 288928 288929 289292 289296 289297 289303"
local MORE = { [18640] = 4, [18662] = 10, [21038] = 5, [252264] = 1000, [268880] = 5, [268881] = 5, [268882] = 5, [268883] = 5, [268912] = 5, [268913] = 5, [274917] = 5, [279276] = 20, [288336] = 5, [288337] = 5, [288338] = 5, [288339] = 5, [288340] = 5 }
local limit = {}
for id in ONE:gmatch("%d+") do limit[tonumber(id)] = 1 end
for id, n in pairs(MORE) do limit[id] = n end

local function FromTooltip(id)
    local get = C_TooltipInfo and C_TooltipInfo.GetItemByID
    local ok, tip = pcall(get or error, id)
    if not (ok and type(tip) == "table" and type(tip.lines) == "table" and tip.lines[2]) then return end   -- not loaded yet: asked again
    local many = "^" .. (ITEM_UNIQUE_MULTIPLE or "Unique (%d)"):gsub("([%(%)])", "%%%1"):gsub("%%d", "(%%d+)") .. "$"
    for _, l in ipairs(tip.lines) do
        local t = l.leftText
        if type(t) == "string" then
            if t == (ITEM_UNIQUE or "Unique") then return 1 end
            if t:match(many) then return tonumber(t:match(many)) end
        end
    end
    return false
end
-- how many of an item a character may carry; nil = no limit
function ns.CarryMax(id)
    if limit[id] == nil then limit[id] = FromTooltip(id) end
    return limit[id] or nil
end
-- how many more may be bought: what is in the bags, the bank, listed or on its way counts. nil = no limit
function ns.CarryRoom(id)
    local max = ns.CarryMax(id)
    if not max then return end
    local bank = ns.Char().bank
    return math.max(0, max - ns.Holding(id) - (bank and bank[id] or 0))
end

---------------------------------------------------------------------------
-- Posting fees: 20% of the merchant price for 8 h, three times that for 24 h (used while it is at most 5% of the price)
---------------------------------------------------------------------------
function ns.Deposit(sell, price, qty)
    local d = sell * qty * 0.2
    return d * 3 <= price * qty * 0.05 and d * 3 or d
end
local function Fee(id, price, qty) return math.ceil(ns.Deposit(select(11, GetItemInfo(id)) or 0, price or 0, qty)) end
ns.PostFee = Fee
-- the fees of every post that waits in the queue, also of what is still in the mail: no deal may spend that gold
function ns.FeesDue()
    local sum = 0
    for _, s in ipairs(ns.TradeQueue().steps) do
        if s.a == "post" then sum = sum + math.max(s.needs or 0, Fee(s.id, s.shown or s.price or ns.ValueOf(s.id), s.qty or 1)) end
    end
    return sum
end

---------------------------------------------------------------------------
-- Room in the bags
---------------------------------------------------------------------------
function ns.SlotsFor(id, qty) return math.ceil(qty / math.max(1, select(8, GetItemInfo(id)) or 1)) end
-- free slots, less what is bought and still in the mail. afterPosts: as if what the queue can post had left the bags already
function ns.BagRoom(afterPosts)
    local room, q = ns.FreeSlots(), ns.TradeQueue()
    for _, s in ipairs(q.steps) do
        if s.a == "post" then
            local have = ns.BagCount(s.id, s.var)
            if s.mail and s.qty > have then room = room - ns.SlotsFor(s.id, s.qty - have) end
            if afterPosts and not s.needs and have > 0 then room = room + ns.SlotsFor(s.id, math.min(have, s.qty)) end
        end
    end
    for _, k in ipairs({ "vendor", "de" }) do
        for id, n in pairs(q[k]) do
            local away = n - ns.BagCount(id)
            if away > 0 then room = room - ns.SlotsFor(id, away) end
        end
    end
    return room
end

---------------------------------------------------------------------------
-- What came back unsold, from the auction mails. One round = everything of an item that expired within 4 hours. A sale in the
-- day before it or later wipes the slate: the item does sell
---------------------------------------------------------------------------
local ROUND, REMEMBER = 4 * 3600, 7 * DAY
local index, last, count
local function Base(name) return (name:gsub(" of .*$", "")) end
local function Index()
    local log = GreedyGoblinDB.mySales or {}
    if index and last == log[#log] and count == #log then return index end
    index, last, count = { sold = {}, id = {}, name = {} }, log[#log], #log
    for _, m in ipairs(log) do
        local name = type(m.item) == "string" and m.item:gsub(" %(%d+%)$", "")
        if name and m.t and m.kind == "sold" then
            for _, k in ipairs({ name, Base(name) }) do index.sold[k] = math.max(index.sold[k] or 0, m.t) end
        elseif name and m.t and m.kind == "expired" then
            local by, k = m.id and index.id or index.name, m.id or name
            by[k] = by[k] or {}; table.insert(by[k], { m.t, name })
        end
    end
    return index
end
-- how many rounds of an item came back since it last sold (none when the last one is over a week ago)
-- only: its full name, to count just the ones with that very ending
function ns.CameBack(id, only)
    local name, ix = only or GetItemInfo(id), Index()
    local sold, times = name and ix.sold[name] or 0, {}
    for _, l in ipairs({ ix.id[id] or {}, name and ix.name[name] or {} }) do
        for _, e in ipairs(l) do if e[1] - DAY > sold and (not only or e[2] == only) then table.insert(times, e[1]) end end
    end
    table.sort(times)
    if not times[1] or time() - times[#times] > REMEMBER then return 0 end
    local n, start = 0, nil
    for _, t in ipairs(times) do if not start or t - start > ROUND then n, start = n + 1, t end end
    return n
end

---------------------------------------------------------------------------
-- Single items (gear, recipes: what doesn't stack) that came back unsold too often (setting giveUp): disenchant them or sell them to
-- a merchant, whichever brings more. Not for epics, nor when it brings next to nothing against the price (writs: a merchant pays
-- nothing for them and posting costs 1c). Things that stack are never given up this way.
-- Returns "de" | "vendor", what it brings, how often it came back; nil = go on posting
---------------------------------------------------------------------------
local WORTH = 0.05   -- it must bring at least this part of its price
function ns.GivenUp(id, ending)
    local tries = tonumber(ns.Settings().giveUp) or 0
    local name, _, quality, _, _, _, _, stack, _, _, sell, class = GetItemInfo(id)
    if tries <= 0 or not name or stack ~= 1 or (quality or 0) >= 4 then return end
    local back = ns.CameBack(id, ending and ns.FullName(id, ending) or name)
    if back < tries then return end
    local use, brings = "vendor", sell or 0
    if (class == 2 or class == 4) and quality >= 2 and ns.HasTSM() and ns.CanDisenchant() then
        local de = (ns.TsmPrice("Destroy", id) or 0) * (1 - ns.AH_CUT)
        if de > brings then use, brings = "de", math.floor(de) end
    end
    local market
    if ending then market = ns.EndingValue(id, ending) else market = ns.ValueOf(id) end
    if brings <= 0 or brings < (market or 0) * WORTH then return end
    return use, brings, back
end

---------------------------------------------------------------------------
-- Why an item is no good to buy and resell now, or nil
---------------------------------------------------------------------------
local FALLING, FLOOD = 0.5, 7   -- under half of this realm's longer history; more than 7 days of sales listed
function ns.NoResale(id, ending)
    if ns.CameBack(id) > 0 then return "it came back unsold lately" end
    local market = ns.HasTSM() and ns.TsmPrice("DBMarket", id)
    local usual = market and ns.TsmPrice("DBHistorical", id)
    if usual and market < usual * FALLING then return string.format("its price is crashing (%s, usually %s)", ns.Money(market), ns.Money(usual)) end
    if ending then return end   -- the listings are those of all endings
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local it = m and m.items and m.items[id]
    local _, perDay = ns.SalesOf(id)
    if it and perDay and perDay > 0 and (it.q or 0) > perDay * FLOOD then
        return string.format("far too many are listed (%d, about %d days of sales)", it.q, math.floor(it.q / perDay + 0.5))
    end
end
