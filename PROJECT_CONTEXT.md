# No Quest Hints Forever — Product Context and Decision Record

> **Reviewed: 2026-11-09.** This is a durable record of product intent and verified development decisions recovered from earlier chats and the repository. It does **not** supersede [README.md](README.md), [CHANGELOG.md](CHANGELOG.md), [AGENTS.md](AGENTS.md), source code or current GitHub issues/PRs. The handoff at the end is a dated snapshot, not a live status feed.

## Why this addon exists

**Read the quest. Explore the world. Find your own way.**

The project began as a small quality-of-life addon for the immersive **World of Warcraft: Forever** experience. The owner wanted the world map to be **geography, not quest GPS**: read the quest, look for landmarks, travel naturally and ask other players for directions rather than following objective blobs, markers and arrows.

The goal is **removing spoilers, not removing the game**. Keep the quest journal and descriptions, real quest progress, the world map itself, quest-giver exclamation marks, ordinary NPC interactions and compatibility with voiceover addons. No automated pathfinding, external quest databases or replacement quest objectives.

A later decision deliberately softened the all-or-nothing approach: when stuck, the player can selectively **Show hint** for a specific quest, revealing Blizzard's native blue area, POI/turn-in marker, journal or tracker badge and possible SuperTrack navigation. Multiple quest IDs can be allowed. Doing this must not turn on hints for unrelated quests, add quests to the right-side tracked list, or pop open the map from a context-menu action.

## Feature boundaries — published v1.3.0

Six independent per-character options are available. They should not affect one another.

| Setting | User-facing intent and limits |
| --- | --- |
| Hide quest map hints | Hide supported Blizzard world-map/minimap quest areas, markers and navigation. Allow individually approved quest hints; restore the player's own CVar values on disable. |
| Hide objective tracker | Conceal the right-side task list cosmetically without deleting quest data, changing tracked quests or hiding the journal. |
| Hide quest hints in tooltips | Hide objective titles/progress in native unit and world-object mouseover lines, not normal unit/object information. |
| Hide quest NPC names | Override only `UnitNameFriendlySpecialNPCName`. Blizzard's shared category may hide other special/friendly NPC names too: this is not precise quest-NPC filtering. |
| Hide item sell prices | Hide native sell-price tooltip lines **until a merchant is open**, without changing actual vendor values or other addons' overlays. |
| Hide quest progress popups | Suppress the relevant native yellow quest objective notifications, not ordinary information or red UI/combat errors. |

Prefer supported, original Blizzard UI over custom replacements. In particular, selective revealed quests use native providers/pins/badges; original interactive quest markers should remain functional. `C_SuperTrack` can point to a revealed quest without adding it to the watch list, and navigation must remain hidden for unrevealed targets. Some CVars are absent in Forever and some quests lack navigable destinations, so avoid claiming universal support.

### Persistence and the restoration lesson

- Options are saved per character. The legacy `NoQuestHintsForeverChar.enabled` means **map suppression**, and `revealedQuests` holds individually allowed quest IDs. Do not reset these on an upgrade.
- Some affected game CVars are account-scoped. Back up the user's **actual prior values**, reapply only the active character's selected behavior, and restore saved baselines when the relevant feature is disabled. Do not modify other NPC name categories.
- The **1.1.0 bug** captured SavedVariables too early and could fail to restore map settings after `/reload`. **v1.1.1** fixed initialization on `ADDON_LOADED`; older affected installations sometimes needed manual recovery. This is why tests need to reflect Blizzard load/save ordering and character changes.
- Green standalone Lua tests do not prove which Blizzard CVar values persist through `/reload`, logout, disabling an addon or competing addons. Test those in the real Forever client.

## UX decisions — v1.4.0

The owner rejected the extra standalone addon settings dialog. Settings should work like **CatQuest**: six checkboxes directly inside Blizzard **Options → AddOns → No Quest Hints** with compact labels and hover-only descriptions. PR #18 initially grouped them into **Quest hints** and **Additional immersion**. The owner subsequently approved **Quest hints** plus **Item prices**, with two equal-rank price controls in merged PR #20 (see below); that change is now in main. `/nqh` opens this standard category.

### Three first-run playstyles

New characters choose one of three realm-rule-style cards:

- **As in Blizzard:** no restrictions; keep normal game behavior.
- **Immersion:** all five quest-related concealment options; vendor prices unaffected.
- **Full immersion:** quest concealment plus hidden prices outside trading. Merged PR #20 deliberately keeps auction prices visible by default, following the owner's explicit choice; strict auction hiding is a separate manual option.

**No change before confirmation.** Clicking a card only selects it; **Begin adventure** applies it. Closing the chooser, choosing Later or Customize does not select a playstyle. An unfinished chooser must not be mistaken for a completed first run after `/reload`. Existing characters preserve their preferences on upgrade rather than being shown onboarding or force-switched to a preset. Players may subsequently customize individual controls or choose another playstyle. Completion is recorded by `onboardingComplete`, not by whether all checkboxes happen to be OFF. Restoring settings does not make an existing character a new install. Deleting the addon folder does not delete its SavedVariables; modifying save files while the game runs can be overwritten from memory.

