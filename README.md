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
│   ├── Main.hx          # entry point
│   └── states/
│       ├── MenuState.hx # main menu (placeholder)
│       └── PlayState.hx # gameplay (placeholder)
├── assets/
│   ├── data/            # charts, configs (json)
│   ├── images/          # sprites, backgrounds
│   ├── music/           # instrumentals, vocals
│   └── sounds/          # sfx
├── export/     # compiled builds (ignored by git)
├── docs/       # design notes and documentation
└── project.xml # OpenFL/Lime build config
```

## Roadmap
- [ ] Chart loading system (JSON parsing)
- [ ] Note spawning and scrolling
- [ ] Input + hit windows (sick/good/bad/shit)
- [ ] Health system / game over
- [ ] Week select / freeplay menu
