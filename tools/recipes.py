"""Builds addon/GreedyGoblin/Recipes.lua: every recipe with its materials, skill levels and where it is learned.

python tools/recipes.py <folder with the game's tables as CSV> <RecipeMetadata_Generated.lua>

The tables are the client's own (SkillLine, SkillLineAbility, TradeSkillCategory, SpellName, SpellReagents, SpellEffect, ItemSparse,
ItemEffect, ItemXItemEffect). The second file is from Recipe Registry (MIT, see THIRD-PARTY.md): the skill a trainer
asks for, who sells a pattern, and which recipes are in the tables but not in the game."""
import csv, os, re, sys

folder, registry = sys.argv[1], sys.argv[2]
PROFESSIONS = {"Alchemy", "Blacksmithing", "Cooking", "Enchanting", "Engineering", "First Aid", "Leatherworking", "Mining", "Poisons", "Tailoring"}
FORBIDDEN = {"alliance": {"Orgrimmar", "Thunder Bluff", "Undercity"}, "horde": {"Stormwind City", "Ironforge", "Darnassus"}}   # the other side's cities

def table(name):
    with open(os.path.join(folder, name + ".csv"), encoding="utf-8-sig", newline="") as f:
        yield from csv.DictReader(f)

reg = {}
with open(registry, encoding="utf-8") as f: text = f.read()
# its own numbering of the zones: the list of names that has Feralas in it
zones = next(dict(re.findall(r'\[(\d+)\] = "([^"]*)"', b)) for b in re.findall(r'\{\n(?:\s*\[\d+\] = "[^"\n]*",\n)+', text) if '"Feralas"' in b)
for m in re.finditer(r"\n        \[(\d+)\] = \{(.*?)\n        \},", text, re.S):
    body = m[2]
    def one(pattern):
        x = re.search(pattern, body)
        return x and x[1]
    places = [dict(name=a, zone=b, faction=c) for a, b, c in
              re.findall(r'\{ name = "([^"]+)", zone = (\d+)[^}]*?(?:faction = "(\w+)" )?\}', one(r"\bsourcePlaces = (.*)") or "")]
    reg[m[1]] = dict(skill=int(one(r"\brequiredSkill = (\d+)") or 0), kind=one(r'\bsourceKind = "(\w+)"'), removed="removed = true" in body, places=places)

skill = {r["ID"]: r["DisplayName_lang"] for r in table("SkillLine")}
spell = {r["ID"]: r["Name_lang"] for r in table("SpellName")}
category = {r["ID"]: r for r in table("TradeSkillCategory")}
reagents = {r["SpellID"]: [(r[f"Reagent_{i}"], r[f"ReagentCount_{i}"]) for i in range(8) if r[f"Reagent_{i}"] not in ("", "0")] for r in table("SpellReagents")}
makes = {}
for r in table("SpellEffect"):
    if r["Effect"] == "24" and r["EffectItemType"] != "0":
        makes.setdefault(r["SpellID"], (r["EffectItemType"], max(1, round(float(r["EffectBasePointsF"])))))
teaches = {r["ID"]: r["SpellID"] for r in table("ItemEffect") if r["TriggerType"] == "6"}
patterns = {}
for r in table("ItemXItemEffect"):
    s = teaches.get(r["ItemEffectID"])
    if s and r["ItemID"] not in patterns.setdefault(s, []): patterns[s].append(r["ItemID"])
wanted = {i for l in patterns.values() for i in l}
sparse = {r["ID"]: r for r in table("ItemSparse") if r["ID"] in wanted}

def season(c):
    while c in category:
        if "SEASON OF DISCOVERY" in category[c]["Name_lang"]: return True
        c = category[c]["ParentTradeSkillCategoryID"]
    return False

out, seen, dropped = {}, set(), 0
for r in table("SkillLineAbility"):
    s, prof = r["Spell"], skill.get(r["SkillLine"])
    if r["TradeSkillCategoryID"] == "0" or prof not in PROFESSIONS or s in seen or s not in reagents: continue
    seen.add(s)
    known = reg.get(s)
    name = spell.get(s)
    if not name or name == prof or (known and known["removed"]) or (not known and season(r["TradeSkillCategoryID"])):
        dropped += 1
        continue
    yellow, grey = int(r["TrivialSkillLineRankLow"]), int(r["TrivialSkillLineRankHigh"])
    learn, pats, special = 0, [], False
    for p in patterns.get(s, []):
        it = sparse.get(p)
        if not it: continue
        special = special or it["RequiredAbility"] != "0"
        need = int(it["RequiredSkillRank"]) if it["RequiredSkill"] == r["SkillLine"] else 0
        # a merchant's price only when no reputation is needed and somebody is known to sell it
        price = it["BuyPrice"] if it["MinFactionID"] == "0" and known and known["kind"] == "vendor" and known["places"] else "0"
        pats.append((need, f"{p}:{need}:{price}"))
    pats.sort()
    if pats and pats[0][0]: learn = pats[0][0]
    learn = learn or (known and known["skill"]) or 0
    # one teacher a side: he only takes those of his specialization
    if known and known["kind"] == "trainer" and 1 <= len(known["places"]) <= 2: special = True
    # t: a trainer teaches it, or it comes with the profession; p: from a pattern; -: only planned with when known;
    # c: can be made once in some days
    source = "-" if special or not learn else "p" if pats else "t" if r["AcquireMethod"] == "1" or known and known["kind"] == "trainer" else "-"
    if name == "Mooncloth" or name.startswith("Transmute"): source = "c"
    seller = {}
    if source == "p" and known and known["kind"] == "vendor":
        for x in known["places"]:
            for side in [x["faction"]] if x["faction"] else ["alliance", "horde"]:
                if zones.get(x["zone"]) not in FORBIDDEN[side]: seller.setdefault(side, f'{x["name"]}, {zones.get(x["zone"], "?")}')
    item, made = makes.get(s, ("", 1))
    out.setdefault(prof, []).append("|".join([s, name, item, str(made) if made > 1 else "", ",".join(f"{a}:{b}" for a, b in reagents[s]), str(learn), str(yellow), str(grey),
        r["NumSkillUps"] if r["NumSkillUps"] not in ("0", "1") else "", source, ",".join(p for _, p in pats) if source == "p" else "",
        seller.get("alliance", ""), seller.get("horde", "")]))

target = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "addon", "GreedyGoblin", "Recipes.lua")
with open(target, "w", encoding="utf-8", newline="\n") as f:
    f.write("-- Made by tools/recipes.py, don't edit. The game's own tables, and Recipe Registry (MIT, see THIRD-PARTY.md).\n"
            "-- spell|name|makes|how many|materials|skill to learn|turns yellow|turns grey|points each|source|patterns item:skill:merchant price|sold by, Alliance|Horde\n"
            "local _, ns = ...\nns.RecipeText = {\n")
    for prof in sorted(out): f.write(f'["{prof}"] = [==[\n' + "\n".join(sorted(out[prof], key=lambda l: int(l.split("|")[0]))) + "\n]==],\n")
    f.write("}\n")
print({p: len(l) for p, l in sorted(out.items())}, "left out", dropped, "bytes", os.path.getsize(target))