### Native appearance and interaction lessons

Use Forever's **native** realm-rule imagery rather than generic invented cards or downloaded artwork. The v1.4.0 implementation (merged via PR #18) uses `Mode-Selection-Card-Regular`, its glow, `Mode-Selection-Ring`, `CircleMask`, and Blizzard icon assets `INV_Misc_Map_01`, `icon_treasuremap` and `Achievement_Zone_ElwynnForest`. Preserve the authored atlas proportions, genuine circular masked portraits, inner text padding, short localized descriptions and a genuine `SharedGoldRedButtonExtraLargeTemplate` primary confirmation button with two `SharedButtonSmallTemplate` actions aligned symmetrically below its left/right edges. The Selected label belongs inside the card, clear of its bottom border. Do not stretch a small template to impersonate a larger native button, or draw a rectangular backup border behind an existing native border.

The first visual iteration needed multiple corrections: external rectangle, squashed border proportions, flat portrait rings, cramped text, unclear confirmation hierarchy and a lingering background ability tooltip. The current preview includes an unscaled fullscreen mouse/wheel **modal blocker** behind the scaled chooser, hides a pre-existing GameTooltip, and releases the shield on all close paths including Esc, Customize, restore and combat. Do not introduce global tooltip hooks or a continuous `OnUpdate` to mask the problem. The owner reviewed the functional preview and subsequent in-game visual screenshots, approved the final modal/native-button layout, and explicitly requested merging #18 after moving Selected inside the lower border (60px inset). That request was fulfilled. This approval is not evidence that every logout/restore scenario was independently verified or that Issue #3 is fixed.

### Explicit restoration before removal

The v1.4.0 code includes `/nqh`, `/nqh status`, and **`/nqh restore`**; the older, ambiguous map-only `on/off` commands are retired **in v1.4.0 only**. Restore game settings disables all ten restrictions and returns persistent CVars to saved **personal** values, not arbitrary factory defaults. It retains individual revealed-quest permissions and backups for failed restores. The normal logout path attempts CVar cleanup without clearing the player's configured playstyle; the next login may reapply the chosen settings.

An addon that is disabled/uninstalled cannot clean up afterward, and crashes/forced exits may skip restoration. The owner should explicitly restore **while still running the addon**, with SavedVariables intact. Deleting saved data is not a restoration method. The exact CVar-save ordering and addon-off recovery still need validation in Forever.

## Approved follow-up — independent item-price controls (PR #20, pending)

The owner rejected the first auction preview's **Show at auction** child checkbox: its positive meaning conflicted with the parent's negative meaning, and the small indented/disabled row looked subordinate. The final approved model is two independently editable, equal-rank checkboxes under **Item prices**, both phrased as hiding:

| Context | Controlling setting | Default |
| --- | --- | --- |
| Neither merchant nor auction UI is open | Hide outside trading (`hideSellPrices`) | OFF |
| Modern or legacy auction UI is open | Hide at auction (`hideAuctionSellPrices`) | OFF |
| A merchant is open | Native vendor sell values are always visible | No hiding override |

This is the native NPC vendor sell amount, **not** a market estimate, acquisition cost, auction deposit or suggested listing price. Showing it at auction is convenient; hiding it is available for stricter roleplay. The owner explicitly chose **auction values visible when selecting Full immersion**. Thus Full sets outside-trading hiding ON and auction hiding OFF; the other presets set both OFF. A preset reapplies the full nine-checkbox configuration, `/reload` preserves manual choices, and restore/native defaults turn all restrictions OFF.

The earlier preview stored an inverse dependent permission. Migrate it to effective independent hiding: `hideAuctionSellPrices = old hideSellPrices == true AND old showAuctionSellPrices == false`, unless a new-format value already exists; then remove the obsolete field. Migrate only after first-run detection. This preserves effective price visibility, rather than an inactive old permission. Do not reintroduce a parent dependency or small-font child control.

Native window visibility is checked at tooltip composition, including late-loaded `AuctionHouseFrame` and legacy `AuctionFrame`; `IsVisible` takes priority over `IsShown`. Re-hover to rebuild a tooltip after a change. Keep non-item tooltip isolation and other addons' price overlays intact; no global hooks or polling are needed.

### Concise playstyle copy

The owner rejected both long feature enumerations and a pricing-tier comparison layout. Keep the existing three native cards with short prose. The middle describes only quest guidance (no price commentary), and the right adds hidden item sell values outside trading. The approved English copy in #20 is:

- **Immersion:** Hide quest guidance. Read the quests and find your own way.
- **Full immersion:** Everything in Immersion, plus hidden quest levels and item sell prices outside trading.

Localize both immediately in `enUS` and `ruRU`; do not remove the Russian UI when translating repository documentation to English.

## Tracker ghost input and quest-title controls (owner follow-up)

The owner reported that the hidden objective tracker still displayed quest tooltips when hovering its former rows. Source review confirmed the parent was made transparent and its own mouse input disabled, but descendant header buttons remained interactive. The pending fix suppresses root and descendants' click/motion/wheel input, preserves exact original flags, handles newly pooled blocks and restores detached children. It defers protected input changes during combat and retries failed restoration. Only an existing tooltip owned by that subtree is hidden; no global tooltip hooks or world-blocking tracker overlay.

