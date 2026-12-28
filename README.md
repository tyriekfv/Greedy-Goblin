# Greedy Goblin

An auction house addon for World of Warcraft Forever: finds deals, plans what to do with your bags, posts and buys with one press per action, and shows what you earned.

- **Dashboard** - gold, profit of the last 7 days, and the **Make a plan** button
- **Trade queue** - one press of Next = one buy, post or cancel, with the live price checked first
- **Browse** - search the auction house by name, category, class, quality, level, item level and price, and buy by hand
- **Auction** - post anything in your bags by hand: any quantity at any price, next to what others ask
- **Deals** - snipes, gap flips, good endings, disenchant, to merchant: a tab each
- **My bags** - what is worth posting, what a merchant pays more for, what you keep. Single items that keep coming back unsold go to a merchant or are disenchanted after 3 tries (or as many as you set)
- **Crafting** - what each recipe of all your characters really earns: materials priced listing by listing, income at the realm's market value after the cut, how fast it sells, how many are worth making. Cooking, first aid and the like too, all together or one profession at a time
- **Profession window** - opens with a profession in place of the game's: your recipes by category, the real profit beside each, what you are missing, and Create buttons. Can be switched off in Settings
- **Skill-up** - the cheapest way to a higher skill for any profession of any character: what to craft at each level, what it costs after selling the results, which new recipes and patterns pay for themselves
- **My auctions** - everything you have up, with time left, market value and bids; filter, sort, and cancel down the list one press at a time
- **Sales, Prices, Settings**
- **Sale popup** - tells you when an auction sells, with the price after the cut
- **Quick check** - between two full scans, looks up the best 80 items again, live
- **Prices when you hover over an item** - market value, lowest listing, sales, what you paid, best use
- **Letters in your bags** (EllesmereUI Bags) - AH: post it, V: sell it to a merchant, DE: disenchant it

Nothing is automated: every purchase, post and cancel needs its own press. Prices come from TradeSkillMaster (recommended) or Auctionator.

## Install

Double-click `install.cmd`, then restart the game completely (a `/reload` does not find new addons). Open the window with `/goblin`, the minimap icon, or at the auction house.

If you used CraftAdvisor, Greedy Goblin offers to take over its history and settings the first time you log in.

## Desktop app

Shows your gold, sales, profit, deals, auctions and prices in your browser, without the game. It sits next to the clock and reads the file the game saves at every `/reload` and logout. It only reads, only this PC can open it, and nothing is sent anywhere. The addon works without it.

It also reads the prices TSM's desktop app saves about once an hour and tells you with a Windows notification when something is far below what it sells for, below what a merchant pays, or when something you hold got dear. Right-click the coin to choose from which profit, or none.

Double-click `install-app.cmd` (needs the .NET 8 SDK; the app has no other parts to download). It puts a "Greedy Goblin" shortcut on the desktop. Right-click the coin next to the clock for "Start with Windows" and "Exit".

## Development

`addon/GreedyGoblin/Recipes.lua` is made by `tools/recipes.py` from the game's tables and [Recipe Registry](THIRD-PARTY.md). `addon/GreedyGoblin` is the addon; `Core.lua` lists what each file does. Tests run in a fake game client: `pip install lupa`, then `python tests/run-tests.py`. Raise `## Version` in the `.toc` with every change. `desktop` is the app: `Report.cs` works out the numbers by the same rules as `Pages.lua`, `dashboard.html` is the page; `python tests/test-desktop.py` checks it after `dotnet build desktop -c Release`.
