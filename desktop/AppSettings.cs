using System.Text.Json;

namespace GreedyGoblin;

/// <summary>The app's own settings, in %LOCALAPPDATA%\GreedyGoblin\settings.json.</summary>
sealed class AppSettings
{
    public static readonly string Folder = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "GreedyGoblin");
    static readonly string PathOf = Path.Combine(Folder, "settings.json");

    /// <summary>Windows notifications for price alerts from this profit in copper; -1: none.</summary>
    public double NotifyFrom { get; set; } = 5000;

    public static AppSettings Load()
    {
        try { return JsonSerializer.Deserialize<AppSettings>(File.ReadAllText(PathOf)) ?? new(); }
        catch (Exception e) when (e is IOException or JsonException) { return new(); }
    }
    public void Save() { Directory.CreateDirectory(Folder); File.WriteAllText(PathOf, JsonSerializer.Serialize(this)); }
}