The owner also requested two separate controls for native journal/tracker titles:
- **Hide quest levels** removes numeric `[level]` decoration. **Full immersion enables this**, while other presets leave it OFF.
- **Hide difficulty colors** uses normal yellow quest titles instead of level-based green/orange/red. **Every preset leaves it OFF**; it is manual-only for players seeking stricter concealment.

The native Forever/Camelot `QuestUtilsOverrides.GetQuestTitlePrefix` returns a numeric prefix unconditionally, explaining why the default map menu checkbox may not remove it. `QuestPresentation.lua` filters only known title regions after deferred native updates, using raw quest title/level metadata. Preserve party counts, numbers inside real titles, tags, underlying quest data and unrelated UI. The color filter handles outer native difficulty wrappers and hover updates, not NPC/item/objective coloring. Disable/restore uses per-quest snapshots and checks pooled reuse. No global formatter replacements or continuous polling.

These additions expand pending #20 to nine equal-rank controls: seven under Quest hints and two under Item prices. Existing users' new presentation flags remain OFF until explicitly changed or a preset is selected again. Restore/defaults turn all nine OFF. The functionality is implemented and regression-tested in the combined preview, but has not yet been verified by the owner in Forever.

## Engineering, tests and release expectations

- **Client:** WoW Forever, TOC Interface 16001. Not Retail or Classic Era; check API availability and combat restrictions instead of assuming Retail APIs. Runtime and tests target **Lua 5.1**.
- **Architecture:** `Localization.lua` before gameplay modules; `NoQuestHintsForever.lua` for persistence/state/CVars, `Options.lua` for Blizzard settings, and `Onboarding.lua` added in PR #18. Selective hint code lives in the `QuestHints`, `QuestMarkers` and `QuestInlineHints` modules; other filters are isolated by concern.
- **CI:** `bash scripts/run_ci.sh` runs all discovered Lua regression suites, syntax validation and TOC/package integrity. The shared packager is `scripts/package_addon.py`, with runtime file list from `.toc` plus LICENSE. For game-UI changes, add tests **and** request real-client validation; mock testing cannot detect `ADDON_ACTION_BLOCKED`.
- **Preview builds:** owner wants a direct download link to **one installation-ready ZIP** containing `NoQuestHintsForever/` immediately within it. The GitHub Actions artifact already downloads as ZIP, so do not nest another package ZIP inside that artifact. Tagged release jobs still use the canonical packaged ZIP.
- **Workflow:** branch + PR, **Squash and merge only**, required passing CI, and a separate explicit release decision. There are existing CurseForge users; never ship a preview automatically. `.github/release-request.txt` triggers the established publish process. `CURSEFORGE_DESCRIPTION.md` is the editable English project-page source; hand over updated short/full copy for a release. CurseForge availability and GitHub Release creation are different things.
- **Languages:** all project documentation, comments, PRs and commit descriptions are in **English**; direct owner chat is **Russian**; actual addon UI/fixture strings continue to support **ruRU/enUS**.

## Dated handoff — release 1.4.1, 2026-11-07

- The owner verified automatic onboarding opens immediately after world loading, reviewed the final informal Russian copy/layout and explicitly requested release 1.4.1. PR #25 is squash-merged at `49f649dbfe31695d2488da2d24793a7ff1678d1a`, after green CI on the approved final gameplay head `125ec52e1067ef90153d1fc8bdba50bbc3fd2842`.
- Release preparation changes only TOC/request metadata, changelog and this handoff. Use the existing publish.yml to test, tag and publish 1.4.1. Verify publisher success and the release asset before declaring publication complete. Published 1.4.0 is the previous release.
- Automatic onboarding and version chat now wait until LOADING_SCREEN_DISABLED and a deferred callback. Interrupted loading/logout does not consume the upgrade notice. Pending state, combat retry and per-session dismissal remain intact.
- Final UI: white Welcome to No Quest Hints, gold Read the quest slogan, cards, static Choose your playstyle instruction, Begin adventure. No duplicate selected-status footer. Russian copy uses informal singular address; all official locales follow the same structure. Fonts/spacing/icons remain native. Custom art and a one-time reintroduction to all existing users are not implemented.
- Feature history deliberately has no new 1.4.1 entry: this is a fix/copy update. Users upgrading from 1.4.0 receive neutral update text; those skipping 1.4.0 still see its feature invitation and markers.
- Validation: fifteen Lua 5.1 suites, syntax/TOC checks and byte-verified sixteen-file installable ZIP. The owner supplied real-client verification for the startup fix and final text layout. Issue #3 remains unresolved; no broader taint claim is made.
- Preserve the approved bullet-first CurseForge Markdown and prominent repository link in CURSEFORGE_DESCRIPTION.md. Hand over short/full Markdown at release. The owner edits the description manually; GitHub publication does not update it. The existing CurseForge tag webhook handles packaging, with approval/availability checked separately.
- Main ruleset remains active (PR, squash, linear history, no bypass), but its required-status-check list was empty on inspection. Build CI was checked independently. No ruleset changed.

