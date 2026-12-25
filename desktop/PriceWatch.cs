using System.Text.Json;
using System.Text.RegularExpressions;

namespace GreedyGoblin;

/// <summary>Kind: "cheap" (below what it sells for), "vendor" (below what a merchant pays), "sell" (you hold it and it got dear).</summary>
record Alert(string Kind, string Id, string Name, double Now, double Worth, double Profit, double Units, double? SoldDay, double Auctions, double Since, bool New, bool TooDear);
record AlertList(double Checked, List<Alert> Alerts);

/// <summary>What TSM's own app writes into its helper addon about once an hour: lowest price and number of auctions of every item.</summary>
sealed partial class TsmPrices
{
    public record Item(double Min, double Auctions, double? Market, double? Sale, double? SoldDay, double? SaleRate);
    public double Time { get; private init; }
    public Dictionary<string, Item> Items { get; } = new();

    [GeneratedRegex("LoadData\\(\"(AUCTIONDB_\\w+)\",\"([^\"]+)\",\\[\\[return \\{downloadTime=(\\d+),fields=\\{([^}]*)\\},data=\\{(.*?)\\}\\}\\]\\]\\)")]
    private static partial Regex Block();

    /// <summary>scan: the lowest prices of our own last scan; with several realms or factions in the file, the one most like it is yours.</summary>
    public static TsmPrices? Read(string text, IReadOnlyDictionary<string, Fact> scan)
    {
        var blocks = Block().Matches(text).Select(m => (Tag: m.Groups[1].Value, Realm: m.Groups[2].Value, Time: double.Parse(m.Groups[3].Value),
            Rows: Rows(m.Groups[4].Value, m.Groups[5].Value))).ToList();
        var mine = blocks.Where(b => b.Tag == "AUCTIONDB_NON_COMMODITY_DATA")
            .MaxBy(b => b.Rows.Count(r => scan.TryGetValue(r.Key, out var f) && f.ScanMin is double s && r.Value.GetValueOrDefault("minBuyout") == s));
        if (mine.Rows == null) return null;
        Dictionary<string, Dictionary<string, double>> Other(string tag, string? realm) =>
            blocks.FirstOrDefault(b => b.Tag == tag && (realm == null || b.Realm == realm)).Rows ?? new();
        var market = Other("AUCTIONDB_NON_COMMODITY_SCAN_STAT", mine.Realm);
        var sale = Other("AUCTIONDB_REGION_SALE", null);
        var all = new TsmPrices { Time = mine.Time };
        foreach (var (id, r) in mine.Rows)
        {
            double? Get(Dictionary<string, Dictionary<string, double>> t, string f, double by = 1) => t.TryGetValue(id, out var x) && x.TryGetValue(f, out var v) && v > 0 ? v / by : null;
            if (r.GetValueOrDefault("minBuyout") > 0)
                all.Items[id] = new Item(r["minBuyout"], r.GetValueOrDefault("numAuctions"), Get(market, "marketValue"), Get(sale, "regionSale"),
                    Get(sale, "regionSoldPerDay", 1000), Get(sale, "regionSalePercent", 1000));
        }
        return all;
    }

    /// <summary>{{4373,1Q1,2T},...}: item id, then numbers in base 32.</summary>
    static Dictionary<string, Dictionary<string, double>> Rows(string fields, string data)
    {
        var names = fields.Split(',').Select(f => f.Trim('"')).ToArray();
        var rows = new Dictionary<string, Dictionary<string, double>>();
        foreach (var row in data.Split("},{"))
        {
            var p = row.Trim('{', '}').Split(',');
            if (p.Length != names.Length || p.Length == 0 || !p[0].All(char.IsAsciiDigit)) continue;
            var r = new Dictionary<string, double>();
            for (int i = 1; i < p.Length; i++) r[names[i]] = Base32(p[i]);
            rows[p[0]] = r;
        }
        return rows;
    }

    static double Base32(string s)
    {
        double n = 0;
        foreach (char c in s)
        {
            int d = c is >= '0' and <= '9' ? c - '0' : c is >= 'A' and <= 'V' ? c - 'A' + 10 : -1;
            if (d < 0) return 0;
            n = n * 32 + d;
        }
        return n;
    }
}

/// <summary>Compares TSM's hourly prices with the addon's rules and remembers what it has told already.</summary>
sealed class PriceWatch
{
    const double Cut = 0.05, Dear = 1.3;   // sell: at least 30% above market

    sealed class Told { public double Price { get; set; } public double Since { get; set; } }
    readonly string stateFile;
    readonly Dictionary<string, Told>? told;   // null: nothing was ever told
    Dictionary<string, Told> state;
    public AlertList? Current { get; private set; }

    public PriceWatch(string stateFile)
    {
        this.stateFile = stateFile;
        try { if (File.Exists(stateFile)) told = JsonSerializer.Deserialize<Dictionary<string, Told>>(File.ReadAllText(stateFile)); }
        catch (Exception e) when (e is IOException or JsonException) { }
        state = told ?? new();
        firstRun = told == null;
    }
    bool firstRun;

