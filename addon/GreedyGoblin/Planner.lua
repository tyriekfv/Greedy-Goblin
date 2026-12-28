-- Greedy Goblin: "Make a plan". Decides what to do with every item in the bags (post, merchant, leave alone), puts those
-- steps into the trade queue (Trade.lua) and adds the deals of the last market scan. Nothing here calls the auction
-- house: the player presses Next for every buy and post, and every price is checked live before the press.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local Settings = ns.Settings
local GetNumSlots = C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
local GetSlotLink = C_Container and C_Container.GetContainerItemLink or GetContainerItemLink
local FRESH = 20 * 60          -- a market scan older than this is made again first, when the server allows it
local OLD = 3 * 3600           -- deals of a scan older than this are not queued: they are gone by now

ns.PLAN_TIP = "Scans the market (once every 15 min at most), decides for every item in your bags whether to post it or sell it to a merchant, " ..
    "and adds the best deals your budget allows. Then press Next once per action."

-- what posting qty of an item brings: after the cut, at the usual realm price when the market value was pulled far up, and with
-- the deposits lost on listings that don't sell and are posted again. The deposit of the one that sells comes back with the
-- money (seen in the sale mails), so it is deposit * (1 / sale rate - 1); sale rate not known: one lost deposit.
-- What came back unsold counts as well: after two rounds one in three sells. It doesn't get worse than that: cheap things that
-- stack, like herbs, are worth another try as long as the fees leave more than a merchant pays
-- ending: market is the price of that very ending (ns.EndingValue, capped already). It may be far above the item's usual price,
-- which is a blend of all endings: that is no sign of a pulled up price
function ns.PostNet(id, qty, sell, market, ending)
    local back = ns.CameBack(id, ending and ns.FullName(id, ending) or nil)
    local rate = math.min(ns.SalesOf and ns.SalesOf(id) or 0.5, 1 / (math.min(back, 2) + 1))
    return (ending and market or ns.ResaleValue(id, market)) * (1 - ns.AH_CUT) * qty - ns.Deposit(sell, market, qty) * (1 / math.min(1, math.max(rate, 0.05)) - 1)
end

-- single items that came back too often: only when that goes for every one in the bags, each with its own ending
local function GiveUp(id)
    local use, brings, back
    for _, bag in ipairs(ns.BagList()) do
        for slot = 1, (GetNumSlots(bag) or 0) do
            local link = GetSlotLink(bag, slot)
            if link and ns.ItemIDFromLink(link) == id then
                local u, b, n = ns.GivenUp(id, ns.PricedEnding(link))
                if not u then return end
                if not back or n < back then use, brings, back = u, b, n end
            end
        end
    end
    return use, brings, back
end

-- gear with random endings: what each ending in the bags is worth. { { key, n, price } } of those worth posting and what they bring
-- together; nil: none of them has an ending. An ending without a known price is tried when the blended price says so
local function ByEnding(id, sell, blend)
    local out, sum, any = {}, 0, false
    for key, n in pairs(ns.BagEndings(id)) do
        local ending = ns.EndingName(key) and key or nil
        any = any or ending ~= nil
        local value = ending and ns.EndingValue(id, ending)
        local price = value or blend
        if price and not ns.GivenUp(id, ending) and ns.PostNet(id, 1, sell, price, value and ending or nil) > sell then
            table.insert(out, { key = key, n = n, price = price })
            sum = sum + price * n
        end
    end
    table.sort(out, function(a, b) if a.price ~= b.price then return a.price > b.price end return a.key < b.key end)
    if any then return out, sum end
end