## CurseForge presentation decision

After the 1.4.0 release, the owner corrected an overly broad rewrite of the listing. Preserve the live page's established scan-first structure: compact feature bullets near the top, then details for readers who want them. Retain the Explore Azeroth tagline, emoji section headings, prominent Source Code & Bug Reports repository link, separate Issue #3 link and closing Read the quest tagline. Update old feature counts, prices, commands and locales in place; do not move a long introduction or playstyle explanation ahead of the feature summary. The short description remains the existing live text. CURSEFORGE_DESCRIPTION.md is the canonical revised Markdown; the owner copies it to CurseForge manually. This is a documentation-only correction, without a new addon release.

## Post-release onboarding startup report

The owner reset onboarding on a configured character and verified `pending=true, complete=false` after a full game restart, but no chooser appeared. This confirms incomplete setup persisted; it is not solved by clearing the flag again. Version 1.4.0 called MaybeShowWelcome on PLAYER_LOGIN, before loading-screen completion, and recorded the session as shown at that early attempt. The fix removes that automatic call, waits for LOADING_SCREEN_DISABLED, then defers the opening. Loading-start events invalidate queued attempts, combat retries wait until loaded, and ordinary zone transitions must not repeat a dismissed chooser. The owner also requested later delivery of version-upgrade chat so the initial login-message burst is less likely to bury it. The same deferred post-load callback now delivers the notice before attempting the chooser; no seen-version baseline is consumed behind a loading screen or after logout starts. Repeated zone/combat events remain deduplicated. Manual `/nqh welcome` remains available. Regression coverage includes explicit false surviving logout/reload, delayed startup, a second loading screen before the queued callback, combat and Later dismissal. The owner subsequently verified the startup fix and final layout in Forever and explicitly requested release 1.4.1.

## Welcome header design

Final owner-approved composition: white Welcome to No Quest Hints; gold Read the quest. Explore the world. Find your own way.; existing cards; a short static Choose your playstyle instruction above the Begin adventure button. No changing Selected: ... footer sentence. The native card glow/Selected label and active primary button already communicate selection. Preserve existing sizes, spacing and the large gap above the cards. Russian copy addresses the player informally: Читай задания. Исследуй мир. Найди свой путь.; Выбери свой стиль игры. All locales receive the same roles. The owner likes custom circular illustrations shown in generated concepts, but custom assets are not integrated; runtime icons remain native. A one-time reintroduction for existing users was proposed separately and is not implemented.

The owner tested the earlier automatic-opening fix in Forever and confirmed the chooser appears immediately after world loading without an observed delay. The owner also approved the final text composition and requested stable release 1.4.1; PR #25 has been merged.

## Separate bug-report destination

The owner requested a direct Issues link in the full CurseForge description, separate from Source Code, because many players are unfamiliar with GitHub. The final footer labels are Report a Bug or Suggest a Feature → https://github.com/nick-sidorin/no-quest-hints-forever/issues and Source Code → repository root. Include a short instruction to click New issue for either a problem or an idea; ask for client/addon version and reproduction steps only for bug reports. This supersedes the earlier combined Source Code & Bug Reports label while preserving both destinations and the agreed feature-first structure. It changes public description copy only, not in-game support UI or release metadata.

## Release 1.4.3 — owner approval (2026-11-09)

The owner approved the map icon in-game, requested merging #36 and explicitly requested a stable release containing the latest work. Release 1.4.3 consolidates merged #33 (confirmed quest-permission cleanup), #35 (selective-cache isolation), #34 (native gamepad chooser/map compatibility and missing bag-button guard) and #36 (built-in treasure-map addon-list icon). Use the existing publisher and CurseForge webhook. Preserve feature-first listing copy, separate Issues/Source links and the unchanged short description. No new checkbox or feature-history/New-badge entry is introduced.

### Confirmed quest-permission cleanup

Prune only authoritative QUEST_TURNED_IN/QUEST_REMOVED IDs after loading has finished; never infer removal from a filtered/incomplete journal. Coalesce UI/navigation updates outside combat and the synchronous event callback, preserving native SuperTrack selection and per-character settings. The owner waived a separate gameplay regression for this housekeeping change and approved #33 after automated checks.

### Native Gamepad Beta compatibility

The reporter isolated consistent world-map-close blocking with Gamepad Beta enabled, including mouse/keyboard use and all other addons disabled. Owner logs later identified repeated SetPreferredGamepadInteractTarget blocks and a nil native bag-button Lua error entering the script-error frame's gamepad binding path. Skip absent containers/buttons while preserving border behavior and original alpha. The sparse-slot regression fails on the old runtime. The owner verified preview 4087d2d with Gamepad Beta and mouse/keyboard and could no longer reproduce the map-close/movement warning; the next trace contained no blocked action or logged nil-object error. This is not physical controller validation or proof that every taint path is eliminated.

