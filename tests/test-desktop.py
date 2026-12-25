# Checks the desktop app's numbers on a small made-up saved file. First: dotnet build desktop -c Release
import json, os, re, subprocess, sys, tempfile
exe = os.path.join(os.path.dirname(__file__), '..', 'desktop', 'bin', 'Release', 'net8.0-windows', 'GreedyGoblin.exe')
NOW = 1798182600
LUA = r'''
GreedyGoblinDB = {
["settings"] = { ["gapProfit"] = 5 }, ["addonVersion"] = "9.9", -- a comment
["items"] = { [7] = { ["name"] = "Dye", ["market"] = 1500, ["soldDay"] = 3.5 }, [8] = { ["name"] = "Sash", ["saleRate"] = 1.#INF }, [9] = { ["market"] = 5 } },
["mySales"] = {
 { ["kind"] = "sold", ["item"] = "Dye", ["qty"] = 10, ["price"] = 10, ["cut"] = 500, ["net"] = 9900, ["t"] = NOW-100, ["char"] = "A" },
 { ["kind"] = "bought", ["item"] = "Say \"hi\"", ["qty"] = 1, ["price"] = 400, ["t"] = NOW-900000 },
 { ["kind"] = "sold", ["item"] = "Say \"hi\"", ["qty"] = 1, ["price"] = 1000, ["t"] = NOW-200 },
 { ["kind"] = "sold", ["item"] = "Odd", ["qty"] = 1, ["price"] = 200, ["t"] = NOW-300 },
},
["ahLog"] = { { ["kind"] = "bought", ["ok"] = true, ["id"] = 7, ["qty"] = 20, ["price"] = 10000, ["t"] = NOW-400 }, { ["kind"] = "bought", ["id"] = 7, ["qty"] = 5, ["price"] = 9, ["t"] = NOW-400 } },
["gold"] = { ["last"] = { ["A"] = 777 }, ["log"] = { { ["char"] = "A", ["bal"] = 900, ["d"] = -100, ["ctx"] = "ah", ["t"] = NOW-60 }, { ["char"] = "A", ["bal"] = 777, ["d"] = -123, ["ctx"] = "vendor", ["t"] = NOW-50 } } },
["chars"] = { ["A"] = { ["money"] = 0, ["listed"] = { ["t"] = NOW, ["list"] = { { ["id"] = 7, ["name"] = "Dye", ["qty"] = 2, ["unit"] = 1400 }, { ["id"] = 7, ["name"] = "Dye", ["qty"] = 3, ["unit"] = 1400 }, { ["id"] = 7, ["name"] = "Dye of the Eagle", ["qty"] = 1, ["unit"] = 9 } } } } },
["endings"] = { ["names"] = { [55] = "of the Eagle" } },
["found"] = { ["t"] = NOW-500, ["list"] = { { ["a"] = "buy", ["id"] = 7, ["profit"] = 9, ["src"] = "gap" }, { ["a"] = "buy", ["id"] = 7, ["profit"] = 3, ["src"] = "gap" }, { ["a"] = "buy", ["id"] = 8, ["var"] = "55", ["profit"] = 5, ["src"] = "ending" } } },
["queue"] = { ["steps"] = { { ["a"] = "post", ["id"] = 8, ["price"] = 5, ["why"] = "|cff00ff00at|r 3|TInterface\\MoneyFrame\\UI-SilverIcon:14:14:2:0|t" } } },
}
'''
LUA = re.sub(r'NOW(-\d+)?', lambda m: str(NOW + int(m.group(1) or 0)), LUA)
with tempfile.TemporaryDirectory() as d:
    src, out = os.path.join(d, 's.lua'), os.path.join(d, 'o.json')
    open(src, 'w', encoding='utf-8').write(LUA)
    subprocess.run([exe, '--report', src, out, str(NOW)], check=True, timeout=60)
    r = json.load(open(out, encoding='utf-8'))
data = r['data']
week = next(s for s in data['sales'] if s['days'] == 7)
rows = {x['name']: x for x in week['rows']}
bad = 0
def check(name, got, want):
    global bad
    ok = got == want
    bad += not ok
    print('  ok   ' if ok else '  FAIL ', name, '' if ok else f'(got {got!r}, want {want!r})')
check('a stack: what it brought comes from the cut, against the average paid', (rows['Dye']['got'], rows['Dye']['profit']), (9500, 4500))
check('bought before this range: that price counts', rows['Say "hi"']['profit'], 550)
check('no known cost: no profit made up', (rows['Odd']['profit'], week['unknown']), (None, 190))
check('profit in all', week['profit'], 5050)
check('gold from the log, not the 0 of a logout', data['cards']['gold'], 777)
check('the last day: spent at the auction house only, and the gold', (data['days'][-1]['spent'], data['days'][-1]['gold']), (100, 777))
check('identical auctions on one line', [(a['qty'], a['unit'], a['guess'], a['market']) for a in data['auctions']], [(5, 1400, False, 1500), (1, 9, False, None)])
check('a bought deal goes last', [(x['name'], x['done']) for x in data['deals']], [('Sash of the Eagle', False), ('Dye', True)])
check('game text made plain', data['queue'][0]['why'], 'at 3s')
check('prices: only items with a name', [p['name'] for p in r['prices']], ['Dye', 'Sash'])
print('all tests passed' if not bad else f'FAILED: {bad}')
sys.exit(bool(bad))
