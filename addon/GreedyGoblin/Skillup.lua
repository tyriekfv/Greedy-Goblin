-- Greedy Goblin: the Skill-up tab. The cheapest way to a higher profession skill, for any of your characters:
--   what to craft at each skill level, with the chance of a point and what the result brings back
--   recipes a trainer teaches, and patterns that pay for themselves on the way (Recipes.lua has them all)
-- Uses the prices of the Crafting tab. Fills the queue when asked, buys nothing by itself.
local _, ns = ...
local GetItemInfo = ns.GetItemInfo
local Settings, Money = ns.Settings, ns.Money
local ui = ns.ui
local C, W, Box, Text, FlatButton, List, Page = ui.C, ui.W, ui.Box, ui.Text, ui.FlatButton, ui.List, ui.Page
local GREEN, RED, GREY = "|cff5fd38d", "|cffff8a65", "|cffaaaaaa"
local TOP, DAYS = 300, 3        -- the highest skill; how many days of sales the results may take
local EFFORT, TIED = 25, 0.05   -- what one craft more is worth avoiding: copper, and a part of its materials (money tied up)
local SURE = 0.85               -- results for the auction house count less when choosing: they may sell later, or for less
local NONE = 1e8                -- "cost" of a skill level nothing gets you past
local FEE = 10                  -- copper per skill level a trainer's recipe must save: his price isn't known before you ask him

---------------------------------------------------------------------------
-- Every recipe of a profession
---------------------------------------------------------------------------
local books = {}
local function Num(s) return tonumber(s) or 0 end
function ns.RecipeBook(prof)
    if books[prof] or not (ns.RecipeText and ns.RecipeText[prof]) then return books[prof] end
    local book = {}
    for line in ns.RecipeText[prof]:gmatch("[^\r\n]+") do
        local f = {}
        for x in (line .. "|"):gmatch("(.-)|") do table.insert(f, x) end
        local r = { id = tonumber(f[1]), name = f[2], output = tonumber(f[3]), minMade = tonumber(f[4]) or 1, reagents = {},
            learn = Num(f[6]), yellow = Num(f[7]), grey = Num(f[8]), points = tonumber(f[9]) or 1, source = f[10], patterns = {} }
        r.maxMade = r.minMade
        for id, qty in f[5]:gmatch("(%d+):(%d+)") do table.insert(r.reagents, { id = tonumber(id), qty = tonumber(qty) }) end
        for id, need, price in f[11]:gmatch("(%d+):(%d+):(%d+)") do table.insert(r.patterns, { id = tonumber(id), need = tonumber(need), price = tonumber(price) }) end
        r.Alliance, r.Horde = f[12] ~= "" and f[12] or nil, f[13] ~= "" and f[13] or nil
        table.insert(book, r)
    end
    ns.RecipeText[prof] = nil    -- read once, the text isn't needed any more
    books[prof] = book
    return book
end

-- the chance of a skill point: certain until yellow, then falling evenly to nothing at grey
function ns.SkillChance(r, skill)
    if skill >= r.grey then return 0 end
    if skill < r.yellow then return 1 end
    return (r.grey - skill) / (r.grey - r.yellow)
end

-- skill and limit now. The character you play: from the game, others: as last read
local function Rank(who, prof)
    if who == ns.charKey and GetProfessions and GetProfessionInfo then
        local idx = { GetProfessions() }
        for i = 1, 6 do
            if idx[i] then
                local name, _, rank, max = GetProfessionInfo(idx[i])
                if name == prof and rank then return rank, max end
            end
        end
    end
    local c = GreedyGoblinDB.chars[who]
    local p = c and c.professions and c.professions[prof]
    return p and p.rank, p and p.maxRank
end

-- { { who, prof, rank, max } } that can still go up
function ns.SkillChoices()
    local out = {}
    for who, c in pairs(GreedyGoblinDB.chars or {}) do
        for prof in pairs(c.professions or {}) do
            local rank, max = Rank(who, prof)
            if rank and rank < TOP and (books[prof] or ns.RecipeText and ns.RecipeText[prof]) then table.insert(out, { who = who, prof = prof, rank = rank, max = max }) end
        end
    end
    table.sort(out, function(a, b)
        if (a.who == ns.charKey) ~= (b.who == ns.charKey) then return a.who == ns.charKey end
        if a.who ~= b.who then return a.who < b.who end
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.prof < b.prof
    end)
    return out
