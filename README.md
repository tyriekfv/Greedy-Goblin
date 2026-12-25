# Greedy Goblin

An auction house addon for World of Warcraft Forever: finds deals, plans what to do with your bags, posts and buys with one press per action, and shows what you earned.

- **Dashboard** - gold, profit of the last 7 days, and the **Make a plan** button
- **Trade queue** - one press of Next = one buy, post or cancel, with the live price checked first
- **Browse** - search the auction house by name, category, class, quality, level, item level and price, and buy by hand
- **Deals** - snipes, gap flips, good endings, disenchant, to merchant: a tab each
- **My bags** - what is worth posting, what a merchant pays more for, what you keep
- **My auctions, Sales, Prices, Settings**

Nothing is automated: every purchase, post and cancel needs its own press. Prices come from TradeSkillMaster (recommended) or Auctionator.

## Install

Double-click `install.cmd`, then restart the game completely (a `/reload` does not find new addons). Open the window with `/goblin`, the minimap icon, or at the auction house.

If you used CraftAdvisor, Greedy Goblin offers to take over its history and settings the first time you log in.

## Planned

A desktop app for this PC: reads the data the game saves and shows deals, sales and profit in a dashboard. The addon works without it.

## Development

`addon/GreedyGoblin` is the addon; `Core.lua` lists what each file does. Tests run in a fake game client: `pip install lupa`, then `python tests/run-tests.py`. Raise `## Version` in the `.toc` with every change.
