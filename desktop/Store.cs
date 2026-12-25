using System.Text;

namespace GreedyGoblin;

/// <summary>Finds the file the game saves and reads it again whenever it changes. Only ever reads.</summary>
sealed class Store : IDisposable
{
    public Report? Report { get; private set; }
    public string Problem { get; private set; } = "";
    public int Version { get; private set; }
    public event Action? Changed;

    readonly System.Threading.Timer timer;
    (string Path, DateTime Written, long Size) seen;
    int busy;

    // looking at the file's time every 2 seconds costs nothing and never misses a save, which a file watcher can
    public Store() => timer = new System.Threading.Timer(_ => Check(), null, 0, 2000);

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
            if (now == seen) return;
            string text;
            using (var stream = new FileStream(f.FullName, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            using (var reader = new StreamReader(stream, Encoding.UTF8)) text = reader.ReadToEnd();
            Report = new Report(LuaFile.Parse(text), f.LastWriteTime);
            seen = now;
            Problem = "";
            Version++;
            Changed?.Invoke();
            GC.Collect();   // the file is 10 MB and more; the report is small
        }
        catch (IOException) { }          // the game is writing it: next time
        catch (FormatException e) { Fail("The saved data could not be read (" + e.Message + "). Trying again."); }
        catch (Exception e) { Fail(e.Message); }
        finally { Volatile.Write(ref busy, 0); }
    }

    void Fail(string why) { if (Problem != why) { Problem = why; Version++; } }

    public void Dispose() => timer.Dispose();
}
