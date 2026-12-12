# Eltruism Fixes

Small fixes for [Eltruism](https://github.com/eltreum0/eltruism) (ElvUI_EltreumUI) that live
outside it, so an Eltruism update does not undo them. WoW: Forever (16001).

## Fixes

- **Crit and haste in combat.** The "Eltruism Stats 1" datatext shows `N/A` while the game keeps
  your stats secret, which it does in combat. With this addon it shows the real numbers, and it
  updates as soon as combat ends.

After a `/reload` in combat the datatext stays on `N/A` until that combat is over.

## How it works

Addons may not calculate with a secret number, but may pass one to a FontString, which shows it.
ElvUI keeps every datatext in `DataTexts.RegisteredDataTexts` and only assigns them to a panel at
login, so the addon replaces the datatext's `eventFunc` while loading
(`## RequiredDeps: ElvUI_EltreumUI`).

The replacement lets Eltruism draw on a stand-in panel. Readable numbers go to the real text
unchanged. From those the addon also sees whether Eltruism shows the weapon or the spell numbers
(which depends on class and spec): the shown crit is the weapon crit or it is not. When the stats
are secret it uses Eltruism's own format, value colour included, with the secret numbers of that
kind in place of `N/A`.

`ADDON_RESTRICTION_STATE_CHANGED` is added to the datatext's events. It fires right before the
stats become secret and right after they are readable again.

## Development

```
..\Huntsworn\.lua\bin\lua.exe tests\check.lua
```

Lint (StyLua, WoW Lua LS) and the busted specs with 100% line coverage; `tests\setup-lua.ps1`
builds a local `.lua\` instead.
