using System.Text.RegularExpressions;

namespace GreedyGoblin;

record Card(double Gold, double Listed, int Auctions, double Profit7, double Sold7);
record Character(string Name, double Gold, double Level, string Place, double Seen);
record Day(string Date, double Sold, double Spent, double? Gold);
record SaleRow(string Name, double Bought, double Cost, double Sold, double Got, double? Profit);
record SaleRange(int Days, List<SaleRow> Rows, double Profit, double Unknown);
record LastSale(string Name, double Qty, double Got, double T, string Char);
record Auction(string Char, string Name, double Qty, double? Unit, double? Market, double? SoldDay, bool Guess);
record Deal(string Kind, string Name, double Qty, double Max, double Cost, double Value, double Profit, double? Sells, string? Mats, bool Done);
record QueueStep(string Action, string Name, double Qty, double? Price, string Why);
record Price(string Name, double? Now, double? Market, double? SaleRate, double? SoldDay, double Listed);
record ReportData(string Addon, double Saved, double Scan, Card Cards, List<Character> Characters, List<Day> Days, List<SaleRange> Sales,
    List<LastSale> LastSales, List<Auction> Auctions, double AuctionsAt, List<Deal> Deals, List<QueueStep> Queue);

/// <summary>What the price alerts need to know of an item. Bought: when you last bought it. Held: in the bags and banks, without what is bound or kept.</summary>
record Fact(string? Name, double Vendor, double Stack, bool Endings, double? ScanMin, List<(double Price, double Qty)> Ladder, double Listed, double Held, double Bought)
{
    /// <summary>Units listed below the market value at the last scan. It keeps only the cheapest prices: when all of those
    /// are below market, everything beyond them counts too (BelowMarket in Trade.lua).</summary>
    public double BelowMarket(double market)
    {
        double below = Ladder.Where(t => t.Price < market).Sum(t => t.Qty), all = Ladder.Sum(t => t.Qty);
        return Ladder.Count > 0 && Ladder[^1].Price < market && Listed > all ? below + Listed - all : below;
    }
}
/// <summary>The addon's settings for deals, in copper and parts of 1.</summary>
record DealRules(double Snipe, double MinProfit, double Roi, double SaleRate, double SoldDay, double VendorMin, double MaxUnit);

/// <summary>Works out what the dashboard shows from the addon's saved data, by the addon's own rules (Pages.lua).</summary>
sealed partial class Report
{
    const double Cut = 0.05;
    public ReportData Data { get; }
    public List<Price> Prices { get; } = new();
    public Dictionary<string, Fact> Facts { get; } = new();
    public DealRules Rules { get; }

    LuaTable db;
    readonly Dictionary<string, string> names = new();   // item id -> name
    readonly DateTimeOffset now;

    public Report(LuaTable file, DateTimeOffset saved, DateTimeOffset? at = null)
    {
        db = file["GreedyGoblinDB"] as LuaTable ?? throw new FormatException("no Greedy Goblin data in the file");
        now = at ?? DateTimeOffset.Now;
        foreach (var e in db.Table("ahLog").Tables)
            if (e.NumOrNull("id") is double id && e.Text("item") is string n && !names.ContainsKey(Key(id))) names[Key(id)] = n;
        foreach (var (id, v) in db.Table("items").Map)
            if (v is LuaTable t && t.Text("name") is { Length: > 0 } n) names[id] = n;

        var sales = new[] { 1, 7, 30, 0 }.Select(Sales).ToList();
        var auctions = Auctions(out var auctionsAt);
        var chars = Characters();
        var week = sales.First(s => s.Days == 7);
        Data = new ReportData(db.Text("addonVersion") ?? "?", saved.ToUnixTimeSeconds(), db.Table("market").Table("latest").Num("time"),
            new Card(chars.Sum(c => c.Gold), auctions.Sum(a => (a.Unit ?? 0) * a.Qty), auctions.Count, week.Profit, week.Rows.Sum(r => r.Got)),
            chars, Days(14), sales, LastSales(12), auctions, auctionsAt, Deals(), Queue());
        FillPrices();
        var s = db.Table("settings");
        Rules = new DealRules(s.Num("snipePct", 70) / 100, s.Num("minProfit", 500), s.Num("minRoi", 15) / 100, s.Num("minSaleRate", 10) / 100,
            s.Num("minSoldDay", 1), s.Num("vendorMinProfit", 50), s.Num("maxBuyUnit"));
        FillFacts();
        db = LuaTable.Empty;   // 10 MB that nobody needs any more
    }

