# Forge Engine

An engine for Friday Night Funkin' built from scratch.

## Project Status
🚧 In development — just getting started.

## Stack
- **Haxe** (4.3.3+)
- **HaxeFlixel** (plus flixel-addons, flixel-ui)
- **OpenFL / Lime** for rendering

## Setup
1. Install [Haxe](https://haxe.org/download/) and [Neko](https://nekovm.org/download/).
2. Grab haxelib and the libraries we need:
   ```bash
   haxelib install lime
   haxelib install openfl
   haxelib install flixel
   haxelib install flixel-addons
   haxelib install flixel-ui
   haxelib run lime setup
   ```
3. Build and run (swap the target for whatever you're on):
   ```bash
   haxelib run lime test windows
   # or: haxelib run lime test linux / mac / html5
   ```

## Structure
```
forge-engine/
├── source/
│   ├── Main.hx            # entry point, boots straight into PlayState
│   ├── backend/
│   │   ├── Conductor.hx    # BPM/song-position tracking
│   │   └── Song.hx         # chart loading (Psych-compatible JSON)
│   ├── objects/
│   │   ├── Note.hx         # a single note/sustain segment
│   │   └── StrumNote.hx    # the receptor each note scrolls toward
│   └── states/
│       └── PlayState.hx    # the actual gameplay loop
├── assets/
│   ├── data/            # charts (json) — includes a test chart at data/test/easy.json
│   ├── images/          # sprites, backgrounds
│   ├── music/           # instrumentals, vocals
│   └── sounds/          # sfx
├── export/     # compiled builds (ignored by git)
├── docs/       # design notes and documentation
└── project.xml # OpenFL/Lime build config
```

## Where things stand
No menus, no week select — just chart + song playback, on purpose. Right
now you can boot straight into a test chart (`assets/data/test/easy.json`)
with placeholder colored-block notes; no instrumental required, since
Conductor falls back to its own clock if there's no audio loaded.

## Roadmap
- [x] Chart loading (Psych-compatible JSON)
- [x] Note spawning and scrolling
- [x] Sustain/hold notes (input system ported from Lua to native Haxe)
- [ ] Real arrow sprites/animations (placeholders are just colored blocks for now)
- [ ] Judgment tiers (sick/good/bad/shit) instead of a flat hit/miss
- [ ] Health system / game over
- [ ] Broader Psych chart features (events, BPM changes mid-song)
- [ ] Week select / freeplay menu (later, not a priority right now)