-- every item in the bags: { id, qty, market?, each, act, why }, best value first.
-- act: post | vendor (the merchant button sells it) | de (the Disenchant button on the queue) | none (left alone)
function ns.BagPlan()
    ns.ScanInventory()
    local c, st, q = ns.Char(), Settings(), ns.TradeQueue()
    local out = {}
    for id, qty in pairs(c.bags) do
        local name, _, quality, _, _, _, _, _, _, _, sell, class = GetItemInfo(id)
        local e = { id = id, qty = qty, name = name or ("item " .. id), act = "none" }
        sell = sell or 0
        local market = ns.ValueOf(id)
        local gear = class == 2 or class == 4
        local price = ns.PostPrice(id, market)   -- above market when nobody sells below it
        e.market, e.each, e.price = market, price or sell, price
        if not name then e.why = "the game hasn't loaded this item yet"
        elseif st.keep[id] then e.kept, e.why = true, "you keep it"
        elseif c.bound[id] then e.each, e.why = 0, "soulbound"
        elseif (q.de[id] or 0) > (q.bagDe and q.bagDe[id] or 0) then e.why = "bought to disenchant"
        elseif (q.vendor[id] or 0) > (q.bagVendor and q.bagVendor[id] or 0) then e.act, e.each, e.why = "vendor", sell, "bought to sell to a merchant"
        elseif ns.ForCrafting and ns.ForCrafting(id) then e.why = "material for a craft you planned"
        elseif quality == 0 then e.act, e.each, e.why = "vendor", sell, "junk: the merchant button sells it"
        else
            local net = market and ns.PostNet(id, qty, sell, price) or 0
            local back, _, perDay = ns.CameBack(id), ns.SalesOf(id)
            local use, brings, times = GiveUp(id)
            -- came back twice or more, and hardly one a day is sold anywhere: more fees won't change that
            local dud = back >= 2 and sell > 0 and (perDay or 0) < 1
            local ends, sum
            if gear and not use then ends, sum = ByEnding(id, sell, price) end
            if use then
                local paid = ns.PaidFor(id)
                e.act, e.each = use, brings
                e.why = string.format("came back unsold %d times: %s", times, use == "de" and "disenchanting brings about " .. ns.Money(brings) or "a merchant pays " .. ns.Money(brings))
                    .. (paid and " (you paid " .. ns.Money(paid) .. ")" or "") .. ". Press Post to try again, or Keep"
            elseif ends then
                local n = 0
                for _, x in ipairs(ends) do n = n + x.n end
                if n > 0 then
                    e.act, e.ends, e.each = "post", ends, math.floor(sum / qty)
                    e.why = n < qty and string.format("%d of %d are worth posting, priced by their endings", n, qty) or "priced by its ending"
                else e.each, e.why = 0, "gear that is not worth posting with these endings: decide yourself" end
            elseif back >= 2 and sell > 0 and not gear and (dud or net <= sell * qty) then
                e.act, e.each, e.why = "vendor", sell, string.format("came back unsold %d times: a merchant pays %s each", back, ns.Money(sell))
            elseif market and net > sell * qty then e.act, e.why = "post", "the auction house pays more than a merchant"
            elseif sell > 0 and not gear then e.act, e.each, e.why = "vendor", sell, "a merchant pays more than the auction house after the cut and deposits"
            else e.each, e.why = 0, gear and "gear that is not worth posting: decide yourself" or "no price known" end
        end
        table.insert(out, e)
    end
    table.sort(out, function(x, y)
        local a, b = x.each * x.qty, y.each * y.qty
        if a ~= b then return a > b end
        return x.id < y.id
    end)
    return out
end

local function PostQueued(id)
    for _, s in ipairs(ns.TradeQueue().steps) do if s.a == "post" and s.id == id then return s end end
end
ns.PostQueued = PostQueued
local function AddPost(e)
    if PostQueued(e.id) then return false end   -- also what was bought to resell: it has its own step
    if e.ends then
        for _, x in ipairs(e.ends) do table.insert(ns.TradeQueue().steps, { a = "post", id = e.id, var = x.key, qty = x.n, shown = x.price, src = "bags", why = "priced by its ending" }) end
        return true
    end
    table.insert(ns.TradeQueue().steps, { a = "post", id = e.id, qty = e.qty, price = e.market, shown = e.price, src = "bags", why = e.why })
    return true
