using System.Text;

namespace GreedyGoblin;

/// <summary>Finds the file the game saves and reads it again whenever it changes. Only ever reads.</summary>
sealed class Store : IDisposable
{
    public Report? Report { get; private set; }
    public string Problem { get; private set; } = "";
    public int Version { get; private set; }
    public AlertList? Alerts => watch.Current;
    public string AlertProblem { get; private set; } = "";
    /// <summary>New price alerts, on a timer thread.</summary>
    public event Action<List<Alert>>? PriceNews;

    System.Threading.Timer? timer;
    readonly PriceWatch watch = new(Path.Combine(AppSettings.Folder, "alerts.json"));
    TsmPrices? tsm;
    DateTime tsmSeen;
    (string Path, DateTime Written, long Size) seen;
    int busy;

    // looking at the file's time every 2 seconds costs nothing and never misses a save, which a file watcher can
    public void Start() => timer = new System.Threading.Timer(_ => Check(), null, 0, 2000);

    static IEnumerable<string> GameFolders()
    {
        foreach (var d in DriveInfo.GetDrives())
        {
            if (d.DriveType != DriveType.Fixed || !d.IsReady) continue;
            foreach (var p in new[] { @"Program Files (x86)\", @"Program Files\", @"Games\", "" })
                yield return Path.Combine(d.Name, p, "World of Warcraft", "_forever_");
        }
    }

    static FileInfo? Find() => GameFolders().Select(g => Path.Combine(g, "WTF", "Account")).Where(Directory.Exists)
        .SelectMany(Directory.GetDirectories).Select(a => new FileInfo(Path.Combine(a, "SavedVariables", "GreedyGoblin.lua")))
        .Where(f => f.Exists).MaxBy(f => f.LastWriteTimeUtc);

    void Check()
    {
        if (Interlocked.Exchange(ref busy, 1) == 1) return;
        try
        {
            var f = Find();
            if (f == null) { Fail("No saved data yet. Install the Greedy Goblin addon, log in and type /reload once."); return; }
            var now = (f.FullName, f.LastWriteTimeUtc, f.Length);
            if (now == seen) { Prices(f, false); return; }
            string text;
            using (var stream = new FileStream(f.FullName, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            using (var reader = new StreamReader(stream, Encoding.UTF8)) text = reader.ReadToEnd();
            Report = new Report(LuaFile.Parse(text), f.LastWriteTime);
            seen = now;
            Problem = "";
            Version++;
            Prices(f, true);
            GC.Collect();   // the file is 10 MB and more; the report is small
        }
        catch (IOException) { }          // the game is writing it: next time
        catch (FormatException e) { Fail("The saved data could not be read (" + e.Message + "). Trying again."); }
        catch (Exception e) { Fail(e.Message); }
        finally { Volatile.Write(ref busy, 0); }
    }

    /// <summary>TSM's hourly prices: when its app has written new ones, or when our own data changed.</summary>
    void Prices(FileInfo saved, bool changed)
    {
        // <game>\WTF\Account\<account>\SavedVariables\GreedyGoblin.lua
        var game = saved.Directory!.Parent!.Parent!.Parent!.Parent!.FullName;
        var f = new FileInfo(Path.Combine(game, "Interface", "AddOns", "TradeSkillMaster_AppHelper", "AppData.lua"));
        if (Report == null) return;
        if (!f.Exists) { AlertProblem = "TSM's desktop app is not installed: price alerts need the prices it saves."; return; }
        bool news = f.LastWriteTimeUtc != tsmSeen;
        if (!news && !changed) return;
        if (news)
        {
            string text;
            using (var stream = new FileStream(f.FullName, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            using (var reader = new StreamReader(stream, Encoding.UTF8)) text = reader.ReadToEnd();
            var read = TsmPrices.Read(text, Report.Facts);
            // half written, or no prices in it: the old ones stay
            if (read == null || read.Items.Count == 0) { if (tsm == null) AlertProblem = "TSM has saved no auction prices for your realm yet."; return; }
            news = read.Time != tsm?.Time;
            tsm = read;
            tsmSeen = f.LastWriteTimeUtc;
            AlertProblem = "";
        }
        var fresh = watch.Update(Report, tsm!);
        Version++;
        if (news && fresh.Count > 0) PriceNews?.Invoke(fresh);
    }

    void Fail(string why) { if (Problem != why) { Problem = why; Version++; } }

    public void Dispose() => timer?.Dispose();
}
