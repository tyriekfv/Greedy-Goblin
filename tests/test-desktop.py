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
["noVendor"] = { [5530] = true },
["found"] = { ["t"] = NOW-500, ["list"] = { { ["a"] = "buy", ["id"] = 5530, ["profit"] = 99, ["src"] = "vendor" }, { ["a"] = "buy", ["id"] = 7, ["profit"] = 9, ["src"] = "gap", ["qty"] = 7 }, { ["a"] = "buy", ["id"] = 7, ["profit"] = 3, ["src"] = "gap" }, { ["a"] = "buy", ["id"] = 8, ["var"] = "55", ["profit"] = 5, ["src"] = "ending" } } },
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
check('sells in: from sales per day; unknown for an ending', [x['sells'] for x in data['deals']], [None, 2])
check('game text made plain', data['queue'][0]['why'], 'at 3s')
check('prices: only items with a name', [p['name'] for p in r['prices']], ['Dye', 'Sash'])
# price alerts: TSM's numbers are in base 32
def b32(n):
    s = ''
    while n: n, d = divmod(n, 32); s = '0123456789ABCDEFGHIJKLMNOPQRSTUV'[d] + s
    return s or '0'
SAVED = '''GreedyGoblinDB = { ["ahLog"] = { { ["kind"] = "buyout", ["id"] = 10, ["t"] = 2500 } }, ["settings"] = { ["snipePct"] = 70, ["keep"] = { [16] = true } }, ["gold"] = { ["last"] = { ["A"] = 100000 } },
["items"] = { [1] = { ["name"] = "Ring", ["stack"] = 1 }, [2] = { ["name"] = "Cap", ["stack"] = 1 }, [3] = { ["name"] = "Fallen", ["stack"] = 1 }, [9] = { ["name"] = "Deep", ["stack"] = 20 }, [10] = { ["name"] = "Taken", ["stack"] = 1 }, [4] = { ["name"] = "Powder", ["stack"] = 20, ["vendorSell"] = 125 },
 [5] = { ["name"] = "Herb", ["stack"] = 20 }, [6] = { ["name"] = "Slow", ["stack"] = 1 }, [7] = { ["name"] = "Rich", ["stack"] = 1 }, [16] = { ["name"] = "Kept", ["stack"] = 20 }, [8] = { ["name"] = "Fair", ["stack"] = 1 } },
["chars"] = { ["A"] = { ["bags"] = { [5] = 30, [16] = 30 }, ["bank"] = { [5] = 10 } } },
["market"] = { ["latest"] = { ["time"] = 1000, ["items"] = { [1] = { ["min"] = 9000, ["ladder"] = "9000:1,12000:9" }, [2] = { ["min"] = 5000, ["v"] = { }, ["ladder"] = "5000:1" }, [3] = { ["min"] = 5000, ["ladder"] = "5000:30,6000:30" }, [9] = { ["min"] = 5000, ["q"] = 900, ["ladder"] = "5000:1,6000:1" } } } } }'''
def tsm(time, ring, realm='Normal-Alliance'):
    now = {1: (ring, 10), 2: (4000, 3), 3: (5000, 60), 4: (119, 37), 5: (500, 9), 9: (5000, 90), 10: (5000, 3), 6: (4000, 2), 7: (900000, 2), 16: (500, 9), 8: (9000, 5)}
    market = {i: 10000 for i in now} | {4: 119, 5: 200, 16: 200, 7: 2000000}
    sale = {i: (market[i], 5000, 500) for i in now} | {6: (10000, 200, 500)}
    def block(tag, fields, rows): return f'select(2, ...).LoadData("{tag}","{realm}",[[return {{downloadTime={time},fields={{{",".join(chr(34) + x + chr(34) for x in fields)}}},data={{' + ','.join('{' + ','.join([str(k)] + [b32(x) for x in v]) + '}' for k, v in rows.items()) + '}}]])\n'
    return block('AUCTIONDB_NON_COMMODITY_DATA', ['itemString', 'minBuyout', 'numAuctions'], now) + block('AUCTIONDB_NON_COMMODITY_SCAN_STAT', ['itemString', 'marketValue'], {k: (v,) for k, v in market.items()}) \
        + block('AUCTIONDB_REGION_SALE', ['itemString', 'regionSale', 'regionSoldPerDay', 'regionSalePercent'], sale)
with tempfile.TemporaryDirectory() as d:
    f = {n: os.path.join(d, n) for n in ('s.lua', 'a.lua', 'told.json', 'o.json')}
    open(f['s.lua'], 'w').write(SAVED)
    def run(text):
        open(f['a.lua'], 'w').write(text)
        subprocess.run([exe, '--alerts', f['s.lua'], f['a.lua'], f['told.json'], f['o.json']], check=True, timeout=60)
        return json.load(open(f['o.json'], encoding='utf-8'))
    first = run(tsm(2000, 6000))
    got = {(a['kind'], a['name']): a for a in first['current']['alerts']}
    check('alerts: ring, powder, herb and the dear one; not random endings, a fallen price, slow sellers, kept or fair ones', sorted(got), [('cheap', 'Rich'), ('cheap', 'Ring'), ('sell', 'Herb'), ('vendor', 'Powder')])
    check('cheap: profit after the cut', got['cheap', 'Ring']['profit'], 3500)
    check('merchant: profit of a stack', (got['vendor', 'Powder']['worth'], got['vendor', 'Powder']['profit']), (125, 120))
    check('dear: bags and bank together', got['sell', 'Herb']['units'], 40)
    check('costs more than your gold: marked', (got['cheap', 'Rich']['tooDear'], got['cheap', 'Ring']['tooDear']), (True, False))
    check('the very first look tells nothing', first['fresh'], [])
    check('an hour later, only the one bought in between is new', [a['name'] for a in run(tsm(5600, 5900))['fresh']], ['Taken'])
    check('bought before these prices: it counts again', 'Taken' in [a['name'] for a in json.load(open(f['o.json'], encoding='utf-8'))['current']['alerts']], True)
    again = run(tsm(9200, 5000))
    check('much cheaper than when told: told again', [a['name'] for a in again['fresh']], ['Ring'])
    check('the words', again['say'], 'Ring: 50s, sells for 1g')
    run(tsm(12800, 9900)); check('gone and back: told again', [a['name'] for a in run(tsm(16400, 5000))['fresh']], ['Ring'])
    check("another realm in the file: ours is the one like our scan", {a['name']: a['now'] for a in run(tsm(20000, 100, 'Other-Horde').replace('{3,4S8', '{3,1') + tsm(20000, 6000))['current']['alerts']}['Ring'], 6000)
print('all tests passed' if not bad else f'FAILED: {bad}')
sys.exit(bool(bad))