The owner subsequently reported that the 1.4.3 chooser fails in both input modes: CreateFrame rejects GamepadSecureBaseDialogTemplate as forbidden from tainted addon code. Version 1.4.4 restores the ordinary BackdropTemplate chooser and confirmation-only presets. The owner verified the #38 preview opens correctly and explicitly requested the hotfix release on 2026-11-09. Native gamepad navigation in the chooser is temporarily unavailable; do not reuse template registration as evidence of addon permission. The regression mock now rejects creation even when the template is registered. Exclude only NQH pins from native gamepad hover; render allowed titles/objectives in a private tooltip and skip the blob's independent shared-tooltip tick in gamepad mode. NQH map pins are informational under the crosshair; select/focus quests through the journal. Mouse pin actions remain native. Physical controller navigation is still unverified.

The owner discovered that native menu entries were also unselectable by mouse in Gamepad Beta and withdrew the NQH-specific menu report. They explicitly requested reverting the deferred-action experiment; original menu responders were restored and diagnostic counters removed. No menu workaround is included. The runtime/tests after that rollback matched the owner-tested preview. The owner explicitly approved merging #34 and then requested this stable release.

## Maintenance policy

### Active selective-hint waypoint-copy follow-up (2026-11-09)

The owner reproduced the native waypoint Shift-click block on both controller preview #34 and published 1.4.2, after reload with map hiding and one revealed quest. This is outside the all-controls-OFF verification of #31. A level-4 trace shows QuestMarkers calling POIButtonUtil.GetStyle and QuestInlineHints calling a full QuestLogQuests_Update during startup, creating shared QuestCache entries under addon execution. Opening the native journal later reads those entries, taints mapID and the native waypoint pin's owningMap, and blocks CopyToClipboard. A separate candidate replaces shared cached reads and addon-triggered native journal rebuilds with C API state queries and private native-template badges. Preserve native widget appearance, actual clicks, saved permissions, controller PR separation and the existing lazy-provider guard. On 2026-11-09 the owner tested the #35 preview, tried reproducing the same active-quest/reload waypoint-copy scenario and reported no warning, approving the fix to be recorded. #35 was merged independently; do not treat that waypoint-copy test as controller verification. It is included in the owner-approved 1.4.3 release.

### Waypoint-copy investigation (2026-11-08)

The owner isolated Issue #3 outside combat with every hiding checkbox already OFF at login: placing a native user waypoint and Shift-clicking copied coordinates successfully, but Shift-clicking after `/reload` produced the protected-action warning and no clipboard text. No selective quest hint was enabled. The supplied taint log identifies a read of position.y followed by blocked CopyToClipboard; it does not identify the first taint write. PR #31 defers selective map providers and blob-pin creation until map hiding is enabled and a valid quest is revealed. The owner tested the preview in Forever on 2026-11-08, reported that the warning no longer reproduced across repeated cases, and explicitly approved its separate merge. It is based on published 1.4.1, independent of the unsuccessful minimap icon experiment. This is client verification of the reported waypoint-copy scenario, not proof that every older Issue #3 report or active selective-hint path is taint-free. The owner subsequently requested stable hotfix 1.4.2 and an audit of open issues. Close #3 after publication for this confirmed reproduction; preserve the evidence and request a new trace if another protected-action scenario appears. Keep #5 (allowlist pruning) open because it is not implemented and #29 open pending a usable minimap API; draft #30 is excluded from the hotfix.

This document should remain a **decision record with a short, dated handoff**, not a transcript, running debug log or endless list of intermediate artifacts and SHAs. Keep precise bug evidence in Issues, implementation/change discussions in PRs, user instructions in README, version history in CHANGELOG, and enforceable contributor rules in AGENTS. Update this file only when product intent, a material trade-off or the handoff state truly changes.

## Shared standards adoption — 2026-11-10

The owner created `nick-sidorin/wow-addon-standards` and requested uploading the portable practices and connecting this addon. Shared standards version 0.1.0 is vendored at the exact commit in `docs/standards/standards.lock.json`; root `AGENTS.md` explicitly requires reading the shared documents. The Python sync tool reads a reviewed commit from a local clone; CI checks hashes without network access. Project-specific decisions remain local. Both packaging routes exclude the development documents. This adoption changes no runtime code, TOC version, release request, feature history or gameplay behavior; no gameplay release is requested.

## Native timed quests — release 1.5.0 approved 2026-11-11

The owner requested an eleventh independent Hide quest timers option (hideQuestTimers), OFF by default and in all presets. Source research at Gethe/wow-ui-source forever commit 4cd0ab752a77164f654ccbca9d0c1fe8dafceebe confirms Blizzard_QuestTimer owns the actual QuestTimerFrame and its QuestTimerButtonMixin provides title tooltips and quest-opening clicks. Native GetQuestTimers drives its own counter. Do not save/restart an addon deadline. The first shipping feature version is 1.5.0; featureReleases records NQH_HIDE_QUEST_TIMERS so upgrade notices and native New markers identify the actual addition.