    void FillFacts()
    {
        var held = new Dictionary<string, double>();
        var bought = new Dictionary<string, double>();
        foreach (var e in db.Table("ahLog").Tables)
            if (e.Text("kind") is "bought" or "buyout") bought[Key(e.Num("id"))] = Math.Max(bought.GetValueOrDefault(Key(e.Num("id"))), e.Num("t"));
        var keep = db.Table("settings").Table("keep");
        foreach (var c in db.Table("chars").Tables)
            foreach (var place in new[] { "bags", "bank" })
                foreach (var (id, n) in c.Table(place).Map)
                    if (n is double qty && !c.Table("bound").Is(id) && !keep.Is(id)) held[id] = held.GetValueOrDefault(id) + qty;
        var scan = db.Table("market").Table("latest").Table("items");
        foreach (var (id, v) in db.Table("items").Map)
        {
            if (v is not LuaTable i) continue;
            var now = scan.Table(id);
            var ladder = (now.Text("ladder") ?? "").Split(',', StringSplitOptions.RemoveEmptyEntries).Select(t => t.Split(':'))
                .Where(t => t.Length == 2 && double.TryParse(t[0], out _) && double.TryParse(t[1], out _)).Select(t => (double.Parse(t[0]), double.Parse(t[1]))).ToList();
            Facts[id] = new Fact(names.GetValueOrDefault(id), db.Table("noVendor").Is(id) ? 0 : i.Num("vendorSell"), i.Num("stack", 1), now["v"] != null, now.NumOrNull("min"), ladder, now.Num("q"), held.GetValueOrDefault(id), bought.GetValueOrDefault(id));
        }
    }

    static string Key(double id) => ((long)id).ToString();
    string NameOf(string id) => names.GetValueOrDefault(id) ?? "Item " + id;
    string NameOf(LuaTable e, string id)
    {
        var name = e.Text("name") ?? NameOf(id);
        // gear with an ending: "Sage's Sash" + "of the Eagle"
        var ending = e["var"] is string or double ? db.Table("endings").Table("names").Text(Convert.ToString(e["var"], System.Globalization.CultureInfo.InvariantCulture)!) : null;
        return ending != null && !name.EndsWith(ending) ? name + " " + ending : name;
    }
    static DateTime Local(double t) => DateTimeOffset.FromUnixTimeSeconds((long)t).LocalDateTime;

    // ---- sales ----

    /// <summary>What a sale brought after the cut. For stacks the mail's price field holds the quantity, but the cut is 5% of the whole sale.</summary>
    static double Got(LuaTable m)
    {
        double qty = m.Num("qty", 1), price = m.Num("price"), cut = m.Num("cut");
        return price > qty && qty == 1 ? price * (1 - Cut) : cut > 0 ? cut * 19 : m.Num("net");
    }

    sealed class Sum { public double Bought, Cost, Sold, Got; }

    Dictionary<string, Sum> Totals(double from)
    {
        var rows = new Dictionary<string, Sum>();
        Sum Row(string n) => rows.TryGetValue(n, out var r) ? r : rows[n] = new Sum();
        foreach (var m in db.Table("mySales").Tables)
        {
            if (m.Num("t") < from || m.Text("item") is not string item) continue;
            double qty = m.Num("qty", 1), price = m.Num("price");
            if (m.Text("kind") == "sold") { var r = Row(item); r.Sold += qty; r.Got += Got(m); }
            else if (m.Text("kind") == "bought" && qty == 1 && price > 1) { var r = Row(item); r.Bought++; r.Cost += price; }
        }
        // stacks bought: the addon's own log has their price
        foreach (var e in db.Table("ahLog").Tables)
        {
            double qty = e.Num("qty"), price = e.Num("price");
            if (e.Text("kind") != "bought" || !e.Is("ok") || e.Num("t") < from || e.NumOrNull("id") is not double id || price <= 0 || qty <= 0) continue;
            if (!names.TryGetValue(Key(id), out var name)) continue;
            var r = Row(name);
            if (!(qty == 1 && price > 1 && r.Bought > 0)) { r.Bought += qty; r.Cost += price; }
        }
        return rows;
    }

