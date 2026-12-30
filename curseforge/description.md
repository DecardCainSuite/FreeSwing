# Free Swing — CurseForge

## Fields

- **Project name:** Free Swing
- **Summary:** Swing timers for main hand, off hand and ranged, at exactly the size and style you want.
- **Main category:** Combat
- **Extra categories:** HUDs, Class (Warrior, Rogue, Hunter)
- **Logo:** `images/FreeSwing-logo-1024.png` (the 400 px version is there if needed)

## Gallery (title — description)

1. `images/fs_1.png` — **Free Swing** — Swing timers at exactly the size you want.
2. `images/fs_2.png` — **Text & icon** — Name, time, decimals, font and outline for each bar.
3. `images/fs_3.png` — **Auto Shot window** — The end of the reload in red: moving then delays the shot. Shown always, in combat or only while swinging.

---

## Description (paste into the Markdown editor)

# Free Swing

Main hand, off hand and ranged swing timers for WoW Forever.

## Features

- Three bars (main hand, off hand, ranged), each with its own size (no limit), scale, texture, colours, border and background.
- Texts: name and time (remaining, elapsed or both, with decimals), **font with a live preview**, size and outline; optional weapon icon on either side.
- Visibility: always, in combat, only while swinging, or hidden. Dims when your target is out of range.
- Live preview in the options, test mode, copy a bar's style to the others.
- **Unlock mode**: drag the bars, snap to each other or to a grid.
- **Profiles**: every character gets its own profile automatically; copy another character's, export / import.

**Want more fonts?** Install [SharedMedia Additional Fonts](https://www.curseforge.com/wow/addons/shared-media-additional-fonts) (or any LibSharedMedia font pack): its fonts appear automatically in the font lists.

## Auto Shot window

- On the **Ranged** bar, the end of the swing shows the Auto Shot window ("don't move"): it lights up when you must stand still, and turns bright red with *MOVING - shot delayed* if you move. Length, colour and text can be set.

## Commands

- `/swing` — options
- `/swing unlock` / `/swing lock` — move the bars
- `/swing test` — simulate a swing on every bar
- `/swing minimap` — show / hide the minimap button
- `/swing reset [mh|oh|rg|all]` — reset one bar or all of them
- `/swing <bar> width|height|scale <n>` — set a size directly (bar = mh, oh, rg or all)

## Free Hub

Free Swing works on its own. With **Free Hub** installed, its options open inside the hub next to the other Free addons, and a single minimap button replaces theirs.

## Notes

- Built for WoW Forever, using the game's swing event (the combat log is reserved to the game's own interface on this client).
- Bug reports and ideas are welcome in the comments.