end
-- every post of an item: gear has one per ending
local function RemovePosts(id)
    local steps = ns.TradeQueue().steps
    for i = #steps, 1, -1 do if steps[i].a == "post" and steps[i].id == id then table.remove(steps, i) end end
end
-- one item from the "My bags" tab: queue its post, or take it out again
function ns.TogglePost(e)
    if ns.TradeBusy() then return end
    local s = PostQueued(e.id)
    if s then RemovePosts(e.id) else AddPost(e) end
    ns.TradePrepare()
end
function ns.ToggleKeep(id)
    if ns.TradeBusy() then return end
    local k = Settings().keep
    k[id] = not k[id] or nil
    if ns.RepaintBags then ns.RepaintBags() end
    local q = ns.TradeQueue()
    if k[id] then
        RemovePosts(id)
        q.vendor[id] = nil
        if q.bagVendor then q.bagVendor[id] = nil end
        q.de[id] = nil
        if q.bagDe then q.bagDe[id] = nil end
    end
    ns.TradePrepare()
end

-- the steps of a plan. The queue's own steps of the last plan are replaced; what the player bought or queued stays
function ns.BuildPlan()
    ns.planWanted = false
    local q = ns.TradeQueue()
    for i = #q.steps, 1, -1 do if q.steps[i].src == "bags" then table.remove(q.steps, i) end end
    -- items marked for the merchant or to disenchant by the last plan: marked anew below (what was bought for that stays marked)
    for of, marks in pairs({ vendor = q.bagVendor or {}, de = q.bagDe or {} }) do
        for id, n in pairs(marks) do
            local left = (q[of][id] or 0) - n
            q[of][id] = left > 0 and left or nil
        end
    end
    q.bagVendor, q.bagDe = {}, {}
    local posts, sold, des = 0, 0, 0
    for _, e in ipairs(ns.BagPlan()) do
        if e.act == "post" then if AddPost(e) then posts = posts + 1 end
        elseif e.act == "de" then
            if not PostQueued(e.id) then
                q.de[e.id], q.bagDe[e.id] = e.qty, e.qty
                des = des + 1
            end
        elseif e.act == "vendor" and not PostQueued(e.id) then
            local _, _, quality = GetItemInfo(e.id)
            if quality ~= 0 then   -- grey items are sold by the merchant button anyway
                local add = e.qty - (q.vendor[e.id] or 0)
                if add > 0 then q.vendor[e.id], q.bagVendor[e.id] = e.qty, add end
            end
            sold = sold + 1
        end
    end
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local fresh = m and time() - m.time < OLD
    if fresh then ns.FindDeals(true) end
    ns.planMsg = string.format("Plan made: %d to post, %d for a merchant%s%s.", posts, sold, des > 0 and string.format(", %d to disenchant (button on the trade queue)", des) or "",
        fresh and "" or "; no deals, because the market scan is " .. (m and "too old" or "missing"))
    print("|cff33ff99Greedy Goblin|r " .. ns.planMsg)
    ns.TradePrepare()
end

-- the button: a fresh scan first when one is due, then the plan (MarketScan.lua calls BuildPlan when it is read)
function ns.MakePlan()
    if ns.TradeBusy() then return end
    local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
    local due = not m or time() - m.time > FRESH
    if ns.ahOpen and (ns.marketBusy or ns.scanRequested) then
        ns.planWanted = true
        return print("|cff33ff99Greedy Goblin|r the plan is made when the scan is done.")
    end
    if ns.ahOpen and due and ns.MarketCooldown() <= 0 then
        ns.RequestMarketScan()
        if ns.scanRequested or ns.marketBusy then
            ns.planWanted = true
            return ns.TradeRefresh()
        end
    end
    ns.BuildPlan()
end