    SaleRange Sales(int days)
    {
        var ever = Totals(0);
        var range = days > 0 ? Totals(now.ToUnixTimeSeconds() - days * 86400d) : ever;
        double total = 0, unknown = 0;
        var rows = new List<SaleRow>();
        foreach (var (name, r) in range)
        {
            var paid = r.Bought > 0 ? r : ever[name];
            double? profit = null;
            if (r.Sold > 0 && paid.Bought > 0) { profit = r.Got - r.Sold * paid.Cost / paid.Bought; total += profit.Value; }
            else if (r.Sold > 0) unknown += r.Got;
            rows.Add(new SaleRow(name, r.Bought, r.Cost, r.Sold, r.Got, profit));
        }
        return new SaleRange(days, rows.OrderByDescending(r => r.Profit ?? r.Got).ThenBy(r => r.Name, StringComparer.Ordinal).ToList(), total, unknown);
    }

    List<LastSale> LastSales(int most) => db.Table("mySales").Tables.Where(m => m.Text("kind") == "sold" && m.Text("item") != null)
        .OrderByDescending(m => m.Num("t")).Take(most)
        .Select(m => new LastSale(m.Text("item")!, m.Num("qty", 1), Got(m), m.Num("t"), m.Text("char") ?? "")).ToList();

    // ---- gold ----

    List<Character> Characters()
    {
        var gold = db.Table("gold");
        return db.Table("chars").Map.Where(c => c.Value is LuaTable).Select(c =>
        {
            var t = (LuaTable)c.Value!;
            var at = t.Table("location");
            var place = string.Join(", ", new[] { at.Text("subZone"), at.Text("zone") ?? at.Text("map") }.Where(x => !string.IsNullOrEmpty(x)).Distinct());
            // the game says 0 at logout: the gold log knows better
            return new Character(c.Key, gold.Table("last").NumOrNull(c.Key) ?? t.Num("money"), t.Num("level"), place, t.Num("bagsScanned"));
        }).OrderByDescending(c => c.Gold).ToList();
    }

    List<Day> Days(int count)
    {
        var first = now.LocalDateTime.Date.AddDays(1 - count);
        var sold = new double[count];
        var spent = new double[count];
        var gold = new double?[count];
        foreach (var m in db.Table("mySales").Tables)
            if (m.Text("kind") == "sold" && (Local(m.Num("t")).Date - first).Days is var d && d >= 0 && d < count) sold[d] += Got(m);
        var log = db.Table("gold").Table("log").Tables.OrderBy(e => e.Num("t")).ToList();
        var balance = new Dictionary<string, double>();
        int next = 0;
        for (int d = 0; d < count; d++)
        {
            for (; next < log.Count && Local(log[next].Num("t")).Date <= first.AddDays(d); next++)
            {
                var e = log[next];
                balance[e.Text("char") ?? "?"] = e.Num("bal");
                if (e.Text("ctx") == "ah" && e.Num("d") < 0 && Local(e.Num("t")).Date == first.AddDays(d)) spent[d] -= e.Num("d");
            }
            if (balance.Count > 0) gold[d] = balance.Values.Sum();
        }
        return Enumerable.Range(0, count).Select(d => new Day(first.AddDays(d).ToString("yyyy-MM-dd"), sold[d], spent[d], gold[d])).ToList();
    }

    // ---- auctions, deals, queue ----

    List<Auction> Auctions(out double at)
    {
        var list = new List<Auction>();
        double newest = 0;
        foreach (var (who, v) in db.Table("chars").Map)
        {
            if (v is not LuaTable c) continue;
            Auction Make(string name, string id, double qty, double? unit, bool guess)
            {
                var item = db.Table("items").Table(id);
                // gear with an ending: the market value is the one of the plain item, which says nothing about it
                bool plain = item.Text("name") is not string known || known == name;
                return new Auction(who, name, qty, unit, plain ? item.NumOrNull("market") : null, plain ? item.NumOrNull("soldDay") : null, guess);
            }
            if (c["listed"] is LuaTable listed)
            {
                newest = Math.Max(newest, listed.Num("t"));
                foreach (var a in listed.Table("list").Tables)
                {
                    var id = Key(a.Num("id"));
                    list.Add(Make(a.Text("name") ?? NameOf(id), id, a.Num("qty", 1), a.NumOrNull("unit"), false));
                }
                continue;
            }
            // saved by addon 0.2 or older: only how many; the price is the one of the last post
            newest = Math.Max(newest, c.Table("auctions").Num("t"));
            foreach (var (id, qty) in c.Table("auctions").Table("items").Map)
            {
                var post = db.Table("ahLog").Tables.LastOrDefault(e => e.Text("kind") == "posted" && e.Text("char") == who && Key(e.Num("id")) == id);
                if (qty is double q) list.Add(Make(NameOf(id), id, q, post?.NumOrNull("unit"), true));
            }
        }
        at = newest;
        return list.GroupBy(a => (a.Char, a.Name, a.Unit)).Select(g => g.First() with { Qty = g.Sum(a => a.Qty) })
            .OrderByDescending(a => (a.Unit ?? 0) * a.Qty).ToList();
    }

