# Eltruism Fixes

Small fixes for [Eltruism](https://github.com/eltreum0/eltruism) (ElvUI_EltreumUI) that live
outside it, so an Eltruism update does not undo them. WoW: Forever (16001).

> [!NOTE]
> **Inspiration:** crit and haste in Eltruism's bottom bar went blank during combat.

## Fixes

The game keeps your stats secret in combat, and Eltruism's stat datatexts cannot handle that. With
this addon they show the real numbers, and they update as soon as combat ends.

| Datatext | Without the addon | With it |
|---|---|---|
| Eltruism Stats 1: crit, haste | `N/A` | real numbers |
| Eltruism Stats 2: power, hit | `N/A` | real numbers, see below |
| Eltruism Stats 3: armor, dodge | `N/A` | real numbers |
| Eltruism Spell Haste | Lua error | real number |

- After a `/reload` in combat, Stats 1 and 2 stay on `N/A` until that combat is over.
- Power and hit are totals Eltruism adds up itself, which is not possible with secret numbers. The
  addon uses the game's own total when that equals Eltruism's outside combat. Otherwise attack power
  is shown as its parts, such as `200+50-10` (base, buffs, debuffs), and hit stays on `N/A`.
- The tooltip of these datatexts still shows `N/A` in combat.

### Stutter with the mouse on the bar

With the mouse on the fps and latency (ElvUI's *System* datatext, in Eltruism's bar) the game stood still for a
moment each second: its tooltip measures the memory of every addon, over and over. Now that happens behind the
loading screen, and when you press Shift; the tooltip says from when the numbers are.

## How it works

`System.lua` calls ElvUI's own tooltip with the word ElvUI uses in combat to skip measuring, and tells it the
mouse left, so that it does not draw each second.

Addons may not calculate with a secret number or compare it, but may format one and pass the
result to a FontString, which shows it. ElvUI keeps every datatext in
`DataTexts.RegisteredDataTexts` and only assigns them to a panel at login, so the addon replaces a
datatext's `eventFunc` while loading (`## RequiredDeps: ElvUI_EltreumUI`).

`Datatext.lua` lets Eltruism draw on a stand-in panel. What Eltruism can read goes to the real text
unchanged; `N/A` is replaced by the formatted secret number, in Eltruism's own format, value colour
included. Which number that is (weapon or spell, which school, healing) depends on class and spec,
and is learned from what Eltruism shows while the stats are readable: the addon looks for the
function that gives the same number.

`ADDON_RESTRICTION_STATE_CHANGED` is added to the datatexts' events. It fires right before the
stats become secret and right after they are readable again.

Eltruism's other datatexts (teleports, honor, loot method, ammo, config) do not use these stats;
the teleports one already skips combat itself.

With _DebugLog installed, `Debug.lua` logs which datatexts were fixed and which stats it recognised,
in a tab of its own under `/dl`.

## Development

```
..\Huntsworn\.lua\bin\lua.exe tests\check.lua
```

Lint (StyLua, WoW Lua LS) and the busted specs with 100% line coverage; `tests\setup-lua.ps1`
builds a local `.lua\` instead.
