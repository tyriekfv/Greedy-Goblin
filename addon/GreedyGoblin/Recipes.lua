-- Made by tools/recipes.py, don't edit. The game's own tables, and Recipe Registry (MIT, see THIRD-PARTY.md).
-- spell|name|makes|how many|materials|skill to learn|turns yellow|turns grey|points each|source|patterns item:skill:merchant price|sold by, Alliance|Horde
local _, ns = ...
ns.RecipeText = {
["Alchemy"] = [==[
2329|Elixir of Minor Strength|2454||2449:1,765:1,3371:1|15|55|95||t|||
2331|Minor Mana Potion|2455||785:1,2447:1,3371:1|25|65|105||t|||
2332|Minor Rejuvenation Potion|2456||785:2,2447:1,3371:1|40|70|110||t|||
2333|Elixir of Lesser Agility|3390||3355:1,2452:1,3372:1|140|165|205||p|3396:140:0||
2334|Elixir of Minor Fortitude|2458||2449:2,2447:1,3371:1|50|80|120||p|2554:50:0||
2335|Swiftness Potion|2459||2452:1,2450:1,3371:1|60|90|130||p|2555:60:0||
3170|Minor Troll's Blood Elixir|3382||2447:1,2449:2,3371:1|15|60|100||t|||
3171|Elixir of Wisdom|3383||785:1,2450:2,3371:1|90|120|160||t|||
3172|Minor Magic Resistance Potion|3384||785:3,3355:1,3371:1|110|135|175||p|3393:110:0||
3173|Lesser Mana Potion|3385||785:1,3820:1,3371:1|120|145|185||t|||
3174|Potion of Poison Cleansing|3386||1288:1,2453:1,3372:1|120|145|185||p|3394:120:0||
3175|Limited Invulnerability Potion|3387||8839:2,8845:1,8925:1|250|275|315||p|3395:250:0||
3176|Lesser Troll's Blood Elixir|3388||2453:2,2450:2,3372:1|125|150|190||t|||
3177|Elixir of Lesser Defense|3389||3355:1,3820:1,3372:1|130|155|195||t|||
3188|Elixir of Ogre Strength|3391||2449:1,3356:1,3372:1|150|175|215||p|6211:150:0||
3230|Elixir of Minor Agility|2457||2452:1,765:1,3371:1|50|80|120||p|2553:50:0||
3448|Lesser Invisibility Potion|3823||3818:1,3355:1,3372:1|165|185|225||t|||
3449|Shadow Oil|3824|2|3818:4,3369:4,3372:1|165|190|230||p|6068:165:1500|Bliztik, Duskwood|Bliztik, Duskwood
3450|Elixir of Lesser Fortitude|3825||3355:1,3821:1,3372:1|175|195|235||p|3830:175:0||
3451|Troll's Blood Elixir|3826||3357:1,2453:1,3372:1|180|200|240||p|3831:180:0||
3452|Mana Potion|3827||3820:1,3356:1,3372:1|160|180|220||t|||
3453|Draught of Detect Lesser Invisibility|3828||3358:1,3818:1,3372:1|195|215|255||p|3832:195:0||
3454|Frost Oil|3829|2|3358:4,3819:2,3372:1|200|220|260||p|14634:200:2500|Bro'kin, Alterac Mountains|Bro'kin, Alterac Mountains
4508|Minor Discolored Healing Potion|4596||3371:1,2447:1,730:1|50|55|95||p|4597:50:0||
4942|Lesser Stoneshield Potion|4623||3858:1,3821:1,3372:1|215|230|270||p|4624:215:0||
6617|Rage Potion|5631||5635:1,2450:1,3371:1|60|90|130||p|5640:60:100|Xandar Goodbeard, Loch Modan|Hagrus, Orgrimmar
6618|Great Rage Potion|5633||5637:1,3356:1,3372:1|175|195|235||p|5643:175:2000|Ulthir, Darnassus|Hagrus, Orgrimmar
6624|Free Action Potion|5634||6370:2,3820:1,3372:1|150|175|215||p|5642:150:1800|Soolie Berryfizz, Ironforge|Kor'geld, The Drag, Orgrimmar
7179|Draught of Water Breathing|5996||3820:1,6370:2,3371:1|90|120|160||t|||
7183|Elixir of Minor Defense|5997||765:1,2447:1,3371:1|1|55|95||t|||
7255|Holy Protection Potion|6051||2453:1,2452:1,3371:1|100|130|170||p|6053:100:800|Xandar Goodbeard, Loch Modan|Kzixx, Duskwood
7256|Shadow Protection Potion|6048||3369:1,3356:1,3372:1|135|160|200||p|6054:135:900|Harklan Moongrove, Ashenvale|Christoph Jeffcoat, Hillsbrad Foothills
7257|Fire Protection Potion|6049||4402:1,6371:1,3372:1|165|210|250||p|6055:165:1500|Nandar Branson, Hillsbrad Foothills|Jeeda, Stonetalon Mountains
7258|Frost Protection Potion|6050||3819:1,3821:1,3372:1|190|205|245||p|6056:190:2000|Drovnar Strongbrew, Arathi Highlands|Glyx Brewright, Stranglethorn Vale
7259|Nature Protection Potion|6052||3357:1,3820:1,3372:1|190|210|250||p|6057:190:2000|Logannas, Feralas|Bronk, Feralas
7836|Blackmouth Oil|6370||6358:2,3371:1|80|80|100||t|||
7837|Fire Oil|6371|2|6359:2,3371:1|130|150|170||t|||
7841|Swim Speed Potion|6372||2452:1,6370:1,3371:1|100|130|170||t|||
7845|Elixir of Fire Power|6373||6371:2,3356:1,3372:1|140|165|205||t|||
8240|Elixir of Giant Growth|6662||6522:1,2449:1,3371:1|90|120|160||p|6663:90:0||
11447|Draught of Water Walking|8827||6370:1,3357:1,3372:1|180|190|230||-|||
11448|Greater Mana Potion|6149||3358:1,3821:1,3372:1|205|220|260||t|||
11449|Elixir of Agility|8949||3820:1,3821:1,3372:1|185|205|245||t|||
11450|Elixir of Defense|8951||3355:1,3821:1,3372:1|195|215|255||t|||
11451|Oil of Immolation|8956||4625:1,3821:1,8925:1|205|220|260||t|||
11452|Restorative Potion|9030||7067:1,3821:1,8925:1|210|225|265||-|||
11453|Magic Resistance Potion|9036||3358:1,8831:1,8925:1|210|225|265||p|9293:210:0||
11456|Goblin Rocket Fuel|9061|2|4625:1,9260:1,3372:1|210|225|265||p|10644:210:0||
11458|Wildvine Potion|9144||8153:1,8831:1,8925:1|225|225|250||p|9294:225:0||
11459|Philosopher's Stone|9149||3575:4,9262:1,8831:4,4625:4|225|240|280||p|9303:225:8000|Alchemist Pestlezugg, Tanaris|Alchemist Pestlezugg, Tanaris
11460|Draught of Detect Undead|9154||8836:1,8925:1|230|245|285||t|||
11461|Arcane Elixir|9155||8839:1,3821:1,8925:1|235|250|290||t|||
11464|Invisibility Potion|9172||8845:1,8838:1,8925:1|235|250|290||p|9295:235:0||
11465|Elixir of Greater Intellect|9179||8839:1,3358:1,8925:1|235|250|290||t|||
11466|Gift of Arthas|9088||8836:1,8839:1,8925:1|240|255|295||p|9296:240:0||
11467|Elixir of Greater Agility|9187||8838:1,3821:1,8925:1|240|255|295||t|||
11468|Draught of Dream Vision|9197||8831:3,8925:1|240|255|295||p|9297:240:0||
11472|Elixir of Greater Strength|9206||8838:1,8846:1,8925:1|245|260|300||p|9298:245:0||
11473|Ghost Dye|9210|2|8845:2,4342:1,8925:1|245|260|300||p|9302:245:9000|Logannas, Feralas|Bronk, Feralas
11476|Elixir of Shadow Power|9264||8845:2,8925:1|250|265|305||p|9301:250:10000|Maria Lumere, Stormwind City|Algernon, Undercity
11477|Potion of Demon Slaying|9224||8846:1,8845:1,8925:1|250|265|305||p|9300:250:10000|Nina Lightbrew, Blasted Lands|Rartar, Swamp of Sorrows
11478|Draught of Detect Demon|9233||8846:2,8925:1|250|265|305||t|||
11479|Transmute: Iron to Gold|3577||3575:1|225|240|280||c|||
11480|Transmute: Mithril to Truesilver|6037||3860:1|225|240|280||c|||
12609|Catseye Draught|10592||3821:1,3818:1,3372:1|200|220|260||t|||
15833|Dreamless Sleep Potion|12190||8831:3,8925:1|230|245|285||t|||
17187|Transmute: Arcanite|12360||12359:1,12363:1|275|275|290||c|||
17551|Stonescale Oil|13423|2|13422:1,3372:1|250|250|260||t|||
17552|Mighty Rage Potion|13442||8846:2,8925:1|255|270|310||p|13476:255:0||
17553|Superior Mana Potion|13443||8838:1,8839:1,8925:1|260|275|315||p|13477:260:0||
17554|Elixir of Greater Defense|13445||13423:2,8838:1,8925:1|265|280|320||p|13478:265:13000|Soolie Berryfizz, Ironforge|Kor'geld, The Drag, Orgrimmar
17555|Elixir of the Sages|13447||13463:1,13466:2,8925:1|270|285|325||p|13479:270:0||
17557|Elixir of Brute Force|13453||8846:2,13466:2,8925:1|275|290|330||p|13481:275:0||
17559|Transmute: Air to Fire|7078||7082:1|275|275|290||c|||
17560|Transmute: Fire to Earth|7076||7078:1|275|275|290||c|||
17561|Transmute: Earth to Water|7080||7076:1|275|275|290||c|||
17562|Transmute: Water to Air|7082||7080:1|275|275|290||c|||
17563|Transmute: Undeath to Water|7080||12808:1|275|275|290||c|||
17564|Transmute: Water to Undeath|12808||7080:1|275|275|290||c|||
17565|Transmute: Life to Earth|7076||12803:1|275|275|290||c|||
17566|Transmute: Earth to Life|12803||7076:1|275|275|290||c|||
17570|Greater Stoneshield Potion|13455||13423:3,10620:1,8925:1|280|295|335||p|13490:280:0||
17571|Elixir of the Mongoose|13452||13465:2,13466:2,8925:1|280|295|335||p|13491:280:0||
17572|Purification Potion|13462||13467:2,13466:2,8925:1|285|300|340||p|13492:285:0||
17573|Greater Arcane Elixir|13454||13463:2,13465:1,8925:1|285|300|340||p|13493:285:0||
17574|Greater Fire Protection Potion|13457||7068:1,13463:1,8925:1|290|305|345||p|13494:290:0||
17575|Greater Frost Protection Potion|13456||7070:1,13463:1,8925:1|290|305|345||p|13495:290:0||
17576|Greater Nature Protection Potion|13458||7067:1,13463:1,8925:1|290|305|345||p|13496:290:0||
17577|Greater Arcane Protection Potion|13461||11176:1,13463:1,8925:1|290|305|345||p|13497:290:0||
17578|Greater Shadow Protection Potion|13459||3824:1,13463:1,8925:1|290|305|345||p|13499:290:0||
17579|Greater Holy Protection Potion|13460||7069:1,13463:1,8925:1|290|305|345||p|13500:290:0||
17580|Major Mana Potion|13444||13463:2,13467:1,8925:1|295|310|350||p|13501:295:30000|Magnus Frostwake, Western Plaguelands|Magnus Frostwake, Western Plaguelands
17632|Alchemist's Stone|13503||7078:8,7076:8,7082:8,7080:8,12803:8,9262:2,13468:4|275|315|330||p|13517:275:40000|Dala Fairmaw, Mount Hyjal|Dala Fairmaw, Mount Hyjal
17634|Flask of Petrification|13506||13423:30,13465:10,13468:1,8925:1|300|315|330||p|13518:300:0||
17635|Flask of the Titans|13510||8846:20,13423:6,13468:1,8925:1|300|315|330||p|13519:300:0||
17636|Flask of Distilled Wisdom|13511||13463:20,13467:6,13468:1,8925:1|300|315|330||p|13520:300:0||
17637|Flask of Supreme Power|13512||13463:20,13465:6,13468:1,8925:1|300|315|330||p|13521:300:0||
17638|Flask of Chromatic Resistance|13513||13467:20,13465:6,13468:1,8925:1|300|315|330||p|13522:300:0||
21923|Elixir of Frost Power|17708||3819:2,3358:1,3372:1|190|210|250||p|17709:190:0||
22430|Refined Scale of Onyxia|17967||15410:1|0|315|330||-|||
22732|Major Rejuvenation Potion|18253||10286:1,13464:4,13463:4,18256:1|300|310|330||p|18257:300:0||
22808|Draught of Greater Water Breathing|18294||7972:1,8831:2,8925:1|215|230|270||t|||
24266|Gurubashi Mojo Madness|19931|3|12938:1,19943:1,12804:6,13468:1|300|315|330||-|||
24365|Mageblood Elixir|20007||13463:1,13466:2,8925:1|275|290|330||p|20011:275:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24366|Greater Dreamless Sleep Potion|20002||13463:2,13464:1,8925:1|275|290|330||p|20012:275:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24367|Living Action Potion|20008||13467:2,13465:2,10286:2,8925:1|285|300|340||p|20013:285:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24368|Major Troll's Blood Elixir|20004||8846:1,13466:2,8925:1|290|305|345||p|20014:290:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
25146|Transmute: Elemental Fire|7068|3|7077:1|300|301|310||c|||
26277|Elixir of Holy Power|21546||6371:3,4625:3,8925:1|250|265|305||p|21547:250:0||
426607|Elixir of Coalesced Regret|210708||3820:5,3372:1,3369:5,11083:1|90|90|110||p|210709:90:0||
439960|Lesser Arcane Elixir|217398||3356:1,3821:1,8925:1|190|210|215||p|217399:190:0||
1230564|Mana Well|279956||2447:1,3371:1|20|20|20||-|||
1231583|Major Discolored Healing Potion|241650||8925:1,13466:1,730:1|250|290|330||-|||
1244421|Distilled Firewater|246948||3819:4,8846:1,3372:1|250|260|270||p|236754:250:0||
1244645|Lesser Discolored Healing Potion|247239||3371:1,2450:1,730:1|0|85|125||-|||
1244646|Discolored Healing Potion|247240||3372:1,2453:1,730:1|0|135|175||-|||
1244647|Greater Discolored Healing Potion|247241||3372:1,3356:1,730:1|0|175|215||-|||
1244648|Superior Discolored Healing Potion|247242||8925:1,8838:1,730:1|0|230|270||-|||
1245246|Minor Arcane Elixir|247754||2447:1,3371:1|1|10|15||t|||
1245250|Elixir of Minor Force|247755||765:1,3371:1|1|10|15||t|||
1249630|Cerulean Dye|249409||249399:2,3371:1|40|50|90||t|||
1249631|Magenta Dye|249430||249424:2,3372:1|120|130|155||t|||
1249632|Viridian Dye|249431||249274:2,8925:1|215|230|270||t|||
1249633|Sulfuric Acid|249410||249391:2,3371:1|40|50|90||t|||
1250776|Potion of Predatory Senses|250327||3818:2,3821:2,3372:1|195|200|205||p|250363:195:0||
1250777|Elixir of Cunning|250328||13463:3,8846:1,8925:1|275|280|285||p|250364:275:6875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250778|Elixir of the Phalanx|250329||13464:2,8838:2,8925:1|250|255|260||p|250365:250:6250|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250779|Minor Cleric's Elixir|250330||785:2,2453:1,3371:1|45|50|55||p|250366:45:0||
1250780|Lesser Cleric's Elixir|250331||3356:2,3357:2,3372:1|95|100|105||p|250367:95:2375|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250781|Cleric's Elixir|250332||3819:2,4625:2,3372:1|145|150|155||p|250368:145:0||
1250782|Greater Cleric's Elixir|250333||8836:2,8831:1,8925:1|195|200|205||p|250369:195:4875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250783|Elixir of Fortitude|250334||3821:4,3372:1|150|155|160||p|250370:150:0||
1250784|Elixir of Greater Fortitude|250335||8838:3,8925:1|200|205|210||p|250371:200:5000|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250785|Elixir of Wicked Regeneration|250336||13464:3,13463:1,8925:1|285|290|295||p|250372:285:7125|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250786|Elixir of the Owl|250337||13463:3,13465:2,8925:1|280|285|290||p|250373:280:7000|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250787|Elixir of Sages|250338||13463:3,13464:2,8925:1|275|280|285||p|250374:275:6875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250788|Minor Mageblood Elixir|250339||785:2,3371:1|25|30|35||p|250375:25:0||
1250789|Lesser Mageblood Elixir|250340||3356:3,3371:1|75|80|85||p|250376:75:1875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250790|Greater Mageblood Elixir|250341||8839:2,8836:1,8925:1|175|180|185||p|250377:175:4375|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250791|Lesser Arcane Elixir|250342||3356:4,3372:1|120|125|130||p|250378:120:3000|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250792|Elixir of Nature Power|250343||13464:3,8838:1,8925:1|285|290|295||p|250379:285:7125|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250793|Elixir of Minor Spirit|250344||2449:2,2447:1,3371:1|15|20|25||p|250380:15:0||
1250794|Elixir of Lesser Spirit|250345||3355:2,785:1,3371:1|65|70|75||p|250381:65:1625|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250795|Elixir of Spirit|250346||3358:3,3356:1,3372:1|115|120|125||p|250382:115:0||
1250796|Elixir of Greater Spirit|250347||8836:2,8831:2,8925:1|165|170|175||p|250383:165:4125|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250797|Elixir of the Whale|250348||13463:2,8846:1,8925:1|275|280|285||p|250384:275:6875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250798|Elixir of Strength|250349||3355:3,3821:1,3372:1|150|155|160||p|250385:150:0||
1250799|Elixir of Ferocity|250350||8846:2,8845:1,8925:1|275|280|285||p|250386:275:6875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250800|Elixir of the Grizzly|250351||8846:2,8839:1,8925:1|300|305|310||p|250387:300:7500|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250801|Elixir of Lesser Intellect|250353||3356:3,3372:1|95|100|105||p|250388:95:2375|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1250802|Elixir of Intellect|250354||3358:3,3372:1|135|140|145||p|250389:135:0||
1251729|Minor Spellblasting Potion|250932||765:1,2447:1,3371:1|35|40|45||p|250976:35:0||
1251730|Lesser Spellblasting Potion|250933||785:1,765:2,3371:1|85|90|95||p|250977:85:0||
1251731|Spellblasting Potion|250934||3355:1,3369:1,3371:1|135|140|145||p|250978:135:3375|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251732|Greater Spellblasting Potion|250935||3356:2,3818:1,3372:1|185|190|195||p|250979:185:0|Gorhak, Desolace|Gorhak, Desolace
1251733|Superior Spellblasting Potion|250936||3819:2,3358:2,3372:1|235|240|245||p|250980:235:0||
1251734|Major Spellblasting Potion|250937||13463:2,13465:1,8925:1|285|290|295||p|250981:285:7125|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251735|Minor Frenzy Potion|250938||2449:1,765:1,3371:1|40|45|50||p|250982:40:0||
1251736|Lesser Frenzy Potion|250939||2450:1,2449:2,3371:1|90|95|100||p|250983:90:0||
1251737|Frenzy Potion|250940||3818:2,2450:2,3372:1|140|145|150||p|250984:140:3500|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251738|Greater Frenzy Potion|250941||4625:3,3818:2,3372:1|190|195|200||p|250985:190:0|Gorhak, Desolace|Gorhak, Desolace
1251739|Superior Frenzy Potion|250942||8839:3,4625:2,8925:1|240|245|250||p|250986:240:0||
1251740|Major Frenzy Potion|250943||13466:2,8839:2,8925:1|290|295|300||p|250987:290:7250|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251741|Minor Mender's Potion|250944||785:2,2453:1,3371:1|30|35|40||p|250988:30:0||
1251742|Lesser Mender's Potion|250945||3356:2,3357:2,3372:1|80|85|90||p|250989:80:0||
1251743|Mender's Potion|250946||3819:2,4625:2,3372:1|130|135|140||p|250990:130:3250|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251744|Greater Mender's Potion|250947||8836:2,8831:1,8925:1|180|185|190||p|250991:180:0||
1251745|Superior Mender's Potion|250948||8838:2,8836:1,8925:1|230|235|240||p|250992:230:0||
1251747|Major Mender's Potion|250949||13463:2,8838:1,8925:1|280|285|290||p|250993:280:7000|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251748|Potion of Venomous Blood|250950||8846:3,13466:2,8925:1|275|280|285||p|250994:275:6875|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251749|Caustic Smog Potion|250951||8845:2,3369:2,8925:1|265|270|275||p|250995:265:6625|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251751|Dragonfire Potion|250953||13465:2,4625:2,8925:1|245|250|255||p|250997:245:6125|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251752|Potion of Elemental Purging|250954||4625:2,3819:2,8925:1|280|285|290||p|250998:280:7000|Nina Surefire, Three Corners, Redridge Mountains|Apothecary Durelle, The Barrens
1251753|Potion of Beast Slaying|250955||8846:2,13466:2,18256:1|280|285|290||p|250999:280:0||
1263005|Fermenter|279970||3372:1,3356:1,2452:1|140|140|140||p|273085:140:0||
1263078|Alchemy Laboratory|279990||273125:1,8925:1,13463:2|300|300|300||p|273112:300:0||
1277779|Blessed Moonwell Water|266144||266138:1,13468:12,13463:32|300|315|315||p|266132:300:0||
1293559|Flask of Natural Accuracy|274273||248822:1,248821:12,13464:9,18256:1|300|320|330||p|274277:300:0||
1293560|Flask of Natural Aggression|274274||248822:1,248821:18,13465:6,18256:1|300|320|330||p|274278:300:0||
1293561|Flask of Natural Precision|274275||248822:1,248823:12,13463:9,18256:1|300|320|330||p|274279:300:0||
1293562|Flask of Natural Swiftness|274276||248822:1,248823:18,13467:6,18256:1|300|320|330||p|274280:300:0||
1317279|Transmute: Legionite|251290||251291:1,248819:1|275|275|290||c|||
]==],
["Blacksmithing"] = [==[
2660|Rough Sharpening Stone|2862||2835:1|1|15|55||t|||
2661|Copper Chain Belt|2851||2840:6|30|70|110||t|||
2662|Copper Chain Pants|2852||2840:4|15|50|90||t|||
2663|Copper Bracers|2853||2840:2|1|20|60||t|||
2664|Runed Copper Bracers|2854||2840:10,3470:3|65|90|115||t|||
2665|Coarse Sharpening Stone|2863||2836:1|40|40|55||t|||
2666|Runed Copper Belt|2857||2840:10|45|85|125||t|||
2667|Runed Copper Breastplate|2864||2840:12,1210:1,3470:2|55|95|135||p|2881:55:0||
2668|Rough Bronze Leggings|2865||2841:6|80|120|150||t|||
2670|Rough Bronze Cuirass|2866||2841:7|80|120|150||t|||
2671|Rough Bronze Bracers|2867||2841:4|100|115|145||-|||
2672|Patterned Bronze Bracers|2868||2841:5,3478:2|95|125|155||t|||
2673|Silvered Bronze Breastplate|2869||2841:10,2842:2,3478:2,1705:1|105|135|165||p|5578:105:0||
2674|Heavy Sharpening Stone|2871||2838:1|100|100|115||t|||
2675|Shining Silver Breastplate|2870||2841:20,1206:2,1705:2,5500:2,2842:4|120|150|180||t|||
2737|Copper Mace|2844||2840:6,2880:1,2589:2|15|55|95||t|||
2738|Copper Axe|2845||2840:6,2880:1,2589:2|20|60|100||t|||
2739|Copper Shortsword|2847||2840:6,2880:1,2589:2|25|65|105||t|||
2740|Bronze Mace|2848||2841:6,2880:4,2319:1|85|115|145||t|||
2741|Bronze Axe|2849||2841:7,2880:4,2319:1|90|120|150||t|||
2742|Bronze Shortsword|2850||2841:5,2880:4,2319:2|95|125|155||t|||
3115|Rough Weightstone|3239||2835:1|1|15|55||t|||
3116|Coarse Weightstone|3240||2836:1|40|40|55||t|||
3117|Heavy Weightstone|3241||2838:1|100|100|115||t|||
3292|Heavy Copper Broadsword|3487||2840:14,2880:2,818:2,2319:2|70|110|150||t|||
3293|Copper Battle Axe|3488||2840:12,2880:2,774:2,3470:2,2318:2|30|70|110||t|||
3294|Thick War Axe|3489||2840:10,2880:2,2842:2,3470:2,2318:2|45|85|125||t|||
3295|Deadly Bronze Poniard|3490||2841:4,3466:1,2459:1,1210:2,3478:2,2319:2|100|130|160||p|2883:100:0||
3296|Heavy Bronze Mace|3491||2841:8,3466:1,1206:1,1210:1,3478:2,2319:2|105|135|165||t|||
3297|Mighty Iron Hammer|3492||3575:6,3466:2,3391:1,1705:2,3478:2,2319:2|120|150|180||p|3608:120:0||
3319|Copper Chain Boots|3469||2840:8|20|60|100||t|||
3320|Rough Grinding Stone|3470||2835:2|25|45|85||t|||
3321|Copper Chain Vest|3471||2840:8,774:1,3470:2|30|70|110||p|3609:30:0||
3323|Runed Copper Gauntlets|3472||2840:8,3470:2|35|75|115||t|||
3324|Runed Copper Pants|3473||2840:8,2320:3,3470:3|35|75|115||t|||
3325|Gemmed Copper Gauntlets|3474||2840:8,818:1,774:1|35|75|115||p|3610:35:0||
3326|Coarse Grinding Stone|3478||2836:2|50|50|90||t|||
3328|Rough Bronze Shoulders|3480||2841:5,1210:1,3478:1|85|115|145||t|||
3330|Silvered Bronze Shoulders|3481||2841:8,2842:2,3478:2|100|130|160||p|2882:100:0||
3331|Silvered Bronze Boots|3482||2841:6,2842:1,3478:2|105|135|165||t|||
3333|Silvered Bronze Gauntlets|3483||2841:8,2842:1,3478:2|110|140|170||t|||
3334|Green Iron Boots|3484||3575:4,1705:2,3478:2,2605:1|120|150|180||p|3611:120:0||
3336|Green Iron Gauntlets|3485||3575:4,5498:2,3478:2,2605:1|125|155|185||p|3612:125:0||
3337|Heavy Grinding Stone|3486||2838:3|100|100|125||t|||
3491|Big Bronze Knife|3848||2841:6,2880:4,3470:2,818:1,2319:1|80|110|140||t|||
3492|Hardened Iron Shortsword|3849||3575:6,3466:2,3486:1,1705:2,4234:3|135|160|185||p|12162:135:3000|Jutak, Stranglethorn Vale|Jutak, Stranglethorn Vale
3493|Jade Serpentblade|3850||3575:8,3466:2,3486:2,1529:2,4234:3|150|175|200||p|3866:150:0||
3494|Solid Iron Maul|3851||3575:8,3466:2,3486:1,2842:4,4234:2|130|155|180||p|10858:130:3000|Jannos Ironwill, Arathi Highlands|Jazzrik, Badlands
3495|Golden Iron Destroyer|3852||3575:10,3577:4,1705:2,3466:2,4234:2,3486:2|145|170|195||p|3867:145:0||
3496|Moonsteel Broadsword|3853||3859:8,3466:2,3486:2,1705:3,4234:3|155|180|205||p|12163:155:4400|Zarena Cromwind, Stranglethorn Vale|Zarena Cromwind, Stranglethorn Vale
3497|Frost Tiger Blade|3854||3859:8,3466:2,3486:2,1529:2,3829:1,4234:4|175|200|225||p|3868:175:0||
3498|Massive Iron Axe|3855||3575:14,3466:2,3486:2,3577:4,4234:2|160|185|210||p|12164:160:4400|Jaquilina Dramet, Stranglethorn Vale|Jaquilina Dramet, Stranglethorn Vale
3500|Shadow Crescent Axe|3856||3859:10,3466:2,3486:3,3864:2,3824:1,4234:3|175|200|225||p|3869:175:0||
3501|Green Iron Bracers|3835||3575:6,2605:1|140|165|190||t|||
3502|Green Iron Helm|3836||3575:12,3864:1,2605:1|145|170|195||t|||
3503|Golden Scale Coif|3837||3859:8,3577:2,3486:2|165|190|215||p|6047:165:4400|Krinkle Goodsteel, Tanaris|Krinkle Goodsteel, Tanaris
3504|Green Iron Shoulders|3840||3575:7,3486:1,2605:1|135|160|185||p|3870:135:0||
3505|Golden Scale Shoulders|3841||3859:6,3577:2,3486:1|150|175|200||p|3871:150:0||
3506|Green Iron Leggings|3842||3575:8,3486:1,2605:1|130|155|180||t|||
3507|Golden Scale Leggings|3843||3575:10,3577:2,3486:1|145|170|195||p|3872:145:0||
3508|Green Iron Hauberk|3844||3575:20,3486:4,1529:2,1206:2,4255:1|155|180|205||t|||
3511|Golden Scale Cuirass|3845||3859:12,3577:2,3486:4,1529:2|170|195|220||p|3873:170:0||
3513|Polished Steel Boots|3846||3859:8,3864:1,1705:1,3486:2|160|185|210||p|3874:160:0||
3515|Golden Scale Boots|3847||3859:10,3577:4,3486:4,3864:1|175|200|225||p|3875:175:0||
6517|Pearl-handled Dagger|5540||2841:6,3466:1,5498:2,3478:2|85|115|145||t|||
6518|Iridescent Hammer|5541||2841:10,3466:1,5500:1,3478:2,2319:2|115|145|175||p|5543:115:0||
7221|Iron Shield Spike|6042||3575:6,3478:4|125|155|185||p|6044:125:0||
7222|Iron Counterweight|6043||3575:4,3478:2,1705:1|140|165|190||p|6045:140:0||
7223|Golden Scale Bracers|6040||3859:5,3486:2|160|185|210||t|||
7224|Steel Weapon Chain|6041||3859:8,3486:2,4234:4|165|190|215||p|6046:165:0||
7408|Heavy Copper Maul|6214||2840:12,2880:2,2318:2|40|80|120||t|||
7817|Rough Bronze Boots|6350||2841:6,3470:6|70|100|130||t|||
7818|Silver Rod|6338||2842:1,3470:2|75|80|85||t|||
8366|Ironforge Chain|6730||2840:12,774:2,3470:2|70|80|120||-|||
8367|Ironforge Breastplate|6731||2840:16,818:2,3470:3|100|115|155||p|6735:100:0||
8368|Ironforge Gauntlets|6733||2841:8,1210:3,3478:4|140|140|170||-|||
8768|Iron Buckle|7071|2|3575:1|125|125|130||t|||
8880|Copper Dagger|7166||2840:6,2880:1,3470:1,2318:1|25|65|105||t|||
9811|Barbaric Iron Shoulders|7913||3575:8,5635:4,1210:2,3486:2|135|160|185||p|7978:135:0||
9813|Barbaric Iron Breastplate|7914||3575:20,3486:4|135|160|185||p|7979:135:0||
9814|Barbaric Iron Helm|7915||3575:10,5637:2,5635:2|150|175|200||p|7980:150:0||
9818|Barbaric Iron Boots|7916||3575:12,5637:4,818:4,3486:2|155|180|205||p|7981:155:0||
9820|Barbaric Iron Gloves|7917||3575:14,3486:3,5637:2|160|185|210||p|7982:160:0||
9916|Steel Breastplate|7963||3859:16,3486:3|175|200|225||t|||
9918|Solid Sharpening Stone|7964||7912:1|175|175|185||t|||
9920|Solid Grinding Stone|7966||7912:4|175|175|185||t|||
9921|Solid Weightstone|7965||7912:1|175|175|185||t|||
9926|Heavy Mithril Shoulder|7918||3860:8,4234:6|180|200|220||t|||
9928|Heavy Mithril Gauntlet|7919||3860:6,4338:4|180|200|220||t|||
9931|Mithril Plate Pants|7920||3860:12|185|205|225||t|||
9933|Heavy Mithril Pants|7921||3860:10,1705:2|185|205|225||p|7975:185:0||
9935|Steel Plate Helm|7922||3859:14,7966:1|190|210|230||t|||
9937|Mithril Plate Bracers|7924||3860:8,3864:2|190|210|230||p|7995:190:6000|Harggan, The Hinterlands|Gharash, Swamp of Sorrows
9939|Mithril Shield Spike|7967||3860:4,6037:2,7966:4|190|210|230||p|7976:190:0||
9942|Mithril Plate Gloves|7925||3860:8,4234:6,4338:4|220|215|235||-|||
9945|Ornate Mithril Pants|7926||3860:12,6037:1,7966:1,7909:1|195|215|235||p|7983:195:0||
9950|Ornate Mithril Gloves|7927||3860:10,4338:6,6037:1,7966:1|195|215|235||p|7984:195:0||
9952|Ornate Mithril Shoulders|7928||3860:12,6037:1,4304:6|200|220|240||p|7985:200:0||
9954|Truesilver Gauntlets|7938||3860:10,6037:8,7909:3,3864:3,5966:1,7966:2|225|220|240||t|||
9957|Orcish War Leggings|7929||3860:12,7067:1|205|225|245||p|7994:205:0||
9959|Heavy Mithril Breastplate|7930||3860:16|205|225|245||t|||
9961|Mithril Coif|7931||3860:10,4338:6|205|225|245||t|||
9964|Mithril Spurs|7969||3860:4,7966:3|210|230|250||p|7989:210:0||
9966|Mithril Plate Shoulders|7932||3860:14,4304:4,3864:4|210|230|250||p|7991:210:0||
9968|Heavy Mithril Boots|7933||3860:14,4304:4|210|230|250||t|||
9970|Heavy Mithril Helm|7934||3860:14,7909:1|220|230|250||p|7990:220:0||
9972|Ornate Mithril Breastplate|7935||3860:16,6037:6,7077:1,7966:1|240|235|255||-|||
9974|Truesilver Breastplate|7939||3860:12,6037:24,7910:4,7971:4,7966:2|245|240|260||t|||
9979|Ornate Mithril Boots|7936||3860:14,6037:2,4304:4,7966:1,7909:1|245|240|260||-|||
9980|Ornate Mithril Helm|7937||3860:16,6037:2,7971:1,7966:1|245|240|260||-|||
9983|Copper Claymore|7955||2840:10,2880:2,3470:1,2318:1|25|65|105||t|||
9985|Bronze Warhammer|7956||2841:8,3466:1,2319:1|100|155|185||t|||
9986|Bronze Greatsword|7957||2841:12,3466:2,2319:2|105|135|165||t|||
9987|Bronze Battle Axe|7958||2841:14,3466:1,2319:2|110|140|170||t|||
9993|Heavy Mithril Axe|7941||3860:12,3864:2,7966:1,4234:4|185|210|235||t|||
9995|Blue Glittering Axe|7942||3860:16,7909:2,7966:1,4304:4|195|220|245||p|7992:195:0||
9997|Wicked Mithril Blade|7943||3860:14,6037:4,7966:1,4304:2|200|225|250||p|8029:200:0||
10001|Big Black Mace|7945||3860:16,7971:1,1210:4,7966:1,4304:2|205|230|255||t|||
10003|The Shatterer|7954||3860:24,7075:4,6037:6,3864:5,1529:5,7966:4,4304:4|235|235|260||t|||
10005|Dazzling Mithril Rapier|7944||3860:14,7909:1,1705:2,1206:2,7966:1,4338:2|215|240|265||p|7993:215:0||
10007|Phantom Blade|7961||3860:28,7081:6,6037:8,3823:2,7909:6,7966:4,4304:2|245|245|270||t|||
10009|Runed Mithril Hammer|7946||3860:18,7075:2,7966:1,4304:4|220|245|270||p|8028:220:0||
10011|Blight|7959||3860:28,7972:10,6037:10,7966:6,4304:6|250|250|275||t|||
10013|Ebon Shiv|7947||3860:12,6037:6,7910:2,7966:1,4304:2|230|255|280||p|8030:230:10000|Magnus Frostwake, Western Plaguelands|Magnus Frostwake, Western Plaguelands
10015|Truesilver Champion|7960||3860:30,6037:16,7910:6,7081:4,7966:8,4304:6|260|260|285||t|||
11454|Inlaid Mithril Cylinder|9060||3860:5,3577:1,6037:1|200|200|225||p|10713:200:0||
11643|Golden Scale Gauntlets|9366||3859:10,3577:4,3486:4,3864:1|180|200|220||p|9367:180:0||
12259|Silvered Bronze Leggings|10423||2841:12,2842:4,3478:2|130|155|180||p|10424:130:0||
12260|Rough Copper Vest|10421||2840:4|1|15|55||t|||
14379|Golden Rod|11128||3577:1,3478:2|125|130|135||t|||
14380|Truesilver Rod|11144||6037:1,3486:1|175|180|185||t|||
15292|Dark Iron Pulverizer|11608||11371:18,7077:4|240|260|280||-|||
15293|Dark Iron Mail|11606||11371:10,7077:2|245|265|285||p|11614:245:0||
15294|Dark Iron Sunderer|11607||11371:26,7077:4|250|270|290||-|||
15295|Dark Iron Shoulders|11605||11371:6,7077:1|255|275|295||p|11615:255:0||
15296|Dark Iron Plate|11604||11371:20,7077:8|260|280|300||-|||
15972|Glinting Steel Dagger|12259||3859:10,3466:2,1206:1,7067:1,4234:1|155|180|205||t|||
15973|Searing Golden Blade|12260||3859:10,3577:4,7068:2,4234:2|165|190|215||p|12261:165:0||
16639|Dense Grinding Stone|12644||12365:4|225|230|235||t|||
16640|Dense Weightstone|12643||12365:1|225|230|235||t|||
16641|Dense Sharpening Stone|12404||12365:1|225|230|235||t|||
16642|Thorium Armor|12405||12359:16,12361:1,11188:4|225|245|265||p|12682:225:0||
16643|Thorium Belt|12406||12359:12,11186:4|225|245|265||p|12683:225:0||
16644|Thorium Bracers|12408||12359:12,11184:4|230|250|270||p|12684:230:0||
16645|Radiant Belt|12416||12359:10,7077:2|235|255|275||p|12685:235:0||
16646|Imperial Plate Shoulders|12428||12359:24,8170:6,3864:2|240|260|280||p|12687:240:0||
16647|Imperial Plate Belt|12424||12359:22,8170:6,7909:1|240|260|280||p|12688:240:0||
16648|Radiant Breastplate|12415||12359:18,7077:2,7910:1|245|265|285||p|12689:245:0||
16649|Imperial Plate Bracers|12425||12359:20,7910:1|245|265|285||p|12690:245:0||
16651|Thorium Shield Spike|12645||12359:4,12644:4,7076:2|250|270|290||p|12692:250:0||
16652|Thorium Boots|12409||12359:20,8170:8,11185:4|255|275|295||p|12693:255:0||
16653|Thorium Helm|12410||12359:24,7910:1,11188:4|255|275|295||p|12694:255:0||
16654|Radiant Gloves|12418||12359:18,7077:4|260|280|300||p|12695:260:0||
16655|Fiery Plate Gauntlets|12631||12359:20,12655:6,7078:2,7910:4|265|285|305||-|||
16656|Radiant Boots|12419||12359:14,7077:4|265|285|305||p|12697:265:0||
16657|Imperial Plate Boots|12426||12359:34,7910:1,7909:1|270|290|310||p|12700:270:0||
16658|Imperial Plate Helm|12427||12359:34,7910:2|270|290|310||p|12701:270:0||
16659|Radiant Circlet|12417||12359:18,7077:4|270|290|310||p|12702:270:0||
16660|Dawnbringer Shoulders|12625||12359:20,12360:4,12364:2,7080:2|265|285|305||-|||
16662|Thorium Leggings|12414||12359:26,11186:4|275|295|315||p|12704:275:0||
16663|Imperial Plate Chest|12422||12359:40,7910:2|275|295|315||p|12705:275:0||
16664|Runic Plate Shoulders|12610||12359:20,12360:2,3577:6|275|295|315||p|12706:275:0||
16665|Runic Plate Boots|12611||12359:20,12360:2,2842:10|275|295|315||p|12707:275:0||
16667|Demon Forged Breastplate|12628||12359:40,12662:10,12361:4,7910:4|260|280|300||-|||
16724|Whitesoul Helm|12633||12359:20,12655:4,6037:6,3577:6,12800:2|290|310|330||-|||
16725|Radiant Leggings|12420||12359:20,7077:4|280|300|320||p|12713:280:0||
16726|Runic Plate Helm|12612||12359:30,12360:2,6037:2,12364:1|280|300|320||p|12714:280:0||
16729|Lionheart Helm|12640||12359:80,12360:12,8146:40,12361:10,12800:4|300|320|340||-|||
16730|Imperial Plate Leggings|12429||12359:44,7910:2|280|300|320||p|12715:280:0||
16731|Runic Breastplate|12613||12359:40,12360:2,7910:1|285|305|325||p|12718:285:0||
16732|Runic Plate Leggings|12614||12359:40,12360:2,7910:1|285|305|325||p|12719:285:0||
16741|Stronghold Gauntlets|12639||12360:15,12655:20,7076:10,12361:4,12799:4|300|320|340||-|||
16742|Enchanted Thorium Helm|12620||12360:6,12655:16,7076:6,12799:2,12800:1|300|320|340||-|||
16744|Enchanted Thorium Leggings|12619||12360:10,12655:20,7080:6,12361:2,12364:1|300|320|340||-|||
16745|Enchanted Thorium Breastplate|12618||12360:8,12655:24,7076:4,7080:4,12364:2,12800:2|300|320|340||-|||
16960|Thorium Greatsword|12764||12359:16,12644:2,8170:4|260|260|285||-|||
16965|Bleakwood Hew|12769||12359:30,12803:6,8153:6,12799:6,12644:2,8170:8|270|270|295||-|||
16967|Inlaid Thorium Hammer|12772||12359:30,3577:4,6037:2,12361:2,8170:4|270|270|295||-|||
16969|Ornate Thorium Handaxe|12773||12359:20,12799:2,12644:2,8170:4|250|275|300||p|12819:250:16000|Magnus Frostwake, Western Plaguelands|Magnus Frostwake, Western Plaguelands
16970|Dawn's Edge|12774||12359:30,12655:4,7910:4,12361:4,12644:2,8170:4|250|275|300||-|||
16971|Huge Thorium Battleaxe|12775||12359:40,12644:6,8170:6|255|280|305||p|12823:255:20000|Magnus Frostwake, Western Plaguelands|Magnus Frostwake, Western Plaguelands
16973|Enchanted Battlehammer|12776||12359:20,12655:6,12364:2,12804:4,8170:4|255|280|305||-|||
16978|Blazing Rapier|12777||12655:10,7078:4,7077:4,12800:2,12644:2|255|280|305||-|||
16983|Serenity|12781||12655:6,12360:2,12804:4,12799:2,12361:2,12364:1|260|285|310||-|||
16984|Volcanic Hammer|12792||12359:30,7077:4,7910:4,8170:4|265|290|315||p|12828:265:0||
16985|Corruption|12782||12359:40,12360:2,12662:16,12808:8,12361:2,12644:2,8170:4|265|290|315||-|||
16986|Blood Talon|12795||12655:10,12360:10,12662:8,7910:10,12644:2|300|325|350||-|||
16987|Darkspear|12802||12655:20,12804:20,12364:2,12800:2,12644:2|300|325|350||-|||
16988|Hammer of the Titans|12796||12359:50,12360:15,12809:4,12810:6,7076:10|300|320|340||-|||
16990|Arcanite Champion|12790||12360:15,12800:8,12811:1,12799:4,12810:8,12644:2|300|320|340||-|||
16991|Annihilator|12798||12359:40,12360:12,12808:10,12364:8,12644:2,12810:4|300|295|315||-|||
16992|Frostguard|12797||12360:18,12361:8,12800:8,7080:4,12644:2,12810:4|300|320|340||-|||
16993|Masterwork Stormhammer|12794||12655:20,12364:8,12799:8,7076:6,12810:4|300|320|340||-|||
16994|Arcanite Reaper|12784||12360:20,12810:6,12644:2|300|320|340||-|||
16995|Heartseeker|12783||12360:10,12655:10,12810:2,7910:6,12800:6,12799:6,12644:4|300|320|340||-|||
19666|Silver Skeleton Key|15869|2|2842:1,3470:1|75|75|95||t|||
19667|Golden Skeleton Key|15870|2|3577:1,3486:1|125|125|145||t|||
19668|Truesilver Skeleton Key|15871|2|6037:1,7966:1|175|175|195||t|||
19669|Arcanite Skeleton Key|15872|2|12360:1,12644:1|250|250|260||t|||
20201|Arcanite Rod|16206||12360:3,12644:1|250|250|260||t|||
20872|Fiery Chain Girdle|16989||11371:6,17010:3,17011:3|270|290|310||-|||
20873|Fiery Chain Shoulders|16988||11371:16,17010:4,17011:5|300|320|340||-|||
20874|Dark Iron Bracers|17014||11371:4,17010:2,17011:2|270|290|310||-|||
20876|Dark Iron Leggings|17013||11371:16,17010:4,17011:6|300|320|340||-|||
20890|Dark Iron Reaver|17015||11371:16,17010:12,11382:2,12810:2|300|320|340||-|||
20897|Dark Iron Destroyer|17016||11371:18,17011:12,11382:2,12810:2|300|320|340||-|||
21161|Sulfuron Hammer|17193||17203:8,11371:20,12360:50,7078:25,11382:10,17011:10,17010:10|300|325|350||p|18592:300:0||
21913|Edge of Winter|17704||3859:10,3829:1,7070:2,7069:2,4234:2|165|190|215||p|17706:165:0||
22757|Elemental Sharpening Stone|18262||7067:2,12365:3|300|275|295||p|18264:300:0||
23632|Girdle of the Dawn|19051||12359:8,6037:6,12811:1|265|285|305||p|19203:265:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23633|Gloves of the Dawn|19057||12360:2,6037:10,12811:1|300|320|340||p|19205:300:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23636|Dark Iron Helm|19148||17011:4,17010:2,11371:4|300|320|340||-|||
23637|Dark Iron Gauntlets|19164||17011:3,17010:5,17012:4,11371:4,11382:2|300|320|340||-|||
23638|Black Amnesty|19166||17011:3,17010:6,12360:12,11382:1,11371:4|300|320|340||-|||
23639|Blackfury|19167||17011:5,17010:2,12360:16,11371:6|300|320|340||-|||
23650|Ebon Hand|19170||17011:4,17010:7,12360:12,11371:8,12800:4|300|295|315||-|||
23652|Blackguard|19168||17011:6,17010:6,12360:10,11371:6,12809:12|300|295|315||-|||
23653|Nightfall|19169||17011:8,17010:5,12360:10,11371:12,12364:4|300|295|315||-|||
24136|Bloodsoul Breastplate|19690||12359:20,19774:10,19726:2,7910:2|300|320|340||p|19776:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24137|Bloodsoul Shoulders|19691||12359:16,19774:8,19726:2,7910:1|300|320|340||p|19777:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24138|Bloodsoul Gauntlets|19692||12359:12,19774:6,19726:2,12810:4|300|320|340||p|19778:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24139|Darksoul Breastplate|19693||12359:20,19774:14,12799:2|300|320|340||p|19779:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24140|Darksoul Leggings|19694||12359:18,19774:12,12799:2|300|320|340||p|19780:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24141|Darksoul Shoulders|19695||12359:16,19774:10,12799:1|300|320|340||p|19781:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24399|Dark Iron Boots|20039||17011:3,17010:3,17012:4,11371:6|300|320|340||-|||
24912|Darkrune Gauntlets|20549||12359:12,20520:6,6037:6,12810:2|300|320|340||p|20553:300:0||
24913|Darkrune Helm|20551||12359:16,20520:8,6037:8,11754:1|300|320|340||p|20555:300:0||
24914|Darkrune Breastplate|20550||12359:20,20520:10,6037:10|300|320|340||p|20554:300:0||
27585|Heavy Obsidian Belt|22197||22202:14,12655:4,7076:2|300|320|340||-|||
27586|Jagged Obsidian Shield|22198||22203:8,22202:24,12655:8,7076:4|300|320|340||p|22219:300:0|Lieutenant General Andorov, Ruins of Ahn'Qiraj|Lieutenant General Andorov, Ruins of Ahn'Qiraj
27587|Thick Obsidian Breastplate|22196||22203:18,22202:40,12655:12,7076:10,12364:4|300|320|340||p|22222:300:0||
27588|Light Obsidian Belt|22195||22202:14,12810:4|300|320|340||-|||
27589|Black Grasp of the Destroyer|22194||22203:8,22202:24,12810:8,13512:1|300|320|340||p|22220:300:0||
27590|Obsidian Mail Tunic|22191||22203:15,22202:36,12810:12,12809:10,12800:4|300|320|340||p|22221:300:0|Lieutenant General Andorov, Ruins of Ahn'Qiraj|Lieutenant General Andorov, Ruins of Ahn'Qiraj
27829|Titanic Leggings|22385||12360:12,12655:20,7076:10,13510:2|300|320|340||-|||
27830|Persuader|22384||12360:15,11371:10,12808:20,20520:20,15417:10,12753:2|300|320|340||-|||
27832|Sageblade|22383||12360:12,20725:2,13512:2,12810:4|300|320|340||-|||
28242|Icebane Breastplate|22669||22682:7,12359:16,12360:2,7080:4|300|320|340||p|22703:300:0|Master Craftsman Omarion, Naxxramas|Master Craftsman Omarion, Naxxramas
28243|Icebane Gauntlets|22670||22682:5,12359:12,12360:2,7080:2|300|320|340||p|22704:300:0|Master Craftsman Omarion, Naxxramas|Master Craftsman Omarion, Naxxramas
28244|Icebane Bracers|22671||22682:4,12359:12,12360:2,7080:2|300|320|340||p|22705:300:0|Master Craftsman Omarion, Naxxramas|Master Craftsman Omarion, Naxxramas
430397|Blackfathom Sharpening Stone|211845||2863:1,10938:1|0|100|120||-|||
435910|Low-Background Truesilver Plates|213376||6037:1,213373:5|200|200|220||p|215384:200:0||
439120|Golden Scale Gauntlets|217273||3859:10,3577:4,3486:4,3864:1|205|225|245||p|217274:205:0||
1230171|Sharpening Wheel|279944||2835:1,2840:1|20|20|20||-|||
1245287|Copper Rod|6217||2840:1|1|10|15||t|||
1252229|Gemmed Copper Boots|250620||2840:2,818:2,774:2,2318:4|35|40|40||p|251332:35:0||
1252230|Strange Copper Boots|250621||2840:2,10940:4,2318:2|35|40|40||p|251333:35:0||
1252231|Glowing Copper Boots|250482||2840:2,10938:4,2318:2|35|40|40||p|251334:35:0||
1252232|Sterling Silver Boots|250483||2842:6,2840:2,3478:2,2319:2|100|130|160||p|251335:100:0||
1252233|Sterling Silver Leggings|250484||2842:10,2840:3,3478:3|105|135|165||p|251336:105:0||
1252234|Sterling Silver Gauntlet|250485||2842:6,2840:2,3478:2|105|135|165||p|251337:105:0||
1252235|Sterling Silver Shoulders|250486||2842:6,2840:2,3478:2|110|140|170||p|251338:110:0||
1252236|Sterling Silver Breastplate|250487||2842:12,2840:4,3478:3|125|155|185||p|251339:125:0||
1252237|Veteran's Chain Shirt|250488||2841:4,3470:2,5498:2|80|85|85||p|251340:80:0||
1252238|Guard's Chain Shirt|250489||2841:4,3470:2,1210:2|80|85|85||p|251341:80:0||
1252239|Protector's Chain Shirt|250490||2841:4,3470:2,818:2|80|85|85||p|251342:80:0||
1252240|Acolyte's Chain Shirt|250491||2841:4,3470:2,10940:2|80|85|85||p|251343:80:0||
1252241|Crusader's Chain Shirt|250492||2841:4,3470:2,10938:2|80|85|85||p|251344:80:0||
1252242|Veteran's Chain Leggings|250493||2841:6,3478:2,5498:4|95|100|100||p|251345:95:0||
1252243|Guard's Chain Leggings|250494||2841:6,3478:2,1210:4|95|100|100||p|251346:95:0||
1252244|Protector's Chain Leggings|250495||2841:6,3478:2,818:4|95|100|100||p|251347:95:0||
1252245|Acolyte's Chain Leggings|250496||2841:6,3478:2,10940:4|95|100|100||p|251348:95:0||
1252246|Crusader's Chain Leggings|250497||2841:6,3478:2,10938:4|95|100|100||p|251349:95:0||
1252247|Veteran's Chain Helm|250498||2841:8,3478:2,5498:6|125|130|130||p|251350:125:0||
1252248|Guard's Chain Helm|250499||2841:8,3478:2,1210:6|125|130|130||p|251351:125:0||
1252249|Protector's Chain Helm|250500||2841:8,3478:2,818:6|125|130|130||p|251352:125:0||
1252250|Acolyte's Chain Helm|250501||2841:8,3478:2,10940:6|125|130|130||p|251353:125:0||
1252251|Crusader's Chain Helm|250502||2841:8,3478:2,10938:6|125|130|130||p|251354:125:0||
1252252|Veteran's Boots|250503||2841:12,3478:2,249427:4,5498:5|85|115|145||p|251355:85:2125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252253|Guard's Boots|250504||2841:12,3478:2,249427:4,1210:5|85|115|145||p|251356:85:2125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252254|Protector's Boots|250505||2841:12,3478:2,249427:4,818:5|85|115|145||p|251357:85:2125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252255|Acolyte's Boots|250506||2841:12,3478:2,249427:4,10940:5|85|115|145||p|251358:85:2125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252256|Crusader's Boots|250507||2841:12,3478:2,249427:4,10938:5|85|115|145||p|251359:85:2125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252257|Veteran's Gloves|250508||2841:10,3470:4,249410:2,5498:3|80|110|140||p|251360:80:2000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252258|Guard's Gloves|250509||2841:10,3470:4,249410:2,1210:3|80|110|140||p|251361:80:2000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252259|Protector's Gloves|250510||2841:10,3470:4,249410:2,818:3|80|110|140||p|251362:80:2000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252260|Acolyte's Gloves|250511||2841:10,3470:4,249410:2,10940:3|80|110|140||p|251363:80:2000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252261|Crusader's Gloves|250512||2841:10,3470:4,249410:2,10938:3|80|110|140||p|251364:80:2000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252262|Veteran's Chain Belt|250513||2840:12,3470:4,249427:2,5498:2|45|85|125||p|251365:45:1125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252263|Guard's Chain Belt|250514||2840:12,3470:4,249427:2,1210:2|45|85|125||p|251366:45:1125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252264|Protector's Chain Belt|250515||2840:12,3470:4,249427:2,818:2|45|85|125||p|251367:45:1125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252265|Acolyte's Chain Belt|250516||2840:12,3470:4,249427:2,10940:2|45|85|125||p|251368:45:1125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252266|Crusader's Chain Belt|250517||2840:12,3470:4,249427:2,10938:2|45|85|125||p|251369:45:1125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252267|Veteran's Silvered Chain Shirt|250518||2841:20,3478:6,2842:5,249427:6,5498:8|110|140|170||p|251370:110:2750|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252268|Guard's Silvered Chain Shirt|250519||2841:20,3478:6,2842:5,249427:6,1210:8|110|140|170||p|251371:110:2750|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252269|Protector's Silvered Chain Shirt|250520||2841:20,3478:6,2842:5,249427:6,818:8|110|140|170||p|251372:110:2750|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252270|Acolyte's Silvered Chain Shirt|250521||2841:20,3478:6,2842:5,249427:6,10940:8|110|140|170||p|251373:110:2750|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252271|Crusader's Silvered Chain Shirt|250522||2841:20,3478:6,2842:5,249427:6,10938:8|110|140|170||p|251374:110:2750|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252272|Veteran's Silvered Chain Leggings|250523||2841:20,3478:8,2842:6,249427:6,5498:8|125|155|185||p|251375:125:3125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252273|Guard's Silvered Chain Leggings|250524||2841:20,3478:8,2842:6,249427:6,1210:8|125|155|185||p|251376:125:3125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252274|Protector's Silvered Chain Leggings|250525||2841:20,3478:8,2842:6,249427:6,818:8|125|155|185||p|251377:125:3125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252275|Acolyte's Silvered Chain Leggings|250526||2841:20,3478:8,2842:6,249427:6,10940:8|125|155|185||p|251378:125:3125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252276|Crusader's Silvered Chain Leggings|250527||2841:20,3478:8,2842:6,249427:6,10938:8|125|155|185||p|251379:125:3125|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252277|Veteran's Silvered Chain Helm|250528||2841:15,3478:6,2842:4,249427:4,5498:6|95|125|155||p|251380:95:2375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252278|Guard's Silvered Chain Helm|250529||2841:15,3478:6,2842:4,249427:4,1210:6|95|125|155||p|251381:95:2375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252279|Protector's Silvered Chain Helm|250530||2841:15,3478:6,2842:4,249427:4,818:6|95|125|155||p|251382:95:2375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252280|Acolyte's Silvered Chain Helm|250531||2841:15,3478:6,2842:4,249427:4,10940:6|95|125|155||p|251383:95:2375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252281|Crusader's Silvered Chain Helm|250532||2841:15,3478:6,2842:4,249427:4,10938:6|95|125|155||p|251384:95:2375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252282|Hard Gold Cuirass|250533||3577:12,3859:3,3486:2|145|170|195||p|251385:145:0||
1252283|Hard Gold Boots|250534||3577:6,3859:2,3486:2,4234:2|150|175|200||p|251386:150:0||
1252284|Hard Gold Bracers|250535||3577:6,3859:1,3486:2|160|185|210||p|251387:160:0||
1252285|Hard Gold Leggings|250536||3577:10,3859:2,3486:2|165|190|215||p|251388:165:0||
1252286|Hard Gold Coif|250537||3577:10,3859:2,3486:2|170|195|220||p|251389:170:0||
1252287|Hard Gold Gauntlet|250538||3577:8,3859:2,3486:2|175|200|225||p|251390:175:6250|Gorhak, Desolace|Gorhak, Desolace
1252288|Hard Gold Pauldrons|250539||3577:8,3859:2,3486:2|175|200|225||p|251391:175:0||
1252289|Shining Mithril Breastplate|250540||3860:8,6037:9,3486:2,7971:2|195|215|235||p|251392:195:0||
1252290|Shining Mithril Pauldrons|250541||3860:6,6037:3,3486:2,4304:2|195|215|235||p|251393:195:0||
1252291|Shining Mithril Boots|250542||3860:4,6037:3,3486:2,4304:4|200|220|240||p|251394:200:0||
1252292|Shining Mithril Helm|250543||3860:8,6037:9,3486:2,7075:1|215|235|255||p|251395:215:0||
1252293|Shining Mithril Pants|250544||3860:6,6037:9,3486:2,7075:1|220|240|260||p|251396:220:0||
1252294|Shining Mithril Gauntlet|250545||3860:5,6037:6,3486:2,7909:2|220|240|260||p|251397:220:0||
1252295|Officer's Boots|250546||3859:4,3486:4,1529:4|200|205|205||p|251398:200:0||
1252296|Sentinel's Boots|250547||3859:4,3486:4,8831:4|200|205|205||p|251399:200:0||
1252297|Warder's Boots|250548||3859:4,3486:4,7971:4|200|205|205||p|251400:200:0||
1252298|Prefect's Boots|250549||3859:4,3486:4,13926:1|200|205|205||p|251401:200:0||
1252299|Justicar's Boots|250550||3859:4,3486:4,7079:4|200|205|205||p|251402:200:0||
1252300|Officer's Gloves|250551||12359:8,7966:4,1529:4|250|255|255||p|251403:250:0||
1252301|Sentinel's Gloves|250552||12359:8,7966:4,8831:4|250|255|255||p|251404:250:0||
1252302|Warder's Gloves|250553||12359:8,7966:4,7971:4|250|255|255||p|251405:250:0||
1252303|Prefect's Gloves|250554||12359:8,7966:4,13926:1|250|255|255||p|251406:250:0||
1252304|Justicar's Gloves|250555||12359:8,7966:4,7079:4|250|255|255||p|251407:250:0||
1252305|Officer's Belt|250556||3575:6,3486:2,1529:2|150|155|155||-|||
1252306|Sentinel's Belt|250557||3575:6,3486:2,8831:2|150|155|155||-|||
1252307|Warder's Belt|250558||3575:6,3486:2,7971:2|150|155|155||-|||
1252308|Prefect's Belt|250559||3575:6,3486:2,13926:1|150|155|155||-|||
1252309|Justicar's Belt|250560||3575:6,3486:2,7079:2|150|155|155||-|||
1252310|Officer's Sabatons|250561||12359:12,7966:3,249432:4,249410:4,1529:6,249427:4|240|260|280||p|251413:240:6000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252311|Sentinel's Sabatons|250562||12359:12,7966:3,249432:4,249410:4,8831:6,249427:4|240|260|280||p|251414:240:6000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252312|Warder's Sabatons|250563||12359:12,7966:3,249432:4,249410:4,7971:3,249427:4|240|260|280||p|251415:240:6000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252313|Prefect's Sabatons|250564||12359:12,7966:3,249432:4,249410:4,13926:1,249427:4|240|260|280||p|251416:240:6000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252314|Justicar's Sabatons|250565||12359:12,7966:3,249432:4,249410:4,7079:3,249427:4|240|260|280||p|251417:240:6000|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252315|Officer's Gauntlet|250566||3859:10,3486:4,249432:4,249410:2,1529:4|175|200|225||p|251418:175:4375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252316|Sentinel's Gauntlet|250567||3859:10,3486:4,249432:4,249410:2,8831:4|175|200|225||p|251419:175:4375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252317|Warder's Gauntlet|250568||3859:10,3486:4,249432:4,249410:2,7971:2|175|200|225||p|251420:175:4375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252318|Prefect's Gauntlet|250569||3859:10,3486:4,249432:4,249410:2,13926:1|175|200|225||p|251421:175:4375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252319|Justicar's Gauntlet|250570||3859:10,3486:4,249432:4,249410:2,7079:2|175|200|225||p|251422:175:4375|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252320|Officer's Waistguard|250571||12359:16,7966:4,249432:6,249410:6,1529:10|250|270|290||p|251423:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252321|Sentinel's Waistguard|250572||12359:16,7966:4,249432:6,249410:6,8831:10|250|270|290||p|251424:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252322|Warder's Waistguard|250573||12359:16,7966:4,249432:6,249410:6,7971:5|250|270|290||p|251425:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252323|Prefect's Waistguard|250574||12359:16,7966:4,249432:6,249410:6,13926:1|250|270|290||p|251426:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252324|Justicar's Waistguard|250575||12359:16,7966:4,249432:6,249410:6,7079:5|250|270|290||p|251427:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252325|Officer's Pauldrons|250576||3860:12,7966:2,249432:6,249410:4,1529:8,11139:1|210|230|250||p|251428:210:5250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252326|Sentinel's Pauldrons|250577||3860:12,7966:2,249432:6,249410:4,8831:8,11139:1|210|230|250||p|251429:210:5250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252327|Warder's Pauldrons|250578||3860:12,7966:2,249432:6,249410:4,7971:4,11139:1|210|230|250||p|251430:210:5250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252328|Prefect's Pauldrons|250579||3860:12,7966:2,249432:6,249410:4,13926:1,11139:1|210|230|250||p|251431:210:5250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252329|Justicar's Pauldrons|250580||3860:12,7966:2,249432:6,249410:4,7079:4,11139:1|210|230|250||p|251432:210:5250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252330|Officer's Wristguards|250581||12359:10,7966:2,249432:6,249410:4,1529:6,11139:1|225|250|275||p|251433:225:5625|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252331|Sentinel's Wristguards|250582||12359:10,7966:2,249432:6,249410:4,8831:6,11139:1|225|250|275||p|251434:225:5625|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252332|Warder's Wristguards|250583||12359:10,7966:2,249432:6,249410:4,7971:3,11139:1|225|250|275||p|251435:225:5625|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252333|Prefect's Wristguards|250584||12359:10,7966:2,249432:6,249410:4,13926:1,11139:1|225|250|275||p|251436:225:5625|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252334|Justicar's Wristguards|250585||12359:10,7966:2,249432:6,249410:4,7079:3,11139:1|225|250|275||p|251437:225:5625|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252335|Blessed Plate Pauldrons|250586||12359:20,12361:1,8170:6|240|260|280||p|251438:240:0||
1252336|Blessed Plate Boots|250587||12359:24,12361:1,8170:6|240|260|280||p|251439:240:0||
1252337|Blessed Plate Gauntlet|250588||12359:20,12361:2|245|265|285||p|251440:245:0||
1252338|Imperial Plate Gauntlets|250589||12359:24,7910:1|255|275|295||p|251441:255:0||
1252339|Blessed Plate Bracers|250590||12359:16,12361:1|255|275|295||p|251442:255:0||
1252340|Blessed Plate Leggings|250591||12359:40,12361:2|270|290|310||p|251443:270:0||
1252341|Blessed Plate Belt|250592||12359:18,12361:1,7071:1,8170:6|270|290|310||p|251444:270:0||
1252342|Blessed Plate Helm|250593||12359:30,12361:2|275|295|315||p|251445:275:0||
1252343|Blessed Plate Chest|250594||12359:36,12361:2|280|300|320||p|251446:280:0||
1252344|Enriched Thorium Breastplate|250595||251290:8,251291:16,7082:4,7078:4,249726:4|300|320|340||p|251447:300:7500|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252345|Enriched Thorium Leggings|250596||251290:10,251291:12,7082:6,249726:3|300|320|340||p|251448:300:7500|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252346|Enriched Thorium Helm|250597||251290:6,251291:10,7078:6,249726:3|300|320|340||p|251449:300:7500|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252347|Champion's Legplates|250598||251290:12,251291:20,7082:10,13512:2|300|320|340||p|251450:300:0||
1252348|Stalwart Helm|250599||251290:12,12359:80,7910:10,12800:4,7971:20|300|320|340||p|251451:300:0||
1252349|Martyr's Legplates|250600||251290:12,251291:20,7078:10,13511:2|300|320|340||p|251452:300:0||
1252350|Breastplate of Salvation|250601||251290:12,12359:80,12361:10,12800:4,12662:20|300|320|340||p|251453:300:0||
1252351|Brass Knuckles|250602||2841:6,2880:4,3470:2,1210:2,2319:1|80|110|140||p|251454:80:0||
1252352|Bronze Dory|250603||2841:8,2880:4,2319:1|95|125|155||p|251455:95:0||
1252353|Iron Fists|250604||3575:6,3466:2,3486:1,2842:2,4234:2|130|155|180||p|251456:130:0||
1252354|Steel Spear|250605||3859:10,3466:2,7069:1,3486:4,4234:1|160|185|210||p|251457:160:0||
1252355|Iron Morningstar|250606||3575:14,3466:2,3486:2,3864:4,4234:2|165|190|215||p|251458:165:6000|Gorhak, Desolace|Gorhak, Desolace
1252356|Mithril Shortsword|250607||3860:8,3466:2,3486:2,1705:4,4234:2|180|200|220||p|251459:180:0||
1252357|Mithril Warhammer|250608||3860:12,3864:2,7966:1,4234:4|190|210|230||p|251460:190:7500|Martha Wellsworth, Riverglades|
1252358|Mithril Claws|250609||3860:8,1529:1,7966:1,4234:2|195|215|235||p|251461:195:0||
1252359|Mithril Claymore|250610||3860:16,3577:6,7966:2,4234:4|195|215|235||p|251462:195:0||
1252360|Mithril Stiletto|250611||3860:16,1210:6,3577:2,7966:1|210|230|250||p|251463:210:0||
1252361|Charged Mithril Battleaxe|250612||3860:20,7082:6,7966:4,4234:4|215|235|255||p|251464:215:0||
1252362|Thorium Greatmace|250613||12359:18,251291:4,7076:4,249726:10,12644:2|250|270|290||p|251465:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252363|Thorium Cestus|250614||12359:12,251291:6,7082:4,249726:10,12644:1|250|270|290||p|251466:250:6250|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1252364|Thorium Poleaxe|250615||12359:20,251291:6,249726:10,12803:4,8170:4|260|280|305||p|251467:260:0||
1252365|Bold Dirk|250616||12359:30,7082:4,249726:10,8170:4|270|290|310||p|251468:270:100000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1252366|Stormcarver|250617||251290:20,249726:10,12644:2|300|320|340||p|251469:300:0|Meilosh, Felwood|Meilosh, Felwood
1252367|Bagh Nakh|250618||251290:10,251291:10,249726:10,7910:4,12361:4|300|320|340||p|251470:300:0|Meilosh, Felwood|Meilosh, Felwood
1252368|Legionite Glaive|250619||251290:15,251291:6,249726:10,248820:4,248822:1|300|320|340||p|251471:300:7500|Stondry Darkhammer, Three Corners, Redridge Mountains|Gor'mak, The Barrens
1263041|Anvil|279988||2841:5,3478:2,2319:2|140|140|140||p|273086:140:0||
1263073|Master Forge|279955||273127:1,12359:5,8170:2|300|300|300||p|273113:300:0||
1277780|Dark Iron Brazier|266145||266139:1,12360:12,11371:8|300|315|315||p|266133:300:0||
1292945|Justice Leggings|273908||274030:5,12360:4,251291:18,18567:1|300|320|330||p|273976:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292946|Justice Gauntlets|273909||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273977:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292947|Justice Spaulders|273910||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273978:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292948|Justice Greaves|273911||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273979:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292949|Justice Legplates|273912||274030:5,12360:4,251291:18,18567:1|300|320|330||p|273980:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292950|Justice Gloves|273913||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273981:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292951|Justice Epaulets|273914||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273982:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292952|Justice Treads|273915||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273983:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292953|Justice Legguards|273916||274030:5,12360:4,251291:18,18567:1|300|320|330||p|273984:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292954|Justice Handguards|273917||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273985:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292955|Justice Pauldrons|273918||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273986:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292956|Justice Sabatons|273919||274030:3,12360:2,251291:12,18567:1|300|320|330||p|273987:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292981|Legplates of Glory|273944||274030:5,12360:4,251291:18,18567:1|300|320|330||p|274012:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292982|Gauntlets of Glory|273945||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274013:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292983|Shoulders of Glory|273946||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274014:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292984|Greaves of Glory|273947||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274015:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292985|Legguards of Glory|273948||274030:5,12360:4,251291:18,18567:1|300|320|330||p|274016:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292986|Handguards of Glory|273949||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274017:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292987|Pauldrons of Glory|273950||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274018:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292988|Sabatons of Glory|273951||274030:3,12360:2,251291:12,18567:1|300|320|330||p|274019:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1297138|Goregasher Grips|275622||12359:7,12655:5,7078:3,18567:1|285|290|295||p|275598:285:0|Vargus, Silithus|Vargus, Silithus
1297139|Goregasher Support|275623||12359:11,12655:5,7078:3,18567:1|290|295|300||p|275599:290:0|Vargus, Silithus|Vargus, Silithus
1297140|Goregasher Stompers|275624||12359:9,12655:5,7078:3,18567:1|295|295|300||p|275600:295:0|Vargus, Silithus|Vargus, Silithus
1297141|Clutchlord's Grips|275625||12359:7,12655:5,7076:3,18567:1|285|290|295||p|275601:285:0|Vargus, Silithus|Vargus, Silithus
1297142|Clutchlord's Support|275626||12359:11,12655:5,7076:3,18567:1|290|295|300||p|275602:290:0|Vargus, Silithus|Vargus, Silithus
1297143|Clutchlord's Stompers|275627||12359:9,12655:5,7076:3,18567:1|295|295|300||p|275603:295:0|Vargus, Silithus|Vargus, Silithus
1301421|Cloudy Skyforged Chainmail|276992||2840:8,2880:1|60|65|70||p|276928:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301422|Cloudy Skyforged Wristguards|276993||2840:5|50|55|60||p|276929:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301423|Cloudy Skyforged Gauntlets|276994||2840:7|55|60|65||p|276930:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301424|Cloudy Skyforged Chain|276995||2840:6|50|55|60||p|276931:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301425|Cloudy Skyforged Legguards|276996||2840:8,2880:1|60|65|70||p|276932:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301426|Cloudy Skyforged Greaves|276997||2840:7|55|60|65||p|276933:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301445|Azure Skyforged Chainmail|277016||2840:8,2880:1|60|65|70||p|276952:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301446|Azure Skyforged Wristguards|277017||2840:5|50|55|60||p|276953:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301447|Azure Skyforged Gauntlets|277018||2840:7|55|60|65||p|276954:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301448|Azure Skyforged Chain|277019||2840:6|50|55|60||p|276955:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301449|Azure Skyforged Legguards|277020||2840:8,2880:1|60|65|70||p|276956:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301450|Azure Skyforged Greaves|277021||2840:7|55|60|65||p|276957:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301526|Cloudy Skyforged Helm|277040||3575:18,3486:5,5498:1|175|185|190||p|276976:175:0||Sutara Plainstalker, Mulgore
1301527|Cloudy Skyforged Pauldrons|277041||3575:14,3486:3,5498:1|175|185|190||p|276977:175:0||Sutara Plainstalker, Mulgore
1301534|Azure Skyforged Helm|277048||3575:18,3486:5,7909:1|175|185|190||p|276984:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1301535|Azure Skyforged Pauldrons|277049||3575:14,3486:3,7909:1|175|185|190||p|276985:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1302598|Rough Copper Chain Boots|277672||2840:9|50|60|70||p|277673:50:0||
1306533|Ironwood Blade|279259||274030:2,251290:1,251291:14|300|310|325||p|279308:300:0||
1306534|Forest Defender's Axe|279260||274030:4,251290:1,251291:20|300|310|325||p|279309:300:0||
1306535|Greenhammer|279261||274030:2,251290:1,251291:16|300|310|325||p|279310:300:0||
1306536|Evergreen Shield|279262||274030:2,251290:1,251291:10|300|310|325||p|279311:300:0||
1306537|Depleted Thorium Sabatons|279263||274030:2,251290:1,251291:12|300|310|325||p|279312:300:0||
1306538|Heavy Thorium Gauntlets|279264||274030:2,251290:1,251291:14|300|310|325||p|279313:300:0||
1306539|Azerothium Legplates|279265||274030:3,251290:1,251291:18|300|310|325||p|279314:300:0||
1317962|Cracked Blacksmith Hammer|285279||2841:18,2842:2,818:1|110|115|120||p|285289:110:5000|Stondry Darkhammer, Redridge Mountains|Gor'mak, The Barrens
1317963|Mithril Blacksmith Hammer|285280||3860:10,3577:2,7910:1|195|200|205||p|285290:195:5000|Stondry Darkhammer, Redridge Mountains|Gor'mak, The Barrens
1317964|Arcanite Blacksmith Hammer|285281||11371:4,12360:1,12361:1|270|275|280||p|285291:270:5000|Stondry Darkhammer, Redridge Mountains|Gor'mak, The Barrens
]==],
["Cooking"] = [==[
2538|Charred Wolf Meat|2679||2672:1|1|45|85||t|||
2539|Spiced Wolf Meat|2680||2672:1,2678:1|10|50|90||t|||
2540|Roasted Boar Meat|2681||769:1|1|45|85||t|||
2541|Coyote Steak|2684||2673:1|50|90|130||t|||
2542|Goretusk Liver Pie|724||723:1,2678:1|50|90|130||p|2697:50:400|Kendor Kabonka, Stormwind City|
2543|Westfall Stew|733||729:1,730:1,731:1|75|115|155||p|728:75:200|Kendor Kabonka, Stormwind City|
2544|Crab Cake|2683||2674:1,2678:1|75|115|155||t|||
2545|Cooked Crab Claw|2682||2675:1,2678:1|85|125|165||p|2698:85:400|Kendor Kabonka, Stormwind City|
2546|Dry Pork Ribs|2687||2677:1,2678:1|80|120|160||t|||
2547|Redridge Goulash|1082||1081:1,1080:1|100|135|175||p|2699:100:800|Kendor Kabonka, Stormwind City|
2548|Succulent Pork Ribs|2685||2677:2,2692:1|110|130|170||p|2700:110:400|Kendor Kabonka, Stormwind City|
2549|Seasoned Wolf Kabob|1017|3|1015:2,2678:1|100|140|180||p|2701:100:1600|Kendor Kabonka, Stormwind City|
2795|Beer Basted Boar Ribs|2888||2886:1,2894:1|25|60|100||p|2889:25:240|Kendor Kabonka, Stormwind City|
3370|Crocolisk Steak|3662||2924:1,2678:1|80|120|160||p|3678:80:400|Kendor Kabonka, Stormwind City|
3371|Blood Sausage|3220|2|3173:1,3172:1,3174:1|60|100|140||p|3679:60:400|Kendor Kabonka, Stormwind City|
3372|Murloc Fin Soup|3663||1468:2,2692:1|90|130|170||p|3680:90:1600|Kendor Kabonka, Stormwind City|
3373|Crocolisk Gumbo|3664||3667:1,2692:1|120|160|200||p|3681:120:1600|Kendor Kabonka, Stormwind City|
3376|Curiously Tasty Omelet|3665||3685:1,2692:1|130|170|210||p|3682:130:1600|Kendor Kabonka, Stormwind City|Nerrist, Stranglethorn Vale
3377|Gooey Spider Cake|3666||2251:2,2692:1|110|150|190||p|3683:110:1600|Kendor Kabonka, Stormwind City|
3397|Big Bear Steak|3726||3730:1,2692:1|110|150|190||p|3734:110:1600|Ulthaan, Ashenvale|Super-Seller 680, Desolace
3398|Hot Lion Chops|3727||3731:1,2692:1|125|175|215||p|3735:125:1800|Vendor-Tron 1000, Desolace|Zargh, The Barrens
3399|Tasty Lion Steak|3728||3731:2,3713:1|150|190|230||p|3736:150:0||
3400|Soothing Turtle Bisque|3729||3712:1,3713:1|175|215|255||p|3737:175:0||
4094|Barbecued Buzzard Wing|4457||3404:1,2692:1|175|215|255||p|4609:175:1000|Narj Deepslice, Arathi Highlands|Super-Seller 680, Desolace
6412|Kaldorei Spider Kabob|5472||5465:1|10|50|90||p|5482:10:0||
6413|Scorpid Surprise|5473||5466:1|20|60|100||p|5483:20:140||Grimtak, Durotar
6414|Roasted Kodo Meat|5474|2|5467:1,2678:1|35|75|115||p|5484:35:240||Wunna Darkmane, Mulgore
6415|Fillet of Frenzy|5476|2|5468:1,2678:1|50|90|130||p|5485:50:400|Laird, Darkshore|
6416|Strider Stew|5477|2|5469:1,4536:1|50|90|130||p|5486:50:440||Tari'qa, The Barrens
6417|Dig Rat Stew|5478|2|5051:1|90|130|170||p|5487:90:800|Prospector Khazgorm, The Barrens|
6418|Crispy Lizard Tail|5479|2|5470:1,2692:1|100|140|180||p|5488:100:400||Tari'qa, The Barrens
6419|Lean Venison|5480|2|5471:1,2678:4|110|150|190||p|5489:110:1200|Ulthaan, Ashenvale|Vendor-Tron 1000, Desolace
6499|Boiled Clams|5525||5503:1,159:1|50|90|130||t|||
6500|Goblin Deviled Clams|5527||5504:1,2692:1|125|165|205||t|||
6501|Clam Chowder|5526||5503:1,1179:1,2678:1|90|130|170||p|5528:90:800|Kriggon Talsone, Westfall|
7213|Giant Clam Scorcho|6038||4655:1,2692:1|175|215|255||p|6039:175:5000|Kelsey Yance, Stranglethorn Vale|Kelsey Yance, Stranglethorn Vale
7751|Brilliant Smallfish|6290||6291:1|1|45|85||p|6325:1:40|Gretta Ganter, Dun Morogh|Harn Longcast, Mulgore
7752|Slitherskin Mackerel|787||6303:1|1|45|85||p|6326:1:40|Tansy Puddlefizz, Ironforge|Martine Tramblay, Tirisfal Glades
7753|Longjaw Mud Snapper|4592||6289:1|50|90|130||p|6328:50:400|Khara Deepwater, Loch Modan|Killian Sanatha, Silverpine Forest
7754|Loch Frenzy Delight|6316||6317:1,2678:1|50|90|130||p|6329:50:400|Khara Deepwater, Loch Modan|
7755|Bristle Whisker Catfish|4593||6308:1|100|140|180||p|6330:100:1200|Kilxx, The Barrens|Kilxx, The Barrens
7827|Rainbow Fin Albacore|5095||6361:1|50|90|130||p|6368:50:400|Kriggon Talsone, Westfall|Killian Sanatha, Silverpine Forest
7828|Rockscale Cod|4594||6362:1|175|190|230||p|6369:175:2200|Heldan Galesong, Darkshore|Kelsey Yance, Stranglethorn Vale
8238|Savory Deviate Delight|6657||6522:1,2678:1|85|125|165||p|6661:85:0||
8604|Herb Baked Egg|6888||6889:1,2678:1|1|45|85||t|||
8607|Smoked Bear Meat|6890||3173:1|40|80|120||p|6892:40:250|Drac Roughcut, Loch Modan|Andrew Hilbert, Silverpine Forest
9513|Thistle Tea|7676||2452:1,159:1|60|100|140||p|18160:60:200,7678:60:200|Smudge Thunderwood, Alterac Mountains|Smudge Thunderwood, Alterac Mountains
13028|Goldthorn Tea|10841|4|3821:1,159:1|175|215|255||t|||
15853|Lean Wolf Steak|12209||1015:1,2678:1|125|165|205||p|12227:125:1600|Super-Seller 680, Desolace|Super-Seller 680, Desolace
15855|Roast Raptor|12210||12184:1,2692:1|175|215|255||p|12228:175:5000|Corporal Bluth, Stranglethorn Vale|Nerrist, Stranglethorn Vale
15856|Hot Wolf Ribs|13851||12203:1,2692:1|175|215|255||p|12229:175:5000|Vivianna, Feralas|Sheendra Tallgrass, Feralas
15861|Jungle Stew|12212|2|12202:1,159:1,4536:2|175|215|255||p|12231:175:3000|Corporal Bluth, Stranglethorn Vale|Nerrist, Stranglethorn Vale
15863|Carrion Surprise|12213||12037:1,2692:1|175|215|255||p|12232:175:5000|Vendor-Tron 1000, Desolace|Vendor-Tron 1000, Desolace
15865|Mystery Stew|12214||12037:1,2596:1|175|215|255||p|12233:175:3000|Helenia Olden, Dustwallow Marsh|Super-Seller 680, Desolace
15906|Dragonbreath Chili|12217||12037:1,4402:1,2692:1|200|240|280||p|12239:200:0||
15910|Heavy Kodo Stew|12215|2|12204:2,3713:1,159:1|200|240|280||p|12240:200:7000|Vendor-Tron 1000, Desolace|Vendor-Tron 1000, Desolace
15915|Spiced Chili Crab|12216||12206:1,2692:2|225|265|305||p|16111:225:12000|Kriggon Talsone, Westfall|Uthok, Stranglethorn Vale
15933|Monster Omelet|12218||12207:1,3713:2|225|265|305||p|16110:225:12000|Malygen, Felwood|Bale, Felwood
15935|Crispy Bat Wing|12224||12223:1,2678:1|1|45|85||p|12226:1:25||Abigail Shiel, Tirisfal Glades
18238|Spotted Yellowtail|6887||4603:1|225|265|305||p|13939:225:16000|Gikkix, Tanaris|Gikkix, Tanaris
18239|Cooked Glossy Mightfish|13927||13754:1,3713:1|225|265|305||p|13940:225:16000|Kelsey Yance, Stranglethorn Vale|Kelsey Yance, Stranglethorn Vale
18240|Grilled Squid|13928||13755:1,3713:1|240|280|320||p|13942:240:16000|Gikkix, Tanaris|Gikkix, Tanaris
18241|Filet of Redgill|13930||13758:1|225|265|305||p|13941:225:16000|Kelsey Yance, Stranglethorn Vale|Kelsey Yance, Stranglethorn Vale
18242|Hot Smoked Bass|13929||13756:1,2692:2|240|280|320||p|13943:240:16000|Kelsey Yance, Stranglethorn Vale|Kelsey Yance, Stranglethorn Vale
18243|Nightfin Soup|13931||13759:1,159:1|250|290|330||p|13945:250:20000|Gikkix, Tanaris|Gikkix, Tanaris
18244|Poached Sunscale Salmon|13932||13760:1|250|290|330||p|13946:250:20000|Gikkix, Tanaris|Gikkix, Tanaris
18245|Lobster Stew|13933||13888:1,159:1|275|315|355||p|13947:275:20000|Vivianna, Feralas|Sheendra Tallgrass, Feralas
18246|Mightfish Steak|13934||13893:1,2692:1,3713:1|275|315|355||p|13948:275:20000|Vivianna, Feralas|Sheendra Tallgrass, Feralas
18247|Baked Salmon|13935||13889:1,3713:1|275|315|355||p|13949:275:20000|Vivianna, Feralas|Sheendra Tallgrass, Feralas
20626|Undermine Clam Chowder|16766|2|7974:2,2692:1,1179:1|225|265|305||p|16767:225:3000|Jabbey, Tanaris|Jabbey, Tanaris
20916|Mithril Headed Trout|8364||8365:1|175|215|255||p|17062:175:2200|Heldan Galesong, Darkshore|Kelsey Yance, Stranglethorn Vale
21143|Gingerbread Cookie|17197||6889:1,17194:1|1|45|85||p|17200:1:25|Khole Jinglepocket, Stormwind City|Seersa Copperpinch, Thunder Bluff
21144|Egg Nog|17198||6889:1,1179:1,17196:1,17194:1|35|75|115||p|17201:35:240|Khole Jinglepocket, Stormwind City|Seersa Copperpinch, Thunder Bluff
21175|Spider Sausage|17222||12205:2|200|240|280||t|||
22480|Tender Wolf Steak|18045||12208:1,3713:1|225|265|305||p|18046:225:12000|Truk Wildbeard, The Hinterlands|Dirge Quikcleave, Tanaris
22761|Runn Tum Tuber Surprise|18254||18255:1,3713:1|275|315|355||p|18267:275:0||
24418|Heavy Crocolisk Stew|20074||3667:2,3713:1|150|160|200||p|20075:150:2000||Ogg'marr, Dustwallow Marsh
24801|Smoked Desert Dumplings|20452||20424:1,3713:1|285|325|365||-|||
25659|Dirge's Kickin' Chimaerok Chops|21023|5|2692:1,9061:1,8150:1,21024:1|300|325|365||p|21025:300:0||
25704|Smoked Sagefish|21072||21071:1,2678:1|80|120|160||p|21099:80:500|Gloria Femmel, Redridge Mountains|Derak Nightfall, Hillsbrad Foothills
25954|Sagefish Delight|21217||21153:1,2692:1|175|215|255||p|21219:175:5000|Gloria Femmel, Redridge Mountains|Derak Nightfall, Hillsbrad Foothills
470359|Darkclaw Bisque|232436||13888:1,227813:1|300|325|365||p|232437:300:0||
470370|Smoked Redgill|232438||13758:1|300|325|365||p|232443:300:0||
1225758|Prowler Steak|238637|2|12202:2,239016:1|250|260|280||p|238645:250:0||
1225759|Filet o' Flank|238638|2|12203:2,239016:1|250|260|280||p|238646:250:0||
1225760|Sunrise Omelette|238639|2|12207:2,239016:1|250|260|280||p|238647:250:0||
1225762|Specklefin Feast|238641||4603:12,12184:4,6362:3,239017:1|280|290|310||p|238649:280:0||
1225763|Grand Lobster Banquet|238642||13888:12,3712:4,3404:3,239017:1|280|290|310||p|238650:280:0||
1229737|Basic Campfire|279981||4470:1|1|1|5||t|||
1247741|Spinefin Halibut|8957||8959:1|0|210|220||-|||
1249957|Peace Tea|249865||159:1,2447:2|25|30|45||p|249879:25:0||
1249958|Royal Tea|249866||1179:1,785:2|100|105|125||p|249880:100:0||
1249959|Root Tea|249867||1205:1,3357:2|125|155|185||p|249881:125:0||
1249960|Triage Tea|249868||1708:1,3818:2|180|195|235||p|249882:180:0||
1249961|Sunny Tea|249869||1645:1,8838:2|200|220|250||p|249883:200:0||
1249962|Sage's Tea|249870||8766:1,13465:2|250|260|290||p|249884:250:0||
1249963|Venomous Smoothie|249871||159:1,2678:1,1475:1|25|30|45||p|249885:25:625|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1249964|Slimy Smoothie|249872||1179:1,2678:2,3174:1|100|105|120||p|249886:100:2500|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1249965|Mrrggl Smrrthle|249873||1205:1,2692:2,1468:1|125|135|145||p|249887:125:3125|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1249966|Calcified Smoothie|249874||1708:1,2692:3,5637:1|180|185|195||p|249888:180:4500|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1249967|Spicy Smoothie|249875||1645:1,3713:3,4402:1|200|215|225||p|249889:200:5000|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1249968|Wicked Smoothie|249876||8766:1,3713:4,8146:1|250|255|270||p|249890:250:6250|Kalsey Sanden, Three Corners, Redridge Mountains|Aza'bek, The Barrens
1250142|Savory Stag Sliders|250065||5471:2,2692:3|225|230|245||p|250173:225:20000|Qia, Winterspring|Qia, Winterspring
1250143|Soaring Pamplona|250066||3404:3,3713:3|275|280|310||p|250174:275:0||
1250144|Bat Hachee|250067||12223:3,3713:2|275|280|310||p|250175:275:0||
1250145|Savory Turtle Stew|250068||3712:3,3713:3|275|280|310||p|250176:275:0||
1250146|Flank au Poivre|250069||12203:3,3713:3|275|285|315||p|250177:275:0||
1250147|Bear Bruscitti|250070||3730:3,3713:3|275|280|310||p|250178:275:0||
1250148|Steaming Stag Steak|250071||5471:3,3713:4|275|280|310||p|250179:275:0||
1250149|Swiftstrike Steak|250072||12202:3,3713:2|275|280|310||p|250180:275:0||
1250150|Raging Raptor Ribs|250073||12184:2,2692:3|180|280|310||p|250181:180:0||
1250151|Bear Brisket|250074||3730:2,2692:3|175|200|220||p|250182:175:0||
1250152|Prehistoric Pulled Raptor|250075||12184:3,3713:4|275|280|310||p|250183:275:0||
1250153|Raptor Rouladen|250076||12184:2,2692:4|225|230|245||p|250184:225:0||
1250154|Twice-Spiced Raptor Slice|250077||12184:1,2678:2|75|115|150||p|250185:75:0||
1250155|Giant Scrambled Eggs|250078||12207:2,2692:4|175|195|220||p|250186:175:0||
1250156|Tasty Raptor Bites|250079||3685:1,2678:4|25|35|75||p|250187:25:0||
1250157|Breakfast Omelette|250080||6889:1,2678:4|75|80|95||p|250188:75:0||
1250158|Clam Linguine|250081||7974:3,3713:4|275|280|310||p|250189:275:0||
1252566|Savory Whimsyfin Delight|251525||251524:1,2678:1|85|125|165||p|251526:85:0||
1262978|Cookie's Feast|279957||12037:2,12204:1,3713:1|140|145|145||p|273102:140:0||
1263067|Iron Oven|279982||10284:10,159:5,3713:4|300|300|300||p|273115:300:0||
1270633|Skywall Souffle|263509||6889:1,2678:1|25|30|45||p|263511:25:0||
1270635|Pincer Bites|263512||2675:1,2678:1|35|40|55||p|263513:35:0||
1283400|Journeyman Campfire|279961||11291:1|90|95|95||p|273087:90:0||
1291341|Expert Campfire|279974||272941:1|200|205|205||p|273101:200:0||
1294014|Sweetpaw Jam|267341||249796:3,3713:1|275|280|285||p|274415:275:5000|Dala Fairmaw, Mount Hyjal|Dala Fairmaw, Mount Hyjal
1295805|Briny Seafood Stew|274971||730:2,12206:1,2692:1|200|220|240||p|274972:200:0||
1295834|Plain Ol' Paletusk|274976||769:2,2678:1|185|200|230||p|274977:185:2000|Martha Wellsworth, Riverglades|
1319313|Plated Armorfish|286152||13890:1,3713:1|225|245|255||p|286153:225:0||
]==],
["Enchanting"] = [==[
7418|Enchant Bracer - Inferior Stamina|||247786:1|1|20|25||t|||
7420|Enchant Chest - Inferior Stamina|||10940:1|15|70|110||t|||
7421|Runed Copper Rod|6218||6217:1,247786:1|1|5|10||t|||
7426|Enchant Chest - Minor Absorption|||10938:1|40|90|130||t|||
7428|Enchant Bracer - Minor Deflect|||10938:1|1|80|120||t|||
7443|Enchant Chest - Minor Intellect|||10938:1|20|80|120||p|6342:20:0||
7454|Enchant Cloak - Minor Resistance|||10940:1,10938:1|45|95|135||t|||
7457|Enchant Bracer - Minor Stamina|||10940:2|50|100|140||t|||
7745|Enchant 2H Weapon - Minor Impact|||10940:1,10978:1|100|130|170||t|||
7748|Enchant Chest - Lesser Stamina|||10940:1,10938:1|60|105|145||t|||
7766|Enchant Bracer - Minor Spirit|||10938:1|60|105|145||p|6344:60:0||
7771|Enchant Cloak - Minor Protection|||10940:2|90|110|150||p|6345:90:0||
7776|Enchant Chest - Lesser Intellect|||10938:2|80|115|155||p|6346:80:0||
7779|Enchant Bracer - Minor Agility|||10940:1,10938:2|80|115|155||t|||
7782|Enchant Bracer - Minor Strength|||10940:3|80|115|155||p|6347:80:0||
7786|Enchant Weapon - Minor Beastslayer|||10940:2,10939:1|90|120|160||p|6348:90:0||
7788|Enchant Weapon - Minor Striking|||10940:1,10938:1,10978:1|90|120|160||t|||
7793|Enchant 2H Weapon - Lesser Intellect|||10938:4|100|130|170||p|6349:100:500|Tilli Thistlefuzz, Ironforge|Nata Dawnstrider, Thunder Bluff
7795|Runed Silver Rod|6339||6338:1,10940:3,10938:4,1210:1|100|130|170||t|||
7857|Enchant Chest - Stamina|||10940:2,10998:1|120|145|185||t|||
7859|Enchant Bracer - Lesser Spirit|||10998:1|120|145|185||p|6375:120:0||
7861|Enchant Cloak - Lesser Fire Resistance|||6371:1,10998:1|125|150|190||t|||
7863|Enchant Boots - Minor Stamina|||10940:4|125|150|190||p|6376:125:0||
7867|Enchant Boots - Minor Agility|||10940:3,10998:1|125|150|190||p|6377:125:1000|Zixil, Hillsbrad Foothills|Nata Dawnstrider, Thunder Bluff
13378|Enchant Shield - Minor Stamina|||10998:1,10940:1|105|130|170||t|||
13380|Enchant 2H Weapon - Lesser Spirit|||10998:1,10940:3|110|135|175||p|11038:110:0||
13419|Enchant Cloak - Minor Agility|||10998:1|110|135|175||p|11039:110:800|Dalria, Ashenvale|Kulwia, Stonetalon Mountains
13421|Enchant Cloak - Lesser Protection|||10940:3,10978:1|115|140|180||t|||
13464|Enchant Shield - Lesser Protection|||10940:1,10978:1|115|140|180||p|11081:115:0||
13485|Enchant Shield - Lesser Spirit|||10998:1,10940:2|130|155|195||t|||
13501|Enchant Bracer - Lesser Stamina|||11083:1|130|155|195||t|||
13503|Enchant Weapon - Lesser Striking|||11083:1,11084:1|140|165|205||t|||
13522|Enchant Cloak - Lesser Shadow Resistance|||10998:1,6048:1|135|160|200||p|11098:135:0||
13529|Enchant 2H Weapon - Lesser Impact|||11083:1,11084:1|145|170|210||t|||
13536|Enchant Bracer - Lesser Strength|||11083:1|140|165|205||p|11101:140:2500|Dalria, Ashenvale|Kulwia, Stonetalon Mountains
13538|Enchant Chest - Lesser Absorption|||10940:1,10998:1,11084:1|140|165|205||t|||
13607|Enchant Chest - Intellect|||11082:1|145|170|210||t|||
13612|Enchant Gloves - Mining|||11083:1,2772:1|145|170|210||p|11150:145:0||
13617|Enchant Gloves - Herbalism|||11083:1,3356:1|145|170|210||p|11151:145:0||
13620|Enchant Gloves - Fishing|||11083:1,6370:1|145|170|210||p|11152:145:0||
13622|Enchant Bracer - Lesser Intellect|||11082:1|150|175|215||t|||
13626|Enchant Chest - Minor Stats|||10998:1,11083:1,11084:1|150|175|215||t|||
13628|Runed Golden Rod|11130||11128:1,5500:1,11082:1,11083:1|150|175|215||t|||
13631|Enchant Shield - Lesser Stamina|||11134:1|155|175|215||t|||
13635|Enchant Cloak - Defense|||11138:1,11083:1|155|175|215||t|||
13637|Enchant Boots - Lesser Agility|||11083:1|160|180|220||t|||
13640|Enchant Chest - Greater Stamina|||11083:2|160|180|220||t|||
13642|Enchant Bracer - Spirit|||11134:1|165|185|225||t|||
13644|Enchant Boots - Lesser Stamina|||11083:2|170|190|230||t|||
13646|Enchant Bracer - Lesser Deflection|||11134:1,11083:1|170|190|230||p|11163:170:3000|Micha Yance, Hillsbrad Foothills|Keena, Arathi Highlands
13648|Enchant Bracer - Stamina|||11083:3|170|190|230||t|||
13653|Enchant Weapon - Lesser Beastslayer|||5637:1,11138:1|175|195|235||p|11164:175:0||
13655|Enchant Weapon - Lesser Elemental Slayer|||7067:1,11138:1|175|195|235||p|11165:175:0||
13657|Enchant Cloak - Fire Resistance|||11134:1,7068:1|175|195|235||t|||
13659|Enchant Shield - Spirit|||11134:1,11137:1|180|200|240||t|||
13661|Enchant Bracer - Strength|||11137:1|180|200|240||t|||
13663|Enchant Chest - Greater Intellect|||11134:1|185|205|245||t|||
13687|Enchant Boots - Lesser Spirit|||11134:2|190|210|250||p|11167:190:0||
13689|Enchant Shield - Lesser Block|||11135:1,11137:1,11139:1|195|215|255||p|11168:195:0||
13693|Enchant Weapon - Striking|||11135:1,11139:1|195|215|255||t|||
13695|Enchant 2H Weapon - Impact|||11137:2,11139:1|200|220|260||t|||
13698|Enchant Gloves - Skinning|||11137:1,7392:1|200|220|260||p|11166:200:0||
13700|Enchant Chest - Lesser Stats|||11135:1,11137:1,11139:1|200|220|260||t|||
13702|Runed Truesilver Rod|11145||11144:1,7971:1,11135:1,11137:1|200|220|260||t|||
13746|Enchant Cloak - Greater Defense|||11137:1|205|225|265||t|||
13794|Enchant Cloak - Resistance|||11174:1|205|225|265||t|||
13815|Enchant Gloves - Agility|||11137:1|210|230|270||t|||
13817|Enchant Shield - Stamina|||11137:2|210|230|270||p|11202:210:0||
13822|Enchant Bracer - Intellect|||11174:1|210|230|270||t|||
13836|Enchant Boots - Stamina|||11137:2|215|235|275||t|||
13841|Enchant Gloves - Advanced Mining|||11137:2,6037:1|215|235|275||p|11203:215:0||
13846|Enchant Bracer - Greater Spirit|||11174:1,11137:1|220|240|280||p|11204:220:0||
13858|Enchant Chest - Superior Stamina|||11137:3|220|240|280||t|||
13868|Enchant Gloves - Advanced Herbalism|||11137:2,8838:1|225|245|285||p|11205:225:0||
13882|Enchant Cloak - Lesser Agility|||11174:1|225|245|285||p|11206:225:0||
13887|Enchant Gloves - Strength|||11174:1,11137:2|225|245|285||t|||
13890|Enchant Boots - Minor Speed|||11177:1,7909:1,11174:1|225|245|285||t|||
13898|Enchant Weapon - Fiery Weapon|||11177:2,7078:1|265|285|325||p|11207:265:0||
13905|Enchant Shield - Greater Spirit|||11174:2,11176:1|230|250|290||t|||
13915|Enchant Weapon - Demonslaying|||11177:1,11176:1,9224:1|230|250|290||p|11208:230:0||
13917|Enchant Chest - Superior Intellect|||11175:1|230|250|290||t|||
13931|Enchant Bracer - Deflection|||11174:2,11176:1|235|255|295||p|11223:235:5800|Mythrin'dir, Darnassus|Banalash, Swamp of Sorrows
13933|Enchant Shield - Frost Resistance|||11178:1,3829:1|235|255|295||p|11224:235:0||
13935|Enchant Boots - Agility|||11175:1|235|255|295||t|||
13937|Enchant 2H Weapon - Greater Impact|||11178:1,11176:1|240|260|300||t|||
13939|Enchant Bracer - Greater Strength|||11176:1,11174:2|240|260|300||t|||
13941|Enchant Chest - Stats|||11178:1,11176:1,11175:1|245|265|305||t|||
13943|Enchant Weapon - Greater Striking|||11178:1,11175:1|245|265|305||t|||
13945|Enchant Bracer - Greater Stamina|||11176:3|245|265|305||p|11225:245:0||
13947|Enchant Gloves - Riding Skill|||11178:1,11176:2|250|270|310||p|11226:250:0||
13948|Enchant Gloves - Minor Haste|||11178:1,8153:1|250|270|310||t|||
14293|Lesser Magic Wand|11287||4470:1,10938:1|10|75|115||t|||
14807|Greater Magic Wand|11288||4470:1,10938:2|70|110|150||t|||
14809|Lesser Mystic Wand|11289||11291:1,11134:1|155|175|215||t|||
14810|Greater Mystic Wand|217287||11291:1,11134:1,11137:1|175|195|235||t|||
15596|Smoking Heart of the Mountain|11811||11382:1,7078:1,14343:3|265|285|325||p|11813:265:0||
17180|Enchanted Thorium|12655||12359:1,11176:3|250|250|260||t|||
17181|Enchanted Leather|12810||8170:1,16202:1|250|250|260||t|||
20008|Enchant Bracer - Greater Intellect|||16202:2|255|275|315||p|16214:255:0||
20009|Enchant Bracer - Superior Spirit|||16202:2,11176:7|270|290|330||p|16218:270:0||
20010|Enchant Bracer - Superior Strength|||16204:6,16203:6|295|315|355||p|16246:295:0||
20011|Enchant Bracer - Superior Stamina|||16204:15|300|320|360||p|16251:300:0||
20012|Enchant Gloves - Greater Agility|||16202:2,16204:2|270|290|330||p|16219:270:0||
20013|Enchant Gloves - Greater Strength|||16203:4,16204:4|295|315|355||p|16244:295:0||
20014|Enchant Cloak - Greater Resistance|||16202:1,7077:1,7075:1,7079:1,7081:1,7972:1|265|285|325||p|16216:265:0||
20015|Enchant Cloak - Superior Defense|||16204:8|285|305|345||p|16224:285:20000|Lorelae Wintersong, Moonglade|Lorelae Wintersong, Moonglade
20016|Enchant Shield - Superior Spirit|||16203:2,16204:4|280|300|340||p|16222:280:0||
20017|Enchant Shield - Greater Stamina|||11176:6|265|285|325||p|16217:265:12000|Mythrin'dir, Darnassus|Daniel Bartlett, Undercity
20020|Enchant Boots - Greater Stamina|||11176:6|260|280|320||p|16215:260:0||
20023|Enchant Boots - Greater Agility|||16203:8|295|315|355||p|16245:295:0||
20024|Enchant Boots - Spirit|||16203:2,16202:1|275|295|335||p|16220:275:0||
20025|Enchant Chest - Greater Stats|||14344:4,16204:15,16203:10|300|320|360||p|16253:300:0||
20026|Enchant Chest - Major Stamina|||16204:6,14343:1|275|295|335||p|16221:275:0||
20028|Enchant Chest - Major Intellect|||16203:3,14343:1|290|310|350||p|16242:290:0||
20029|Enchant Weapon - Icy Chill|||14343:4,7080:1,7082:1,13467:1|285|305|345||p|16223:285:0||
20030|Enchant 2H Weapon - Superior Impact|||14344:4,16204:10|295|315|355||p|16247:295:0||
20031|Enchant Weapon - Superior Striking|||14344:2,16203:10|300|320|360||p|16250:300:0||
20032|Enchant Weapon - Lifestealing|||14344:6,12808:6,12803:6|300|320|360||p|16254:300:0||
20033|Enchant Weapon - Unholy Weapon|||14344:4,12808:4|295|315|355||p|16248:295:0||
20034|Enchant Weapon - Crusader|||14344:4,12811:2|300|320|360||p|16252:300:0||
20035|Enchant 2H Weapon - Major Spirit|||16203:12,14344:2|300|320|360||p|16255:300:0||
20036|Enchant 2H Weapon - Major Intellect|||16203:12,14344:2|300|320|360||p|16249:300:0||
20051|Runed Arcanite Rod|16207||16206:1,13926:1,16204:10,16203:4,14343:4,14344:2|290|310|350||p|16243:290:22000|Lorelae Wintersong, Moonglade|Lorelae Wintersong, Moonglade
21931|Enchant Weapon - Winter's Might|||11135:1,11137:1,11139:1,3819:1|190|210|250||p|17725:190:0||
22749|Enchant Weapon - Spell Power|||14344:4,16203:12,7078:4,7080:4,7082:4,13926:2|300|320|360||p|18259:300:0||
22750|Enchant Weapon - Healing Power|||14344:4,16203:8,12803:6,7080:6,12811:1|300|320|360||p|18260:300:0||
23799|Enchant Weapon - Strength|||14344:6,16203:6,16204:4,7076:2|290|310|350||p|19444:290:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
23800|Enchant Weapon - Agility|||14344:6,16203:6,16204:4,7082:2|290|310|350||p|19445:290:0||Meilosh, Felwood
23801|Enchant Bracer - Mana Regeneration|||16204:16,16203:4,7080:2|290|310|350||p|19446:290:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23802|Enchant Bracer - Healing Power|||14344:2,16204:20,16203:4,12803:6|300|320|360||p|19447:300:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23803|Enchant Weapon - Mighty Spirit|||14344:10,16203:8,16204:15|300|320|360||p|19448:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
23804|Enchant Weapon - Mighty Intellect|||14344:15,16203:12,16204:20|300|320|360||p|19449:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
25072|Enchant Gloves - Threat|||20725:4,14344:6,18512:8|300|320|360||p|20726:300:0||
25073|Enchant Gloves - Shadow Power|||20725:3,14344:10,12808:6|300|320|360||p|20727:300:0||
25074|Enchant Gloves - Frost Power|||20725:3,14344:10,7080:4|300|320|360||p|20728:300:0||
25078|Enchant Gloves - Fire Power|||20725:2,14344:10,7078:4|300|320|360||p|20729:300:0||
25079|Enchant Gloves - Healing Power|||20725:3,14344:8,12811:1|300|320|360||p|20730:300:0||
25080|Enchant Gloves - Superior Agility|||20725:3,14344:8,7082:4|300|320|360||p|20731:300:0||
25081|Enchant Cloak - Greater Fire Resistance|||20725:3,14344:8,7078:4|300|320|360||p|20732:300:0,229008:300:0|Kania, Silithus|Kania, Silithus
25082|Enchant Cloak - Greater Nature Resistance|||20725:2,14344:8,12803:4|300|320|360||p|20733:300:0,229009:300:0|Kania, Silithus|Kania, Silithus
25083|Enchant Cloak - Stealth|||20725:3,14344:8,13468:2|300|320|360||p|20734:300:0||
25084|Enchant Cloak - Subtlety|||20725:4,14344:6,11754:2|300|320|360||p|20735:300:0||
25086|Enchant Cloak - Dodge|||20725:3,14344:8,12809:8|300|320|360||p|20736:300:0||
25124|Minor Wizard Oil|20744||10940:1,17034:1,3371:1|5|30|65||p|20758:5:500|Kania, Silithus|Kania, Silithus
25125|Minor Mana Oil|20745||11083:1,17034:2,3372:1|150|160|180||p|20752:150:3000|Kania, Silithus|Kania, Silithus
25126|Lesser Wizard Oil|20746||11137:1,17035:2,3372:1|200|210|230||p|20753:200:4000|Kania, Silithus|Kania, Silithus
25127|Lesser Mana Oil|20747||11176:1,8831:1,8925:1|250|260|280||p|20754:250:10000|Kania, Silithus|Kania, Silithus
25128|Wizard Oil|20750||16204:3,4625:2,8925:1|275|285|305||p|20755:275:20000|Kania, Silithus|Kania, Silithus
25129|Brilliant Wizard Oil|20749||14344:2,4625:3,18256:1|300|310|330||p|20756:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
25130|Brilliant Mana Oil|20748||14344:2,8831:3,18256:1|300|310|330||p|20757:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
27837|Enchant 2H Weapon - Agility|||14344:10,16203:6,16204:14,7082:4|290|310|350||p|22392:290:0||Meilosh, Felwood
435481|Enchant Weapon - Dismantle|||11174:4,5637:2,11177:2|225|200|235||p|215129:225:0||
435903|Enchant Chest - Retricutioner|||11177:1,11176:2|225|200|240||p|215138:225:0||
439134|Greater Mystic Wand|217287||11291:1,11135:1,11137:1|0|195|235||-|||
439156|Sigil of Innovation|217308||11137:5|225|225|230||p|215141:225:0||
448624|Scroll of Spatial Mending|220792||4470:1,10940:4|120|120|160||p|223163:120:0||
463866|Sigil of Flowing Waters|228978||16204:1|290|305|320||p|228979:290:0||
463869|Conductive Shield Coating|228980||16204:2,4625:1,8925:1|275|285|305||p|228981:275:0||
463871|Enchant Shield - Law of Nature|||14344:4,16203:12,7078:4,7080:4,7076:1,12811:1|300|320|360||p|228982:300:0||
471400|Magnificent Trollshine|232611||8151:3,8152:3,14344:2,18256:1|300|310|330||p|232610:300:0||
1213616|Enchant Chest - Living Stats|||20725:2,16204:8,16203:5,13458:10,234011:2,234010:2|0|320|360||-|||
1213622|Enchant Gloves - Holy Power|||20725:2,14344:5,13180:2,12735:1|300|320|360||p|249536:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1213626|Enchant Gloves - Arcane Power|||20725:2,14344:5,12753:1|300|320|360||p|249534:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1217189|Enchant Bracer - Spell Power|||14344:2,16204:20,16203:4,7080:2,7078:2,7082:2|0|320|360||-|||
1217203|Enchant Bracer - Agility|||20725:2,16204:10,16203:2,7082:2|0|320|360||-|||
1219577|Enchant Off-Hand - Superior Intellect|||20725:2,16204:18,7082:2|300|320|360||p|274391:300:0||
1219578|Enchant Off-Hand - Excellent Spirit|||20725:2,16204:18,7080:2|300|320|360||p|274392:300:0||
1219579|Enchant Off-Hand - Wisdom|||14344:6,16204:18,7082:1,7080:1|300|320|360||p|274393:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1219580|Enchant 2H Weapon - Spellblasting|||20725:3,16204:24,12938:1,8831:6|300|320|360||p|274394:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1219581|Enchant Shield - Excellent Stamina|||14344:6,16204:18,7076:2|300|320|360||p|274395:300:0||
1219587|Enchant Cloak - Agility|||16203:3,16204:9,7078:1|300|320|360||p|274399:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1220623|Enchant Shield - Critical Strike|||14344:5,16204:15,12938:1|300|320|360||p|274400:300:0||
1220624|Enchant Bracer - Greater Spellpower|||16203:3,16204:9,12808:12,8831:2|300|320|360||p|274401:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1230643|Enchanted Lute|279976||4470:1,10940:1|20|20|20||-|||
1231128|Enchant Weapon - Grand Crusader|||14344:5,12811:2,20725:2,12938:1|280|305|310||p|241191:280:0||
1231139|Enchant 2H Weapon - Grand Arcanist|||14344:10,12811:4,20725:4,12938:1|280|305|310||p|241195:280:0||
1231164|Enchant Weapon - Grand Sorcerer|||14344:6,12811:3,20725:2,12938:1|280|305|310||p|241201:280:0||
1232172|Enchant 2H Weapon - Grand Inquisitor|||14344:10,12811:6,20725:4,12938:1|280|305|310||p|242361:280:0||
1245320|Dust to Motes|247786|3|10940:1|1|10|15||t|||
1245321|Novice's Practice Wand|247789||4470:1,247786:1|1|10|15||t|||
1248458|Enchant Bracer - Minor Intellect|||10938:1|70|110|150||p|249474:70:0||
1248459|Enchant Bracer - Minor Healing Power|||10938:2|90|120|160||p|249475:90:0||
1248460|Enchant Bracer - Lesser Agility|||11134:1|140|165|205||p|249486:140:10000|Gorhak, Desolace|Gorhak, Desolace
1248461|Twisted Nether Wand|249144||11174:1,11176:1,11291:1|185|205|245||p|249487:185:0||
1248497|Enchant Bracer - Agility|||11137:1|190|225|265||p|249488:190:0||
1248498|Enchant Bracer - Lesser Healing Power|||11134:2|205|225|265||p|249489:205:10000|Gorhak, Desolace|Gorhak, Desolace
1248500|Enchant Bracer - Greater Agility|||11176:3,11174:1|240|260|300||p|249514:240:0||
1248505|Lesser Eternal Wand|249232||16202:1,11176:1,11291:1|245|265|305||p|249515:245:0||
1248509|Dreambough Wand|249234||11174:2,11137:1,11291:1|215|235|275||p|249512:215:0||
1248510|Enchant 2H Weapon - Lesser Agility|||11137:2,11139:1,11174:1|210|230|270||p|249511:210:0||
1248511|Enchant 2H Weapon - Lesser Strength|||11137:1,11139:1,11174:2|220|240|280||p|249513:220:0||
1248515|Greater Eternal Wand|249237||16203:2,16204:1,11291:1|275|285|305||p|249522:275:0||
1248528|Enchant Gloves - Advanced Skinning|||11176:2,15407:1|250|270|310||p|249516:250:0||
1248599|Enchant Bracer - Superior Agility|||16204:3,16203:3,14344:1|295|315|355||p|249524:295:0||
1248607|Enchant 2H Weapon - Mighty Spell Power|||248819:2,16203:6,7076:4,12808:4,20725:2,248820:2|300|320|360||p|249525:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248636|Enchant 2H Weapon - Mighty Healing Power|||248819:4,16203:6,249726:4,249274:4,20725:4,248820:4|300|320|360||p|249526:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248640|Enchant Gloves - Superior Strength|||20725:4,16203:8,7076:2|300|320|360||p|274398:300:7500|Alynsia, Redridge Mountains|Beneris, The Barrens
1248645|Enchant Gloves - Natural Power|||20725:2,14344:5,248822:4|300|320|360||p|249535:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248650|Brilliant Wand|249385||16203:1,16204:3,14344:2,11291:1|275|320|360||p|249537:275:6875|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248661|Enchant Bracer - Superior Intellect|||16203:10|300|320|360||p|249538:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248665|Enchant Bracer - Superior Deflection|||14344:3|300|320|360||p|249539:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248668|Enchant 2H Weapon - Strength|||14344:8,16203:10,16204:8,12363:4|290|295|300||p|249523:290:0||
1248703|Glimmering Staff|249392||11084:4,10978:2,11291:4,11082:1,10940:5,249391:3|140|140|180||p|249482:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248739|Soulstaff|249393||11084:2,10978:1,11291:4,11082:1,11083:6,1210:2|140|140|180||p|249483:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248745|Orb of Mystic Insight|249394||10978:2,11082:2,10940:5|140|140|180||p|249484:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248748|Orb of Souls|249395||10978:2,11082:2,11083:2|140|140|180||p|249485:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248752|Mystic Mushroom|249396||10978:1,10939:2,10940:5,4605:1|130|140|180||p|249476:130:3250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248754|Tenets of the Silver Hand|249397||11084:1,10939:1,10940:2,3013:5|130|140|180||p|249477:130:3250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248755|Polished Driftwood Icon|249398||11084:1,10939:2,10940:3,4470:1|130|140|180||p|249478:130:3250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248757|Enchant Weapon - Insight|||10940:10,11084:4,11082:4,249391:4,249399:4|140|140|180||p|249479:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248760|Enchant Weapon - Recovery|||11083:6,11084:4,11082:6,249391:4,2775:4|140|140|180||p|249480:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248805|Enchant Weapon - Revelation|||11083:8,11084:6,11082:2,249409:2,249410:4|140|140|180||p|249481:140:3500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1248974|Talons of Wrath|249441||11178:2,11175:4,11176:6,249430:2,249409:1,11291:1|210|225|265||p|249493:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249006|Libram of Invocation|249442||11178:2,11175:3,11176:4,249430:2,249409:1,2289:4|210|225|265||p|249494:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249015|Totem of Ancestral Protection|249443||11178:2,11175:2,11176:2,249432:4,249410:2,11291:2|210|225|265||p|249495:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249019|Enchant Necklace - Strength|||11175:4,11178:2,11176:10,249410:4,249425:4|210|225|265||p|249496:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249057|Enchant Necklace - Spell Power|||11175:5,11178:2,11176:8,249409:2,249430:2|210|225|265||p|249502:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249058|Enchant Necklace - Healing Power|||11175:3,11178:2,11176:4,249391:4,249424:4|210|225|265||p|249503:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249059|Enchant Necklace - Agility|||11175:2,11178:2,11176:6,249410:4,249430:2|210|225|265||p|249504:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249060|Enchant Necklace - Deflection|||11175:8,11178:2,11176:2,249409:2,249430:2|210|225|265||p|249505:210:5250|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249061|Radiant Staff|249453||11178:4,11177:2,11291:4,11175:4,11176:6,249409:2,249430:2|220|225|265||p|249506:220:5500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249064|Dreamstaff|249454||11178:4,11177:2,11291:4,11175:6,11176:8,249409:2,249430:2|220|225|265||p|249507:220:5500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249069|Truesilver Conduit|249455||11178:3,11177:2,11291:2,11175:2,11176:3,249409:1,249430:2|220|225|265||p|249508:220:5500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249070|Twisting Essence Jar|249456||6037:4,11175:12,11135:12,249409:1,249430:2|220|225|265||p|249509:220:5500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249071|Enchant Chest - Absorption|||11176:10,11175:4,11178:2|220|225|265||p|249510:220:5500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249107|Frozen Heart of the Mountain|249469||11382:1,12808:1,14343:3|265|285|325||p|249519:265:0||
1249112|Molten Heart of the Mountain|249470||11382:1,7076:1,14343:3|265|285|325||p|249520:265:0||
1249114|Dormant Heart of the Mountain|249473||11382:1,7080:1,14343:3|265|285|325||p|249521:265:0||
1249128|Idol of the Dream|220606||14344:2,16203:4,16204:6,249431:4,249430:2,249409:2,11291:4|300|320|360||p|249529:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249152|Libram of Holy Alacrity|228175||14344:4,16203:3,16204:4,249431:4,249430:2,249409:2,10308:4|300|320|360||p|249530:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1249154|Totem of Thunder|228176||14344:1,16203:8,16204:10,249431:4,249430:2,249409:2,11291:4|300|320|360||p|249532:300:7500|Alynsia, Three Corners, Redridge Mountains|Beneris, The Barrens
1263056|Arcane Salvager|279985||11137:2,11174:1|140|140|140||p|273103:140:0||
1263082|Arcane Forge|279987||273128:1,14344:2,16203:4|300|300|300||p|273116:300:0||
1277781|Wisplight Lantern|266146||266140:1,20725:12,16203:8|300|315|315||p|266134:300:0||
1294054|Enchant Gloves - Lotus Claw|||248822:1,14343:2,16204:12,16202:4|295|295|300||p|274424:295:5000|Dala Fairmaw, Mount Hyjal|Dala Fairmaw, Mount Hyjal
1306520|Torch of Light|279246||274030:2,20725:1,14344:6,16202:5|300|310|325||p|279295:300:0||
1306521|Steadfast Libram|279247||274030:1,20725:1,16203:2,16204:12|300|310|325||p|279296:300:0||
1306522|Libram of Infusion|279248||274030:1,20725:1,16203:2,16204:12|300|310|325||p|279297:300:0||
1306523|Totem of Urgency|279249||274030:1,20725:1,16203:2,16204:12|300|310|325||p|279298:300:0||
1306524|Idol of Swiftness|279250||274030:1,20725:1,16203:2,16204:12|300|310|325||p|279299:300:0||
1306525|Idol of the Ursine Twins|279251||274030:1,20725:1,16203:2,16204:12|300|310|325||p|279300:300:0||
1328948|Enchant Boots - Speed|||11178:2,11176:8,11175:2,12361:1|280|280|300||p|289560:280:6200|Alynsia, Redridge Mountains|Beneris, The Barrens
]==],
["Engineering"] = [==[
3918|Rough Blasting Powder|4357||2835:1|1|20|40||t|||
3919|Rough Dynamite|4358|2|4357:1,2589:1|1|30|60||t|||
3920|Crafted Light Shot|8067|200|4357:1,2840:1|1|30|60||t|||
3922|Handful of Copper Bolts|4359||2840:1|30|45|60||t|||
3923|Rough Copper Bomb|4360|2|2840:1,4359:1,4357:2,2589:1|30|60|90||t|||
3924|Copper Tube|4361||2840:2,2880:1|50|80|110||t|||
3925|Rough Boomstick|4362||4361:1,4359:1,4399:1|50|80|110||t|||
3926|Copper Modulator|4363||4359:2,2840:1,2589:2|65|95|125||t|||
3928|Mechanical Squirrel|4401||4363:1,4359:1,2840:1,774:2|75|105|135||p|4408:75:0||
3929|Coarse Blasting Powder|4364||2836:1|75|85|95||t|||
3930|Crafted Heavy Shot|8068|200|4364:1,2840:1|75|85|95||t|||
3931|Coarse Dynamite|4365|2|4364:3,2589:1|75|90|105||t|||
3932|Target Dummy|4366||4363:1,4359:2,2841:1,2592:1|85|115|145||t|||
3933|Small Seaforium Charge|4367||4364:2,4363:1,2318:1,159:1|100|130|160||p|4409:100:0||
3934|Flying Tiger Goggles|4368||2318:6,818:2|100|130|160||t|||
3936|Deadly Blunderbuss|4369||4361:2,4359:4,4399:1,2319:2|105|130|155||t|||
3937|Large Copper Bomb|4370|3|2840:3,4364:4,4404:1|105|105|155||t|||
3938|Bronze Tube|4371||2841:2,2880:1|105|105|155||t|||
3939|Lovingly Crafted Boomstick|4372||4371:2,4359:2,4400:1,1206:3|120|145|170||p|13309:120:1000|Fradd Swiftgear, Wetlands|Jinky Twizzlefixxit, Thousand Needles
3940|Shadow Goggles|4373||2319:4,1210:2|120|145|170||p|4410:120:0||
3941|Small Bronze Bomb|4374|2|4364:4,2841:2,4404:1,2592:1|120|120|170||t|||
3942|Whirring Bronze Gizmo|4375||2841:2,2592:1|125|125|175||t|||
3944|Flame Deflector|4376||4375:1,4402:1|125|125|175||p|4411:125:0||
3945|Heavy Blasting Powder|4377||2838:1|125|125|145||t|||
3946|Heavy Dynamite|4378|3|4377:2,2592:1|125|125|145||t|||
3947|Crafted Solid Shot|8069|200|4377:1,2841:1|125|125|145||t|||
3949|Silver-plated Shotgun|4379||4371:2,4375:2,4400:1,2842:3|130|155|180||t|||
3950|Big Bronze Bomb|4380|3|4377:2,2841:3,4404:1|140|140|190||t|||
3952|Minor Recombobulator|4381||4371:1,4375:2,2319:2,1206:1|140|165|190||p|14639:140:1500|Namdo Bizzfizzle, Gnomeregan|
3953|Bronze Framework|4382||2841:2,2319:1,2592:1|145|145|195||t|||
3954|Moonsight Rifle|4383||4371:3,4375:3,4400:1,1705:2|145|170|195||p|4412:145:0||
3955|Explosive Sheep|4384||4382:1,4375:1,4377:2,2592:2|150|175|200||t|||
3956|Green Tinted Goggles|4385||2319:4,1206:2,4368:1|150|175|200||t|||
3957|Ice Deflector|4386||4375:1,3829:1|155|175|195||p|13308:155:1800|Rizz Loosebolt, Alterac Mountains|Rizz Loosebolt, Alterac Mountains
3958|Iron Strut|4387||3575:2|160|160|180||t|||
3959|Discombobulator Ray|4388||4375:3,4306:2,1529:1,4371:1|160|180|200||p|4413:160:0||
3960|Portable Bronze Mortar|4403||4371:4,4387:1,4377:4,2319:4|165|185|205||p|4414:165:0||
3961|Gyrochronatom|4389||3575:1,10558:1|170|170|210||t|||
3962|Iron Grenade|4390|3|3575:1,4377:1,4306:1|175|175|215||t|||
3963|Compact Harvest Reaper Kit|4391||4387:2,4382:1,4389:2,4234:4|175|175|215||t|||
3965|Advanced Target Dummy|4392||4387:1,4382:1,4389:1,4234:4|185|185|225||t|||
3966|Craftsman's Monocle|4393||4234:6,3864:2|185|205|225||p|4415:185:0||
3967|Big Iron Bomb|4394|2|3575:3,4377:3,4404:1|190|190|230||t|||
3968|Goblin Land Mine|4395||4377:3,3575:2,4389:1|195|215|235||p|4416:195:0||
3969|Mechanical Dragonling|4396||4382:1,4387:4,4389:4,3864:2,7191:1|200|220|240||p|13311:200:10000|Gnaz Blunderflame, Stranglethorn Vale|Gnaz Blunderflame, Stranglethorn Vale
3971|Gnomish Cloaking Device|4397||4389:4,1529:2,1705:2,3864:2,7191:1|200|220|240||p|7742:200:2400|Zan Shivsproket, Alterac Mountains|Zan Shivsproket, Alterac Mountains
3972|Large Seaforium Charge|4398||10505:2,4234:2,159:1|200|200|240||p|4417:200:0||
3973|Silver Contact|4404|5|2842:1|90|110|140||t|||
3977|Crude Scope|4405||4361:1,774:1,4359:1|60|90|120||t|||
3978|Standard Scope|4406||4371:1,1206:1|110|135|160||t|||
3979|Accurate Scope|4407||4371:1,1529:1,3864:1|180|200|220||p|13310:180:2000|Mazk Snipeshot, Stranglethorn Vale|Mazk Snipeshot, Stranglethorn Vale
6458|Ornate Spyglass|5507||4371:2,4375:2,4363:1,1206:1|135|160|185||t|||
7430|Arclight Spanner|6219||2840:6|50|70|90||t|||
8243|Flash Bomb|4852||4611:1,4377:1,4306:1|185|185|225||p|6672:185:0||
8334|Practice Lock|6712||2841:1,4359:2,2880:1|100|115|130||t|||
8339|EZ-Thro Dynamite|6714|2|4364:3,2589:1,260794:1|100|115|130||p|6716:100:0||
8895|Goblin Rocket Boots|7189||10026:1,10559:2,4234:4,9061:2,10560:1|130|245|265||p|7192:130:0||
9269|Gnomish Universal Remote|7506||2841:6,4375:1,814:2,818:1,774:1|125|150|175||p|7560:125:1200|Gearcutter Cogspinner, Ironforge|Jinky Twizzlefixxit, Thousand Needles
9271|Aquadynamic Fish Attractor|6533|3|2841:2,6530:1,4364:1|150|150|170||t|||
9273|Goblin Jumper Cables|7148||3575:6,4375:2,814:2,4306:2,1210:2,7191:1|165|160|200||p|7561:165:2000|Veenix, Stonetalon Mountains|Veenix, Stonetalon Mountains
12584|Gold Power Core|10558|3|3577:1|150|150|190||t|||
12585|Solid Blasting Powder|10505||7912:2|175|175|195||t|||
12586|Solid Dynamite|10507|2|10505:1,4306:1|175|175|195||t|||
12587|Bright-Eye Goggles|10499||4234:6,3864:2|175|195|215||p|10601:175:0||
12589|Mithril Tube|10559||3860:3|195|195|235||t|||
12590|Gyromatic Micro-Adjustor|10498||3859:4|175|175|215||t|||
12591|Unstable Trigger|10560||3860:1,4338:1,10505:1|200|200|240||t|||
12594|Fire Goggles|10500||4385:1,3864:2,7068:2,4234:4|205|225|245||t|||
12595|Mithril Blunderbuss|10508||10559:1,10560:1,4400:1,3860:4,7068:2|205|225|245||t|||
12596|Hi-Impact Mithril Slugs|10512|200|3860:1,10505:1|210|210|250||t|||
12597|Deadly Scope|10546||10559:1,7909:2,4304:2|210|230|250||p|10602:210:3000|Knaz Blunderflame, Stranglethorn Vale|Knaz Blunderflame, Stranglethorn Vale
12599|Mithril Casing|10561||3860:3|215|215|255||t|||
12603|Mithril Frag Bomb|10514|3|10561:1,10560:1,10505:1|215|215|255||t|||
12607|Catseye Ultra Goggles|10501||4304:4,7909:2,10592:1|220|240|260||p|10603:220:0||
12614|Mithril Heavy-bore Rifle|10510||10559:2,10560:1,4400:1,3860:6,3864:2|220|240|260||p|10604:220:0||
12615|Spellpower Goggles Xtreme|10502||4304:4,7910:2|225|245|265||p|10605:225:0||
12616|Parachute Cloak|10518||4339:4,10285:2,10560:1,10505:4|225|245|265||p|10606:225:0||
12617|Deepdive Helmet|10506||3860:8,10561:1,6037:1,818:4,774:4|230|250|270||p|10607:230:3600|Jubie Gadgetspring, Azshara|Jubie Gadgetspring, Azshara
12618|Rose Colored Goggles|10503||4304:6,7910:2|230|250|270||t|||
12619|Hi-Explosive Bomb|10562|4|10561:2,10560:1,10505:2|235|235|275||t|||
12620|Sniper Scope|10548||10559:1,7910:1,6037:2|240|260|280||p|10608:240:0||
12621|Mithril Gyro-Shot|10513|200|3860:2,10505:2|245|245|285||t|||
12622|Green Lens|10504||4304:8,1529:3,7909:3,10286:2,8153:2|245|265|285||t|||
12624|Mithril Mechanical Dragonling|10576||3860:14,7077:4,6037:4,9060:2,9061:2,7910:2|250|270|290||p|10609:250:4000|Ruppo Zipcoil, The Hinterlands|Ruppo Zipcoil, The Hinterlands
12715|Goblin Rocket Fuel Recipe|10644||10648:1,10647:1|205|205|205||-|||
12716|Goblin Mortar|10577||10559:2,3860:4,10505:5,10558:1,7068:1|205|225|245||-|||
12717|Goblin Mining Helmet|10542||3860:8,3864:1,7067:4|205|225|245||-|||
12718|Goblin Construction Helmet|10543||3860:8,3864:1,7068:4|205|225|245||-|||
12719|Explosive Arrow|10579|100|3030:100,10505:2,3860:2|0|210|250||-|||
12754|The Big One|10586|2|10561:1,9061:1,10507:6,10560:1|235|235|275||-|||
12755|Goblin Bomb Dispenser|10587||10561:2,10505:4,6037:6,10560:1,4407:2|230|230|270||-|||
12758|Goblin Rocket Helmet|10588||10543:1,9061:4,3860:4,10560:1|245|265|285||-|||
12759|Gnomish Death Ray|10645||10559:2,10560:1,12808:1,7972:4,9060:1|240|260|280||-|||
12760|Goblin Sapper Charge|10646||4338:1,10505:3,10560:1|205|205|245||-|||
12895|Inlaid Mithril Cylinder Plans|10713||10648:1,10647:1|205|205|205||-|||
12897|Gnomish Goggles|10545||10500:1,10559:1,10558:2,8151:2,4234:2|210|230|250||-|||
12899|Gnomish Shrink Ray|10716||10559:1,10560:1,3860:4,8151:4,1529:2|205|225|245||-|||
12900|Mobile Alarm|10719||10559:1,10560:1,3860:4|0|205|245||-|||
12902|Gnomish Net-o-Matic Projector|10720||10559:1,10285:2,4337:4,10505:2,3860:4|210|230|250||-|||
12903|Gnomish Harm Prevention Belt|10721||7387:1,3860:4,6037:2,10560:1,7909:2|215|235|255||-|||
12905|Gnomish Rocket Boots|10724||10026:1,10559:2,4234:4,10505:8,4389:4|225|245|265||-|||
12906|Gnomish Battle Chicken|10725||10561:1,6037:6,3860:6,9060:2,10558:1,1529:2|230|250|270||-|||
12907|Gnomish Mind Control Cap|10726||3860:10,6037:4,10558:1,7910:2,4338:4|235|255|275||-|||
12908|Goblin Dragon Gun|10727||10559:2,9061:4,3860:6,6037:6,10560:1|240|260|280||-|||
13240|The Mortar: Reloaded|10577||10577:1,3860:1,10505:3|205|0|0||-|||
15255|Mechanical Repair Kit|11590||3860:1,4338:1,10505:1|200|200|240||t|||
15628|Pet Bombling|11825||4394:1,7077:1,7191:1,3860:6|205|205|210||p|11828:205:0||
15633|Lil' Smoky|11826||7075:1,4389:2,7191:1,3860:2,6037:1|205|205|205||p|11827:205:0||
19567|Salt Shaker|15846||10561:1,12359:6,10558:1,10560:4|250|270|290||t|||
19788|Dense Blasting Powder|15992||12365:2|250|250|260||t|||
19790|Thorium Grenade|15993|3|15994:1,12359:3,15992:3,14047:3|260|280|300||p|16041:260:0||
19791|Thorium Widget|15994||12359:3,14047:1|260|280|300||p|16042:260:0||
19792|Thorium Rifle|15995||10559:2,10561:2,15994:2,12359:4,10546:1|260|280|300||p|16043:260:0||
19793|Lifelike Mechanical Toad|15996||12803:1,15994:4,10558:1,8170:1|265|285|305||p|16044:265:0||
19794|Spellpower Goggles Xtreme Plus|15999||10502:1,7910:4,12810:2,14047:8|270|290|310||p|16045:270:0||
19795|Thorium Tube|16000||12359:6|275|295|315||p|16047:275:0||
19796|Dark Iron Rifle|16004||16000:2,11371:6,10546:2,12361:2,12799:2,8170:4|275|295|315||p|16048:275:0||
19799|Dark Iron Bomb|16005|3|15994:2,11371:1,15992:3,14047:3|285|305|325||p|16049:285:0||
19800|Thorium Shells|15997|200|12359:2,15992:1|285|305|325||p|16051:285:0||
19814|Masterwork Target Dummy|16023||10561:1,16000:1,15994:2,6037:1,8170:2,14047:4|275|295|315||p|16046:275:16000|Xizzer Fizzbolt, Winterspring|Xizzer Fizzbolt, Winterspring
19815|Delicate Arcanite Converter|16006||12360:1,14227:1|285|305|325||p|16050:285:20000|Xizzer Fizzbolt, Winterspring|Xizzer Fizzbolt, Winterspring
19819|Voice Amplification Modulator|16009||16006:2,10558:1,15994:1,12799:1|290|310|330||p|16052:290:0||
19825|Master Engineer's Goggles|16008||10500:1,12364:2,12810:4|290|310|330||p|16053:290:0||
19830|Arcanite Dragonling|16022||10576:1,16006:8,12655:10,15994:6,10558:4,12810:6|300|320|340||p|16054:300:0||
19831|Arcane Bomb|16040|3|16006:1,12359:3,14047:1|300|320|340||p|16055:300:0||
19833|Flawless Arcanite Rifle|16007||12360:10,16000:2,7078:2,7076:2,12800:2,12810:2|300|320|340||p|16056:300:0||
21940|Snowmaster 9000|17716||3860:8,4389:4,17202:4,3829:1|190|190|230||p|17720:190:0||
22704|Field Repair Bot 74A|18232||12359:12,8170:4,7191:1,7067:2,7068:1|300|320|340||p|18235:300:0||
22793|Biznicks 247x128 Accurascope|18283||17011:2,7076:2,16006:4,11371:6,16000:1|300|320|340||p|18290:300:0||
22795|Core Marksman Rifle|18282||17010:4,17011:2,12360:6,16006:2,16000:2|300|320|340||p|18292:300:0||
22797|Force Reactive Disk|18168||12360:6,16006:2,7082:8,12803:12,7076:8|300|320|340||p|18291:300:0||
23066|Red Firework|9318|3|4377:1,4234:1|150|150|175||p|18647:150:1800||Sovik, Valley of Honor, Orgrimmar
23067|Blue Firework|9312|3|4377:1,4234:1|150|150|175||p|18649:150:1800|Gearcutter Cogspinner, Ironforge|
23068|Green Firework|9313|3|4377:1,4234:1|150|150|175||p|18648:150:1800|Crazk Sparks, Stranglethorn Vale|Crazk Sparks, Stranglethorn Vale
23069|EZ-Thro Dynamite II|18588||10505:1,4306:1,260801:1|200|200|220||p|18650:200:5000|Blizrik Buckshot, Tanaris|Blizrik Buckshot, Tanaris
23070|Dense Dynamite|18641|2|15992:2,14047:3|250|250|270||t|||
23071|Truesilver Transformer|18631||6037:2,7067:2,7069:1|260|270|280||p|18651:260:0||
23077|Gyrofreeze Ice Reflector|18634||15994:6,18631:2,12361:2,7078:4,3829:2,13467:4|260|280|300||p|18652:260:12000|Xizzer Fizzbolt, Winterspring|Xizzer Fizzbolt, Winterspring
23078|Goblin Jumper Cables XL|18587||15994:2,18631:2,7191:2,14227:2,7910:2|265|285|305||-|||
23079|Major Recombobulator|18637||16000:2,18631:1,14047:2|275|285|295||p|18655:275:0||
23080|Powerful Seaforium Charge|18594||15994:2,15992:3,8170:2,159:1|275|275|295||p|18656:275:0||
23081|Hyper-Radiant Flame Reflector|18638||11371:4,18631:3,7080:6,7910:4,12800:2|290|310|330||p|18657:290:0||
23082|Ultra-Flash Shadow Reflector|18639||11371:8,18631:4,12803:6,12808:4,12800:2,12799:2|300|320|340||p|18658:300:0||
23096|Alarm-O-Bot|18645||12359:4,15994:2,8170:4,7910:1,7191:1|265|275|285||-|||
23129|World Enlarger|18660||10561:1,15994:2,10558:1,10560:1,3864:1|260|260|270||-|||
23486|Dimensional Ripper - Everlook|18984||3860:10,18631:1,7077:4,7910:2,10586:1|260|285|305||-|||
23489|Ultrasafe Transporter - Gadgetzan|18986||3860:12,18631:2,7075:4,7079:2,7909:4,9060:1|260|285|305||-|||
23507|Snake Burst Firework|19026|4|15992:2,14047:2,8150:1|250|250|270||p|19027:250:5000|Zorbin Fandazzle, Feralas|Zorbin Fandazzle, Feralas
24356|Bloodvine Goggles|19999||19726:4,19774:5,16006:2,12804:8,12810:4|300|320|340||p|20000:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24357|Bloodvine Lens|19998||19726:5,19774:5,16006:1,12804:8,12810:4|300|320|340||p|20001:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
26011|Tranquil Mechanical Yeti|21277||15407:1,15994:4,7079:2,18631:2,10558:1|250|320|340||-|||
26416|Small Blue Rocket|21558|5|4364:1,2319:1|125|125|150||p|21724:125:700|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26417|Small Green Rocket|21559|5|4364:1,2319:1|125|125|150||p|21725:125:700|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26418|Small Red Rocket|21557|5|4364:1,2319:1|125|125|150||p|21726:125:700|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26420|Large Blue Rocket|21589|5|4377:1,4234:1|175|175|200||p|21727:175:1100|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26421|Large Green Rocket|21590|5|4377:1,4234:1|175|175|200||p|21728:175:1100|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26422|Large Red Rocket|21592|5|4377:1,4234:1|175|175|200||p|21729:175:1100|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26423|Blue Rocket Cluster|21571|5|10505:1,4304:1|225|225|250||p|21730:225:3500|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26424|Green Rocket Cluster|21574|5|10505:1,4304:1|225|225|250||p|21731:225:3500|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26425|Red Rocket Cluster|21576|5|10505:1,4304:1|225|225|250||p|21732:225:3500|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26426|Large Blue Rocket Cluster|21714|5|15992:1,8170:1|275|275|285||p|21733:275:16000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26427|Large Green Rocket Cluster|21716|5|15992:1,8170:1|275|275|285||p|21734:275:16000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26428|Large Red Rocket Cluster|21718|5|15992:1,8170:1|275|275|285||p|21735:275:16000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26442|Firework Launcher|21569||9060:2,9061:2,10560:2,10561:1|225|245|265||p|21738:225:3500|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26443|Firework Cluster Launcher|21570||9060:3,9061:3,18631:1,10561:1|275|295|315||p|21737:275:16000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
28327|Steam Tonk Controller|22728||15994:2,10561:1,10558:1|275|295|315||p|22729:275:8000|Gelvas Grimegate, Elwynn Forest|Gelvas Grimegate, Elwynn Forest
424641|Shredder Autosalvage Unit|210147||4382:1,4375:2,4234:1|135|135|145||p|210178:135:0||
431362|Soul Vessel|211427||1210:4,9262:1,16583:1|205|205|215||p|212230:205:0||
435956|Polished Truesilver Gears|213383||6037:1,213381:5|200|200|220||p|215429:200:0||
435964|High-Yield Radiation Bomb|215127|3|10505:1,215430:1,3860:2|225|225|235||p|215431:225:0||
435966|Ez-Thro Radiation Bomb|215168|3|10505:2,215430:1,3860:2|225|225|235||p|215432:225:0||
1226210|Tinker: Teleport|||238737:1,16006:1,15994:1|0|280|285||-|||
1226211|Tinker: Nitro Boosts|||238737:1,16006:1,16000:1|0|280|285||-|||
1226212|Tinker: Magnetic Displacement|||238737:1,16006:1,4387:2|0|280|285||-|||
1228088|Pop-Up Shrub|237023||15994:1,10560:1,4382:1|250|255|260||p|239222:250:0||
1230656|Reagent Bot|279950||4359:1,4361:1|20|20|20||-|||
1249634|Sandpaper|249432||249425:2,2996:1|120|130|155||t|||
1263034|Repair Bot|279949||4375:2,4371:1,4234:1|140|140|140||p|273092:140:0||
1263083|Anarchist's Workbench|279989||273129:1,15994:2|300|300|300||p|273117:300:0||
1266893|SAF-T Tabs|260784||2589:1,249409:1|25|25|30||p|264201:25:625|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266905|SAF-T Dynamite|260792||4357:2,2589:1|25|25|35||p|264202:25:625|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266906|SAF-T Copper Bomb|260793||2840:1,4359:1,4357:2,2589:1,260784:2|55|55|65||p|264203:55:1375|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266907|EZ-Thro Wrap|260794||2592:1,249410:1|100|100|105||p|264204:100:2500|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266908|EZ-Thro Copper Bomb XL|260795||2840:3,4364:4,4404:1,260794:1|130|130|180||p|264205:130:3250|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266909|No Slip SAF-T Padding|260796||4234:1,249430:1|145|145|150||p|264206:145:3625|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266910|SAF-T Bronze Bomb|260797||4364:4,2841:2,4404:1,2592:1,260796:1|145|145|195||p|264207:145:0||
1266911|SAF-T Jumbo Dynamite|260798||4377:2,2592:1,260796:1|150|150|170||p|264208:150:0||
1266912|SAF-T Bell|260799||2841:2,249432:1|175|175|180||p|264209:175:4375|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266913|Shafety Sheep|260800||4382:1,4375:1,4377:2,2592:2,260799:1|175|200|225||p|264210:175:0||
1266914|EZ-Thro Fireproof Fuse|260801||4404:1,249428:1|190|190|195||p|264211:190:4750|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266915|EZ-Thro Bronze Mortar|260802||4371:4,4387:1,4377:4,2319:4,260801:1|190|210|230||p|264212:190:0||
1266916|EZ-Thro Grenade|260803||3575:1,4377:1,4306:1,260801:1|200|200|240||p|264213:200:0||
1266917|SAF-T Casing|260804||10561:1,4234:1|215|215|220||p|264214:215:0||
1266918|SAF-T Bomb|260805||3575:3,4377:3,4404:1,260804:1|215|215|245||p|264215:215:0||
1266919|Emergency Field Cloak|260806||4397:1,260804:1|225|245|265||p|264216:225:5625|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266920|Compact Critter Carrier|260807||4234:10,10559:10,11175:2,10558:1|225|230|235||p|264217:225:5625|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266921|EZ-Thro Tru-Trigger|260808||6037:1,249431:1|240|240|245||p|264218:240:0||
1266922|Tru-Trigger Frag Bomb|260809||10561:1,10560:1,10505:1,260808:1|240|240|280||p|264219:240:0||
1266923|SAF-T Disposable Parachute|260810||10518:1,260804:1|250|270|290||p|264220:250:6250|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266924|Gnomish Army Knife|260811||10561:1,10558:1,15994:2|250|250|255||p|264221:250:6250|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266925|Loot-A-Rang|260812||12359:5,16203:5|275|275|280||p|264222:275:6875|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266926|SAF-T Tube|260813||12359:1,249726:1|275|275|280||p|264223:275:0||
1266927|SAF-T Clever Dynamite|260814||15992:2,14047:3,260813:1|275|275|295||p|264224:275:0||
1266928|EZ-Thro Shell|260815||12359:2,249429:1|285|285|290||p|264225:285:0||
1266929|EZ-Thro Thorium Grenade|260816||15994:1,12359:3,15992:3,14047:3,260815:1|285|285|305||p|264226:285:0||
1266930|EZ-Thro Dark Bomb|260817||15994:2,11371:1,15992:3,14047:3,260815:1|300|320|340||p|264227:300:0||
1266931|EZ-Thro Mana Bomb|260818||16006:1,12359:3,14047:1,260815:1|300|320|340||p|264228:300:0||
1266932|EZ-Thro Field Transporter: Gadgetzan|260819||18986:1,260815:1|300|320|340||p|264229:300:0||
1266933|SAF-T Emergency Ripper: Everlook|260820||18984:1,260813:2|300|320|340||p|264230:300:0||
1266934|EZ and SAF Field Transporter: Mt. Hyjal|260821||260823:1,260815:1,260813:1|300|320|340||p|264231:300:0||
1266935|Ultrasafe Rechargeable Battery|260822||249410:2,249426:1,249431:1,12359:2,3860:1,248822:1|300|320|340||p|264232:300:7500|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266936|Dimensional Transporter - Mt. Hyjal|260823||3860:10,18631:1,7075:4,7082:4,251290:2|300|320|340||p|264233:300:100000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1266937|Gnomish Poultryizer|260824||16204:10,14344:2,249726:2,251290:2|300|320|340||p|264234:300:7500|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266938|Ultralight Goblin Glider|260825||249431:2,249726:2,249429:8,12359:6|300|320|340||p|264235:300:7500|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266939|Gnomish Weather Machine|260826||7076:2,7078:2,7082:2,7080:2,248822:2|300|320|340||p|264236:300:0||
1266940|Stealthman 52|260827||15994:2,16204:2,15992:2|300|320|340||p|264237:300:7500|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1266941|SAF-T Nitro Boosts|260828||238787:1,260813:2|300|320|340||p|264238:300:0||
1266942|EZ-Thro Magnetic Displacer|260829||238788:1,260815:1|300|320|340||p|264239:300:0||
1266943|SAF-T Teleport|260830||238786:1,260813:2|300|320|340||p|264240:300:0||
1277782|Moongazer's Lens|266147||266141:1,16006:12,16000:4,7191:5|300|315|315||p|266135:300:0||
1286792|Centaur Banner Deployment Device|269900||4387:6,4389:2,10558:4,4234:30|190|190|205||p|269901:190:3000|Gorhak, Desolace|Gorhak, Desolace
1286796|Hoof-Shaped Foot Pedal|269902||4387:3,4382:2,4389:1,10558:1,4234:4|140|150|160||p|269903:140:3000|Gorhak, Desolace|Gorhak, Desolace
1293088|9-60 Battery Pack|274048||249409:1,249391:1,3575:1|125|125|145||-|||
1293849|Swiftfeather Arrow|274387|200|251291:8,17056:5,7069:1|300|310|320||p|274389:300:0||
1293850|Swiftstrike Shot|274388|200|251291:8,12365:8,7067:1|300|310|320||p|274390:300:0||
1302161|Harvester Override Signalcaster|277132||255007:4,4363:2,4405:1|65|65|80||p|277470:65:0||
1306546|SAF-T Ultra Precision Scope|279272||251290:1,251291:12|300|310|325||p|279321:300:0||
1306547|Hyper Deluxe Sniper Rifle Mk XVII|279273||274030:4,251290:2,251291:10,12800:1|300|310|325||p|279322:300:0||
1308178|Whimsical Waistwrap|280306||4382:2,4375:1,4305:2|175|180|185||p|280321:175:4375|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308179|Gizmo Girdle|280307||4375:2,4382:1,2319:4|175|180|185||p|280322:175:4375|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308180|Clanking Cord|280308||4371:2,4363:1,2319:4|175|180|185||p|280323:175:4375|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308183|Floppy Goggles|280310||5507:1,4389:1,4339:2|200|205|210||p|280325:200:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308184|Bent Goggles|280311||5507:1,4389:1,4234:8|200|205|210||p|280326:200:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308185|Stuckbutton Goggles|280312||5507:1,4389:1,4234:8|200|205|210||p|280327:200:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1308186|Dented Goggles|280313||5507:1,4389:1,3860:2|200|205|210||p|280328:200:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1317270|Unsanctified Grenade|284869|3|18631:1,12359:1,15992:3,14047:2|260|280|300||p|284870:260:0||
1317958|Satchel of Copper Bombs|285275||4360:20,2318:6,4359:4|85|90|95||p|285285:85:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1317959|Satchel of Bronze Bombs|285276||4380:20,2319:6,4375:1|165|170|175||p|285286:165:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1317960|Satchel of Iron Bombs|285277||4394:20,4304:6,4389:1|230|235|240||p|285287:230:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1317961|Satchel of Dark Iron Bombs|285278||16005:20,8170:6,10560:1|285|290|295||p|285288:285:5000|Fritz Fizzle, Three Corners, Redridge Mountains|Fizzlefuse, The Barrens
1319154|Small Purple Rocket|21560|5|4364:1,2319:1|125|125|150||p|286076:125:0||
1319155|Small White Rocket|21561|5|4364:1,2319:1|125|125|150||p|286077:125:0||
1319156|Small Yellow Rocket|21562|5|4364:1,2319:1|125|125|150||p|286078:125:0||
1319157|Large Purple Rocket|21591|5|4377:1,4234:1|175|175|200||p|286079:175:0||
1319158|Large White Rocket|21593|5|4377:1,4234:1|175|175|200||p|286080:175:0||
1319159|Large Yellow Rocket|21595|5|4377:1,4234:1|175|175|200||p|286081:175:0||
1319160|Purple Rocket Cluster|21575|5|10505:1,4304:1|225|225|250||p|286082:225:0||
1319161|White Rocket Cluster|21577|5|10505:1,4304:1|225|225|250||p|286083:225:0||
1319162|Yellow Rocket Cluster|21578|5|10505:1,4304:1|225|225|250||p|286084:225:0||
1319163|Large Purple Rocket Cluster|21717|5|15992:1,8170:1|275|275|285||p|286085:275:0||
1319164|Large White Rocket Cluster|21719|5|15992:1,8170:1|275|275|285||p|286086:275:0||
1319165|Large Yellow Rocket Cluster|21720|5|15992:1,8170:1|275|275|285||p|286087:275:0||
]==],
["First Aid"] = [==[
3275|Linen Bandage|1251||2589:1|1|30|60||t|||
3276|Heavy Linen Bandage|2581||2589:2|40|50|100||t|||
3277|Wool Bandage|3530||2592:1|80|80|150||t|||
3278|Heavy Wool Bandage|3531||2592:2|115|115|185||t|||
7928|Silk Bandage|6450||4306:1|150|150|210||t|||
7929|Heavy Silk Bandage|6451||4306:2|180|180|240||p|16112:0:2200|Deneb Walker, Arathi Highlands|Balai Lok'Wein, Dustwallow Marsh
7934|Anti-Venom|6452|3|1475:1|80|80|150||t|||
7935|Strong Anti-Venom|6453|3|1288:1|130|130|200||p|6454:0:0||
10840|Mageweave Bandage|8544||4338:1|210|210|270||p|16113:0:5000|Deneb Walker, Arathi Highlands|Balai Lok'Wein, Dustwallow Marsh
10841|Heavy Mageweave Bandage|8545||4338:2|0|240|300||-|||
18629|Runecloth Bandage|14529||14047:1|0|260|320||-|||
18630|Heavy Runecloth Bandage|14530||14047:2|0|290|350||-|||
23787|Powerful Anti-Venom|19440|3|19441:1|300|300|360||p|19442:0:0|Quartermaster Miranda Breechlock, Eastern Plaguelands|Quartermaster Miranda Breechlock, Eastern Plaguelands
30021|Crystal Infused Bandage|23684|4|23567:1,14047:10|0|300|360||-|||
470349|Dense Runecloth Bandage|232433||14530:2|300|315|340||p|232434:0:0||
1230117|First Aid Kit|279968||1251:3,159:1|20|20|20||-|||
1244431|Minor Healing Potion|118||3371:1,2678:1,2447:1|1|55|95||t|||
1244432|Lesser Healing Potion|858||3371:1,2678:2,2450:1|55|85|125||t|||
1244433|Healing Potion|929||3372:1,2692:1,2453:1|110|135|175||t|||
1244434|Greater Healing Potion|1710||3372:1,2692:3,3357:1|155|175|215||p|255723:0:0||
1244435|Superior Healing Potion|3928||8925:1,3713:1,8838:1|215|230|270||p|255725:0:0||
1244436|Major Healing Potion|13446||8925:1,3713:3,13464:1|275|290|330||p|255729:0:80000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1259341|Potent Anti-Venom|255715|3|255645:1|215|230|290||p|255728:0:0||
1259342|Simple Poultice|255716|3|3174:1,2678:1,2723:1|90|90|160||t|||
1259343|Clever Poultice|255717|3|1468:1,3713:1,2686:1|140|160|220||p|255724:0:0||
1259344|Superior Poultice|255718|3|7070:1,2692:1,2596:1|210|225|285||p|255727:0:0||
1259345|Powerful Poultice|255719|3|7080:1,2692:1,2594:1|280|295|355||p|255731:0:0||
1259347|Woolen Tourniquet|255720||2592:2,2321:2|120|120|190||t|||
1259348|Leather Tourniquet|255721||4304:2,4291:2|200|220|280||p|255726:0:0||
1259349|Surgical Tourniquet|255722||8170:2,14047:2,8343:2|265|280|340||p|255730:0:0||
1262996|Toxin Study|279940||6452:1,8544:2,4470:2|140|140|140||p|273105:140:0||
1263001|Plague Doctor's Laboratory|279951||4470:2,6453:2,14530:5|300|300|300||p|273118:300:0||
]==],
["Leatherworking"] = [==[
2149|Handstitched Leather Boots|2302||2318:2,2320:1|1|40|70||t|||
2152|Light Armor Kit|2304||2318:1|1|30|60||t|||
2153|Handstitched Leather Pants|2303||2318:4,2320:1|15|45|75||t|||
2158|Fine Leather Boots|2307||2318:7,2320:2|65|95|125||p|2406:65:0||
2159|Fine Leather Cloak|2308||2318:10,2321:2|50|70|100||t|||
2160|Embossed Leather Vest|2300||2318:8,2320:4|35|65|95||t|||
2161|Embossed Leather Boots|2309||2318:8,2320:5|50|80|110||t|||
2162|Embossed Leather Cloak|2310||2318:5,2320:2|40|70|100||t|||
2163|White Leather Jerkin|2311||2318:8,2320:2,2324:1|40|70|100||p|2407:40:0||
2164|Fine Leather Gloves|2312||4231:1,2318:4,2320:2|50|80|110||p|2408:50:0||
2165|Medium Armor Kit|2313||2319:4,2320:1|75|90|105||t|||
2166|Toughened Leather Armor|2314||2319:10,4231:2,2321:2|95|120|145||t|||
2167|Gray Leather Boots|2315||2319:4,2321:2,4340:1|75|100|125||t|||
2168|Dark Leather Cloak|2316||2319:8,2321:1,4340:1|85|110|135||t|||
2169|Dark Leather Tunic|2317||2319:6,2321:1,4340:1|75|100|125||p|2409:75:0||
2881|Light Leather|2318||2934:3|1|20|40||t|||
3753|Handstitched Leather Belt|4237||2318:6,2320:1|25|55|85||t|||
3756|Embossed Leather Gloves|4239||2318:3,2320:2|40|70|100||t|||
3759|Embossed Leather Pants|4242||4231:1,2318:6,2320:2|50|80|110||t|||
3760|Hillman's Cloak|3719||4234:5,2321:2|125|145|165||t|||
3761|Fine Leather Tunic|4243||4231:3,2318:6,2320:4|60|90|120||t|||
3762|Hillman's Leather Vest|4244||4243:1,4231:2,2320:2|75|100|125||p|4293:75:0||
3763|Fine Leather Belt|4246||2318:6,2320:2|55|85|115||t|||
3764|Hillman's Leather Gloves|4247||2319:14,2321:4|120|145|170||t|||
3765|Dark Leather Gloves|4248||2312:1,4233:1,2321:1,4340:1|95|140|165||p|7360:95:0||
3766|Dark Leather Belt|4249||4246:1,4233:1,2321:2,4340:1|100|125|150||t|||
3767|Hillman's Belt|4250||2319:8,3383:1,2321:2|95|125|150||p|4294:95:0||
3768|Hillman's Shoulders|4251||4233:1,2319:4,2321:1|105|130|155||t|||
3769|Dark Leather Shoulders|4252||2319:12,3390:1,4340:1,2321:2|115|140|165||p|4296:115:0||
3770|Toughened Leather Gloves|4253||2319:4,4233:2,3389:2,3182:2,2321:2|110|135|160||t|||
3771|Barbaric Gloves|4254||4234:6,5637:2,2321:1|125|150|170||p|4297:125:0||
3772|Green Leather Armor|4255||4234:9,2605:2,2321:4|130|150|170||p|7613:130:2000|Wenna Silkbeard, Wetlands|George Candarte, Hillsbrad Foothills
3773|Guardian Armor|4256||4236:2,4234:12,3824:1,2321:2|150|170|190||p|4299:150:0||
3774|Green Leather Belt|4257||4236:1,4234:5,2321:1,2605:1,7071:1|135|155|175||t|||
3775|Guardian Belt|4258||4236:2,4234:4,2321:1,7071:1|145|165|185||p|4298:145:0||
3776|Green Leather Bracers|4259||4236:2,4234:6,2605:1,2321:1|155|175|195||t|||
3777|Guardian Leather Bracers|4260||4234:6,4236:2,4291:1|170|190|210||p|4300:170:0||
3778|Gem-studded Leather Belt|4262||4236:4,5500:2,1529:2,3864:1,2321:1|160|180|200||p|14635:160:0||
3779|Barbaric Belt|4264||4234:6,4236:2,4096:2,5633:1,4291:1,7071:1|175|195|215||p|4301:175:0||
3780|Heavy Armor Kit|4265||4234:5,2321:1|125|145|165||t|||
3816|Cured Light Hide|4231||783:1,4289:1|30|50|70||t|||
3817|Cured Medium Hide|4233||4232:1,4289:1|75|90|105||t|||
3818|Cured Heavy Hide|4236||4235:1,4289:3|125|135|145||t|||
4096|Raptor Hide Harness|4455||4461:6,4234:4,2321:2|140|160|180||p|13287:140:0||
4097|Raptor Hide Belt|4456||4461:4,4234:4,2321:2|140|160|180||p|13288:140:0||
5244|Kodo Hide Bag|5081||5082:3,2318:4,2320:1|35|65|95||p|5083:35:0||
6661|Barbaric Harness|5739||4234:14,2321:2,7071:1|165|185|205||t|||
6702|Murloc Scale Belt|5780||5784:8,2318:6,2321:1|65|95|125||p|5786:65:550|Gina MacGregor, Westfall|Andrew Hilbert, Silverpine Forest
6703|Murloc Scale Breastplate|5781||5784:12,4231:1,2318:8,2321:1|70|100|130||p|5787:70:600|Gina MacGregor, Westfall|Andrew Hilbert, Silverpine Forest
6704|Thick Murloc Armor|5782||5785:12,4236:1,4234:10,2321:3|145|165|185||p|5788:145:650|Micha Yance, Hillsbrad Foothills|Christoph Jeffcoat, Hillsbrad Foothills
6705|Murloc Scale Bracers|5783||5785:16,4236:1,4234:14,4291:1|165|185|205||p|5789:165:2800|Helenia Olden, Dustwallow Marsh|Blixrez Goodstitch, Stranglethorn Vale
7126|Handstitched Leather Vest|5957||2318:3,2320:1|1|40|70||t|||
7133|Fine Leather Pants|5958||2319:8,2997:1,2321:1|80|105|130||p|5972:80:0||
7135|Dark Leather Pants|5961||2319:12,4340:1,2321:1|90|115|140||t|||
7147|Guardian Pants|5962||4234:12,4305:2,2321:2|135|155|175||t|||
7149|Barbaric Leggings|5963||4234:10,2321:2,1206:1|145|165|185||p|5973:145:650|Lardan, Ashenvale|Jandia, Thousand Needles
7151|Barbaric Shoulders|5964||4234:8,4236:1,2321:2|150|170|190||t|||
7153|Guardian Cloak|5965||4234:14,4305:2,4291:2|125|180|200||p|4295:125:0,5974:160:0||
7156|Guardian Gloves|5966||4234:4,4236:1,4291:1|165|185|205||t|||
7953|Deviate Scale Cloak|6466||6470:8,4231:1,2321:1|65|95|125||p|6474:65:550|Kalldan Felmoon, The Barrens|Kalldan Felmoon, The Barrens
7954|Deviate Scale Gloves|6467||6471:2,6470:6,2321:2|80|105|130||p|6475:80:1500|Kalldan Felmoon, The Barrens|Kalldan Felmoon, The Barrens
7955|Deviate Scale Belt|6468||6471:10,6470:10,2321:2|90|115|140||p|6476:90:0||
8322|Moonglow Vest|6709||2318:6,4231:1,2320:4,5498:1|65|90|120||p|6710:65:0||
9058|Handstitched Leather Cloak|7276||2318:2,2320:1|1|40|70||t|||
9059|Handstitched Leather Bracers|7277||2318:2,2320:3|1|40|70||t|||
9060|Light Leather Quiver|7278||2318:4,2320:2|25|55|85||t|||
9062|Small Leather Ammo Pouch|7279||2318:3,2320:4|25|55|85||t|||
9064|Rugged Leather Pants|7280||2318:5,2320:5|30|60|90||p|7288:30:0||
9065|Light Leather Bracers|7281||2318:6,2320:4|45|75|105||t|||
9068|Light Leather Pants|7282||2318:10,4231:1,2321:1|70|100|130||t|||
9070|Black Whelp Cloak|7283||7286:12,2319:4,2321:1|75|100|125||p|7289:75:650|Clyde Ranthal, Redridge Mountains|
9072|Red Whelp Gloves|7284||7287:6,2319:4,2321:1|95|120|145||p|7290:95:0||
9074|Nimble Leather Gloves|7285||2457:1,2319:6,2321:1|95|120|145||t|||
9145|Fletcher's Gloves|7348||2319:8,5116:4,2321:2|100|125|150||t|||
9146|Herbalist's Gloves|7349||2319:8,3356:4,2321:2|110|135|160||p|7361:110:0||
9147|Earthen Leather Shoulders|7352||2319:6,7067:1,2321:2|110|135|160||p|7362:110:2000|Zixil, Hillsbrad Foothills|Zixil, Hillsbrad Foothills
9148|Pilferer's Gloves|7358||2319:10,5373:2,2321:2|115|140|165||p|7363:115:0||
9149|Heavy Earthen Gloves|7359||2319:12,7067:2,2997:2,2321:2|120|145|170||p|7364:120:0||
9193|Heavy Quiver|7371||4234:8,2321:2|125|145|165||t|||
9194|Heavy Leather Ammo Pouch|7372||4234:8,2321:2|125|145|165||t|||
9195|Dusky Leather Leggings|7373||4234:10,2325:1,2321:2|140|160|180||p|7449:140:0||
9196|Dusky Leather Armor|7374||4234:10,3824:1,2321:2|150|170|190||t|||
9197|Green Whelp Armor|7375||7392:4,4234:10,2321:2|150|170|190||p|7450:150:0||
9198|Frost Leather Cloak|7377||4234:6,7067:2,7070:2,2321:2|155|175|195||t|||
9201|Dusky Bracers|7378||4234:16,2325:1,4291:2|160|180|200||t|||
9202|Green Whelp Bracers|7386||7392:6,4234:8,4291:2|165|185|205||p|7451:165:2800|Pratt McGrubben, Feralas|Jangdor Swiftstrider, Feralas
9206|Dusky Belt|7387||4234:10,4305:2,2325:2,7071:1|170|190|210||t|||
9207|Dusky Boots|7390||4234:8,7428:2,3824:1,4291:2|175|195|215||p|7452:175:0||
9208|Swift Boots|7391||4234:10,2459:2,4337:2,4291:1|175|195|215||p|7453:175:0||
10482|Cured Thick Hide|8172||8169:1,8150:1|175|175|175||t|||
10487|Thick Armor Kit|8173||4304:5,4291:1|175|195|215||t|||
10490|Comfortable Leather Hat|8174||4234:12,4236:2,4291:2|175|195|215||p|8384:175:0||
10499|Nightscape Tunic|8175||4304:7,4291:2|180|200|220||t|||
10507|Nightscape Headband|8176||4304:5,4291:2|180|200|220||t|||
10509|Turtle Scale Gloves|8187||4304:6,8167:8,8343:1|180|200|220||p|8385:180:3500|Pratt McGrubben, Feralas|Jangdor Swiftstrider, Feralas
10511|Turtle Scale Breastplate|8189||4304:6,8167:12,8343:1|185|205|225||t|||
10516|Nightscape Shoulders|8192||4304:8,4338:6,4291:3|185|205|225||p|8409:185:4000|Nioma, The Hinterlands|Jangdor Swiftstrider, Feralas
10518|Turtle Scale Bracers|8198||4304:8,8167:12,8343:1|185|205|225||t|||
10520|Big Voodoo Robe|8200||4304:10,8151:4,8343:1|190|210|230||p|8386:190:0||
10525|Tough Scorpid Breastplate|8203||4304:12,8154:12,4291:4|195|215|235||p|8395:195:0||
10529|Wild Leather Shoulders|8210||4304:10,8153:1,8172:1|195|215|235||p|8403:195:0||
10531|Big Voodoo Mask|8201||4304:8,8151:6,8343:1|195|215|235||p|8387:195:0||
10533|Tough Scorpid Bracers|8205||4304:10,8154:4,4291:2|195|215|235||p|8397:195:0||
10542|Tough Scorpid Gloves|8204||4304:6,8154:8,4291:2|200|220|240||p|8398:200:0||
10544|Wild Leather Vest|8211||4304:12,8153:2,8172:1|200|220|240||p|8404:200:0||
10546|Wild Leather Helmet|8214||4304:10,8153:2,8172:1|200|220|240||p|8405:200:0||
10548|Nightscape Pants|8193||4304:14,4291:4|205|225|245||t|||
10550|Nightscape Cloak|8195||4304:12,4291:4|205|225|245||p|8388:205:0||
10552|Turtle Scale Helm|8191||4304:14,8167:24,8343:1|205|225|245||t|||
10554|Tough Scorpid Boots|8209||4304:12,8154:12,4291:6|210|230|250||p|8399:210:0||
10556|Turtle Scale Leggings|8185||4304:14,8167:28,8343:1|210|230|250||t|||
10558|Nightscape Boots|8197||4304:16,8343:2|210|230|250||t|||
10560|Big Voodoo Pants|8202||4304:10,8152:6,8343:2|215|230|250||p|8389:215:0||
10562|Big Voodoo Cloak|8216||4304:14,8152:4,8343:2|215|235|255||p|8390:215:0||
10564|Tough Scorpid Shoulders|8207||4304:12,8154:16,8343:2|215|235|255||p|8400:215:0||
10566|Wild Leather Boots|8213||4304:14,8153:4,8172:2|220|240|260||p|8406:220:0||
10568|Tough Scorpid Leggings|8206||4304:14,8154:8,8343:2|220|240|260||p|8401:220:0||
10570|Tough Scorpid Helm|8208||4304:10,8154:20,8343:2|225|245|265||p|8402:225:0||
10572|Wild Leather Leggings|8212||4304:16,8153:2,8172:2|225|245|265||p|8407:225:0||
10574|Wild Leather Cloak|8215||4304:16,8153:2,8172:2|225|245|265||p|8408:225:0||
10619|Dragonscale Gauntlets|8347||4304:24,8165:12,8343:4,8172:2|225|220|240||-|||
10621|Wolfshead Helm|8345||4304:18,8368:2,8146:8,8343:4,8172:2|225|220|240||-|||
10630|Gauntlets of the Sea|8346||4304:20,7079:8,7075:2,8172:1,8343:4|230|225|245||-|||
10632|Helm of Fire|8348||4304:40,7077:8,7075:4,8172:2,8343:4|250|245|265||-|||
10647|Feathered Breastplate|8349||4304:40,8168:40,7971:2,8172:4,8343:4|250|245|265||-|||
10650|Dragonscale Breastplate|8367||4304:40,8165:30,8343:4,8172:4|255|250|270||-|||
14930|Quickdraw Quiver|8217||4304:12,8172:1,8949:1,4291:4|200|220|240||t|||
14932|Thick Leather Ammo Pouch|8218||4304:10,8172:1,8951:1,4291:6|200|220|240||t|||
16650|Wildthorn Mail|12624||8170:40,12810:2,12803:4,8153:4,12364:1,14341:1|245|265|285||-|||
16661|Storm Gauntlets|12632||8170:20,12810:4,7080:4,12361:4,14341:1|270|290|310||-|||
16728|Helm of the Great Chief|12636||8170:40,12810:4,8168:60,12799:6,12364:2,14341:1|290|290|310||-|||
16746|Invulnerable Mail|12641||249427:20,12810:30,12364:6,12800:6,249429:10,14341:2|295|295|310||-|||
19047|Cured Rugged Hide|15407|2|8171:1,15409:1|225|225|235||t|||
19048|Heavy Scorpid Bracers|15077||8170:4,15408:4,14341:1|255|250|270||p|15724:255:12000|Zannok Hidepiercer, Silithus|Zannok Hidepiercer, Silithus
19049|Wicked Leather Gauntlets|15083||8170:8,2325:1,14341:1|235|255|275||p|15725:235:12000|Leonard Porter, Western Plaguelands|Werg Thickblade, Tirisfal Glades
19050|Green Dragonscale Breastplate|15045||8170:20,15412:25,14341:2|235|255|275||-|||
19051|Heavy Scorpid Vest|15076||8170:6,15408:6,14341:1|240|260|280||p|15727:240:0||
19052|Wicked Leather Bracers|15084||8170:8,2325:1,14341:1|240|260|280||p|15728:240:0||
19053|Chimeric Gloves|15074||8170:6,15423:6,14341:1|240|260|280||-|||
19054|Red Dragonscale Breastplate|15047||8170:40,15414:30,14341:1|290|310|330||-|||
19055|Runic Leather Gauntlets|15091||8170:10,14047:6,14341:1|245|265|285||p|15731:245:0||
19058|Rugged Armor Kit|15564||8170:5|225|225|245||t|||
19059|Volcanic Leggings|15054||8170:6,7078:1,7075:1,14341:1|245|265|285||-|||
19060|Green Dragonscale Leggings|15046||8170:20,15412:25,14341:1|245|265|285||-|||
19061|Living Shoulders|15061||8170:12,12803:4,14341:1|245|265|285||-|||
19062|Ironfeather Shoulders|15067||8170:24,15420:80,1529:2,14341:1|245|265|285||-|||
19063|Chimeric Boots|15073||8170:4,15423:8,14341:1|250|270|290||-|||
19064|Heavy Scorpid Gauntlets|15078||8170:6,15408:8,14341:1|250|270|290||p|15738:250:0||
19065|Runic Leather Bracers|15092||8170:6,7971:1,14047:6,14341:1|250|270|290||p|15739:250:0||
19066|Frostsaber Boots|15071||8170:4,15422:6,14341:1|250|270|290||-|||
19067|Stormshroud Pants|15057||8170:16,7080:2,7082:2,14341:1|250|270|290||-|||
19068|Warbear Harness|15064||8170:28,15419:12,14341:1|250|270|290||-|||
19070|Heavy Scorpid Belt|15082||8170:6,15408:8,14341:1|255|275|295||p|15743:255:0||
19071|Wicked Leather Headband|15086||8170:12,2325:1,14341:1|255|275|295||p|15744:255:0||
19072|Runic Leather Belt|15093||8170:12,14047:10,14341:1|255|275|295||p|15745:255:0||
19073|Chimeric Leggings|15072||8170:8,15423:8,14341:1|255|275|295||-|||
19074|Frostsaber Leggings|15069||8170:6,15422:8,14341:1|260|280|300||-|||
19075|Heavy Scorpid Leggings|15079||8170:8,15408:12,14341:1|260|280|300||p|15748:260:0||
19076|Volcanic Breastplate|15053||8170:8,7078:1,7076:1,14341:1|260|280|300||-|||
19077|Blue Dragonscale Breastplate|15048||8170:28,15415:30,15407:1,14341:1|260|280|300||-|||
19078|Living Leggings|15060||8170:16,12803:6,15407:1,14341:1|260|280|300||-|||
19079|Stormshroud Armor|15056||8170:16,7080:3,7082:3,15407:1,14341:1|260|280|300||-|||
19080|Warbear Woolies|15065||8170:24,15419:14,14341:1|260|280|300||-|||
19081|Chimeric Vest|15075||8170:10,15423:10,14341:1|265|285|305||-|||
19082|Runic Leather Headband|15094||8170:14,14047:10,14341:1|265|285|305||p|15756:265:0||
19083|Wicked Leather Pants|15087||8170:16,15407:1,2325:3,14341:1|265|285|305||p|15757:265:0||
19084|Devilsaur Gauntlets|15063||8170:30,15417:8,14341:1|265|285|305||-|||
19085|Black Dragonscale Breastplate|15050||8170:40,15416:60,15407:1,14341:2|265|285|305||-|||
19086|Ironfeather Breastplate|15066||8170:40,15420:120,1529:1,15407:1,14341:1|265|285|305||-|||
19087|Frostsaber Gloves|15070||8170:6,15422:10,14341:1|270|290|310||-|||
19088|Heavy Scorpid Helm|15080||8170:8,15408:12,15407:1,14341:1|270|290|310||p|15762:270:25000|Zannok Hidepiercer, Silithus|Zannok Hidepiercer, Silithus
19089|Blue Dragonscale Shoulders|15049||8170:28,15415:30,12810:2,15407:1,14341:1|270|290|310||-|||
19090|Stormshroud Shoulders|15058||8170:12,7080:3,7082:3,12810:2,14341:1|270|290|310||-|||
19091|Runic Leather Pants|15095||8170:18,14047:12,12810:2,14341:1|275|295|315||p|15765:275:0||
19092|Wicked Leather Belt|15088||8170:14,2325:2,14341:2|275|295|315||p|15768:275:0||
19093|Onyxia Scale Cloak|15138||15410:1,14044:1,14341:1|300|320|340||-|||
19094|Black Dragonscale Shoulders|15051||8170:44,15416:45,12810:2,15407:1,14341:1|270|310|330||-|||
19095|Living Breastplate|15059||8170:16,12803:8,14342:2,15407:1,14341:2|290|310|330||-|||
19097|Devilsaur Leggings|15062||8170:30,15417:14,15407:1,14341:1|290|310|330||-|||
19098|Wicked Leather Armor|15085||8170:20,15407:2,14256:6,2325:4,14341:2|280|300|320||p|15773:280:0||
19100|Heavy Scorpid Shoulders|15081||8170:14,15408:14,15407:1,14341:2|280|300|320||p|15774:280:0||
19101|Volcanic Shoulders|15055||8170:10,7078:1,7076:1,14341:2|280|300|320||-|||
19102|Runic Leather Armor|15090||8170:22,12810:4,14047:16,15407:1,14341:2|285|305|325||p|15776:285:0||
19103|Runic Leather Shoulders|15096||8170:16,12810:4,14047:18,15407:1,14341:2|285|305|325||p|15777:285:0||
19104|Frostsaber Tunic|15068||8170:12,15422:12,15407:1,14341:2|290|310|330||-|||
19106|Onyxia Scale Breastplate|15141||8170:40,15410:12,15416:60,14341:2|300|320|340||-|||
19107|Black Dragonscale Leggings|15052||8170:40,15416:60,12810:4,15407:1,14341:2|290|310|330||-|||
20648|Medium Leather|2319||2318:4|75|75|85||t|||
20649|Heavy Leather|4234||2319:5|125|125|135||t|||
20650|Thick Leather|4304||4234:6|175|175|180||t|||
20853|Corehound Boots|16982||17012:20,17010:6,17011:2,14341:2|295|315|335||-|||
20854|Molten Helm|16983||17012:15,17010:3,17011:6,14341:2|300|320|340||-|||
20855|Black Dragonscale Boots|16984||12810:6,15416:30,17010:4,17011:3,14341:2|300|320|340||-|||
21943|Gloves of the Greatfather|17721||4234:8,7067:4,4291:1|165|185|205||p|17722:165:0||
22331|Rugged Leather|8170||4304:6|225|225|225||t|||
22711|Shadowskin Gloves|18238||4304:6,7428:8,7971:2,4236:2,1210:4,8343:1|175|185|205||p|18239:175:0||
22727|Core Armor Kit|18251||17012:3,14341:2|300|320|340||p|18252:300:0||
22815|Gordok Ogre Suit|18258||8170:4,14048:2,18240:1,14341:1|275|285|295||-|||
22921|Girdle of Insight|18504||8170:12,12804:12,15407:2,14341:4|290|310|330||p|18514:290:0||
22922|Mongoose Boots|18506||8170:12,7082:6,11754:4,15407:2,14341:4|290|310|330||p|18515:290:0||
22923|Swift Flight Bracers|18508||8170:12,18512:8,15420:60,15407:4,14341:4|290|310|330||p|18516:290:0||
22926|Chromatic Cloak|18509||8170:30,12607:12,15416:30,15414:30,15407:5,14341:8|300|320|340||-|||
22927|Hide of the Wild|18510||8170:30,12803:12,7080:10,18512:8,15407:3,14341:8|300|320|340||-|||
22928|Shifting Cloak|18511||8170:30,7082:12,12753:4,12809:8,15407:4,14341:8|300|320|340||-|||
23190|Heavy Leather Ball|18662||4234:2,2321:1|125|125|135||p|18731:125:2000|Bombus Finespindle, Ironforge|Tamar, Orgrimmar
23399|Barbaric Bracers|18948||4234:8,4236:2,5498:4,4461:1,5637:4|130|155|175||p|18949:130:0||
23628|Heavy Timbermaw Belt|19043||8170:12,7076:3,12803:3,14341:1|265|285|305||p|19202:265:0||Meilosh, Felwood
23629|Heavy Timbermaw Boots|19048||8170:20,7076:6,12803:6,14341:1|295|300|320||p|19204:295:0||Meilosh, Felwood
23703|Might of the Timbermaw|19044||8170:30,12804:2,12803:4,15407:2,14341:2|265|285|305||p|19326:265:0||Meilosh, Felwood
23704|Timbermaw Brawlers|19049||12810:8,12804:6,12803:6,15407:2,14227:2|295|315|335||p|19327:295:0||Meilosh, Felwood
23705|Dawn Treaders|19052||8170:30,12809:2,7080:4,15407:2,14341:2|265|285|305||p|19328:265:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23706|Golden Mantle of the Dawn|19058||12810:8,12803:4,12809:4,15407:2,14341:2|295|315|335||p|19329:295:0,227895:300:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23707|Lava Belt|19149||17011:5,15407:4,14227:4|300|320|340||p|19330:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
23708|Chromatic Gauntlets|19157||17010:5,17011:2,17012:4,12607:4,15407:4,14227:4|300|320|340||-|||
23709|Corehound Belt|19162||17010:8,17012:12,12810:10,15407:4,14227:4|300|320|340||-|||
23710|Molten Belt|19163||17010:2,17011:7,7076:6,15407:4,14227:4|300|320|340||-|||
24121|Primal Batskin Jerkin|19685||19767:14,15407:5,12803:4,14341:4|300|320|340||p|19769:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24122|Primal Batskin Gloves|19686||19767:10,15407:4,12803:4,14341:3|300|320|340||p|19770:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24123|Primal Batskin Bracers|19687||19767:8,15407:3,12803:4,14341:3|300|320|340||p|19771:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24124|Blood Tiger Breastplate|19688||19768:35,19726:2,15407:3,14341:3|300|320|340||p|19772:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24125|Blood Tiger Shoulders|19689||19768:25,19726:2,15407:3,14341:3|300|320|340||p|19773:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24654|Blue Dragonscale Leggings|20295||8170:28,15415:36,15407:2,14341:2|300|310|330||-|||
24655|Green Dragonscale Gauntlets|20296||8170:20,15412:30,15407:1,14341:2|260|275|295||-|||
24703|Dreamscale Breastplate|20380||12810:12,20381:6,12803:4,15407:4,14227:6|300|320|340||-|||
24846|Spitfire Bracers|20481||20500:1,20498:20,7078:2|300|310|330||-|||
24847|Spitfire Gauntlets|20480||20500:2,20498:30,7078:2,15407:1|300|305|325||-|||
24848|Spitfire Breastplate|20479||20500:3,20498:40,7078:2,15407:2|300|310|330||-|||
24849|Sandstalker Bracers|20476||20501:1,20498:20,18512:2|300|310|330||-|||
24850|Sandstalker Gauntlets|20477||20501:2,20498:30,18512:2,15407:1|300|310|330||-|||
24851|Sandstalker Breastplate|20478||20501:3,20498:40,18512:2,15407:2|300|310|330||-|||
24940|Black Whelp Tunic|20575||2319:8,7286:8,4231:1,2321:2|75|100|125||p|20576:75:0||
26279|Stormshroud Gloves|21278||12810:6,7080:4,7082:4,15407:2,14227:2|290|310|330||-|||
28219|Polar Tunic|22661||22682:7,12810:16,7080:2,15407:4,14227:4|300|320|340||-|||
28220|Polar Gloves|22662||22682:5,12810:12,7080:2,15407:3,14227:4|300|320|340||-|||
28221|Polar Bracers|22663||22682:4,12810:12,7080:2,15407:2,14227:4|300|320|340||-|||
28222|Icy Scale Breastplate|22664||22682:7,15408:24,7080:2,15407:4,14227:4|300|320|340||-|||
28223|Icy Scale Gauntlets|22666||22682:5,15408:16,7080:2,15407:3,14227:4|300|320|340||-|||
28224|Icy Scale Bracers|22665||22682:4,15408:16,7080:2,15407:2,14227:4|300|320|340||-|||
28472|Bramblewood Helm|22759||12810:12,19726:2,12803:2,15407:2|300|320|340||-|||
28473|Bramblewood Boots|22760||12810:6,18512:2,12803:2,15407:2|300|320|340||-|||
28474|Bramblewood Belt|22761||12810:4,12803:2,15407:1|300|320|340||-|||
44953|Winter Boots|34086||2840:1,2997:1,8170:4,14341:1|285|0|0||p|34262:285:5000|Wulmort Jinglepocket, Ironforge|Penney Copperpinch, Orgrimmar
435819|Faintly Glowing Leather|213369||8172:1,213370:5|200|200|220||p|215367:200:0||
439118|Turtle Scale Gloves|217270||4304:6,8167:8,8343:1|205|225|245||p|217271:205:0||
1229432|Camp Tent|279978||2318:5|20|20|20||-|||
1254965|Forceful Rugged Armor Kit|252488||15564:1,11176:2,9206:2,249429:1,248824:1|235|235|255||p|252942:235:5500|Nioma, The Hinterlands|Jangdor Swiftstrider, Feralas
1254966|Mystic Rugged Armor Kit|252487||15564:1,11176:2,13444:2,249429:1,248824:1|235|235|255||p|252941:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254967|Pristine Scorpid Leggings|252606||8170:20,15408:40,12810:12,15407:4,249429:10,14341:2,248825:20|300|320|340||p|252940:300:0||
1254968|Black Dragonscale Helm|252605||8170:20,15416:40,12810:12,15407:4,249429:10,14341:2,248825:20|300|320|340||p|252939:300:0||
1254969|Blue Dragonscale Helm|252604||8170:20,15415:40,12810:12,15407:6,249429:10,14341:2,248825:20|300|320|340||p|252938:300:0||
1254970|Red Dragonscale Leggings|252603||8170:20,15414:40,12810:12,15407:4,249429:10,14341:2,248825:20|300|320|340||p|252937:300:0||
1254971|Charged Scorpid Boots|252602||8170:12,15408:14,14341:1,7069:2|280|300|320||p|252936:280:0||
1254972|Supple Scorpid Sabatons|252601||8170:20,15408:10,14341:1|280|300|320||p|252935:280:0||
1254973|Charged Scorpid Leggings|252600||8170:12,15408:14,14341:1,7069:2|270|290|310||p|252934:270:0||
1254974|Supple Scorpid Vest|252599||8170:20,15408:10,14341:1|270|290|310||p|252933:270:100000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1254975|Charged Scorpid Vest|252598||8170:6,15408:12,14341:1,7069:2|260|280|300||p|252932:260:0||
1254976|Supple Scorpid Helm|252597||8170:11,15408:10,14341:1|260|280|300||p|252931:260:0||
1254977|Charged Scorpid Gauntlets|252596||8170:4,15408:8,14341:1,7069:2|255|275|295||p|252930:255:0||
1254978|Supple Scorpid Belt|252595||8170:9,15408:6,14341:1|255|275|295||p|252929:255:0||
1254979|Heavy Scorpid Boots|252594||8170:6,15408:8,14341:1|255|275|295||p|252928:255:0||
1254980|Charged Scorpid Bracers|252593||8170:2,15408:4,14341:1,7069:2|255|275|295||p|252927:255:0||
1254981|Supple Scorpid Shoulders|252592||8170:9,15408:6,14341:1|255|275|295||p|252926:255:0||
1254982|Mender's Mail Belt|252591||8170:12,8172:4,249428:10,8343:2,5500:8,249427:5|250|270|290||p|252925:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254983|Skirmisher's Mail Belt|252590||8170:12,8172:4,249428:10,8343:2,3864:8,249427:5|250|270|290||p|252924:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254984|Skycaller's Mail Belt|252589||8170:12,8172:4,249428:10,8343:2,7070:3,249427:5|250|270|290||p|252923:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254985|Stalker's Mail Belt|252588||8170:12,8172:4,249428:10,8343:2,7069:3,249427:5|250|270|290||p|252922:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254986|Mender's Mail Gauntlets|252587||4304:16,8172:2,5500:4|250|255|255||p|252921:250:0||
1254987|Skirmisher's Mail Gauntlets|252586||4304:16,8172:2,3864:4|250|255|255||p|252920:250:0||
1254988|Skycaller's Mail Gauntlets|252585||4304:16,8172:2,7070:2|250|255|255||p|252919:250:0||
1254989|Stalker's Mail Gauntlets|252584||4304:16,8172:2,7069:2|250|255|255||p|252918:250:0||
1254990|Charged Scorpid Shoulders|252583||8170:4,15408:8,14341:1,7069:2|250|270|290||p|252917:250:0||
1254991|Supple Scorpid Bracers|252582||8170:7,15408:2,14341:1|250|270|290||p|252916:250:0||
1254992|Charged Scorpid Helm|252581||8170:4,15408:6,14341:1,7069:2|240|260|280||p|252915:240:0||
1254993|Supple Scorpid Leggings|252580||8170:9,15408:4,14341:1|240|260|280||p|252914:240:0||
1254994|Mender's Mail Sabatons|252579||4304:16,8172:2,249428:8,8343:2,5500:6,249427:4|235|255|275||p|252913:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254995|Skirmisher's Mail Sabatons|252578||4304:16,8172:2,249428:8,8343:2,3864:6,249427:4|235|255|275||p|252912:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254996|Skycaller's Mail Sabatons|252577||4304:16,8172:2,249428:8,8343:2,7070:2,249427:4|235|255|275||p|252911:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254997|Stalker's Mail Sabatons|252576||4304:16,8172:2,249428:8,8343:2,7069:2,249427:4|235|255|275||p|252910:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1254998|Charged Scorpid Belt|252575||8170:6,15408:6,14341:1|230|250|270||p|252909:230:0||
1254999|Supple Scorpid Boots|252574||8170:12,15408:4,14341:1|230|250|270||p|252908:230:0||
1255000|Mender's Mail Bracers|252573||4304:12,4236:4,249428:6,8343:2,5500:4,249427:3|225|220|240||p|252907:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255001|Skirmisher's Mail Bracers|252572||4304:12,4236:4,249428:6,8343:2,3864:4,249427:3|225|220|240||p|252906:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255002|Skycaller's Mail Bracers|252571||4304:12,4236:4,249428:6,8343:2,7070:1,249427:3|225|220|240||p|252905:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255003|Stalker's Mail Bracers|252570||4304:12,4236:4,249428:6,8343:2,7069:1,249427:3|225|220|240||p|252904:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255004|Mender's Mail Shoulders|252569||4304:10,4236:3,249428:4,4291:2,5500:3,249427:2|210|220|240||p|252903:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255005|Skirmisher's Mail Shoulders|252568||4304:10,4236:3,249428:4,4291:2,3864:3,249427:2|210|220|240||p|252902:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255006|Skycaller's Mail Shoulders|252567||4304:10,4236:3,249428:4,4291:2,7070:1,249427:2|210|220|240||p|252901:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255007|Stalker's Mail Shoulders|252566||4304:10,4236:3,249428:4,4291:2,7069:1,249427:2|210|220|240||p|252900:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255008|Mender's Mail Boots|252565||4234:8,4233:2,5500:2|200|205|205||p|252899:200:0||
1255009|Skirmisher's Mail Boots|252564||4234:8,4233:2,3864:2|200|205|205||p|252898:200:0||
1255010|Skycaller's Mail Boots|252563||4234:8,4233:2,7070:2|200|205|205||p|252897:200:0||
1255011|Stalker's Mail Boots|252562||4234:8,4233:2,7069:2|200|205|205||p|252896:200:0||
1255012|Ironfeather Leggings|252486||8170:20,15420:120,1529:4,15407:2,14341:4,249429:10,248825:20|300|320|340||p|252895:300:0||
1255013|Warbear Helm|252485||8170:20,15419:20,14341:4,15407:2,249429:10,248825:20|300|320|340||p|252894:300:0||
1255014|Timbermaw Tunic|252484||12810:6,12804:20,12803:20,249429:10,15407:4,14341:10,248825:20|300|320|340||p|252893:300:0||
1255015|Dawn Armor|252483||12810:6,12809:10,7080:20,249429:10,15407:4,14341:10,248825:20|300|320|340||p|252892:300:0||
1255016|Living Crown|252561||8170:20,12803:20,7080:20,249429:10,15407:4,14341:10,248825:20|300|320|340||p|252891:300:0||
1255017|Blue Suede Hat|252482||8170:16,14341:1,6260:4|280|300|320||p|252890:280:0||
1255018|Tooled Leather Pants|252560||8170:18,14341:1,6261:1,15407:1|280|300|320||p|252889:280:0||
1255019|Blue Suede Bracers|252559||8170:10,14341:1,6260:1|275|295|315||p|252888:275:0||
1255020|Tooled Leather Epaulets|252558||8170:12,14341:1,6261:1,15407:1|275|295|315||p|252887:275:0||
1255021|Blue Suede Belt|252481||8170:14,14341:1,6260:2|270|290|310||p|252886:270:0||
1255022|Tooled Leather Bracers|252557||8170:10,14341:1,6261:1|270|290|310||p|252885:270:0||
1255023|Wicked Leather Shoulders|252556||8170:12,14341:1,2325:1,15407:1|270|290|310||p|252884:270:0||
1255024|Blue Suede Armor|252480||8170:14,15407:2,14341:2,6260:4,15415:6|265|285|305||p|252883:265:0||
1255025|Tooled Leather Crown|252555||8170:14,14341:1,6261:1|265|285|305||p|252882:265:0||
1255026|Blue Suede Shoulders|252554||8170:10,14341:1,6260:2|260|280|300||p|252881:260:0||
1255027|Tooled Leather Gauntlets|252553||8170:10,14341:1,6261:1|260|280|300||p|252880:260:0||
1255028|Wicked Leather Boots|252479||8170:10,14341:1,2325:1|260|280|300||p|252879:260:0||
1255029|Blue Suede Pants|252478||8170:14,14341:1,6260:3,15407:1|255|275|295||p|252878:255:0||
1255030|Tooled Leather Armor|252552||8170:16,14341:1,6261:3,15407:2,13423:6|255|275|295||p|252877:255:100000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1255031|Mender's Leather Waistguard|252477||8170:12,8172:4,249428:10,8343:2,5500:8,249427:5|250|270|290||p|252876:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255032|Skycaller's Leather Waistguard|252476||8170:12,8172:4,249428:10,8343:2,7070:3,249427:5|250|270|290||p|252875:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255033|Warden's Leather Waistguard|252475||8170:12,8172:4,249428:10,8343:2,7067:3,249427:5|250|270|290||p|252874:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255034|Skulker's Leather Waistguard|252474||8170:12,8172:4,249428:10,8343:2,3182:8,249427:5|250|270|290||p|252873:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255035|Prowler's Leather Waistguard|252473||8170:12,8172:4,249428:10,8343:2,1529:8,249427:5|250|270|290||p|252872:250:6250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255036|Mender's Leather Gauntlets|252551||4304:16,8172:2,5500:4|250|255|255||p|252871:250:0||
1255037|Skycaller's Leather Gauntlets|252550||4304:16,8172:2,7070:2|250|255|255||p|252870:250:0||
1255038|Warden's Leather Gauntlets|252549||4304:16,8172:2,7067:2|250|255|255||p|252869:250:0||
1255039|Skulker's Leather Gauntlets|252548||4304:16,8172:2,3182:4|250|255|255||p|252868:250:0||
1255040|Prowler's Leather Gauntlets|252547||4304:16,8172:2,1529:4|250|255|255||p|252867:250:0||
1255041|Blue Suede Gloves|252546||8170:8,14341:1,6260:1|240|260|280||p|252866:240:0||
1255042|Tooled Leather Boots|252545||8170:8,14341:1,6261:1|240|260|280||p|252865:240:0||
1255043|Mender's Leather Boots|252472||4304:16,8172:2,249428:8,8343:2,5500:6,249427:4|235|255|275||p|252864:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255044|Skycaller's Leather Boots|252471||4304:16,8172:2,249428:8,8343:2,7070:2,249427:4|235|255|275||p|252863:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255045|Warden's Leather Boots|252470||4304:16,8172:2,249428:8,8343:2,7067:2,249427:4|235|255|275||p|252862:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255046|Skulker's Leather Boots|252469||4304:16,8172:2,249428:8,8343:2,3182:6,249427:4|235|255|275||p|252861:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255047|Prowler's Leather Boots|252468||4304:16,8172:2,249428:8,8343:2,1529:6,249427:4|235|255|275||p|252860:235:5875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255048|Blue Suede Shoes|252467||8170:8,14341:1,6260:1|235|255|275||p|252859:235:0||
1255049|Tooled Leather Belt|252544||8170:8,14341:1,6261:1|235|255|275||p|252858:235:0||
1255050|Mender's Leather Bracers|252543||4304:12,4236:4,249428:6,8343:2,5500:4,249427:3|225|245|265||p|252857:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255051|Skycaller's Leather Bracers|252542||4304:12,4236:4,249428:6,8343:2,7070:2,249427:3|225|245|265||p|252856:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255052|Warden's Leather Bracers|252541||4304:12,4236:4,249428:6,8343:2,7067:2,249427:3|225|245|265||p|252855:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255053|Skulker's Leather Bracers|252540||4304:12,4236:4,249428:6,8343:2,3182:4,249427:3|225|245|265||p|252854:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255054|Prowler's Leather Bracers|252539||4304:12,4236:4,249428:6,8343:2,1529:4,249427:3|225|245|265||p|252853:225:5625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255055|Mender's Leather Shoulders|252538||4304:10,4236:3,249428:4,4291:2,5500:3,249427:2|210|230|250||p|252852:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255056|Skycaller's Leather Shoulders|252537||4304:10,4236:3,249428:4,4291:2,7070:1,249427:2|210|230|250||p|252851:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255057|Warden's Leather Shoulders|252536||4304:10,4236:3,249428:4,4291:2,7067:1,249427:2|210|230|250||p|252850:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255058|Skulker's Leather Shoulders|252535||4304:10,4236:3,249428:4,4291:2,3182:3,249427:2|210|230|250||p|252849:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255059|Prowler's Leather Shoulders|252534||4304:10,4236:3,249428:4,4291:2,1529:3,249427:2|210|230|250||p|252848:210:5250|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255060|Mender's Leather Shoes|252533||4234:8,4233:2,5500:2|200|205|205||p|252847:200:0||
1255061|Skycaller's Leather Shoes|252532||4234:8,4233:2,7070:2|200|205|205||p|252846:200:0||
1255062|Warden's Leather Shoes|252466||4234:8,4233:2,7067:2|200|205|205||p|252845:200:0||
1255063|Skulker's Leather Shoes|252531||4234:8,4233:2,3182:2|200|205|205||p|252844:200:0||
1255064|Prowler's Leather Shoes|252465||4234:8,4233:2,1529:2|200|205|205||p|252843:200:0||
1255065|Mender's Leather Gloves|252530||4234:16,4236:2,249428:2,4291:2,5500:2,249427:1|175|195|215||p|252842:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255066|Skycaller's Leather Gloves|252529||4234:16,4236:2,249428:2,4291:2,7070:1,249427:1|175|195|215||p|252841:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255067|Skirmisher's Leather Gloves|252528||4234:16,4236:2,249428:2,4291:2,3864:2,249427:1|175|195|215||p|252840:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255068|Warden's Leather Gloves|252527||4234:16,4236:2,249428:2,4291:2,7067:1,249427:1|175|195|215||p|252839:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255069|Stalker's Leather Gloves|252526||4234:16,4236:2,249428:2,4291:2,7069:1,249427:1|175|195|215||p|252838:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255070|Skulker's Leather Gloves|252525||4234:16,4236:2,249428:2,4291:2,3182:2,249427:1|175|195|215||p|252837:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255071|Prowler's Leather Gloves|252524||4234:16,4236:2,249428:2,4291:2,1529:2,249427:1|175|195|215||p|252836:175:4375|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255073|Forceful Thick Armor Kit|252463||8173:1,11137:2,3391:2|185|205|225||p|252834:185:4625|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255074|Mystic Thick Armor Kit|252462||8173:1,11137:2,3827:2|185|205|225||p|252833:185:3500|Gorhak, Desolace|Gorhak, Desolace
1255075|Mender's Leather Belt|252523||4234:8,4233:2,5500:1|150|155|155||p|252832:150:2000|Granny Finespindle, Ironforge|
1255076|Skycaller's Leather Belt|252522||4234:8,4233:2,7070:1|150|155|155||p|252831:150:2000|Granny Finespindle, Ironforge|
1255077|Skirmisher's Leather Belt|252461||4234:8,4233:2,3864:1|150|155|155||p|252830:150:2000|Granny Finespindle, Ironforge|
1255078|Warden's Leather Belt|252460||4234:8,4233:2,7067:1|150|155|155||p|252829:150:2000|Granny Finespindle, Ironforge|
1255079|Stalker's Leather Belt|252521||4234:8,4233:2,7069:1|150|155|155||p|252828:150:2000|Granny Finespindle, Ironforge|
1255080|Skulker's Leather Belt|252520||4234:8,4233:2,3182:1|150|155|155||p|252827:150:2000|Granny Finespindle, Ironforge|
1255081|Prowler's Leather Belt|252459||4234:8,4233:2,1529:1|150|155|155||p|252826:150:2000|Granny Finespindle, Ironforge|
1255082|Wisdom's Leather Leggings|252519||2319:12,4233:4,249427:8,2321:3,5498:8|125|150|170||p|252825:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255083|Stormrider's Leather Kilt|252518||2319:12,4233:4,249427:8,2321:3,249409:1|125|150|170||p|252824:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255084|Totemic Leather Leggings|252458||2319:12,4233:4,249427:8,2321:3,249410:4|125|150|170||p|252823:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255085|Defender's Leather Kilt|252457||2319:12,4233:4,249427:8,2321:3,2458:8|125|150|170||p|252822:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255086|Trapper's Leather Legguards|252517||2319:12,4233:4,249427:8,2321:3,6470:8|125|150|170||p|252821:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255087|Brawler's Leather Legguards|252516||2319:12,4233:4,249427:8,2321:3,1210:8|125|150|170||p|252820:125:3125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255088|Wisdom's Leather Helm|252515||2319:12,4233:2,5498:3|125|130|130||p|252819:125:0||
1255089|Stormrider's Leather Helm|252514||2319:12,4233:2,249409:1|125|130|130||p|252818:125:0||
1255090|Totemic Leather Helm|252456||2319:12,4233:2,249410:3|125|130|130||p|252817:125:0||
1255091|Defender's Leather Helm|252455||2319:12,4233:2,2458:3|125|130|130||p|252816:125:0||
1255092|Trapper's Leather Helm|252513||2319:12,4233:2,6470:3|125|130|130||p|252815:125:0||
1255093|Brawler's Leather Helm|252512||2319:12,4233:2,1210:3|125|130|130||p|252814:125:0||
1255095|Forceful Heavy Armor Kit|252453||4265:1,11083:2,6662:2|135|155|175||p|252812:135:2000|Saenorion, Darnassus|Mahu, Thunder Bluff
1255096|Mystic Heavy Armor Kit|252452||4265:1,11083:2,3385:2|135|155|175||p|252811:135:2000|Saenorion, Darnassus|Mahu, Thunder Bluff
1255097|Wisdom's Leather Tunic|252511||2319:10,4233:3,249427:6,2321:3,5498:6|110|135|160||p|252810:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255098|Stormrider's Leather Tunic|252510||2319:10,4233:3,249427:6,2321:3,249409:1|110|135|160||p|252809:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255099|Totemic Leather Tunic|252451||2319:10,4233:3,249427:6,2321:3,249410:3|110|135|160||p|252808:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255100|Defender's Leather Tunic|252450||2319:10,4233:3,249427:6,2321:3,2458:6|110|135|160||p|252807:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255101|Trapper's Leather Tunic|252509||2319:10,4233:3,249427:6,2321:3,6470:6|110|135|160||p|252806:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255102|Brawler's Leather Tunic|252508||2319:10,4233:3,249427:6,2321:3,1210:6|110|135|160||p|252805:110:2750|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255103|Hillman's Leather Boots|252449||4233:1,2319:6,2321:1|110|135|160||p|252804:110:0||
1255104|Wisdom's Leather Hood|252507||2319:8,4233:2,249427:4,2321:2,5498:4|100|125|150||p|252803:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255105|Stormrider's Leather Hood|252506||2319:8,4233:2,249427:4,2321:2,249409:1|100|125|150||p|252802:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255106|Totemic Leather Hood|252448||2319:8,4233:2,249427:4,2321:2,249410:2|100|125|150||p|252801:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255107|Defender's Leather Hood|252447||2319:8,4233:2,249427:4,2321:2,2458:4|100|125|150||p|252800:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255108|Trapper's Leather Hood|252505||2319:8,4233:2,249427:4,2321:2,6470:4|100|125|150||p|252799:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255109|Brawler's Leather Hood|252504||2319:8,4233:2,249427:4,2321:2,1210:4|100|125|150||p|252798:100:2500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255110|Wisdom's Leather Pants|252503||2319:8,4231:4,5498:2|100|105|105||p|252797:100:0||
1255111|Stormrider's Leather Pants|252502||2319:8,4231:4,249409:1|100|105|105||p|252796:100:0||
1255112|Totemic Leather Pants|252446||2319:8,4231:4,249410:2|100|105|105||p|252795:100:0||
1255113|Defender's Leather Pants|252445||2319:8,4231:4,2458:2|100|105|105||p|252794:100:0||
1255114|Trapper's Leather Pants|252501||2319:8,4231:4,6470:2|100|105|105||p|252793:100:0||
1255115|Brawler's Leather Pants|252500||2319:8,4231:4,1210:2|100|105|105||p|252792:100:0||
1255116|Wisdom's Leather Boots|252444||2318:14,4231:4,249427:3,2321:1,5498:3|85|110|135||p|252791:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255117|Stormrider's Leather Boots|252443||2318:14,4231:4,249427:3,2321:1,249409:1|85|110|135||p|252790:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255118|Totemic Leather Boots|252442||2318:14,4231:4,249427:3,2321:1,249410:2|85|110|135||p|252789:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255119|Defender's Leather Boots|252441||2318:14,4231:4,249427:3,2321:1,2458:3|85|110|135||p|252788:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255120|Trapper's Leather Boots|252440||2318:14,4231:4,249427:3,2321:1,6470:3|85|110|135||p|252787:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255121|Brawler's Leather Boots|252439||2318:14,4231:4,249427:3,2321:1,1210:3|85|110|135||p|252786:85:2125|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255123|Forceful Medium Armor Kit|252437||2313:1,10940:2,2454:2|80|95|110||p|252784:80:500|Saenorion, Darnassus|Mahu, Thunder Bluff
1255124|Mystic Medium Armor Kit|252436||2313:1,10940:2,2455:2|80|95|110||p|252783:80:500|Saenorion, Darnassus|Mahu, Thunder Bluff
1255125|Wisdom's Leather Gloves|252499||2318:12,4231:3,249427:2,2321:1,5498:2|75|100|125||p|252782:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255126|Stormrider's Leather Gloves|252498||2318:12,4231:3,249427:2,2321:1,249409:1|75|100|125||p|252781:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255127|Totemic Leather Gloves|252497||2318:12,4231:3,249427:2,2321:1,249410:1|75|100|125||p|252780:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255128|Defender's Leather Gloves|252496||2318:12,4231:3,249427:2,2321:1,2458:2|75|100|125||p|252779:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255129|Trapper's Leather Gloves|252495||2318:12,4231:3,249427:2,2321:1,6470:2|75|100|125||p|252778:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255130|Brawler's Leather Gloves|252494||2318:12,4231:3,249427:2,2321:1,1210:2|75|100|125||p|252777:75:1875|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255131|Wisdom's Leather Armor|252493||2318:16,4231:2,5498:1|75|80|80||p|252776:75:0||
1255132|Stormrider's Leather Armor|252492||2318:16,4231:2,249409:1|75|80|80||p|252775:75:0||
1255133|Totemic Leather Armor|252435||2318:16,4231:2,249410:1|75|80|80||p|252774:75:0||
1255134|Defender's Leather Armor|252434||2318:16,4231:2,2458:1|75|80|80||p|252773:75:0||
1255135|Trapper's Leather Armor|252491||2318:16,4231:2,6470:1|75|80|80||p|252772:75:0||
1255136|Brawler's Leather Armor|252490||2318:16,4231:2,1210:1|75|80|80||p|252771:75:0||
1255137|Wisdom's Leather Belt|252433||2318:10,4231:2,249427:2,2320:1,5498:1|60|90|120||p|252770:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255138|Stormrider's Leather Belt|252432||2318:10,4231:2,249427:2,2320:1,249409:1|60|90|120||p|252769:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255139|Totemic Leather Belt|252431||2318:10,4231:2,249427:2,2320:1,249410:1|60|90|120||p|252768:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255140|Defender's Leather Belt|252430||2318:10,4231:2,249427:2,2320:1,2458:1|60|90|120||p|252767:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255141|Trapper's Leather Belt|252429||2318:10,4231:2,249427:2,2320:1,6470:1|60|90|120||p|252766:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255142|Brawler's Leather Belt|252428||2318:10,4231:2,249427:2,2320:1,1210:1|60|90|120||p|252765:60:1500|Daniel Stitchsong, Three Corners, Redridge Mountains|Pawani, The Barrens
1255143|Moonglow Boots|252427||2318:12,4231:2,5498:1|35|40|40||p|252764:35:500|Granny Finespindle, Ironforge|
1255144|Murloc Scale Shoes|252426||2318:12,4231:2,5784:4|35|40|40||p|252763:35:500|Granny Finespindle, Ironforge|
1255145|Dark Leather Boots|252425||2318:24,4231:2,4340:1|35|40|40||p|252762:35:500|Granny Finespindle, Ironforge|
1255146|Black Whelp Slippers|252424||2318:12,4231:2,7286:2|35|40|40||p|252761:35:500|Granny Finespindle, Ironforge|
1263031|Tanning Rack|279941||2319:5,2321:3,4470:2|125|125|125||p|273096:125:0||
1263079|Sewing Machine|279945||273130:1,8170:5,14341:1|300|300|300||p|273121:300:0||
1277783|Drums of Glory|266149||266142:1,15407:12,8170:48|300|315|315||p|266136:300:0||
1292920|Grovekeeper Trousers|273884||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273952:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292921|Grovekeeper Grips|273885||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273953:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292923|Grovekeeper Shoulderpads|273886||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273954:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292924|Grovekeeper Stompers|273887||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273955:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292925|Grovekeeper Kilt|273888||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273956:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292926|Grovekeeper Mitts|273889||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273957:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292927|Grovekeeper Mantle|273890||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273958:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292928|Grovekeeper Sandals|273891||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273959:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292929|Grovekeeper Legguards|273892||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273960:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292930|Grovekeeper Handguards|273893||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273961:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292931|Grovekeeper Pauldrons|273894||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273962:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292932|Grovekeeper Boots|273895||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273963:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292933|Grovekeeper Leggings|273896||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273964:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292934|Grovekeeper Gauntlets|273897||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273965:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292935|Grovekeeper Spaulders|273898||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273966:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292936|Grovekeeper Treads|273899||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273967:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292937|Wildstalker's Legguards|273900||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273968:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292938|Wildstalker's Gauntlets|273901||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273969:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292939|Wildstalker's Spaulders|273902||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273970:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292940|Wildstalker's Greaves|273903||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273971:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292965|Grimstitch Pants|273928||274030:5,15407:4,248825:24,14341:8|300|320|330||p|273996:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292966|Grimstitch Gloves|273929||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273997:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292967|Grimstitch Spaulders|273930||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273998:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292968|Grimstitch Boots|273931||274030:3,15407:2,248825:18,14341:8|300|320|330||p|273999:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292969|Spiritcaller Leggings|273932||274030:5,15407:4,248825:24,14341:8|300|320|330||p|274000:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292970|Spiritcaller Grips|273933||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274001:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292971|Spiritcaller Spaulders|273934||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274002:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292972|Spiritcaller Treads|273935||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274003:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292973|Spiritcaller Pants|273936||274030:5,15407:4,248825:24,14341:8|300|320|330||p|274004:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292974|Spiritcaller Gauntlets|273937||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274005:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292975|Spiritcaller Epaulets|273938||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274006:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292976|Spiritcaller Greaves|273939||274030:3,15407:2,248825:18,14341:8|300|320|330||p|274007:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1294289|Centaur Hoofwarmers|274490||4304:12,8343:2|165|170|180||p|274491:165:5000|Gorhak, Desolace|Gorhak, Desolace
1297126|Bileblister Claws|275610||8170:12,12810:3,7082:3,14341:6|285|290|295||p|275586:285:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297127|Bileblister Girdle|275611||8170:18,12810:3,7082:3,14341:6|290|295|300||p|275587:290:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297128|Bileblister Boots|275612||8170:15,12810:3,7082:3,14341:6|295|295|300||p|275588:295:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297129|Hivethrasher's Claws|275613||8170:12,12810:3,7076:3,14341:6|285|290|295||p|275589:285:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297130|Hivethrasher's Girdle|275614||8170:18,12810:3,7076:3,14341:6|290|295|300||p|275590:290:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297131|Hivethrasher's Boots|275615||8170:15,12810:3,7076:3,14341:6|295|295|300||p|275591:295:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297132|Scalegut Clenchers|275616||15408:5,12810:3,7078:3,14341:6|285|290|295||p|275592:285:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297133|Scalegut Belt|275617||15408:7,12810:3,7078:3,14341:6|290|295|300||p|275593:290:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297134|Scalegut Treaders|275618||15408:6,12810:3,7078:3,14341:6|295|295|300||p|275594:295:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297135|Broodwatcher's Clenchers|275619||15408:5,12810:3,7080:3,14341:6|285|290|295||p|275595:285:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297136|Broodwatcher's Belt|275620||15408:7,12810:3,7080:3,14341:6|290|295|300||p|275596:290:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1297137|Broodwatcher's Treaders|275621||15408:6,12810:3,7080:3,14341:6|295|295|300||p|275597:295:0|Aendel Windspear, Silithus|Aendel Windspear, Silithus
1299914|Spiritcaller Kilt|276538||274030:5,15407:4,248825:24,14341:8|300|320|330||p|276542:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1299915|Spiritcaller Gloves|276539||274030:3,15407:2,248825:18,14341:8|300|320|330||p|276543:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1299916|Spiritcaller Mantle|276540||274030:3,15407:2,248825:18,14341:8|300|320|330||p|276544:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1299917|Spiritcaller Boots|276541||274030:3,15407:2,248825:18,14341:8|300|320|330||p|276545:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1301427|Cloudy Gustwoven Harness|276998||2318:7,4231:1,2320:2|60|65|70||p|276934:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301428|Cloudy Gustwoven Bracers|276999||2318:4,2320:3|50|55|60||p|276935:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301429|Cloudy Gustwoven Gloves|277000||2318:6,2320:4|55|60|65||p|276936:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301430|Cloudy Gustwoven Belt|277001||2318:5,2320:3|50|55|60||p|276937:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301431|Cloudy Gustwoven Trousers|277002||2318:7,2320:2|60|65|70||p|276938:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301432|Cloudy Gustwoven Boots|277003||2318:6,2320:3|55|60|65||p|276939:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301433|Cloudy Windraveled Jerkin|277004||2318:7,4231:1,2320:2|60|65|70||p|276940:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301434|Cloudy Windraveled Armguards|277005||2318:4,2320:3|50|55|60||p|276941:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301435|Cloudy Windraveled Mitts|277006||2318:6,2320:4|55|60|65||p|276942:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301436|Cloudy Windraveled Strap|277007||2318:5,2320:3|50|55|60||p|276943:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301437|Cloudy Windraveled Pants|277008||2318:7,2320:2|60|65|70||p|276944:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301438|Cloudy Windraveled Footwraps|277009||2318:6,2320:3|55|60|65||p|276945:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301451|Azure Gustwoven Harness|277022||2318:7,4231:1,2320:2|60|65|70||p|276958:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301452|Azure Gustwoven Bracers|277023||2318:4,2320:3|50|55|60||p|276959:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301453|Azure Gustwoven Gloves|277024||2318:6,2320:4|55|60|65||p|276960:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301454|Azure Gustwoven Belt|277025||2318:5,2320:3|50|55|60||p|276961:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301455|Azure Gustwoven Trousers|277026||2318:7,2320:2|60|65|70||p|276962:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301456|Azure Gustwoven Boots|277027||2318:6,2320:3|55|60|65||p|276963:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301457|Azure Windraveled Jerkin|277028||2318:7,4231:1,2320:2|60|65|70||p|276964:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301458|Azure Windraveled Armguards|277029||2318:4,2320:3|50|55|60||p|276965:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301459|Azure Windraveled Mitts|277030||2318:6,2320:4|55|60|65||p|276966:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301460|Azure Windraveled Strap|277031||2318:5,2320:3|50|55|60||p|276967:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301461|Azure Windraveled Pants|277032||2318:7,2320:2|60|65|70||p|276968:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301462|Azure Windraveled Footwraps|277033||2318:6,2320:3|55|60|65||p|276969:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301528|Cloudy Gustwoven Hood|277042||4234:15,4236:3,8343:1,2324:8|175|185|190||p|276978:175:0||Sutara Plainstalker, Mulgore
1301529|Cloudy Gustwoven Spaulders|277043||4234:12,4236:2,8343:1,2324:6|175|185|190||p|276979:175:0||Sutara Plainstalker, Mulgore
1301530|Cloudy Windraveled Cover|277044||4234:15,4236:3,8343:1,2324:8|175|185|190||p|276980:175:0||Sutara Plainstalker, Mulgore
1301531|Cloudy Windraveled Drapes|277045||4234:12,4236:2,8343:1,2324:6|175|185|190||p|276981:175:0||Sutara Plainstalker, Mulgore
1301536|Azure Gustwoven Hood|277050||4234:15,4236:3,8343:1,6260:4|175|185|190||p|276986:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1301537|Azure Gustwoven Spaulders|277051||4234:12,4236:2,8343:1,6260:3|175|185|190||p|276987:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1301538|Azure Windraveled Cover|277052||4234:15,4236:3,8343:1,6260:4|175|185|190||p|276988:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1301539|Azure Windraveled Drapes|277053||4234:12,4236:2,8343:1,6260:3|175|185|190||p|276989:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1302604|Light Leather Reagent Bag|277715||2318:8,4231:1,2320:3|30|40|50||p|277716:30:150|Saenorion, Darnassus|
1306526|Elderwild Waistcord|279252||274030:2,248824:1,248825:12|300|310|325||p|279301:300:0||
1306527|Outlaw's Collar|279253||274030:3,248824:2,248825:22|300|310|325||p|279302:300:0||
1306528|Elderwild Pants|279254||274030:3,248824:2,248825:18|300|310|325||p|279303:300:0||
1306529|Eternity Pauldrons|279255||274030:2,248824:1,248825:12|300|310|325||p|279304:300:0||
1306530|Tranquil Wristguards|279256||274030:1,248824:1,248825:10|300|310|325||p|279305:300:0||
1306531|Mourning Handguards|279257||274030:2,248824:1,248825:12|300|310|325||p|279306:300:0||
1306532|Wild Leather Armor Kit|279258||248825:22,14341:3|300|310|325||p|279307:300:0||
]==],
["Mining"] = [==[
2657|Smelt Copper|2840||2770:1|1|25|70||t|||
2658|Smelt Silver|2842||2775:1|75|100|125||t|||
2659|Smelt Bronze|2841|2|2840:1,3576:1|65|65|115||t|||
3304|Smelt Tin|3576||2771:1|65|50|75||t|||
3307|Smelt Iron|3575||2772:1|125|130|140||t|||
3308|Smelt Gold|3577||2776:1|155|170|185||t|||
3569|Smelt Steel|3859||3575:1,3857:1|165|165|165||t|||
10097|Smelt Mithril|3860||3858:1|175|175|175||t|||
10098|Smelt Truesilver|6037||7911:1|230|230|230||t|||
14891|Smelt Dark Iron|11371||11370:8|230|230|230||-|||
16153|Smelt Thorium|12359||10620:1|250|250|250||t|||
22967|Smelt Elementium|17771||18562:1,12360:10,17010:1,18567:3|0|310|320||-|||
1230161|Lodestone|279960||2835:1,2840:1|20|20|20||-|||
1249637|Smelt Azerothium|249726||249426:2,3857:1|275|275|275||t|||
1262975|Rock Garden|279948||2838:2,2772:1,2842:1|140|140|140||p|273097:140:0||
1263071|Molten Foundry|279952||12359:5,12365:2,6037:1|300|300|300||p|273122:300:0||
1306126|Smelt Heavy Thorium|251291||248815:1|300|300|315||t|||
]==],
["Poisons"] = [==[
2835|Deadly Poison|2892||5173:1,3372:1|0|175|225||-|||
2837|Deadly Poison II|2893||5173:2,3372:1|0|215|265||-|||
3420|Crippling Poison|3775||2930:1,3371:1|0|125|175||-|||
3421|Crippling Poison II|3776||8923:3,8925:1|0|275|325||-|||
5763|Mind-numbing Poison|5237||2928:1,2930:1,3371:1|0|150|200||-|||
6510|Blinding Powder|5530|3|3818:1|0|170|220||-|||
8681|Instant Poison|6947||2928:1,3371:1|0|125|175||-|||
8687|Instant Poison II|6949||2928:3,3372:1|0|165|215||-|||
8691|Instant Poison III|6950||8924:1,3372:1|0|205|255||-|||
8694|Mind-numbing Poison II|6951||2928:4,2930:4,3372:1|0|215|265||-|||
11341|Instant Poison IV|8926||8924:2,8925:1|0|245|295||-|||
11342|Instant Poison V|8927||8924:3,8925:1|0|285|335||-|||
11343|Instant Poison VI|8928||8924:4,8925:1|0|325|375||-|||
11357|Deadly Poison III|8984||5173:3,8925:1|0|255|305||-|||
11358|Deadly Poison IV|8985||5173:5,8925:1|0|295|345||-|||
11400|Mind-numbing Poison III|9186||8924:2,8923:2,8925:1|0|285|335||-|||
13220|Wound Poison|10918||2930:1,5173:1,3372:1|0|185|235||-|||
13228|Wound Poison II|10920||2930:1,5173:2,3372:1|0|225|275||-|||
13229|Wound Poison III|10921||8923:1,5173:2,8925:1|0|265|315||-|||
13230|Wound Poison IV|10922||8923:2,5173:2,8925:1|0|305|355||-|||
25347|Deadly Poison V|20844||5173:7,8925:1|0|300|350||-|||
439500|Sebacious Poison|217345||8923:4,8925:1|0|300|350||-|||
439503|Atrophic Poison|217347||8924:7,8925:1|0|300|350||-|||
439505|Numbing Poison|217346||8924:3,8925:1,8923:1|0|300|350||-|||
458822|Occult Poison I|226374||5173:5,8925:1,8923:5|0|295|345||-|||
1214168|Occult Poison II|234444||5173:7,8925:1|0|300|350||-|||
]==],
["Tailoring"] = [==[
2385|Brown Linen Vest|2568||2996:1,2320:1|10|45|70||t|||
2386|Linen Boots|2569||2996:3,2320:1,2318:1|40|65|100||t|||
2387|Linen Cloak|2570||2996:1,2320:1|1|35|60||t|||
2389|Red Linen Robe|2572||2996:3,2320:2,2604:2|25|50|85||p|2598:25:0||
2392|Red Linen Shirt|2575||2996:2,2320:1,2604:1|25|50|85||t|||
2393|White Linen Shirt|2576||2996:1,2320:1,2324:1|1|35|60||t|||
2394|Blue Linen Shirt|2577||2996:2,2320:1,6260:1|25|50|85||t|||
2395|Barbaric Linen Vest|2578||2996:4,2318:1,2321:1|40|65|100||t|||
2396|Green Linen Shirt|2579||2996:3,2321:1,2605:1|40|65|100||t|||
2397|Reinforced Linen Cape|2580||2996:2,2320:3|35|60|95||t|||
2399|Green Woolen Vest|2582||2997:2,2321:2,2605:1|60|85|120||t|||
2401|Woolen Boots|2583||2997:4,2321:2,2318:2|70|95|130||t|||
2402|Woolen Cape|2584||2997:1,2321:1|55|80|115||t|||
2403|Gray Woolen Robe|2585||2997:4,2321:3,4340:1|80|105|140||p|2601:80:0||
2406|Gray Woolen Shirt|2587||2997:2,2321:1,4340:1|80|90|110||t|||
2963|Bolt of Linen Cloth|2996||2589:2|1|25|50||t|||
2964|Bolt of Woolen Cloth|2997||2592:3|55|70|85||t|||
3755|Linen Bag|4238||2996:3,2320:3|1|30|65||t|||
3757|Woolen Bag|4240||2997:3,2321:1|50|75|110||t|||
3758|Green Woolen Bag|4241||2997:5,2605:1,2321:1|75|100|135||p|4292:75:0||
3813|Small Silk Pack|4245||4305:3,4234:2,2321:3|125|145|175||t|||
3839|Bolt of Silk Cloth|4305||4306:4|100|110|120||t|||
3840|Heavy Linen Gloves|4307||2996:2,2320:1|25|50|85||t|||
3841|Green Linen Bracers|4308||2996:3,2320:2,2605:1|35|60|95||t|||
3842|Handstitched Linen Britches|4309||2996:4,2321:2|45|70|105||t|||
3843|Heavy Woolen Gloves|4310||2997:3,2321:1|60|85|120||t|||
3844|Heavy Woolen Cloak|4311||2997:3,2321:2,5498:2|80|105|140||p|4346:80:0||
3845|Soft-soled Linen Boots|4312||2996:5,2318:2,2321:1|55|80|115||t|||
3847|Red Woolen Boots|4313||2997:4,2318:2,2321:1,2604:2|75|80|115||p|4345:75:0||
3848|Double-stitched Woolen Shoulders|4314||2997:3,2321:2|85|110|145||t|||
3849|Reinforced Woolen Shoulders|4315||2997:6,2319:2,2321:2|95|120|155||p|4347:95:0||
3850|Heavy Woolen Pants|4316||2997:5,2321:4|85|110|145||t|||
3851|Phoenix Pants|4317||2997:6,5500:1,2321:3|100|125|160||p|4349:100:0||
3852|Gloves of Meditation|4318||2997:4,2321:3,3383:1|105|125|155||t|||
3854|Azure Silk Gloves|4319||4305:3,4234:2,6260:2,2321:2|120|140|170||p|7114:120:1000|Wenna Silkbeard, Wetlands|Kireena, Desolace
3855|Spidersilk Boots|4320||4305:2,2319:4,3182:4,5500:1|100|125|160||t|||
3856|Spider Silk Slippers|4321||4305:3,3182:1,2321:2|115|135|160||p|4350:115:0||
3857|Enchanter's Cowl|4322||4305:3,2321:2,4337:2|130|150|180||p|14630:130:1000|Xizk Goodstitch, Stranglethorn Vale|Xizk Goodstitch, Stranglethorn Vale
3858|Shadow Hood|4323||4305:4,4291:1,3824:1|135|155|185||p|4351:135:0||
3859|Azure Silk Vest|4324||4305:5,6260:4|125|145|175||t|||
3860|Boots of the Enchanter|4325||4305:4,4291:1,4337:2|140|160|190||p|4352:140:0||
3861|Long Silken Cloak|4326||4305:4,3827:1,4291:1|150|170|200||t|||
3862|Icy Cloak|4327||4339:3,4291:2,3829:1,4337:2|165|185|215||p|4355:165:0||
3863|Spider Belt|4328||4305:4,4337:2,7071:1|145|165|195||p|4353:145:0||
3864|Star Belt|4329||4339:4,4234:4,3864:1,7071:1,4291:1|165|185|215||p|4356:165:0||
3865|Bolt of Mageweave|4339||4338:5|140|145|150||t|||
3866|Stylish Red Shirt|4330||2997:3,2604:2,2321:1|85|110|145||t|||
3868|Phoenix Gloves|4331||2997:4,5500:1,2321:4,2324:2|100|125|160||p|4348:100:0||
3869|Bright Yellow Shirt|4332||4305:1,4341:1,2321:1|110|120|130||p|14627:110:800|Danielle Zipstitch, Duskwood|
3870|Dark Silk Shirt|4333||4305:2,4340:2,2321:1|120|130|140||p|6401:120:1100|Sheri Zipstitch, Duskwood|Mallen Swain, Hillsbrad Foothills
3871|Formal White Shirt|4334||4305:3,2324:2,2321:1|135|145|155||t|||
3872|Rich Purple Silk Shirt|4335||4305:4,4342:1,4291:1|150|160|170||p|4354:150:0||
3873|Black Swashbuckler's Shirt|4336||4305:5,2325:1,4291:1|165|175|185||p|10728:165:1500|Narkk, Stranglethorn Vale|Narkk, Stranglethorn Vale
3914|Brown Linen Pants|4343||2996:2,2320:1|25|50|85||t|||
3915|Brown Linen Shirt|4344||2996:1,2320:1|1|35|60||t|||
6521|Pearl-clasped Cloak|5542||2997:3,2321:2,5498:1|70|95|130||t|||
6686|Red Linen Bag|5762||2996:4,2321:1,2604:1|50|75|110||p|5771:50:200|Gina MacGregor, Westfall|Mahu, Thunder Bluff
6688|Red Woolen Bag|5763||2997:5,2604:1,2321:1|90|115|150||p|5772:90:500|Amy Davenport, Redridge Mountains|Mahu, Thunder Bluff
6690|Lesser Wizard's Robe|5766||4305:2,2321:2,3182:2|110|130|160||t|||
6692|Robes of Arcana|5770||4305:4,2321:2,3182:2|125|145|175||p|5773:125:0||
6693|Green Silk Pack|5764||4305:5,4234:3,2321:3,2605:1|140|160|190||p|5774:140:0||
6695|Black Silk Pack|5765||4305:6,2325:1,2321:4|150|170|200||p|5775:150:0||
7623|Brown Linen Robe|6238||2996:3,2320:1|25|50|85||t|||
7624|White Linen Robe|6241||2996:3,2320:1,2324:1|25|50|85||t|||
7629|Red Linen Vest|6239||2996:3,2320:1,2604:1|35|60|95||p|6271:35:0||
7630|Blue Linen Vest|6240||2996:3,2320:1,6260:1|35|60|95||p|6270:35:200|Tharynn Bouden, Elwynn Forest|Borya, The Drag, Orgrimmar
7633|Blue Linen Robe|6242||2996:4,2320:2,6260:2|45|70|105||p|6272:45:300|Elynna, Darnassus|Ranik, The Barrens
7636|Green Woolen Robe|6243||2997:3,2321:2,2605:1|90|90|125||-|||
7639|Blue Overalls|6263||2997:4,2321:2,6260:2|75|100|135||p|6274:75:400|Gina MacGregor, Westfall|Mallen Swain, Hillsbrad Foothills
7643|Greater Adept's Robe|6264||2997:5,2321:3,2604:3|90|115|150||p|6275:90:800|Rann Flamespinner, Loch Modan|Ranik, The Barrens
7892|Stylish Blue Shirt|6384||2997:4,6260:2,4340:1,2321:1|95|120|155||p|6390:95:0||
7893|Stylish Green Shirt|6385||2997:4,2605:2,4340:1,2321:1|95|120|155||p|6391:95:0||
8465|Simple Dress|6786||2996:2,2320:1,6260:1,2324:1|25|50|85||t|||
8467|White Woolen Dress|6787||2997:3,2324:4,2321:1|85|110|145||t|||
8483|White Swashbuckler's Shirt|6795||4305:3,2324:2,4291:1|125|135|145||t|||
8489|Red Swashbuckler's Shirt|6796||4305:3,2604:2,4291:1|140|150|160||t|||
8758|Azure Silk Pants|7046||4305:4,6260:2,2321:3|115|135|165||t|||
8760|Azure Silk Hood|7048||4305:2,6260:2,2321:1|120|130|140||t|||
8762|Silk Headband|7050||4305:3,2321:2|125|135|145||t|||
8764|Earthen Vest|7051||4305:3,7067:1,2321:2|135|155|185||t|||
8766|Azure Silk Belt|7052||4305:4,7070:1,6260:2,2321:2,7071:1|140|160|190||t|||
8770|Robe of Power|7054||4339:2,7067:2,7070:2,7068:2,7069:2,4291:2|155|175|205||t|||
8772|Crimson Silk Belt|7055||4305:4,7071:1,2604:2,4291:1|140|160|190||t|||
8774|Green Silken Shoulders|7057||4305:5,4291:2|145|165|195||t|||
8776|Linen Belt|7026||2996:1,2320:1|15|50|85||t|||
8778|Boots of Darkness|7027||4305:3,2319:2,6048:1,2321:2|140|135|165||-|||
8780|Hands of Darkness|7047||4305:3,4234:2,6048:2,2321:2|120|140|170||p|7092:120:0||
8782|Truefaith Gloves|7049||4305:3,4234:2,929:4,2321:1|125|145|175||p|7091:125:0||
8784|Green Silk Armor|7065||4305:5,2605:2,4291:1|130|150|180||p|7090:130:0||
8786|Azure Silk Cloak|7053||4305:3,6260:2,2321:2|140|160|190||p|7089:140:1500|Brienna Starglow, Feralas|Jun'ha, Arathi Highlands
8789|Crimson Silk Cloak|7056||4305:5,2604:2,6371:2,4291:1|145|165|195||p|7087:145:1200|Xizk Goodstitch, Stranglethorn Vale|Xizk Goodstitch, Stranglethorn Vale
8791|Crimson Silk Vest|7058||4305:4,2604:2,2321:2|150|170|190||t|||
8793|Crimson Silk Shoulders|7059||4305:5,6371:2,2604:2,4291:2|155|175|205||p|7084:155:0||
8795|Azure Shoulders|7060||4305:6,7072:2,6260:2,4291:2|155|175|205||p|7085:155:0||
8797|Earthen Silk Belt|7061||4305:5,7067:4,4234:4,7071:1,4291:2|160|180|210||p|7086:160:0||
8799|Crimson Silk Pantaloons|7062||4305:4,2604:2,4291:2|160|180|200||t|||
8802|Crimson Silk Robe|7063||4305:8,7068:4,3827:2,2604:4,4291:1|170|185|215||p|7088:170:5000|Vizzklick, Tanaris|Vizzklick, Tanaris
8804|Crimson Silk Gloves|7064||4305:6,7068:2,6371:2,4304:2,2604:4,4291:2|175|190|220||t|||
12044|Simple Linen Pants|10045||2996:1,2320:1|1|40|60||t|||
12045|Simple Linen Boots|10046||2996:2,2318:1,2320:1|20|50|85||t|||
12046|Simple Kilt|10047||2996:4,2321:1|50|75|110||t|||
12047|Colorful Kilt|10048||2997:5,2604:3,2321:1|70|95|130||p|10316:70:0||
12048|Black Mageweave Vest|9998||4339:2,4291:3|170|185|215||t|||
12049|Black Mageweave Leggings|9999||4339:2,4291:3|170|185|215||t|||
12050|Black Mageweave Robe|10001||4339:3,8343:1|175|190|220||t|||
12052|Shadoweave Pants|10002||4339:3,10285:2,8343:1|210|190|220||-|||
12053|Black Mageweave Gloves|10003||4339:2,8343:2|180|195|225||t|||
12055|Shadoweave Robe|10004||4339:3,10285:2,8343:1|215|195|225||-|||
12056|Red Mageweave Vest|10007||4339:3,2604:2,8343:1|180|195|225||p|10300:180:0||
12059|White Bandit Mask|10008||4339:1,2324:1,8343:1|180|185|195||p|10301:180:0||
12060|Red Mageweave Pants|10009||4339:3,2604:2,8343:1|180|195|225||p|10302:180:0||
12061|Orange Mageweave Shirt|10056||4339:1,6261:1,8343:1|180|185|195||t|||
12062|Stormcloth Pants|10010||4339:4,7079:2,8343:2|185|200|230||p|254681:185:0||
12063|Stormcloth Gloves|10011||4339:3,7079:2,8343:2|185|200|230||p|254682:185:6875|Gorhak, Desolace|Gorhak, Desolace
12064|Orange Martial Shirt|10052||4339:2,6261:2,8343:1|185|190|200||p|10311:185:3000|Elynna, Darnassus|Mahu, Thunder Bluff
12065|Mageweave Bag|10050||4339:4,4291:2|190|205|235||t|||
12066|Red Mageweave Gloves|10018||4339:3,2604:2,8343:2|190|205|235||p|10312:190:0||
12067|Dreamweave Gloves|10019||4339:4,8153:4,10286:2,8343:2|190|205|235||t|||
12068|Stormcloth Vest|10020||4339:5,7079:3,8343:2|190|205|235||p|254683:190:0||
12069|Cindercloth Robe|10042||4339:5,7077:2,8343:2|190|205|235||t|||
12070|Dreamweave Vest|10021||4339:6,8153:6,10286:2,8343:2|190|205|235||t|||
12071|Shadoweave Gloves|10023||4339:5,10285:5,8343:2|225|205|235||-|||
12072|Black Mageweave Headband|10024||4339:3,8343:2|230|205|235||t|||
12073|Black Mageweave Boots|10026||4339:3,8343:2,4304:2|230|205|235||t|||
12074|Black Mageweave Shoulders|10027||4339:3,8343:2|230|205|235||t|||
12075|Lavender Mageweave Shirt|10054||4339:2,4342:2,8343:2|190|195|205||p|10314:190:4000|Outfitter Eric, Ironforge|Borya, The Drag, Orgrimmar
12076|Shadoweave Shoulders|10028||4339:5,10285:4,8343:2|235|210|240||-|||
12077|Simple Black Dress|10053||4339:3,2325:1,8343:1,2324:1|235|200|210||t|||
12078|Red Mageweave Shoulders|10029||4339:4,2604:2,8343:3|195|210|240||p|10315:195:0||
12079|Red Mageweave Bag|10051||4339:5,2604:2,8343:2|235|210|240||t|||
12080|Pink Mageweave Shirt|10055||4339:3,10290:1,8343:1|195|200|210||p|10317:195:4000|Outfitter Eric, Ironforge|Borya, The Drag, Orgrimmar
12081|Admiral's Hat|10030||4339:3,4589:6,8343:2|200|215|245||p|10318:200:0||
12082|Shadoweave Boots|10031||4339:6,10285:6,8343:3,4304:2|240|215|245||-|||
12083|Stormcloth Headband|10032||4339:4,7079:4,8343:2|200|215|245||p|254684:200:0||
12084|Red Mageweave Headband|10033||4339:4,2604:2,8343:2|200|215|245||p|10320:200:0||
12085|Tuxedo Shirt|10034||4339:4,8343:2|200|205|215||p|10321:200:4500|Outfitter Eric, Ironforge|Millie Gregorian, Undercity
12086|Shadoweave Mask|10025||4339:2,10285:8,8343:2|200|215|245||p|10463:200:0||
12087|Stormcloth Shoulders|10038||4339:5,7079:6,8343:3|200|215|245||p|254685:200:0||
12088|Cindercloth Boots|10044||4339:5,7077:1,8343:3,4304:2|245|215|245||t|||
12089|Tuxedo Pants|10035||4339:4,8343:3|140|205|215||p|10323:140:4500|Outfitter Eric, Ironforge|Millie Gregorian, Undercity
12090|Stormcloth Boots|10039||4339:6,7079:6,8343:3,4304:2|205|220|250||p|254686:205:0||
12091|White Wedding Dress|10040||4339:5,8343:3,2324:1|140|145|155||p|10325:140:10000|Alexandra Bolero, Stormwind City|Mahu, Thunder Bluff
12092|Dreamweave Circlet|10041||4339:8,8153:4,10286:2,8343:3,6037:1,1529:1|250|220|250||t|||
12093|Tuxedo Jacket|10036||4339:5,8343:3|140|155|185||p|10326:140:5000|Outfitter Eric, Ironforge|Millie Gregorian, Undercity
18401|Bolt of Runecloth|14048||14047:5|250|210|215||t|||
18402|Runecloth Belt|13856||14048:3,14341:1|255|225|255||t|||
18403|Frostweave Tunic|13869||14048:5,7079:2,14341:1|210|225|255||p|14466:210:0||
18404|Frostweave Robe|13868||14048:5,7079:2,14341:1|210|225|255||p|14467:210:0||
18405|Runecloth Bag|14046||14048:5,8170:2,14341:1|215|230|260||p|14468:215:0||
18406|Runecloth Robe|13858||14048:5,14227:1,14341:1|215|230|260||p|14469:215:12000|Darnall, Moonglade|Darnall, Moonglade
18407|Runecloth Tunic|13857||14048:5,14227:1,14341:1|215|230|260||p|14470:215:0||
18408|Cindercloth Vest|14042||14048:5,7077:3,14341:1|215|230|260||p|14471:215:0||
18409|Runecloth Cloak|13860||14048:4,14227:1,14341:1|220|240|270||p|14472:220:12000|Darnall, Moonglade|Darnall, Moonglade
18410|Ghostweave Belt|14143||14048:3,9210:2,14227:1,14341:1|220|235|265||p|14473:220:0||
18411|Frostweave Gloves|13870||14048:3,7080:1,14341:1|215|230|260||p|14474:215:0||
18412|Cindercloth Gloves|14043||14048:4,7077:3,14341:1|225|240|270||p|14476:225:0||
18413|Ghostweave Gloves|14142||14048:4,9210:2,14227:1,14341:1|225|240|270||p|14477:225:0||
18414|Brightcloth Robe|14100||14048:5,3577:2,14341:1|225|240|270||p|14478:225:0||
18415|Brightcloth Gloves|14101||14048:4,3577:2,14341:1|225|240|270||p|14479:225:0||
18416|Ghostweave Vest|14141||14048:6,9210:4,14227:1,14341:1|225|240|270||p|14480:225:0||
18417|Runecloth Gloves|13863||14048:4,8170:4,14341:1|230|245|275||p|14481:230:0||
18418|Cindercloth Cloak|14044||14048:5,7078:1,14341:1|230|245|275||p|14482:230:0||
18419|Felcloth Pants|14107||14048:5,14256:4,14341:1|230|245|275||p|14483:230:16000|Lorelae Wintersong, Moonglade|Lorelae Wintersong, Moonglade
18420|Brightcloth Cloak|14103||14048:4,3577:2,14341:1|230|245|275||p|14484:230:0||
18421|Wizardweave Leggings|14132||14048:6,11176:1,14341:1|230|245|275||p|14485:230:0||
18422|Cloak of Fire|14134||14048:6,7078:4,7077:4,7068:4,14341:1|235|250|280||p|14486:235:0||
18423|Runecloth Boots|13864||14048:4,14227:2,8170:4,14341:1|235|250|280||p|14488:235:0||
18424|Frostweave Pants|13871||14048:6,7080:1,14341:1|235|250|280||p|14489:235:0||
18434|Cindercloth Pants|14045||14048:6,7078:1,14341:1|235|250|280||p|14490:235:0||
18436|Robe of Winter Night|14136||14048:10,14256:12,12808:4,7080:4,14341:1|245|260|290||p|14493:245:0||
18437|Felcloth Boots|14108||14048:6,14256:4,8170:4,14341:1|240|255|285||p|14492:240:0||
18438|Runecloth Pants|13865||14048:6,14227:2,14341:1|240|255|285||p|14491:240:0||
18439|Brightcloth Pants|14104||14048:6,3577:4,14227:1,14341:1|245|260|290||p|14494:245:0||
18440|Mooncloth Leggings|14137||14048:6,14342:4,14341:1|245|270|300||p|14497:245:0||
18441|Ghostweave Pants|14144||14048:6,9210:4,14341:1|245|260|290||p|14495:245:0||
18442|Felcloth Hood|14111||14048:5,14256:4,14341:1|245|260|290||p|14496:245:0||
18444|Runecloth Headband|13866||14048:4,14227:2,14341:1|250|265|295||p|14498:250:0||
18445|Mooncloth Bag|14155||14048:4,14342:1,14341:1,249431:10,249430:2,249409:4|255|270|300||p|14499:255:0||
18446|Wizardweave Robe|14128||14048:8,11176:2,14341:1|255|270|300||p|14500:255:0||
18447|Mooncloth Vest|14138||14048:6,14342:4,14341:1|270|285|315||p|14501:270:0||
18448|Mooncloth Shoulders|14139||14048:5,14342:5,14341:1|275|290|320||p|14507:275:0||
18449|Runecloth Shoulders|13867||14048:7,14227:2,8170:4,14341:1|260|275|305||p|14504:260:0||
18450|Wizardweave Turban|14130||14048:6,11176:4,7910:1,14341:1|260|275|305||p|14505:260:0||
18451|Felcloth Robe|14106||14048:8,14256:8,12662:4,14341:2|260|275|305||p|14506:260:0||
18452|Mooncloth Circlet|14140||14048:4,14342:6,12800:1,12810:2,14341:2|280|295|325||p|14509:280:0||
18453|Felcloth Shoulders|14112||14048:7,14256:6,12662:4,8170:4,14341:2|265|280|310||p|14508:265:0||
18454|Gloves of Spell Mastery|14146||14048:10,14342:8,9210:8,13926:4,12364:4,12810:6,14341:2,249431:10|295|310|340||p|14511:295:0||
18455|Bottomless Bag|14156||14048:8,14342:12,14344:2,249429:5,249428:5,249431:8,14341:2|300|315|345||p|14510:300:0||
18456|Truefaith Vestments|14154||14048:12,14342:8,12811:2,13926:2,9210:8,14341:2,249431:10|295|310|340||p|14512:295:0||
18457|Robe of the Archmage|14152||14048:12,7078:8,7082:8,7076:8,7080:8,14341:2,249431:10|295|310|340||p|14513:295:0||
18458|Robe of the Void|14153||14048:12,12662:20,14256:40,7078:8,12808:8,14341:2,249431:10|295|310|340||p|14514:295:0||
18560|Mooncloth|14342||14256:2|230|270|300||c|||
19435|Mooncloth Boots|15802||14048:6,14342:4,7971:2,14341:1|290|285|315||-|||
20848|Flarecore Mantle|16980||14048:12,17010:4,17011:4,12810:6,14341:2|300|315|345||p|17017:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
20849|Flarecore Gloves|16979||14048:8,17010:6,7078:4,12810:2,14341:2|300|315|345||p|17018:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
21945|Green Holiday Shirt|17723||4305:5,2605:4,4291:1|155|165|175||p|17724:155:0||
22759|Flarecore Wraps|18263||14342:6,17010:8,7078:2,12810:6,14341:4|300|320|350||p|18265:300:0||
22813|Gordok Ogre Suit|18258||14048:2,8170:4,18240:1,14341:1|275|285|295||-|||
22866|Belt of the Archmage|18405||14048:16,9210:8,14342:8,7080:10,7078:10,14344:4,14341:6,249431:10|295|310|340||p|18414:295:0||
22867|Felcloth Gloves|18407||14048:12,14256:20,12662:6,12808:8,14341:2|280|295|325||p|18415:280:0||
22868|Inferno Gloves|18408||14048:12,7078:10,7910:2,14341:2|280|295|325||p|18416:280:0||
22869|Mooncloth Gloves|18409||14048:12,14342:6,13926:2,14341:2|280|295|325||p|18417:280:0||
22870|Cloak of Warding|18413||14048:12,12809:4,12360:1,14341:2|280|295|325||p|18418:280:0||
22902|Mooncloth Robe|18486||14048:6,14342:4,13926:2,14341:2|275|290|320||p|18487:275:40000|Shen'dralar Provisioner, Dire Maul|Shen'dralar Provisioner, Dire Maul
23662|Wisdom of the Timbermaw|19047||14048:8,7076:3,12803:3,14227:2|255|270|300||p|19215:255:0||Meilosh, Felwood
23663|Mantle of the Timbermaw|19050||14342:5,7076:5,12803:5,14227:2|290|305|334||p|19218:290:0||Meilosh, Felwood
23664|Argent Boots|19056||14048:6,12810:4,13926:2,12809:2,14227:2|255|270|300||p|19216:255:0,227896:290:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23665|Argent Shoulders|19059||14342:5,12809:2,14227:2|290|305|335||p|19217:290:0,227897:300:0|Argent Quartermaster Hasana, Tirisfal Glades|Argent Quartermaster Hasana, Tirisfal Glades
23666|Flarecore Robe|19156||14342:10,17010:2,17011:3,7078:6,14227:4|300|315|345||p|19219:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
23667|Flarecore Leggings|19165||14342:8,17010:5,17011:3,7078:10,14227:4|300|315|345||p|19220:300:0|Lokhtos Darkbargainer, Blackrock Depths|Lokhtos Darkbargainer, Blackrock Depths
24091|Bloodvine Vest|19682||14342:3,19726:5,12804:4,14048:4,14227:2|300|315|345||p|19764:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24092|Bloodvine Leggings|19683||14342:4,19726:4,12804:4,14048:4,14227:2|300|315|345||p|19765:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24093|Bloodvine Boots|19684||14342:3,19726:3,12810:4,14048:4,14227:4|300|315|345||p|19766:300:0|Rin'wosho the Trader, Stranglethorn Vale|Rin'wosho the Trader, Stranglethorn Vale
24901|Runed Stygian Leggings|20538||14048:6,20520:8,14256:6,14227:2|285|300|330||p|20546:285:0||
24902|Runed Stygian Belt|20539||14048:2,20520:6,14256:2,12810:2,14227:2|285|300|330||p|20548:285:0||
24903|Runed Stygian Boots|20537||14048:4,20520:6,14256:4,12810:2,14227:2|285|300|330||p|20547:285:0||
26085|Soul Pouch|21340||14048:6,8170:4,7972:2,14341:1|215|230|260||p|21358:215:12000|Vizzklick, Tanaris|Vizzklick, Tanaris
26086|Felcloth Bag|21341||14256:12,12810:6,20520:2,14227:4|285|260|290||-|||
26087|Core Felcloth Bag|21342||14256:20,17012:16,19726:8,7078:4,14227:4|300|315|345||p|21371:300:0||
26403|Festival Dress|21154||14048:4,4625:2,2604:2,14341:1|205|220|250||p|21722:205:5000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
26407|Festival Suit|21542||14048:4,4625:2,2604:2,14341:1|205|220|250||p|21723:205:5000|Fariel Starsong, Moonglade|Fariel Starsong, Moonglade
27658|Enchanted Mageweave Pouch|22246||4339:4,11137:4,8343:2|190|205|235||p|22307:190:6000|Kania, Silithus|Kania, Silithus
27659|Enchanted Runecloth Bag|22248||14048:5,16203:2,14341:2|230|245|275||p|22308:230:20000|Kania, Silithus|Kania, Silithus
27660|Big Bag of Enchantment|22249||14048:6,14344:4,12810:4,14227:4|255|270|300||p|22309:255:0||
27724|Cenarion Herb Bag|22251||14048:5,8831:10,11040:8,14341:2|230|245|275||p|22310:230:0|Mishta, Silithus|Mishta, Silithus
27725|Satchel of Cenarius|22252||14048:6,14342:2,13468:1,14227:4|255|270|300||p|22312:255:0|Mishta, Silithus|Mishta, Silithus
28205|Glacial Gloves|22654||22682:5,14048:4,7080:4,14227:4|300|315|345||-|||
28207|Glacial Vest|22652||22682:7,14048:8,7080:6,14227:8|300|315|345||-|||
28208|Glacial Cloak|22658||22682:5,14048:4,7080:2,14227:4|300|315|345||-|||
28209|Glacial Wrists|22655||22682:4,14048:2,7080:2,14227:4|300|315|345||-|||
28210|Gaea's Embrace|22660||19726:1,14342:2,12803:4,14227:4|300|315|345||p|22683:300:0|Mishta, Silithus|Mishta, Silithus
28480|Sylvan Vest|22756||14048:4,19726:2,12803:2,14227:2|300|315|345||p|22774:300:0|Mishta, Silithus|Mishta, Silithus
28481|Sylvan Crown|22757||14048:4,14342:2,12803:2,14227:2|300|315|345||p|22773:300:0|Mishta, Silithus|Mishta, Silithus
28482|Sylvan Shoulders|22758||14048:2,12803:4,14227:2|300|315|345||p|22772:300:0|Mishta, Silithus|Mishta, Silithus
44950|Green Winter Clothes|34087||14048:4,2997:1,2605:2,14341:1|250|250|255||p|34261:250:5000||Penney Copperpinch, Orgrimmar
44958|Red Winter Clothes|34085||14048:4,2997:1,2604:2,14341:1|250|250|255||p|34319:250:5000|Wulmort Jinglepocket, Ironforge|
428424|Phoenix Bindings|210781||2997:6,814:2,2321:2|125|125|150||p|211247:125:0||
435827|Hyperconductive Arcano-Filament|213379||4339:2,213378:5,8343:5|200|200|220||p|215368:200:0||
435841|Invoker's Cord|215366||4305:3,1210:1,2321:1,4340:1|150|170|200||p|215369:150:0||
435848|Invoker's Mantle|215365||4305:4,4340:4,2321:1,6260:4|150|170|200||p|215370:150:0||
461727|Leather-Reinforced Runecloth Bag|227844||14048:5,8170:2,14341:1,15407:1|300|315|345||p|228121:300:0||
1227723|Crusader's Knapsack|239147||12811:1,14048:14,2604:8,14227:3|250|260|265||p|239149:250:0||
1227724|Crimson Dawnwoven Bag|239148||12938:1,14048:24,2604:4,12808:2,12811:2|290|300|305||p|239150:290:0||
1229504|Faction Banner|279972||2996:1,2320:1|20|20|20||-|||
1257013|Linen Reagent Bag|253664||2996:6,2320:6|5|30|65||p|253665:5:150|Dani'ill, Darnassus|Borya, The Drag, Orgrimmar
1257017|Woolen Reagent Bag|253667||2997:3,2321:1,249409:1|70|75|110||p|253668:70:250|Dani'ill, Darnassus|Borya, The Drag, Orgrimmar
1257368|Novice Arcanist's Sash|253885||2996:8,2321:2,2455:2|50|55|55||p|253886:50:0||
1257369|Novice Ardent's Sash|253887||2996:8,2321:2,118:2|50|55|55||p|253888:50:0||
1257370|Pristine Boots|253889||2997:8,2321:2,249409:2,249427:1|60|85|120||p|253890:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257371|Silky Boots|253891||2997:8,2321:2,249409:2,3182:1|60|85|120||p|253892:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257372|Flame Boots|253893||2997:8,2321:2,249409:2,6371:1|60|85|120||p|253894:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257373|Shadow Boots|253895||2997:8,2321:2,249409:2,1210:1|60|85|120||p|253896:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257374|Pearly Boots|253897||2997:8,2321:2,249409:2,5498:1|60|85|120||p|253898:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257375|Shining Boots|253899||2997:8,2321:2,249409:2,249391:1|60|85|120||p|253900:60:1500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257376|Filigreed Pristine Gown|253901||2997:8,2321:4,249409:1,249427:2|75|80|80||p|253902:75:0||
1257377|Filigreed Silky Gown|253903||2997:8,2321:4,249409:1,3182:2|75|80|80||p|253904:75:0||
1257378|Filigreed Flame Gown|253905||2997:8,2321:4,249409:1,6371:2|75|80|80||p|253906:75:0||
1257379|Filigreed Shadow Gown|253907||2997:8,2321:4,249409:1,1210:2|75|80|80||p|253908:75:0||
1257380|Filigreed Pearly Gown|253909||2997:8,2321:4,249409:1,5498:2|75|80|80||p|253910:75:0||
1257381|Filigreed Shining Gown|253911||2997:8,2321:4,249409:1,249391:2|75|80|80||p|253912:75:0||
1257382|Pristine Gloves|253913||2997:6,2321:4,249409:2,249427:2|75|100|135||p|253914:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257383|Silky Gloves|253915||2997:6,2321:4,249409:2,3182:2|75|100|135||p|253916:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257384|Flame Gloves|253917||2997:6,2321:4,249409:2,6371:2|75|100|135||p|253918:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257385|Shadow Gloves|253919||2997:6,2321:4,249409:2,1210:2|75|100|135||p|253920:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257386|Pearly Gloves|253921||2997:6,2321:4,249409:2,5498:2|75|100|135||p|253922:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257387|Shining Gloves|253923||2997:6,2321:4,249409:2,249391:2|75|100|135||p|253924:75:1875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257388|Pristine Sash|253925||4305:4,2321:4,249409:2,249427:3|85|110|145||p|253926:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257389|Silky Sash|253927||4305:4,2321:4,249409:2,3182:3|85|110|145||p|253928:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257390|Flame Sash|253929||4305:4,2321:4,249409:2,6371:3|85|110|145||p|253930:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257391|Shadow Sash|253931||4305:4,2321:4,249409:2,1210:3|85|110|145||p|253932:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257392|Pearly Sash|253933||4305:4,2321:4,249409:2,5498:3|85|110|145||p|253934:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257393|Shining Sash|253935||4305:4,2321:4,249409:2,249391:3|85|110|145||p|253936:85:2125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257394|Filigreed Pristine Leggings|253937||4305:8,2321:4,249409:1,249427:4|100|105|105||p|253938:100:0||
1257395|Filigreed Silky Leggings|253939||4305:8,2321:4,249409:1,3182:4|100|105|105||p|253940:100:0||
1257396|Filigreed Flame Leggings|253941||4305:8,2321:4,249409:1,6371:4|100|105|105||p|253942:100:0||
1257397|Filigreed Shadow Leggings|253943||4305:8,2321:4,249409:1,1210:4|100|105|105||p|253944:100:0||
1257398|Filigreed Pearly Leggings|253945||4305:8,2321:4,249409:1,5498:4|100|105|105||p|253946:100:0||
1257399|Filigreed Shining Leggings|253947||4305:8,2321:4,249409:1,249391:4|100|105|105||p|253948:100:0||
1257400|Pristine Circlet|253949||4305:6,4291:2,249409:2,249427:4,2842:1,11082:0|100|125|160||p|253950:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257401|Silky Circlet|253951||4305:6,4291:2,249409:2,3182:4,2842:1,11082:0|100|125|160||p|253952:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257402|Flame Circlet|253953||4305:6,4291:2,249409:2,6371:4,2842:1,11082:0|100|125|160||p|253954:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257403|Shadow Circlet|253955||4305:6,4291:2,249409:2,1210:4,2842:1,11082:0|100|125|160||p|253956:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257404|Pearly Circlet|253957||4305:6,4291:2,249409:2,5498:4,2842:1,11082:0|100|125|160||p|253958:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257405|Shining Circlet|253959||4305:6,4291:2,249409:2,249391:4,2842:1,11082:0|100|125|160||p|253960:100:2500|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257406|Pristine Gown|253961||4305:6,4291:2,249409:4,249427:6,2842:2,11082:0|110|130|160||p|253962:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257407|Silky Gown|253963||4305:6,4291:2,249409:4,3182:6,2842:2,11082:0|110|130|160||p|253964:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257408|Flame Gown|253965||4305:6,4291:2,249409:4,6371:6,2842:2,11082:0|110|130|160||p|253966:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257409|Shadow Gown|253967||4305:6,4291:2,249409:4,1210:6,2842:2,11082:0|110|130|160||p|253968:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257410|Pearly Gown|253969||4305:6,4291:2,249409:4,5498:6,2842:2,11082:0|110|130|160||p|253970:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257411|Shining Gown|253971||4305:6,4291:2,249409:4,249391:6,2842:2,11082:0|110|130|160||p|253972:110:2750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257412|Silk Reagent Bag|253973||4305:3,4234:2,2321:3,249409:3|125|135|140||p|253974:125:1000|Gorhak, Desolace|Gorhak, Desolace
1257413|Filigreed Pristine Circlet|253975||4305:8,2321:4,249409:1,249427:6|125|130|130||p|253976:125:0||
1257414|Filigreed Silky Circlet|253977||4305:8,2321:4,249409:1,3182:6|125|130|130||p|253978:125:0||
1257415|Filigreed Flame Circlet|253979||4305:8,2321:4,249409:1,6371:6|125|130|130||p|253980:125:0||
1257416|Filigreed Shadow Circlet|253981||4305:8,2321:4,249409:1,1210:6|125|130|130||p|253982:125:0||
1257417|Filigreed Pearly Circlet|253983||4305:8,2321:4,249409:1,5498:6|125|130|130||p|253984:125:0||
1257418|Filigreed Shining Circlet|253985||4305:8,2321:4,249409:1,249391:6|125|130|130||p|253986:125:0||
1257419|Pristine Leggings|253987||4305:8,2321:3,249409:4,249427:8,2842:2,11082:0|125|145|175||p|253988:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257420|Silky Leggings|253989||4305:8,2321:3,249409:4,3182:8,2842:2,11082:0|125|145|175||p|253990:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257421|Flame Leggings|253991||4305:8,2321:3,249409:4,6371:8,2842:2,11082:0|125|145|175||p|253992:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257422|Shadow Leggings|253993||4305:8,2321:3,249409:4,1210:8,2842:2,11082:0|125|145|175||p|253994:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257423|Pearly Leggings|253995||4305:8,2321:3,249409:4,5498:8,2842:2,11082:0|125|145|175||p|253996:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257424|Shining Leggings|253997||4305:8,2321:3,249409:4,249391:8,2842:2,11082:0|125|145|175||p|253998:125:3125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257425|Earthen Leggings|253999||4305:4,7067:1,2321:2|140|160|190||p|254000:140:0||
1257426|Gilded Slippers|254001||4339:8,8343:4,249430:1,249409:1,3577:1|140|145|145||p|254002:140:0||
1257427|Frothing Slippers|254003||4339:8,8343:4,249430:1,249409:1,7079:1|140|145|145||p|254004:140:0||
1257428|Fiery Slippers|254005||4339:8,8343:4,249430:2,249409:1,7077:2|140|145|145||p|254006:140:0||
1257429|Black Slippers|254007||4339:8,8343:4,249430:1,249409:1,7971:2|140|145|145||p|254008:140:0||
1257430|Golden Slippers|254009||4339:8,8343:4,249430:1,249409:1,13926:1|140|145|145||p|254010:140:0||
1257431|Radiant Slippers|254011||4339:8,8343:4,249430:1,249409:1,11178:1|140|145|145||p|254012:140:0||
1257432|Earthen Silk Slippers|254013||4305:4,7067:1,2321:2,4234:2|145|165|195||p|254014:145:0||
1257433|Earthen Silk Hood|254015||4305:4,7067:2,2321:2|150|170|200||p|254016:150:0||
1257434|Earthen Silk Gloves|254017||4305:5,7067:2,4291:2|160|180|210||p|254018:160:0||
1257435|Earthen Silk Cuffs|254019||4305:4,7067:1,4291:1|165|185|215||p|254020:165:0||
1257436|Gilded Handwraps|254021||4339:6,8343:4,249430:2,249409:1,3577:4|165|185|215||p|254022:165:0||
1257437|Frothing Handwraps|254023||4339:6,8343:4,249430:2,249409:1,7079:2|165|185|215||p|254024:165:4125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257438|Fiery Handwraps|254025||4339:6,8343:4,249430:2,249409:1,7077:2|165|185|215||p|254026:165:4125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257439|Black Handwraps|254027||4339:6,8343:4,249430:2,249409:1,7971:2|165|185|215||p|254028:165:4125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257440|Golden Handwraps|254029||4339:6,8343:4,249430:2,249409:1,13926:1|165|185|215||p|254030:165:4125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257441|Radiant Handwraps|254031||4339:6,8343:4,249430:2,249409:1,11178:2|165|185|215||p|254032:165:4125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257442|Earthen Silk Shoulders|254033||4305:6,7067:2,4291:3|170|185|215||p|254034:170:0||
1257443|Mageweave Reagent Bag|254035||4339:2,8343:2,249430:1,249409:1|190|205|215||p|254036:190:4750|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257444|Gilded Cord|254037||4339:8,8343:4,249430:3,249409:2,3577:6|190|195|195||p|254038:190:0||
1257445|Frothing Cord|254039||4339:8,8343:4,249430:3,249409:2,7079:6|190|195|195||p|254040:190:0||
1257446|Fiery Cord|254041||4339:8,8343:4,249430:3,249409:2,7077:6|190|195|195||p|254042:190:0||
1257447|Black Cord|254043||4339:8,8343:4,249430:3,249409:2,7971:6|190|195|195||p|254044:190:0||
1257448|Golden Cord|254045||4339:8,8343:4,249430:3,249409:2,13926:1|190|195|195||p|254046:190:0||
1257449|Radiant Cord|254047||4339:8,8343:4,249430:3,249409:2,11178:2|190|195|195||p|254048:190:0||
1257450|Nethergeld Shoulders|254049||4339:8,8343:3,249430:2,249409:2,3577:4,11175:0|195|210|240||p|254050:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257451|Netherfroth Shoulders|254051||4339:8,8343:3,249430:2,249409:2,7079:4,11175:0|195|210|240||p|254052:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257452|Netherflame Shoulders|254053||4339:8,8343:3,249430:2,249409:2,7077:4,11175:0|195|210|240||p|254054:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257453|Netherpearl Shoulders|254055||4339:8,8343:3,249430:2,249409:2,7971:4,11175:0|195|210|240||p|254056:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257454|Nethershine Shoulders|254057||4339:8,8343:3,249430:2,249409:2,13926:1,11175:0|195|210|240||p|254058:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257455|Netherlight Shoulders|254059||4339:8,8343:3,249430:2,249409:2,11178:2,11175:0|195|210|240||p|254060:195:4875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257456|Nethergeld Cuffs|254061||4339:10,8343:3,249430:4,249409:2,3577:6,11175:0|205|220|250||p|254062:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257457|Netherfroth Cuffs|254063||4339:10,8343:3,249430:4,249409:2,7079:6,11175:0|205|220|250||p|254064:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257458|Netherflame Cuffs|254065||4339:10,8343:3,249430:4,249409:2,7077:6,11175:0|205|220|250||p|254066:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257459|Netherpearl Cuffs|254067||4339:10,8343:3,249430:4,249409:2,7971:6,11175:0|205|220|250||p|254068:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257460|Nethershine Cuffs|254069||4339:10,8343:3,249430:4,249409:2,13926:1,11175:0|205|220|250||p|254070:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257461|Netherlight Cuffs|254071||4339:10,8343:3,249430:4,249409:2,11178:2,11175:0|205|220|250||p|254072:205:5125|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257462|Ghostweave Cord|254073||14048:4,9210:1,14227:1,14341:1|215|230|260||p|254074:215:0||
1257463|Earthenweave Gloves|254075||14048:6,7076:1,14341:1|215|230|260||p|254076:215:0||
1257464|Earthenweave Cord|254077||14048:4,7076:2,14341:1|215|230|260||p|254078:215:0||
1257465|Runecloth Reagent Bag|254079||14048:4,8170:2,14341:1,249431:1|215|230|260||p|254080:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257466|Gilded Waistcord|254081||14048:4,8343:4,249430:4,249409:4,3577:6|215|230|260||p|254082:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257467|Frothing Waistcord|254083||14048:4,8343:4,249430:4,249409:4,7079:6|215|230|260||p|254084:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257468|Fiery Waistcord|254085||14048:4,8343:4,249430:4,249409:4,7077:6|215|230|260||p|254086:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257469|Black Waistcord|254087||14048:4,8343:4,249430:4,249409:4,7971:6|215|230|260||p|254088:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257470|Golden Waistcord|254089||14048:4,8343:4,249430:4,249409:4,13926:2|215|230|260||p|254090:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257471|Radiant Waistcord|254091||14048:4,8343:4,249430:4,249409:4,11178:2|215|230|260||p|254092:215:5375|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257472|Earthenweave Boots|254093||14048:4,7076:2,8170:2,14341:1|225|240|270||p|254094:225:0||
1257473|Gilded Gloves|254095||14048:8,8343:4,249430:2,249409:2,3577:2|235|240|240||p|254096:235:0||
1257474|Frothing Gloves|254097||14048:8,8343:4,249430:2,249409:2,7079:2|235|240|240||p|254098:235:0||
1257475|Fiery Gloves|254099||14048:8,8343:4,249430:2,249409:2,7077:4|235|240|240||p|254100:235:0||
1257476|Black Gloves|254101||14048:8,8343:4,249430:2,249409:2,7971:4|235|240|240||p|254102:235:0||
1257477|Golden Gloves|254103||14048:8,8343:4,249430:2,249409:2,13926:1|235|240|240||p|254104:235:0||
1257478|Radiant Gloves|254105||14048:8,8343:4,249430:2,249409:2,11178:1|235|240|240||p|254106:235:0||
1257479|Gilded Sandals|254107||14048:6,8343:4,249430:6,249409:4,3577:6,249427:4|235|250|280||p|254108:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257480|Frothing Sandals|254109||14048:6,8343:4,249430:6,249409:4,7079:6,249427:4|235|250|280||p|254110:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257481|Fiery Sandals|254111||14048:6,8343:4,249430:6,249409:4,7077:6,249427:4|235|250|280||p|254112:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257482|Black Sandals|254113||14048:6,8343:4,249430:6,249409:4,7971:6,249427:4|235|250|280||p|254114:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257483|Golden Sandals|254115||14048:6,8343:4,249430:6,249409:4,13926:2,249427:4|235|250|280||p|254116:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257484|Radiant Sandals|254117||14048:6,8343:4,249430:6,249409:4,11178:2,249427:4|235|250|280||p|254118:235:5875|Mivin Shadowweave, Three Corners, Redridge Mountains|Jim'bek, The Barrens
1257485|Earthenweave Mantle|254119||14048:6,7076:1,14341:1|240|255|285||p|254120:240:0||
1257486|Earthenweave Vest|254121||14048:8,7076:1,14341:1|250|265|295||p|254122:250:0||
1257487|Runecloth Cuffs|254123||14048:5,14227:1,14341:1|250|265|295||p|254124:250:100000|Pexmit, Mount Hyjal|Pexmit, Mount Hyjal
1257488|Earthenweave Leggings|254125||14048:6,7076:2,14341:1|245|260|290||p|254126:245:0||
1257489|Ghostweave Mantle|254127||14048:5,9210:3,14227:1,14341:1|250|265|295||p|254128:250:0||
1257490|Ghostweave Boots|254129||14048:4,9210:2,14227:1,8170:2,14341:1|255|265|295||p|254130:255:0||
1257491|Earthenweave Cuffs|254131||14048:5,7076:1,14341:1|255|270|300||p|254132:255:0||
1257492|Mooncloth Reagent Bag|254133||14048:4,14342:1,14341:1,249431:10,249430:1,249409:1|255|270|300||p|254134:255:0|Dala Fairmaw, Mount Hyjal|Dala Fairmaw, Mount Hyjal
1257493|Ghostweave Hood|254135||14048:6,9210:3,14227:2,14341:1|260|275|305||p|254136:260:0||
1257494|Earthenweave Crown|254137||14048:6,7076:3,14341:1|260|275|305||p|254138:260:0||
1257495|Bottomless Reagent Bag|254139||14048:8,14342:4,14344:2,249427:5,14341:2,249428:5,249429:5|300|315|345||p|254140:300:0||
1263032|Spinning Wheel|279943||4470:2,4305:5,2321:3|140|140|140||p|273099:140:0||
1263080|Loom|279959||273131:1,14048:4,4470:4|300|300|300||p|273124:300:0||
1263425|Faction Banner|279973||2996:1,2320:1|20|20|20||-|||
1277784|Shroud of Stars|266150||266143:1,14342:12,14048:32|300|315|315||p|266137:300:0||
1292941|Manaflare Pants|273904||274030:5,14342:3,14048:22,14341:8|300|320|330||p|273972:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292942|Manaflare Gloves|273905||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273973:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292943|Manaflare Mantle|273906||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273974:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292944|Manaflare Boots|273907||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273975:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292957|Pants of Conviction|273920||274030:5,14342:3,14048:22,14341:8|300|320|330||p|273988:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292958|Gloves of Conviction|273921||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273989:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292959|Mantle of Conviction|273922||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273990:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292960|Treads of Conviction|273923||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273991:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292961|Leggings of Conviction|273924||274030:5,14342:3,14048:22,14341:8|300|320|330||p|273992:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292962|Handguards of Conviction|273925||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273993:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292963|Pauldrons of Conviction|273926||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273994:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292964|Boots of Conviction|273927||274030:3,14342:2,14048:16,14341:8|300|320|330||p|273995:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292977|Demonheart Leggings|273940||274030:5,14342:3,14048:22,14341:8|300|320|330||p|274008:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292978|Demonheart Gloves|273941||274030:3,14342:2,14048:16,14341:8|300|320|330||p|274009:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292979|Demonheart Spaulders|273942||274030:3,14342:2,14048:16,14341:8|300|320|330||p|274010:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1292980|Demonheart Boots|273943||274030:3,14342:2,14048:16,14341:8|300|320|330||p|274011:300:0|Aisarra Nightmeadow, Mount Hyjal|Aisarra Nightmeadow, Mount Hyjal
1297120|Venomspew Gloves|275604||14048:4,14343:1,7082:3,14341:6|285|290|295||p|275580:285:0|Mishta, Silithus|Mishta, Silithus
1297121|Venomspew Cord|275605||14048:6,14343:1,7082:3,14341:6|290|295|300||p|275581:290:0|Mishta, Silithus|Mishta, Silithus
1297122|Venomspew Footpads|275606||14048:5,14343:1,7082:3,14341:6|295|295|300||p|275582:295:0|Mishta, Silithus|Mishta, Silithus
1297123|Swarmtender's Gloves|275607||14048:4,14343:1,7080:3,14341:6|285|290|295||p|275583:285:0|Mishta, Silithus|Mishta, Silithus
1297124|Swarmtender's Cord|275608||14048:6,14343:1,7080:3,14341:6|290|295|300||p|275584:290:0|Mishta, Silithus|Mishta, Silithus
1297125|Swarmtender's Footpads|275609||14048:5,14343:1,7080:3,14341:6|295|295|300||p|275585:295:0|Mishta, Silithus|Mishta, Silithus
1301439|Cloudy Stormsewn Vest|277010||2996:5,2320:2|60|65|70||p|276946:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301440|Cloudy Stormsewn Cuffs|277011||2996:3,2320:3|50|55|60||p|276947:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301441|Cloudy Stormsewn Handwraps|277012||2996:4,2320:4|55|60|65||p|276948:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301442|Cloudy Stormsewn Cord|277013||2996:3,2320:3|50|55|60||p|276949:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301443|Cloudy Stormsewn Leggings|277014||2996:5,2320:2|60|65|70||p|276950:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301444|Cloudy Stormsewn Shoes|277015||2996:4,2320:3|55|60|65||p|276951:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301463|Azure Stormsewn Vest|277034||2996:5,2320:2|60|65|70||p|276970:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301464|Azure Stormsewn Cuffs|277035||2996:3,2320:3|50|55|60||p|276971:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301465|Azure Stormsewn Handwraps|277036||2996:4,2320:4|55|60|65||p|276972:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301466|Azure Stormsewn Cord|277037||2996:3,2320:3|50|55|60||p|276973:50:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301468|Azure Stormsewn Leggings|277038||2996:5,2320:2|60|65|70||p|276974:60:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301469|Azure Stormsewn Shoes|277039||2996:4,2320:3|55|60|65||p|276975:55:0|Vayn Moongaze, Zephras Isle|Vayn Moongaze, Zephras Isle
1301532|Cloudy Stormsewn Cowl|277046||4305:7,11134:2,8343:1,2324:8|175|185|190||p|276982:175:0||Sutara Plainstalker, Mulgore
1301533|Cloudy Stormsewn Epaulets|277047||4305:5,11134:1,8343:1,2324:6|175|185|190||p|276983:175:0||Sutara Plainstalker, Mulgore
1301540|Azure Stormsewn Cowl|277054||4305:7,11134:2,8343:1,6260:4|175|185|190||p|276990:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1301541|Azure Stormsewn Epaulets|277055||4305:5,11134:1,8343:1,6260:3|175|185|190||p|276991:175:0|Archmage Alvareaux, The Silver Enclave, City of Dalaran|
1306540|Robes of Fiery Devastation|279266||274030:3,14342:3,14048:9|300|310|325||p|279315:300:0||
1306541|Mana-infused Cord|279267||274030:2,14342:2,14048:7|300|310|325||p|279316:300:0||
1306542|Rime-encrusted Boots|279268||274030:2,14342:2,14048:7|300|310|325||p|279317:300:0||
1306543|Fel Cape|279269||274030:1,14342:1,14048:5|300|310|325||p|279318:300:0||
1306544|Cloak of Earth and Sky|279270||274030:1,14342:1,14048:5|300|310|325||p|279319:300:0||
1306545|Felblood Soul Bag|279271||14256:8,14048:6|300|310|325||p|279320:300:0||
]==],
}