    List<Deal> Deals()
    {
        var found = db.Table("found");
        double at = found.Num("t"), least = db.Table("settings").Num("gapProfit");   // hidden in the addon: hidden here
        var bought = db.Table("ahLog").Tables.Where(e => e.Text("kind") is "bought" or "buyout" && e.Num("t") >= at).Select(e => Key(e.Num("id"))).ToHashSet();
        return found.Table("list").Tables.Where(d => d.Text("a") == "buy" && (d.Text("src") != "gap" || d.Num("profit") >= least)
            && !(d.Text("src") == "vendor" && db.Table("noVendor").Is(Key(d.Num("id"))))).Select(d =>
        {
            var id = Key(d.Num("id"));
            return new Deal(d.Text("src") ?? "", NameOf(d, id), d.Num("qty", 1), d.Num("max"), d.Num("cost"),
                d.Text("src") is "vendor" or "de" ? (d.Num("cost") + d.Num("profit")) / Math.Max(1, d.Num("qty", 1)) : d.Num("value"), d.Num("profit"),
                SellDays(d, id), d.NumOrNull("mats") is double n ? $"{n:0} {d.Text("mat") ?? "materials"}" : null, bought.Contains(id));
        }).OrderBy(d => d.Done).ThenByDescending(d => d.Profit).ToList();
    }

    /// <summary>Days until all of it is sold: worked out by the addon with the scan (Trade.lua); from an older one only roughly.</summary>
    double? SellDays(LuaTable d, string id)
    {
        if (d.NumOrNull("sells") is double days) return days;
        if (d.Text("src") == "vendor") return 0;
        return d.Text("src") is "snipe" or "gap" && db.Table("items").Table(id).NumOrNull("soldDay") is double perDay && perDay > 0 ? d.Num("qty", 1) / perDay : null;
    }

    List<QueueStep> Queue() => db.Table("queue").Table("steps").Tables.Select(s =>
        new QueueStep(s.Text("a") ?? "", NameOf(s, Key(s.Num("id"))), s.Num("qty", 1), s.NumOrNull("shown") ?? s.NumOrNull("price") ?? s.NumOrNull("max"), Plain(s.Text("why") ?? ""))).ToList();

    /// <summary>Game text without its colors, with coin pictures as g, s, c.</summary>
    public static string Plain(string text)
    {
        text = Coin().Replace(text, m => m.Groups[1].Value[..1].ToLowerInvariant());
        return Codes().Replace(text, "");
    }
    [GeneratedRegex(@"\|T[^|]*UI-(Gold|Silver|Copper)Icon[^|]*\|t")] private static partial Regex Coin();
    [GeneratedRegex(@"\|c[0-9a-fA-F]{8}|\|r|\|T[^|]*\|t")] private static partial Regex Codes();

    // ---- prices ----

    void FillPrices()
    {
        var scan = db.Table("market").Table("latest").Table("items");
        foreach (var (id, v) in db.Table("items").Map)
        {
            if (v is not LuaTable i || !names.TryGetValue(id, out var name)) continue;
            Prices.Add(new Price(name, scan.Table(id).NumOrNull("min") ?? i.NumOrNull("ah"), i.NumOrNull("market"),
                i.NumOrNull("saleRate"), i.NumOrNull("soldDay"), scan.Table(id).Num("q")));
        }
        Prices.Sort((a, b) => string.CompareOrdinal(a.Name, b.Name));
    }
}
