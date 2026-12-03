# No Quest Hints

**Explore Azeroth. Not your quest markers.**

## ✨ Features at a Glance

Fifteen independent, optional controls:

- 🗺️ **Hide Quest Objectives** — Remove objective areas, markers and navigation for unfinished quests.
- ❔ **Hide Quest Turn-in Locations** — Independently hide or retain world-map ? markers for quests ready to turn in.
- 📜 **Hide Objective Tracker** — Clear the on-screen quest list while keeping your journal and quest progress.
- 💬 **Hide Quest Tooltip Hints** — Remove quest names and objective counters from NPC and object tooltips.
- 🎯 **Hide Quest NPC Names** — Hide floating names that reveal quest targets.
- 🔕 **Hide Quest Progress Popups** — Remove yellow objective updates while keeping other game messages.
- 🏰 **Restore Guidance in Dungeons and Raids** — Temporarily show quest tooltip hints, NPC names and yellow progress messages inside instances.
- ⏱️ **Hide Quest Timers** — Keep Blizzard’s timer visible with a hidden tracker, or hide it independently.
- 🔢 **Hide Quest Levels** — Remove numeric level prefixes from journal/tracker titles and native or addon map-marker tooltips.
- 🎨 **Hide Difficulty Colors** — Show quest titles in ordinary yellow instead of difficulty colors.
- 🎒 **Hide Quest Item Borders** — Remove yellow quest-item borders from Blizzard's bags.
- 💰 **Hide Item Sell Prices** — Hide vendor values outside trading and at auction with two independent options.
- 📊 **Hide Experience Bar** — Clear the XP bar while keeping reputation bars.
- 🌄 **Hide Minimap** — Explore without the corner map; keep the world map available.

**All controls are optional and saved per character. Nothing changes until you choose a playstyle or enable an option. Existing users keep their choices.**

## 🧭 Need Help? Reveal Just One Quest.

1. Hide the default quest guidance.
2. Read your quest journal and explore the world.
3. If you're stuck, select **Show hint** for that quest in your journal or its right-click menu.

The game restores its original guidance for the selected quest, where available:

- Blue highlighted objective areas
- Native quest markers
- In-world navigation and distance
- Native quest indicators in the journal and objective tracker

Select **Hide hint** when you no longer need help. You can reveal multiple quests independently. Permissions are cleared when those quests are turned in or removed during play.

**No external quest database. Just Blizzard's own guidance, under your control.**

## ❔ Keep Turn-in Locations, Hide Objectives

Enable **Hide quest objectives** and leave **Hide quest turn-in locations** OFF to explore without objective markers while still seeing where to hand in completed quests. Enable both to hide both classes, or disable both for normal Blizzard behavior.

**Show hint** overrides the hiding rules for that individual quest. **Hide hint** returns it to your global choices. Existing map-hiding preferences migrate without changing what is visible.

Native and addon map-marker tooltips respect hidden levels and difficulty colors. Revealed markers use Blizzard’s original inner/outer glow without rebuilding or scrolling your quest list. Native tooltip content, clicks and zone navigation are preserved. Tracker titles retain your choices when map guidance or tracker visibility changes.

**Minimap limitation:** Native hints cannot be restored for individual quests. Mixed modes keep the common minimap hint layer suppressed; this feature does not control native questgiver icons on the minimap.

## 🏰 Quest Guidance in Dungeons and Raids

Enable **Dungeons and raids → Restore quest guidance** to temporarily restore quest information in NPC/object tooltips, quest NPC names and yellow progress messages such as item 1/5 while inside a dungeon or raid instance.

The option is **OFF by default**, saved per character and independent of your playstyle. Leaving the instance resumes your configured hiding. Your checkboxes remain checked while their effects are paused; your original Blizzard preferences are respected.

Map markers and navigation, quest levels/colors, prices, the tracker, timers, bag borders and HUD settings stay as configured. Outdoor raid groups, battlegrounds and arenas do not activate this exception. Playstyles retain the option; **Restore game settings** turns it OFF.

## 🌍 Choose Your Adventure