After testing Scalding Mornbrew Delivery, the owner rejected the custom compact timer's appearance and explicitly preferred the native timer visible when the tracker is enabled. The revised preview removes replacement rendering entirely, preserves the native frame's parent, scripts, button handlers, pools and data, and allows it to ignore inherited alpha while the tracker is hidden. A scoped input exemption restores only native timer-subtree flags; normal tracker rows remain non-interactive. Never call the native timer updater, layout or button callbacks from addon code. Mutate only scoped cosmetic visibility/position outside combat; leave missing/forbidden native UI alone. An invisible addon-owned anchor and a header-only drag handle retain normalized per-character placement while the time buttons keep native hover/click behavior. Existing native anchors/alpha inheritance are restored on logout. No addon countdown polling remains.

The owner confirmed that the full journal already has a native time line; it must not receive an addon note. The NPC offer note fits between Accept and Decline only if current client metadata identifies that exact offered ID. The diagnostic showed only `NQH time 3364`, without GetTimeAllowed values before acceptance. Reliable first-time warnings for such offers are unresolved, without adding a database or guessing from text/type. The owner tested final preview 71a3cf6 in Forever, reported that it works and looks like the native timer, and explicitly requested release. All 18 automated suites pass. Prepare 1.5.0 via the existing publisher, preserving the confirmed pre-acceptance limitation, saved choices, and the feature-first CurseForge copy with separate Issues/Source links. No physical-controller verification is claimed.

## HUD visibility — release 1.6.0 approved 2026-11-11

After release 1.5.0, the owner requested API research and two optional HUD controls: hide player experience and hide the minimap. Source evidence: Gethe/wow-ui-source forever commit 4cd0ab752a77164f654ccbca9d0c1fe8dafceebe, Blizzard_Minimap/Mainline/Minimap.xml, Blizzard_StatusTrackingBar/Mainline/StatusTrackingManagerOverrides.lua and Shared/StatusTrackingManager.lua. No dedicated hide-XP/minimap CVar was found in the matching source. The generic frame visibility API can hide MinimapCluster and the current XP containers under StatusTrackingBarManager. ExpStatusBarTemplate identifies the player bar with isExpBar; containers can switch to reputation, so never hide the entire manager or override CanShowBar.

Use independent per-character hideExperienceBar/hideMinimap flags, OFF in all presets, ordinary native checkboxes in Interface, full locale coverage and existing restore/status plumbing. Lazily attach secure post-hooks only after opt-in; defer/coalesce reconciliation and all writes outside combat, skip missing/forbidden frames, preserve the latest native Show/Hide/SetShown intent, and restore on uncheck/logout. EditMode wrappers can break snapped layouts: use the existing saved widget HideBase when available, without replacing methods or invoking layout/manager updates. No reparenting, CVar changes, new renderers, polling or gamepad binding calls. Leave the native widgets editable in Edit Mode. The owner verified both controls in Forever, but found that default-position action bars only fill hidden XP space after a pet action triggers a native layout update. Request the same EditModeManager.UpdateBottomActionBarPositions event used by native UpdateShownState once after actual XP-container visibility changes, including restoration. Coalesce multiple container transitions, defer in combat and retain failed/not-ready layout requests for later retry. Never set action-bar anchors manually or resize native bars. The owner tested final preview c4f4dd6, confirmed both controls and immediate layout behavior work, approved squash merge #41 (main 379c30b) and explicitly authorized release. Prepare 1.6.0 via the established publisher. First-shipping feature metadata identifies NQH_HIDE_EXPERIENCE_BAR and NQH_HIDE_MINIMAP, preserving pending unseen markers and all saved choices. All 19 regression suites pass. Custom replacement HUDs are outside scope; physical-controller behavior is not claimed as tested.

## Emergency withdrawal and stable-runtime rollback — 2026-11-12

After publishing 1.6.0, the owner reported repeated ActionButton SetCooldown secret-value errors while using abilities and CompactUnitFrame oldR secret comparisons on Edit Mode entry, both tainted by NQH; disabling the addon stops the issue. #43 removes the addon-originated native action-bar layout notification and suspends hiding in Edit Mode, but remains an unverified candidate. GitHub Actions is experiencing a confirmed major outage; the test runs are queued without jobs. Do not describe #43 as verified or include it in the emergency rollback.

The owner authorized withdrawal, then requested 1.6.1 using the preceding stable version so users receive an automatic update. GitHub 1.6.0 was changed to a draft and its public ZIP returns 404; latest public GitHub release is 1.5.0. Its annotated tag stays fixed to preserve history and prevent tag reuse. CurseForge independently published file 9562944, so GitHub withdrawal alone does not remove it.

Prepare 1.6.1 with runtime bytes restored from v1.5.0 except the TOC version. Restore matching stable tests, add upgrade/retained-settings coverage, compare every packaged runtime byte with v1.5.0 and preserve native timers/all existing preferences. Remove HUD runtime/controls rather than selectively guessing which new interaction is safe. Saved hideExperienceBar/hideMinimap flags remain inert; do not erase them. Existing 1.6.0 upgrade baseline advances to 1.6.1 with a neutral fix notice and no new feature history. Users should fully exit/restart to clear an already tainted session. Keep #43 separate. CurseForge description returns to the benefit-first eleven-control stable copy with a rollback note and separate Issues/Source links.

## HUD reintroduction approved — 2026-11-12

