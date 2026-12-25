using System.Globalization;
using System.Text;

namespace GreedyGoblin;

/// <summary>A Lua table from a saved variables file. Whole-number keys are kept as text too ("4373").</summary>
sealed class LuaTable
{
    public readonly Dictionary<string, object?> Map = new();

    public object? this[string key] => Map.GetValueOrDefault(key);
    public LuaTable Table(string key) => this[key] as LuaTable ?? Empty;
    public string? Text(string key) => this[key] as string;
    public double Num(string key, double or = 0) => this[key] is double d ? d : or;
    public double? NumOrNull(string key) => this[key] is double d ? d : null;
    public bool Is(string key) => this[key] is true;
    public IEnumerable<LuaTable> Tables => Map.Values.OfType<LuaTable>();
    public static readonly LuaTable Empty = new();
}

/// <summary>Reads what the game writes: "Name = value" lines with tables, strings, numbers, true, false and nil. Runs no code.</summary>
sealed class LuaFile
{
    readonly string s;
    int i;
    LuaFile(string text) => s = text;

    public static LuaTable Parse(string text)
    {
        var p = new LuaFile(text);
        var all = new LuaTable();
        for (p.Space(); p.i < p.s.Length; p.Space())
        {
            var name = p.Name();
            p.Expect('=');
            all.Map[name] = p.Value(0);
        }
        return all;
    }

    Exception Bad(string what) => new FormatException($"{what} at character {i}");

    void Space()
    {
        while (i < s.Length)
        {
            if (char.IsWhiteSpace(s[i]) || s[i] == '\uFEFF') i++;
            else if (s[i] == '-' && i + 1 < s.Length && s[i + 1] == '-') { while (i < s.Length && s[i] != '\n') i++; }
            else break;
        }
    }

    void Expect(char c)
    {
        Space();
        if (i >= s.Length || s[i] != c) throw Bad($"'{c}' expected");
        i++;
    }

    string Name()
    {
        int from = i;
        while (i < s.Length && (char.IsLetterOrDigit(s[i]) || s[i] == '_')) i++;
        return i > from ? s[from..i] : throw Bad("name expected");
    }

    object? Value(int depth)
    {
        Space();
        if (depth > 100) throw Bad("too deep");
        if (i >= s.Length) throw Bad("value expected");
        char c = s[i];
        if (c == '{') return Table(depth);
        if (c == '"') return Str();
        if (c == '-' || c == '.' || char.IsDigit(c)) return Number();
        return Name() switch { "true" => true, "false" => false, "nil" => null, "inf" or "nan" => 0d, _ => throw Bad("unknown word") };
    }

    LuaTable Table(int depth)
    {
        i++;
        var t = new LuaTable();
        int next = 1;
        while (true)
        {
            Space();
            if (i >= s.Length) throw Bad("table not closed");
            if (s[i] == '}') { i++; return t; }
            string key;
            if (s[i] == '[')
            {
                i++;
                key = Convert.ToString(Value(depth + 1), CultureInfo.InvariantCulture) ?? "";
                Expect(']');
                Expect('=');
            }
            else key = next++.ToString(CultureInfo.InvariantCulture);
            var v = Value(depth + 1);
            if (v != null) t.Map[key] = v;
            Space();
            if (i < s.Length && (s[i] == ',' || s[i] == ';')) i++;
        }
    }

    double Number()
    {
        int from = i;
        while (i < s.Length && (char.IsLetterOrDigit(s[i]) || s[i] is '-' or '+' or '.' or '#')) i++;
        // "1.#INF" and the like: not a number we can use
        return double.TryParse(s.AsSpan(from, i - from), NumberStyles.Float, CultureInfo.InvariantCulture, out var d) && double.IsFinite(d) ? d : 0;
    }

    string Str()
    {
        i++;
        var b = new StringBuilder();
        while (true)
        {
            if (i >= s.Length) throw Bad("text not closed");
            char c = s[i++];
            if (c == '"') return b.ToString();
            if (c != '\\') { b.Append(c); continue; }
            if (i >= s.Length) throw Bad("text not closed");
            c = s[i++];
            if (char.IsAsciiDigit(c))
            {
                int code = c - '0';
                for (int n = 0; n < 2 && i < s.Length && char.IsAsciiDigit(s[i]); n++) code = code * 10 + (s[i++] - '0');
                b.Append((char)code);
            }
            else b.Append(c switch { 'n' => '\n', 'r' => '\r', 't' => '\t', _ => c });
        }
    }
}
