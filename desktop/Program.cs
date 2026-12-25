using System.Diagnostics;
using System.Drawing.Drawing2D;
using System.Text.Json;
using Microsoft.Extensions.Hosting;
using Microsoft.Win32;

namespace GreedyGoblin;

static class Program
{
    const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run", AppName = "Greedy Goblin";
    static readonly string AddressFile = Path.Combine(AppSettings.Folder, "address.txt");

    static void Open(string address) => Process.Start(new ProcessStartInfo(address) { UseShellExecute = true });

    [STAThread]
    static int Main(string[] args)
    {
        // --report <saved file> <out.json> [unix time]: the numbers without the window (for the tests)
        if (args.Length >= 3 && args[0] == "--report")
        {
            DateTimeOffset? at = args.Length > 3 ? DateTimeOffset.FromUnixTimeSeconds(long.Parse(args[3])) : null;
            var r = new Report(LuaFile.Parse(File.ReadAllText(args[1])), File.GetLastWriteTime(args[1]), at);
            File.WriteAllText(args[2], JsonSerializer.Serialize(new { r.Data, r.Prices }, new JsonSerializerOptions(JsonSerializerDefaults.Web)));
            return 0;
        }

        // --alerts <saved file> <TSM's AppData.lua> <what was told> <out.json>
        if (args.Length == 5 && args[0] == "--alerts")
        {
            var r = new Report(LuaFile.Parse(File.ReadAllText(args[1])), File.GetLastWriteTime(args[1]));
            var watch = new PriceWatch(args[3]);
            var fresh = watch.Update(r, TsmPrices.Read(File.ReadAllText(args[2]), r.Facts)!);
            File.WriteAllText(args[4], JsonSerializer.Serialize(new { watch.Current, fresh, say = fresh.Count > 0 ? PriceWatch.Say(fresh).Text : "" }, new JsonSerializerOptions(JsonSerializerDefaults.Web)));
            return 0;
        }

        using var one = new Mutex(true, @"Local\GreedyGoblinDesktop", out bool first);
        if (!first)   // already running: just show it
        {
            if (File.Exists(AddressFile) && File.ReadAllText(AddressFile) is var a && a.StartsWith("http://127.0.0.1:")) Open(a);
            return 0;
        }
        ApplicationConfiguration.Initialize();
        using var store = new Store();
        var (web, address) = Web.Start(store);
        Directory.CreateDirectory(Path.GetDirectoryName(AddressFile)!);
        File.WriteAllText(AddressFile, address);

        using var icon = Coin();
        var menu = new ContextMenuStrip();
        menu.Items.Add("Open the dashboard", null, (_, _) => Open(address));
        var auto = new ToolStripMenuItem("Start with Windows") { CheckOnClick = true, Checked = StartsWithWindows() };
        auto.CheckedChanged += (_, _) => StartWithWindows(auto.Checked);
        menu.Items.Add(auto);
        var settings = AppSettings.Load();
        var alerts = new ToolStripMenuItem("Price alerts");
        foreach (var (text, from) in new[] { ("Off", -1d), ("All of them", 0), ("From 20s profit", 2000), ("From 50s profit", 5000), ("From 1g profit", 10000), ("From 5g profit", 50000) })
        {
            var choice = new ToolStripMenuItem(text) { Checked = settings.NotifyFrom == from };
            choice.Click += (_, _) =>
            {
                settings.NotifyFrom = from;
                settings.Save();
                foreach (ToolStripMenuItem other in alerts.DropDownItems) other.Checked = other == choice;
            };
            alerts.DropDownItems.Add(choice);
        }
        menu.Items.Add(alerts);
        menu.Items.Add(new ToolStripSeparator());
        menu.Items.Add("Exit", null, (_, _) => Application.Exit());
        using var tray = new NotifyIcon { Icon = icon, Text = AppName, Visible = true, ContextMenuStrip = menu };
        tray.MouseClick += (_, e) => { if (e.Button == MouseButtons.Left) Open(address); };
        tray.BalloonTipClicked += (_, _) => Open(address + "#alerts");
        var window = SynchronizationContext.Current ?? new WindowsFormsSynchronizationContext();
        store.PriceNews += fresh => window.Post(_ =>
        {
            var tell = fresh.Where(a => settings.NotifyFrom >= 0 && a.Profit >= settings.NotifyFrom && !a.TooDear).ToList();
            if (tell.Count == 0) return;
            var (title, text) = PriceWatch.Say(tell);
            tray.ShowBalloonTip(10000, title, text, ToolTipIcon.None);
        }, null);
        store.Start();
        if (!args.Contains("--quiet")) Open(address);
        Application.Run();
        tray.Visible = false;
        web.StopAsync(TimeSpan.FromSeconds(1)).Wait(2000);
        return 0;
    }

    static bool StartsWithWindows() { using var k = Registry.CurrentUser.OpenSubKey(RunKey); return k?.GetValue(AppName) != null; }
    static void StartWithWindows(bool on)
    {
        using var k = Registry.CurrentUser.CreateSubKey(RunKey);
        if (on) k.SetValue(AppName, $"\"{Environment.ProcessPath}\" --quiet"); else k.DeleteValue(AppName, false);
    }

    static Icon Coin()
    {
        using var b = new Bitmap(32, 32);
        using (var g = Graphics.FromImage(b))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using var edge = new SolidBrush(Color.FromArgb(150, 100, 10));
            using var face = new SolidBrush(Color.FromArgb(242, 190, 60));
            g.FillEllipse(edge, 0, 0, 31, 31);
            g.FillEllipse(face, 3, 3, 25, 25);
            using var font = new Font("Segoe UI", 18, FontStyle.Bold, GraphicsUnit.Pixel);
            using var ink = new SolidBrush(Color.FromArgb(20, 90, 40));
            using var mid = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
            g.DrawString("G", font, ink, new RectangleF(0, 0, 32, 32), mid);
        }
        return Icon.FromHandle(b.GetHicon());
    }
}