The owner tested #43 candidate df5959d (manual build 43101120952), reported no further errors, and accepted the remaining XP gap until native layout updates. The ForceUpdateAction probe printed its own diagnostic but did not affect layout, so it is rejected. Read-only external research found XPBarEnhanced explicitly documenting the same native-layout/secret-color taint family and accepting the same delayed native layout; CleanUI reparents frames and ForeverClassicUI owns a replacement layout, neither preserving the requested behavior. No runtime workaround was adopted from them.

The owner then explicitly requested release. Prepare 1.7.0 on current stable 1.6.1, restoring the exact verified candidate runtime except TOC version and explicit reintroduction notice metadata. Keep saved choices and default/preset OFF, EditMode suspension and combat deferral. Preserve rollback/release history; do not merge the obsolete #43 base wholesale. No immediate-gap guarantee, fake skill, pet-autocast toggle, ForceUpdateAction, manual coordinates or native layout callback. Record the reintroduced controls in 1.7.0 feature history so users returning from rollback see them. Validate all 19 suites and exact final-head CI; use the established publisher and separately verify CurseForge visibility. The actual reported scenario was owner-tested, not physical-controller behavior or universal taint safety.

## Split map guidance preview — 2026-11-20

The owner approved replacing the general map checkbox with two equal-rank negative controls: hide unfinished objectives and hide turn-in locations. Legacy enabled remains the objective choice; hideQuestTurnIns migrates from it only when missing. Both ON preserves former behavior, both OFF restores the native global layer and personal CVars, mixed modes reuse the isolated native map widgets for the permitted class. Individual Show hint remains an override; removing it returns the quest to global rules. Presets/restoration set both together; normal checkbox setters remain independent. No watch-list changes or automatic new SuperTrack selection.

Use native ReadyForTurnIn (fallback IsComplete only if the former API is absent), raw C journal/map coordinates and existing native art. No shared Lua caches, native journal/layout dispatch, location database or minimap texture override. Missing metadata is not guessed. Native minimap hints cannot be restored per quest and the common hint layer remains suppressed in mixed modes. Existing questgiver-icon limitations remain.

Requested output is a separate PR and installable preview ZIP; not merge/release. Keep the pending dungeon/raid PR #46 independent. Owner testing should cover the two classes, manual overrides, completion, reload, native restoration and the previous waypoint/controller regression scenarios. The added integration suite models real core/blob/marker modules but cannot prove rendered appearance or absence of taint.

### Marker-hover correction — 2026-11-20

The owner tested the split-map preview and reported that turn-in marker tooltips still show numeric quest levels, while rapidly moving between markers flickers the journal titles. Native QuestPinMixin entry/leave dispatch MapCanvas.QuestPin.OnEnter/OnLeave; QuestLogScrollFrameMixin responds with QuestLogQuests_Update, and the existing deferred title filter runs afterward. The candidate removes both dispatch routes on owned marker pins, keeping their native click scripts and replacing only mouse hover with a private tooltip. Construct titles from raw C quest data and apply independent level/difficulty preferences before SetText; retain title-internal numbers. Mouse hover no longer highlights/auto-scrolls the journal. Do not replace native global return functions, shared tooltip behavior or the journal renderer to force earlier filtering. Owned blob rendering remains unchanged.

The controller tooltip shares title formatting and now accepts automatically allowed map classes as well as explicit reveals. Separate mouse/controller tooltip lifetimes preserve input-mode/combat/map-close cleanup. Regression tests reject shared tooltip/cache/event access, XML-captured native hover, and a forbidden level reaching SetText. Owner retest remains required; no claim of real-client taint safety from mocks.

The owner verified that the private-hover correction appears to work, then requested the native inner/outer marker glow. Source inspection of Blizzard_POIButton/POIButton.lua/.xml and QuestDataProvider.xml identifies HighlightTexture and LinkGlow already instantiated by QuestPinTemplate. Reuse these exact regions via visibility APIs rather than creating new textures, calling the native entry handler or mutating POIButtonHighlightManager. That manager dispatches global events. Preserve the independent selected Glow and snapshot/restore prior region visibility on leave/hide/release; use the same scoped helper for private controller hover. Tests cover repeated enter, prior highlight preservation, selected glow and controller switching. Visual parity still needs owner review.

## Release 1.8.0 authorized — 2026-11-20

The owner tested final PR #48 preview 814b31c, confirmed the split map guidance, private hover and native glow work, and explicitly requested release. Prepare 1.8.0 with those runtime bytes unchanged except TOC version and the new/updated map-row feature metadata. Publish through the existing release-request workflow after final-head build passes and squash merge. Pending instance exception #46 is not included. Update benefit-first CurseForge copy with separate Issues/Source links and the per-quest minimap limitation; listing editing is manual. Preserve runtime data/choices, shared standards pin and all previous native layout/cache restrictions. The owner report is scenario-specific, not physical-controller or universal taint verification.

## Recurring native-marker journal flicker preview — 2026-11-29