After the loading screen finishes, choose a playstyle on first setup, or reopen the chooser with `/nqh welcome`:

- **As in Blizzard:** keep your current game settings; nothing is hidden.
- **Immersion:** hide quest guidance, including both map objectives and turn-in locations.
- **Full immersion:** everything in Immersion, plus hidden numeric quest levels and item sell prices outside trading.

Select a card and confirm to apply it. Customize any option afterward. Difficulty colors, auction prices and quest-item borders remain visible in every preset unless you hide them manually.

## ⏱️ Timed Quests

Hiding the objective tracker no longer has to hide your quest countdown. Keep Blizzard’s original timer, hover over the time for the quest title, or click it to open the quest. Drag the header to reposition it; placement is saved per character.

Enable **Hide quest timers** if you prefer to follow the urgency in the quest text. This option controls the on-screen timer independently of the tracker and is OFF in all playstyle presets. The full quest journal keeps its native presentation.

Pre-acceptance warnings depend on client metadata and are not reliable for every timed quest. The addon does not guess from quest text. Actual time limits and behavior while offline remain controlled by the game.

## 🌄 A Quieter HUD

Under **Interface**, independently enable **Hide experience bar** or **Hide minimap**. Both are OFF by default and in every playstyle preset, and your choices are saved per character.

Action-bar spacing follows the game’s next native layout update, so a temporary gap can remain after hiding XP. Reputation bars and actual XP gain are unchanged. Minimap hiding includes its frame and attached buttons, while the world map and quest timer stay available. Changes wait until combat ends. These controls target Blizzard’s native HUD, not replacement interfaces from other addons.

## 🎮 Native Gamepad Beta

The playstyle chooser currently uses mouse input, including with Gamepad Beta enabled. Native controller navigation inside the chooser is not currently supported. Revealed quest pins show quest details under the map crosshair; **select or focus those quests through the journal**. Mouse interactions remain available in the normal mouse interface.

The map-close/movement warning was checked with Gamepad Beta enabled and mouse/keyboard. Physical controller testing is ongoing.

## ⚙️ Settings

Open **Options → AddOns → No Quest Hints** with `/nqh`. All controls appear directly on that page, with explanations on hover. Playstyle and restoration are at the top; support is at the bottom.

| Command | Action |
| --- | --- |
| `/nqh` | Open addon settings |
| `/nqh welcome` | Reopen the playstyle chooser |
| `/nqh restore` | Immediately turn off all restrictions and restore saved original game settings |
| `/nqh status` | Show current settings and diagnostics |

The **Restore game settings** button asks for confirmation. Cancel or Escape keeps your configuration. **Use restoration before disabling or removing the addon.** It restores your saved personal values; cleanup cannot be guaranteed after a crash or once the addon is unloaded.

Upgrade messages appear after loading and distinguish new features from fixes. Newly added checkboxes carry Blizzard's native **New** marker until viewed.

## ℹ️ Good to Know

- Designed specifically for **World of Warcraft: Forever**.
- Automatically supports **English, Russian, German, French, Spanish, Italian, Brazilian Portuguese, Korean, Simplified Chinese and Traditional Chinese**, including both English and Spanish client variants.
- Preserves the geographical map, quest text, quest progress and quest-giver exclamation marks.
- Merchants always show native vendor sell values. The price controls do not change auction-market prices or selling mechanics.
- Bag-border hiding preserves quality colors, new-item highlights and quest-start exclamation marks.
- Some special NPC names may also be hidden because Blizzard groups them with quest NPC names.
- Custom bag borders and price overlays from other addons remain under those addons' control.

**Update 1.9.1:** Fixes quest levels returning in the HUD tracker and appearing in native map-marker tooltips. Preserves zone hover/navigation, native tooltip content and existing preferences.

**[Report a Bug or Suggest a Feature](https://github.com/nick-sidorin/no-quest-hints-forever/issues)**

Click **New issue** to report a problem or share an idea. For bug reports, include your Forever build, addon version and steps to reproduce.

**[Source Code](https://github.com/nick-sidorin/no-quest-hints-forever)**

---

*Read the quest. Explore the world. Find your own way.*
