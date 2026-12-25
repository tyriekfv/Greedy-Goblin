-- Tests for the sale popup (Alerts.lua) and the letters in the bags (BagMarks.lua).
package.path = "tests/?.lua;" .. package.path
local M = require("mockwow")
local passed, failed = 0, 0
local function check(name, cond, info)
    if cond then passed = passed + 1; io.write("  ok    ", name, "\n")
    else failed = failed + 1; io.write("  FAIL  ", name, info ~= nil and ("  (" .. tostring(info) .. ")") or "", "\n") end
end
local FILES = {}
for line in io.lines("addon/GreedyGoblin/GreedyGoblin.toc") do local f = line:gsub("%s", ""); if f:match("%.lua$") and not f:match("^Libs") then FILES[#FILES + 1] = f end end
C_AddOns = { IsAddOnLoaded = function() return false end, GetAddOnMetadata = function() return "0" end }
ERR_AUCTION_SOLD_S = "A buyer has been found for your auction of %s."
Enum.AuctionHouseNotification = { AuctionSold = 4, AuctionExpired = 5 }
local sounds = 0
function PlaySound() sounds = sounds + 1 end
M.items[1] = { name = "Magenta Dye", commodity = true, sell = 5 }
M.items[2] = { name = "Goggles", classID = 4, sub = 1, quality = 2, sell = 300 }
M.items[3] = { name = "Old Tooth", sell = 28 }
M.items[4] = { name = "Rag", quality = 0, sell = 3, classID = 4 }
M.items[5] = { name = "Letter" }
M.items[6] = { name = "Cheap Belt", classID = 4, sub = 1, quality = 2, sell = 100 }
local tsm = { DBMarket = { [1] = 1500, [2] = 1800, [3] = 3300, [4] = 900, [6] = 200 }, DBRegionSaleAvg = { [3] = 100 }, Destroy = { [2] = 900, [6] = 500 },
    DBRegionSaleRate = { [1] = 0.5, [2] = 0.5, [3] = 0.03, [6] = 0.1 }, DBRegionSoldPerDay = { [1] = 50 } }
TSM_API = { GetCustomPriceValue = function(src, s) local id = tonumber(s:match("%d+")); local n, mul = src:match("^(%w+)%*(%d+)$")
    local v = tsm[n or src] and tsm[n or src][id]; return v and math.floor(v * (tonumber(mul) or 1) + 0.5) or nil end }
local slots = {}
EUI_Bags = { RegisterItemOverlayIcon = function(name, fn) slots[name] = fn end }
local ns = M.Load("addon/GreedyGoblin", FILES)
M.Fire("ADDON_LOADED", "GreedyGoblin"); M.Fire("PLAYER_LOGIN"); M.Run(1)

io.write("sale popup\n")
M.owned = { { 11, 1, 112, 1459 }, { 12, 2, 1, 1857 }, { 13, 2, 1, 1700 }, { 14, 2, 1, 1857 } }
M.Fire("OWNED_AUCTIONS_UPDATED")
local listed = ns.Char().listed
check("the auctions are saved with their prices", #listed.list == 4 and listed.list[1].name == "Magenta Dye" and listed.list[1].unit == 1459)
local box = ns.alertBoxes
local function Chat(name) M.Fire("CHAT_MSG_SYSTEM", ERR_AUCTION_SOLD_S:format(name)) end
M.Fire("CHAT_MSG_SYSTEM", "You are now away."); check("other messages: nothing", #box == 0)
Chat("Magenta Dye")
check("a stack: some or all, price after the cut", box[1]:IsShown() and box[1].text:GetText():find("Some or all of your 112, 1386 each"), box[1].text:GetText())
check("with a sound", sounds == 1)
M.Fire("AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION", 4, "Magenta Dye")
check("the same sale told twice counts once", sounds == 1 and not box[1].title:GetText():find("x2"))
M.Run(3); Chat("Magenta Dye")
check("sold again: one popup that counts", box[1].title:GetText():find("x2") and not box[2])
Chat("Goggles")
check("a single item: the cheapest one, off the list", box[2].text:GetText():find("^1615 after") and #listed.list == 3, box[2].text:GetText())
Chat("Goggles"); check("and the next: added up", box[2].text:GetText():find("^3379 in all") and #listed.list == 2, box[2].text:GetText())
Chat("Unknown Thing"); check("not on the list: still tells", box[3]:IsShown() and box[3].text:GetText():find("by mail"))
M.Fire("AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION", 5, "Goggles"); check("expired is no sale", sounds == 5, sounds)
M.clock = M.clock + 20
for _, b in ipairs({ box[1], box[2], box[3] }) do b._scripts.OnUpdate(b) end
check("they go away", not box[1]:IsShown() and not box[2]:IsShown() and not box[3]:IsShown())
ns.Settings().saleAlert, ns.Settings().saleSound = false, false
Chat("Magenta Dye"); check("switched off", not box[1]:IsShown() and sounds == 5)
ns.NoteListed({ auction = 20, id = 2, item = "Goggles", qty = 1, unit = 900 }); ns.NoteListed({ auction = 20, id = 2, item = "Goggles", qty = 1, unit = 900 })
check("a new post joins the list, once", #listed.list == 3)
M.Fire("AUCTION_CANCELED", 20); check("a cancelled one leaves it", #listed.list == 2)

io.write("letters in the bags\n")
check("registered with the bag addon", slots.GreedyGoblin ~= nil)
local function Use(id, bound) return (ns.BestUse(id, nil, bound)) end
check("cloth and the like: post", Use(1) == "AH")
check("a joke market value doesn't count: merchant", Use(3) == "V")
check("grey: merchant", Use(4) == "V")
check("no value at all: no letter", Use(5) == nil)
check("nobody can disenchant: not suggested", Use(6) == "AH" or Use(6) == "V", Use(6))
GreedyGoblinDB.chars.Other = { canDE = true }
check("an alt can disenchant", Use(6) == "DE", Use(6))
check("still posted when that brings more", Use(2) == "AH")
check("soulbound: an alt can't help", Use(6, true) == "V")
M.spells[13262] = true; check("soulbound: disenchant it yourself", Use(6, true) == "DE")
local button = { _textOverlay = CreateFrame("Frame") }
local text; button._textOverlay.CreateFontString = function() text = CreateFrame("Frame"); return text end
slots.GreedyGoblin(button, { itemLink = "|Hitem:1|h[Magenta Dye]|h", info = {} })
check("drawn on the slot", text:GetText():find("AH"))
ns.ToggleKeep(1); check("kept: no letter", text:GetText() == "")
ns.ToggleKeep(1); slots.GreedyGoblin(button, { info = nil }); check("empty slot: no letter", text:GetText() == "")
slots.GreedyGoblin(button, { itemLink = "|Hitem:4|h[Rag]|h", info = {} }); check("another item in it", text:GetText():find("V"))
ForeverProfiteerDB = { bagBadges = true }; local loaded = C_AddOns.IsAddOnLoaded
C_AddOns.IsAddOnLoaded = function(n) return n == "ForeverProfiteer" end
ns.RepaintBags(); check("Forever Profiteer's letters are on: ours stay away", text:GetText() == "")
ForeverProfiteerDB.bagBadges = false; ns.RepaintBags(); check("its letters off: ours are back", text:GetText():find("V"))
C_AddOns.IsAddOnLoaded = loaded
ns.Settings().bagMarks = false; ns.RepaintBags(); check("switched off", text:GetText() == "")

io.write(string.format("\n%s: %d passed, %d failed\n", failed == 0 and "all tests passed" or "FAILED", passed, failed))
os.exit(failed == 0 and 0 or 1)