The owner reports periodic title-level flicker in released 1.8.0. Start from main 8b71aab, separate from pending instance PR #46. Source-confirmed chain at Gethe/wow-ui-source forever d9c22e3 (1.60.1 build 71139): QuestPinMixin.OnLoad assigns UpdateTooltip=OnMouseEnter; GameTooltip_OnUpdate periodically invokes owner.UpdateTooltip; native pin entry dispatches MapCanvas.QuestPin.OnEnter; QuestLogScrollFrameMixin.OnMapCanvasPinEnter calls QuestLogQuests_Update. That rebuild writes Camelot's unconditional [level+] prefix, while NQH previously filtered only in After(0). The owned-pin workaround in 1.8.0 does not cover native pins when both map controls are OFF. This confirms a reachable code path and an automated reproduction, not the exact owner-client trace.

QuestLogQuests_AddQuestButton and SetupQuestTitleTextColor are local helpers, not safe exported hook points. The candidate uses the narrow accessible boundary after QuestLogQuests_Update and row enter/leave: secure post-hooks correct only existing journal Text/TagText, synchronously before returning to rendering. Captured XML scripts get the same scoped post-handler. Do not replace native return functions or globally hook FontStrings. Do not dispatch native events, invoke journal/layout/cache helpers, or synchronously traverse/write tracker regions. Existing snapshots preserve restoration and title decorations. Combat, forbidden/protected regions retain deferral/skip behavior; native text may be visible during combat until reconciliation rather than violating the existing write guard. This is not a universal taint-safety claim.

The new regression samples state before timers flush, loads real core/owned-marker/private-tooltip/presentation modules, and models the native periodic tooltip path. It fails against the prior module and passes the candidate across all four map modes, independent level/difficulty flags, repeated stationary/rapid hover, pooled reuse and combat restoration. Existing presentation tests previously required the deferred leak; the changed assertion now requires same-update concealment, while tracker deferral is tested separately. Preserve all saved settings, owned marker isolation and native pin interactions. Provide a PR and single-ZIP preview only; no version bump, merge, release or CurseForge publication. Owner should test stationary hover with both map controls OFF, rapid moves, owned pins, row hover, settings toggles, reload, combat recovery and prior waypoint/controller warning scenarios.

## Dungeon/raid guidance exception preview — 2026-11-17

The owner requested an optional location-based exception to avoid missing quest interactions/loot during rushed dungeon play. Final scope restores quest tooltip lines, quest/special NPC names and native yellow quest-progress messages. Map markers and navigation retain normal hiding and manual Show hint behavior; the owner rejected automatic marker restoration because Forever has no dungeon maps. Preserve prices, levels and all unrelated restrictions. Implement per-character restoreGuidanceInInstances, default OFF, using native IsInInstance() (documented in Forever InstanceDocumentation.lua) with inside=true and type party/raid. Outdoor groups, PvP, arenas, scenarios and unknown types do not qualify.

Keep saved restriction flags and quest permissions untouched. The tooltip/NPC/progress native checkbox getters read configured choices independently of effective state. Restore original personal NPC-name CVar baselines, never force 1 against player-owned Blizzard preferences. Coalesce NPC-name/progress refresh after login/reload and zone/loading transitions outside combat/loading, recheck state and drop stale callbacks after logout. Preserve failed backup recovery. Never refresh map pins or change map/navigation enforcement through the exception. Existing presets retain the policy; explicit restore/native defaults disable it.

All locales ship together. Keep this in PR #46 with a verified installable preview ZIP; no release requested. Actual instance rendering and the reported gameplay scenario still need owner verification. Do not promise every quest object or boss loot is highlighted: the addon only removes its own three suppressions.

### Instance exception resumed — 2026-11-21

The owner observed that #46 was excluded from 1.8.0 and asked to finish it, adding native yellow objective-count progress messages (for example item 1/5). Update the existing default-OFF per-character policy to cover tooltips, quest/special NPC names and progress announcements only. Synchronize with stable main, preserving the split map controls, private marker tooltips/glow, clean listing files and original CVar/message-type baselines. Prices, levels/colors, map/navigation, tracker, timers, borders and HUD remain configured. Real progress filtering now uses its effective getter while native checkbox state reads the saved flag. The queue refreshes native message categories on context/toggle changes without touching unrelated warnings. This is a preview update and build request; no new release authorization yet.

On 2026-11-29 the owner explicitly approved merging #46 and requested a release after it. Synchronize with the owner-verified journal flicker fix #50; preserve that runtime and all existing preferences. This approval authorizes the established release workflow. Do not infer physical-controller testing or universal taint safety from approval.

## Release 1.9.0 authorized — 2026-11-29

The owner verified journal flicker preview c2f1bb9, approved #50, then explicitly approved #46 and requested release after it. #46 was synchronized with #50 and merged after all 23 suites and its required build passed. Prepare 1.9.0 from merged 9bc268c with only TOC/version notice metadata changes to runtime. Include the default-OFF three-effect instance policy and the journal correction; preserve all unrelated settings, personal baselines, native interactions and combat guards. Record NQH_INSTANCE_GUIDANCE as new in 1.9.0, update the clean public description files with quest features first and publish through the existing release-request workflow. Verify exact-final-head CI, package bytes, tag target, GitHub asset and CurseForge independently. Listing text is a manual handoff through docs/CURSEFORGE_PUBLISHING.md. Owner approval is not a universal taint/controller claim.