    /// <summary>Works the alerts out again. Returns the ones to tell about: new, or at least 10% cheaper (dearer for "sell") than when last told.</summary>
    public List<Alert> Update(Report r, TsmPrices tsm)
    {
        var next = new Dictionary<string, Told>();
        var fresh = new List<Alert>();
        var list = new List<Alert>();
        foreach (var (kind, id, now, worth, profit, units, item) in Find(r, tsm))
        {
            var key = kind + ":" + id;
            state.TryGetValue(key, out var old);
            bool news = old == null || (kind == "sell" ? now >= old.Price * 1.1 : now <= old.Price * 0.9);
            next[key] = news ? new Told { Price = now, Since = tsm.Time } : old!;
            var a = new Alert(kind, id, r.Facts[id].Name!, now, worth, profit, units, item.SoldDay, item.Auctions, next[key].Since, news && !firstRun, kind != "sell" && now > r.Data.Cards.Gold);
            list.Add(a);
            if (a.New) fresh.Add(a);
        }
        state = next;
        firstRun = false;
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(stateFile))!);
        File.WriteAllText(stateFile, JsonSerializer.Serialize(state));
        Current = new AlertList(tsm.Time, list.OrderByDescending(a => a.Since).ThenByDescending(a => a.Profit).ToList());
        return fresh.OrderByDescending(a => a.Profit).ToList();
    }

    static IEnumerable<(string Kind, string Id, double Now, double Worth, double Profit, double Units, TsmPrices.Item Item)> Find(Report r, TsmPrices tsm)
    {
        var s = r.Rules;
        foreach (var (id, item) in tsm.Items)
        {
            if (!r.Facts.TryGetValue(id, out var f) || f.Name == null) continue;
            // our own scan may be newer than TSM's file: then what was bought since is gone already
            double now = r.Data.Scan > tsm.Time && f.ScanMin is double m ? m : item.Min;
            // stackables: how many are that cheap isn't known, so the profit is that of 20 (or a full stack, if smaller)
            double units = f.Stack > 1 ? Math.Min(f.Stack, 20) : 1;

            if (f.Held > 0 && item.Market is double mv && !f.Endings && now >= mv * Dear && (now - mv) * (1 - Cut) * f.Held >= s.MinProfit)
                yield return ("sell", id, now, mv, (now - mv) * (1 - Cut) * f.Held, f.Held, item);

            if (f.Bought > Math.Max(tsm.Time, r.Data.Scan)) continue;   // the cheap ones may be the ones you took
            if (s.MaxUnit > 0 && now > s.MaxUnit) continue;
            if (f.Vendor > now && (f.Vendor - now) * units >= s.VendorMin) { yield return ("vendor", id, now, f.Vendor, (f.Vendor - now) * units, units, item); continue; }

            // gear with random endings has no price of its own: a cheap one may just have a bad ending
            if (f.Endings || item.Market is not double market || item.SoldDay is not double day || item.SaleRate is not double rate) continue;
            double real = Math.Min(market, item.Sale ?? market);
            // still the same offer as in our scan: that knows how many there are
            if (f.ScanMin <= now) units = Math.Min(units, Math.Max(1, f.Ladder.Where(t => t.Price <= real * s.Snipe).Sum(t => t.Qty)));
            double profit = (real * (1 - Cut) - now) * units;
            if (now > real * s.Snipe || rate < s.SaleRate || day < s.SoldDay || profit < s.MinProfit || profit < now * units * s.Roi) continue;
            // more than a day of sales already sits below the market value: the price has fallen, that is no bargain
            if (f.BelowMarket(market) > Math.Max(1, day)) continue;
            yield return ("cheap", id, now, real, profit, units, item);
        }
    }

    public static string Coins(double c)
    {
        long n = (long)Math.Round(c), g = n / 10000, s = n / 100 % 100, k = n % 100;
        var parts = new List<string>();
        if (g > 0) parts.Add(g + "g");
        if (s > 0) parts.Add(s + "s");
        if (k > 0 && g < 10 || parts.Count == 0) parts.Add(k + "c");
        return string.Join(" ", parts);
    }

    /// <summary>The Windows notification. Its text can hold 255 characters.</summary>
    public static (string Title, string Text) Say(List<Alert> fresh)
    {
        string Line(Alert a) => a.Kind switch
        {
            "sell" => $"{a.Name}: up to {Coins(a.Now)}, normally {Coins(a.Worth)}. You have {a.Units}",
            "vendor" => $"{a.Name}: {Coins(a.Now)}, a merchant pays {Coins(a.Worth)}",
            _ => $"{a.Name}: {Coins(a.Now)}, sells for {Coins(a.Worth)}",
        };
        var title = fresh.Count > 1 ? $"{fresh.Count} price alerts" : fresh[0].Kind == "sell" ? "Good time to sell" : "Cheap right now";
        var text = string.Join("\n", fresh.Take(3).Select(Line));
        if (fresh.Count > 3) text += $"\nand {fresh.Count - 3} more";
        return (title, text.Length > 250 ? text[..247] + "..." : text);
    }
}