end

---------------------------------------------------------------------------
-- The plan
---------------------------------------------------------------------------
-- the cheapest way to a pattern: { cost, id, how }, or nil
local function Pattern(r, rank)
    local best
    local side = UnitFactionGroup and UnitFactionGroup("player") or "Alliance"
    for _, p in ipairs(r.patterns) do
        local latest = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
        local fresh = latest and time() - (latest.time or 0) < 3 * 3600
        local listed = fresh and latest.items[p.id]
        local price
        if fresh then price = listed and listed.min else price = ns.HasTSM() and ns.TsmPrice("DBMinBuyout", p.id) end
        if price and price > 0 and (not best or price < best.cost) then best = { cost = price, id = p.id, need = p.need, ah = true } end
        if p.price > 0 and r[side] and (not best or p.price <= best.cost) then best = { cost = p.price, id = p.id, need = p.need, seller = r[side] } end
    end
    return best
end

-- the way from the skill now to target. knownOnly: only recipes the character has.
-- { who, prof, rank, max, target, steps = { { from, to, r, n, cost, back, use, get?, short } or { from, to } }, crafts, cost, back, learn }
function ns.SkillPlan(who, prof, target, knownOnly)
    local rank, max = Rank(who, prof)
    local book = ns.RecipeBook(prof)
    if not (rank and book) then return nil end
    target = math.min(target or TOP, TOP)
    local plan = { who = who, prof = prof, rank = rank, max = max, target = target, steps = {}, crafts = 0, cost = 0, back = 0, learn = 0 }
    if rank >= target then return plan end

    local has = {}
    for _, r in ipairs(((GreedyGoblinDB.chars[who].professions or {})[prof] or {}).recipes or {}) do has[r.id] = r end

    -- what could be crafted at some point on the way
    local all, usage = {}, {}
    for _, r in ipairs(book) do
        local own = has[r.id]
        local get = nil
        if not own and not knownOnly then
            if r.source == "t" then get = { cost = 0, fee = r.learn * FEE, trainer = true }
            elseif r.source == "p" then get = Pattern(r) end
        end
        if (own or get) and r.grey > rank and r.learn < target and not (own and own.cooldown and own.cooldown > 0) and r.source ~= "c" then
            local from = own and rank or math.max(rank, r.learn, get.need or 0)
            table.insert(all, { r = r, from = from, get = get, reagents = own and #own.reagents > 0 and own.reagents or r.reagents })
        end
    end

    -- prices for the amounts of the last round
    local unit
    local function Unit(id, qty)
        if unit[id] == nil then
            local want = math.max(usage[id] or 0, qty)
            local m = ns.Material(id, want)
            unit[id] = m and { each = m.cost / want, short = m.buy and m.buy.short } or false
        end
        return unit[id]
    end
    local share = (tonumber(Settings().gapDay) or 50) / 100
    local function Price(e)
        e.cost, e.short, e.ok = 0, false, true
        for _, g in ipairs(e.reagents) do
            local u = Unit(g.id, g.qty)
            if not u then e.ok = false return end
            e.cost, e.short = e.cost + u.each * g.qty, e.short or u.short or false
        end
        if e.sale == nil then
            e.sale, e.plain, e.room = false, false, 0
            if e.r.output then
                e.sale, e.plain = ns.CraftIncome(e.r.output, e.r.minMade) or false, ns.CraftIncome(e.r.output, e.r.minMade, true) or false
                local _, perDay = ns.SalesOf(e.r.output)
                e.room = math.floor((perDay or 0) * DAYS * share) - ns.Holding(e.r.output)
            end
        end
    end
    -- what the result of craft number n + 1 brings: at the auction house only as many as sell in a few days
    local function Worth(e, n)
        local s = e.sale
        if s and s.use == "ah" and (n + 1) * e.r.minMade > e.room then s = e.plain end
        if s and s.use == "de" and n >= 20 then      -- the dust must sell too
            local sell = select(11, GetItemInfo(e.r.output)) or 0
            return sell * e.r.minMade, sell > 0 and "vendor" or nil
        end
        return s and s.net or 0, s and s.use or nil
    end
    -- cost of one point at a skill level: every craft that gives none costs too, a profit counts once
    local function Score(e, skill, n)
        if not e.ok or skill < e.from then return nil end
        local chance = ns.SkillChance(e.r, skill) * e.r.points
        if chance <= 0 then return nil end
        local worth, use = Worth(e, n)
        local net = e.cost * (e.short and 2 or 1) - worth * (use == "ah" and SURE or 1)
        return (net > 0 and net / chance or net) + (EFFORT + e.cost * TIED) / chance, chance
    end

    local function Route(set)
        local steps, made, now = {}, {}, nil
        local skill = rank
        while skill < target do
            local best, bestScore, bestChance
            for e in pairs(set) do
                local s, chance = Score(e, skill, made[e] or 0)
                if s and (not best or s < bestScore or s == bestScore and e.r.id < best.r.id) then best, bestScore, bestChance = e, s, chance end
            end
            -- not to and fro between two recipes that cost nearly the same
            if best and now and best ~= now then
                local s, chance = Score(now, skill, made[now] or 0)
                if s and s <= bestScore + math.max(100, math.abs(bestScore) * 0.1) then best, bestChance = now, chance end
            end
            local last = steps[#steps]
            if not last or last.e ~= best then last = { from = skill, e = best, n = 0, before = best and made[best] or 0 }; table.insert(steps, last) end
            last.to = skill + 1
            if best then
                last.n = last.n + 1 / bestChance
                made[best] = (made[best] or 0) + 1 / bestChance
            end
            now, skill = best, skill + 1
        end
        return steps
    end
    -- whole crafts, and prices for exactly these amounts
    local function Total(steps)
        usage, unit = {}, {}
        local seen = {}
        for _, s in ipairs(steps) do
            if s.e then
                s.count = math.ceil(s.n - 0.001)
                for _, g in ipairs(s.e.reagents) do usage[g.id] = (usage[g.id] or 0) + g.qty * s.count end
            end
        end
        local sum, gaps = 0, 0
        for _, s in ipairs(steps) do
            if s.e then
                Price(s.e)
                s.cost, s.back, s.use = s.e.cost * s.count, 0, nil
                for i = 0, s.count - 1 do
                    local v, use = Worth(s.e, math.floor(s.before) + i)
                    s.back, s.use = s.back + v, s.use or use
                end
                sum = sum + s.cost - s.back
                if s.e.get and not seen[s.e] then seen[s.e] = true; sum = sum + s.e.get.cost + (s.e.get.fee or 0) end
            else gaps = gaps + s.to - s.from end
        end
        return sum + gaps * NONE
    end

    local best, bestSum
    for _ = 1, 3 do
        unit = {}
        for _, e in ipairs(all) do Price(e) end
        -- start with what is known; add what must be learned only while it saves more than it costs
        local set, low, left = {}, {}, {}
        for _, e in ipairs(all) do if not e.get then set[e] = true elseif e.ok then table.insert(left, e) end end
        local function Lower(e)
            for skill = math.max(rank, e.from), target - 1 do
                local s = Score(e, skill, 0)
                if s and s < (low[skill] or NONE) then low[skill] = s end
            end
        end
        for e in pairs(set) do Lower(e) end
        for _ = 1, 15 do
            local pick, gain
            for i = #left, 1, -1 do
                local e, n, save = left[i], 0, 0
                for skill = math.max(rank, e.from), math.min(target, e.r.grey) - 1 do
                    local s, chance = Score(e, skill, n)
                    local old = low[skill] or NONE
                    if s and s < old then save = save + old - s; n = n + 1 / chance end
                end
                save = save - e.get.cost - (e.get.fee or 0)
                if save <= 0 then table.remove(left, i)     -- it can only save less later
                elseif not pick or save > gain then pick, gain = e, save end
            end
            if not pick then break end
            for i, e in ipairs(left) do if e == pick then table.remove(left, i) break end end
            set[pick] = true
            Lower(pick)
        end
        local steps = Route(set)
        local sum = Total(steps)
        if not best or sum < bestSum then best, bestSum = steps, sum end
    end
    Total(best)

    local learned = {}
    for _, s in ipairs(best) do
        local e = s.e
        local step = { from = s.from, to = s.to }
        if e then
            step.r = { id = e.r.id, name = e.r.name, output = e.r.output, minMade = e.r.minMade, maxMade = e.r.maxMade, reagents = e.reagents }
            step.n, step.cost, step.back, step.use, step.short = s.count, s.cost, s.back, s.use, e.short
            step.yellow, step.grey = e.r.yellow, e.r.grey
            if e.get and not learned[e] then
                learned[e] = true
                step.get = e.get
                plan.learn = plan.learn + e.get.cost
                plan.trainer = plan.trainer or e.get.trainer
            end
            plan.crafts, plan.cost, plan.back = plan.crafts + s.count, plan.cost + s.cost, plan.back + s.back
        else plan.gap = true end
        table.insert(plan.steps, step)
    end
    return plan
end

-- the materials of one step (and its pattern, when that is on the auction house) into the trade queue
function ns.QueueStep(plan, s)
    if not (s and s.r) then return end
    local r = s.r
    local list = { { r = { id = r.id, name = r.name, output = r.output or -1, minMade = r.minMade, maxMade = r.maxMade, reagents = r.reagents }, n = s.n, who = plan.who } }
    if s.get and s.get.ah then
        table.insert(list, { r = { id = -2, name = "pattern", output = -2, minMade = 1, maxMade = 1, reagents = { { id = s.get.id, qty = 1 } } }, n = 1, who = plan.who })
    end
    local say = ns.QueueMaterials(list)
    if say and r.id > 0 then
        ns.SetCraft(r.id, s.n)
        say = say .. string.format(" In the craft queue: %d x %s.", s.n, r.name)
    end
    return say
end

---------------------------------------------------------------------------
-- The tab
---------------------------------------------------------------------------
local USE = { ah = "sell at the AH", vendor = "sell to a merchant", de = "disenchant" }
local function Who(name) return (name:match("^[^-]+")) or name end
local function Coin(v) return (v < 0 and "-" or "") .. Money(math.floor(math.abs(v) + 0.5)) end
local function Net(v) return (v > 0 and RED .. "costs " or GREEN .. "earns ") .. Money(math.floor(math.abs(v) + 0.5)) .. "|r" end
local function Learn(get)
    if not get then return "" end
    if get.trainer then return "learn it from a trainer" end
    if get.seller then return "pattern " .. Money(get.cost) .. ", merchant" end
    return "pattern " .. Money(get.cost) .. ", AH"
end
local function Icon(id)
    local GetIcon = C_Item and C_Item.GetItemIconByID or GetItemIcon
    return id and GetIcon and GetIcon(id) or 134400
end
local function Menu(owner, fill) if MenuUtil and MenuUtil.CreateContextMenu then MenuUtil.CreateContextMenu(owner, function(_, root) fill(root) end) end end

local page
local function CreateSkillup(w)
    local p = Page(w)
    page = p
    p.pick, p.target, p.known, p.sel, p.plan, p.stamp, p.msg, p.loaded = false, TOP, false, 1, false, false, false, 0
    local function Again() p.sel, p.msg, p.stamp = 1, false, false; p.list.offset = 0; p.Refresh() end

    p.who = FlatButton(p, "", 250, 24, function(self)
        Menu(self, function(root)
            for _, x in ipairs(ns.SkillChoices()) do
                root:CreateRadio(string.format("%s: %s %d", Who(x.who), x.prof, x.rank), function() return p.pick and p.pick.who == x.who and p.pick.prof == x.prof end,
                    function() p.pick, p.target = x, TOP; Again() end)
            end
        end)
    end, "Professions of all your characters that can still go up. A character's professions are known after its profession window was open once.", false, "Character and profession")
    p.who:SetPoint("TOPLEFT", 0, -2)
    p.to = FlatButton(p, "", 100, 24, function(self)
        Menu(self, function(root)
            for t = 25, TOP, 25 do
                if p.plan and t > p.plan.rank then root:CreateRadio("To " .. t, function() return p.target == t end, function() p.target = t; Again() end) end
            end
        end)
    end, "How far to plan.", false, "Up to")
    p.to:SetPoint("TOPLEFT", 256, -2)
    p.only = FlatButton(p, "", 180, 24, function() p.known = not p.known; Again() end,
        "Learn new ones, too: recipes from a trainer, and patterns that save more than they cost.", false, "Which recipes")
    p.only:SetPoint("TOPLEFT", 362, -2)
    p.queue = FlatButton(p, "Queue this step", 150, 24, function()
        local s = p.plan and p.plan.steps[p.sel]
        if s then p.msg = ns.QueueStep(p.plan, s) or "The trade queue is busy: try again in a moment."; p.Refresh() end
    end, "Puts what the marked step still needs into the trade queue, and the crafts into the craft queue of the profession window. One step at a time: skill points are luck, so the next step may need more or less.", true)
    p.queue:SetPoint("TOPRIGHT", 0, -2)
    p.sum = Text(p, "GameFontHighlight", W - 40)
    p.sum:SetPoint("TOPLEFT", 4, -36)

    p.list = List(p, { { "Skill", 80 }, { "Craft", 270 }, { "About", 60, "RIGHT" }, { "Materials", 100, "RIGHT" }, { "You get back", 110, "RIGHT" }, { "  First", 180 } }, function(r, s)
        local c = r.cells
        c[1]:SetText(s.from .. " - " .. s.to)
        if s.r then
            c[2]:SetText(s.r.name .. (s.short and RED .. "  (few listed)|r" or ""))
            c[3]:SetText(s.n .. " x")
            c[4]:SetText(Coin(s.cost))
            c[5]:SetText(s.back > 0 and (s.back >= s.cost and GREEN or "") .. Coin(s.back) .. (s.back >= s.cost and "|r" or "") or "-")
            c[6]:SetText("  " .. GREY .. Learn(s.get) .. "|r")
        else
            c[2]:SetText(RED .. "nothing found|r"); c[3]:SetText(""); c[4]:SetText(""); c[5]:SetText(""); c[6]:SetText("")
        end
        if p.plan.steps[p.sel] == s then r.fill:SetColorTexture(unpack(C.now)) end
    end, 12)
    p.list.head:SetPoint("TOPLEFT", 0, -64)
    for _, r in ipairs(p.list.rows) do
        r:SetScript("OnClick", function(self)
            for i, s in ipairs(p.plan and p.plan.steps or {}) do if s == self.entry then p.sel, p.msg = i, false end end
            p.Refresh()
        end)
    end

    -- the marked step
    local card = Box(p, C.card, W - 24, 172)
    card:SetPoint("TOPLEFT", 0, -332)
    p.title = Text(card, "GameFontNormalLarge", W - 60)
    p.title:SetPoint("TOPLEFT", 12, -10)
    p.how = Text(card, "GameFontHighlightSmall", W - 60)
    p.how:SetPoint("TOPLEFT", 12, -32)
    p.mats = {}
    for i = 1, 8 do
        local f = CreateFrame("Frame", nil, card)
        f:SetSize(400, 18)
        f:SetPoint("TOPLEFT", (i - 1) % 2 * 410, -52 - math.floor((i - 1) / 2) * 19)
        f.icon = f:CreateTexture(nil, "ARTWORK")
        f.icon:SetSize(16, 16)
        f.icon:SetPoint("LEFT", 12, 0)
        f.name = Text(f, "GameFontHighlightSmall", 350)
        f.name:SetPoint("LEFT", 34, 0)
        p.mats[i] = f
    end
    p.note = Text(card, "GameFontHighlightSmall", W - 48)
    p.note:SetPoint("BOTTOMLEFT", 12, 10)
    p.note:SetHeight(28)
    p.note:SetWordWrap(true)

    local function Draw()
        local plan = p.plan
        p.only.label:SetText(p.known and "Only what is known" or "Learn new ones, too")
        p.to.label:SetText("To " .. p.target)
        p.who.label:SetText(plan and string.format("%s: %s %d", Who(plan.who), plan.prof, plan.rank) or "Pick a profession")
        p.list.empty:SetText(plan and "Already there." or "Open a profession window once: your professions are read then.")
        p.list.data = plan and plan.steps or {}
        if not plan then p.sum:SetText("")
        else
            local m = GreedyGoblinDB.market and GreedyGoblinDB.market.latest
            local old = not m or time() - (m.time or 0) >= 3 * 3600
            p.sum:SetText(plan.crafts == 0 and "" or string.format("About %d crafts: %s in all|r.  Materials %s, back %s%s%s.  %s", plan.crafts, Net(plan.cost + plan.learn - plan.back),
                Coin(plan.cost), Coin(plan.back), plan.learn > 0 and ", patterns " .. Money(plan.learn) or "", plan.trainer and ", plus the trainer's fees" or "",
                old and RED .. "The last scan is old: scan first.|r" or ""))
        end
        p.list.Draw()
        local s = plan and plan.steps[p.sel]
        if s and s.r then p.queue:Show() else p.queue:Hide() end
        p.title:SetText(not s and "" or s.r and string.format("%d - %d:  about %d x %s", s.from, s.to, s.n, s.r.name) or string.format("%d - %d", s.from, s.to))
        local line = {}
        if s and s.r then
            if s.get then
                table.insert(line, s.get.trainer and "Learn it from a trainer (the fee isn't in the sum)" or s.get.seller and "Buy the pattern for " .. Money(s.get.cost) .. " from " .. s.get.seller
                    or "The pattern costs " .. Money(s.get.cost) .. " at the auction house and is queued along")
            end
            table.insert(line, s.r.output and (s.use and "Then " .. USE[s.use] or "The result is worth nothing") or "An enchantment: nothing to sell")
            table.insert(line, s.grey > s.to and s.to > s.yellow and "not every craft gives a point" or s.to <= s.yellow and "every craft gives a point" or "not every craft gives a point")
        end
        p.how:SetText(table.concat(line, ".  "))
        for i, f in ipairs(p.mats) do
            local g = s and s.r and s.r.reagents[i]
            if g then
                local own, need = ns.OwnedByAll(g.id), g.qty * s.n
                f.icon:SetTexture(Icon(g.id))
                f.name:SetText(string.format("%s%d|r/%d  %s", own >= need and GREEN or RED, own, need, GetItemInfo(g.id) or "..."))
                f:Show()
            else f:Hide() end
        end
        local note = p.msg or ""
        if note == "" and plan then
            if s and not s.r then note = "No recipe with a known price gives points here." .. (p.known and " Allow new recipes above." or " A quest, a rare pattern or a new scan may help.")
            elseif plan.max and plan.max < plan.target then note = string.format("Skill stops at %d until the next rank is learned from a trainer.", plan.max)
            else note = "Skill points are luck: after a step, look here again. The plan starts from the new skill." end
        end
        p.note:SetText(note)
    end

    function p.Refresh()
        if not p.pick then p.pick = ns.SkillChoices()[1] or false end
        if not p.pick then p.plan = false return Draw() end
        local m, newest = GreedyGoblinDB.market and GreedyGoblinDB.market.latest, 0
        local c = GreedyGoblinDB.chars[p.pick.who]
        local x = c and c.professions and c.professions[p.pick.prof]
        local now = table.concat({ p.pick.who, p.pick.prof, tostring((Rank(p.pick.who, p.pick.prof))), p.target, tostring(p.known), m and m.time or 0, x and x.scanned or 0, x and #x.recipes or 0, p.loaded or 0 }, "|")
        if now ~= p.stamp then
            p.stamp = now
            p.plan = ns.SkillPlan(p.pick.who, p.pick.prof, p.target, p.known) or false
            p.sel = math.max(1, math.min(p.sel, p.plan and #p.plan.steps or 1))
        end
        Draw()
    end
    return p
end
ns.AddPage("skillup", "Skill-up", CreateSkillup, nil, "prices")

-- items the game loads later: worked out again once, when they stop coming
local waiting, last = false, 0
ns.On("GET_ITEM_INFO_RECEIVED", function()
    if not (page and page:IsShown()) then return end
    last = GetTime()
    if waiting then return end
    waiting = true
    local function Look()
        if GetTime() - last < 1 then return C_Timer.After(1, Look) end
        waiting = false
        if page:IsShown() then page.loaded = (page.loaded or 0) + 1; pcall(ns.TradeRefresh) end
    end
    C_Timer.After(1.2, Look)
end)
