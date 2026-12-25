using System.Net;
using System.Net.Sockets;
using System.Reflection;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace GreedyGoblin;

/// <summary>The dashboard: one page and its data, answered to this PC only.</summary>
static class Web
{
    const int FirstPort = 27180;

    static int FreePort()
    {
        for (int port = FirstPort; port < FirstPort + 20; port++)
        {
            try { var l = new TcpListener(IPAddress.Loopback, port); l.Start(); l.Stop(); return port; }
            catch (SocketException) { }
        }
        throw new InvalidOperationException("no free port");
    }

    public static (WebApplication App, string Address) Start(Store store)
    {
        int port = FreePort();
        var b = WebApplication.CreateSlimBuilder(new WebApplicationOptions { ContentRootPath = AppContext.BaseDirectory });
        b.Logging.ClearProviders();
        b.WebHost.ConfigureKestrel(k => { k.Listen(IPAddress.Loopback, port); k.AddServerHeader = false; });
        var app = b.Build();

        string page;
        using (var r = new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream("dashboard.html")!)) page = r.ReadToEnd();
        var hosts = new[] { $"127.0.0.1:{port}", $"localhost:{port}" };
        app.Use(async (c, next) =>
        {
            // a web page elsewhere can't get at the data by pointing its own name to this PC
            if (!hosts.Contains(c.Request.Host.Value) || c.Request.Method != "GET") { c.Response.StatusCode = 403; return; }
            c.Response.Headers["Cache-Control"] = "no-store";
            c.Response.Headers["X-Content-Type-Options"] = "nosniff";
            c.Response.Headers["Cross-Origin-Resource-Policy"] = "same-origin";
            c.Response.Headers["Content-Security-Policy"] = "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; img-src data:; frame-ancestors 'none'";
            await next();
        });
        app.MapGet("/", () => Results.Content(page, "text/html; charset=utf-8"));
        app.MapGet("/api/version", () => Results.Json(new { version = store.Version }));
        app.MapGet("/api/data", () => Results.Json(new { version = store.Version, problem = store.Problem, data = store.Report?.Data, alerts = store.Alerts, alertProblem = store.AlertProblem }));
        app.MapGet("/api/prices", (string? q) =>
        {
            var words = (q ?? "").Split(' ', StringSplitOptions.RemoveEmptyEntries);
            var hits = words.Length == 0 ? new List<Price>() : (store.Report?.Prices ?? new()).Where(p => words.All(w => p.Name.Contains(w, StringComparison.OrdinalIgnoreCase))).ToList();
            return Results.Json(new { total = hits.Count, rows = hits.Take(200) });
        });
        app.Start();
        return (app, $"http://127.0.0.1:{port}/");
    }
}
