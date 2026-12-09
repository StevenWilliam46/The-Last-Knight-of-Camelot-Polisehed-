# The Last Knight of Camelot

A 2D top-down action RPG made with **Godot 4**.

Thornbury has fallen and goblins threaten the realm. You play as **Sir Cyrus**, the last knight of Camelot, who must answer King Arthur's summons, venture into the Goblin Hollow, and defeat the Goblin Warlord to save the kingdom.

## Features

- **Story-driven campaign** with a prologue, branching NPC dialogue and a quest log that tracks your progress.
- **Real-time combat**: melee attacks, dash with cooldown, quick healing, and a boss fight with its own health bar.
- **Three explorable areas**: the village of Thornbury, the Kingdom of Camelot and the Goblin Hollow dungeon.
- **Interiors to visit**: tavern, forge, apothecary, chapel, curio shop and the castle throne room.
- **Enemies**: torch goblins, TNT goblins that throw dynamite, and the Goblin Warlord boss.
- **RPG progression**: XP and level-ups, gold, inventory, equipment and shops.
- **World details**: breakable barrels and crates, treasure chests, pickups, wandering sheep, flickering torches and campfires.
- **Save / load system**, pause menu, settings and an animated main menu.
- Keyboard and gamepad support.

## Story

| # | Quest | Objective |
|---|-------|-----------|
| 1 | The King's Summons | Travel north through the village gate and answer King Arthur's summons in Camelot Castle. |
| 2 | The Goblin Hollow | Head east from the village and enter the Goblin Hollow. |
| 3 | The Goblin Warlord | Fight through the Hollow and defeat the Goblin Warlord. |
| 4 | Return to Camelot | Bring news of your victory to King Arthur. |
| 5 | Knight of the Realm | Camelot is safe. Explore, shop, and gear up! |

## Controls

| Action | Keys |
|--------|------|
| Move | `W` `A` `S` `D` / Arrow keys |
| Attack | `J` / `K` |
| Dash | `Space` / `Shift` |
| Interact / Talk | `E` / `F` |
| Inventory | `I` / `Tab` |
| Quick heal | `Q` |
| Pause | `Esc` / `P` |
| Choose dialogue option | `1` – `9` |

## Getting Started

### Requirements

- [Godot Engine 4.7](https://godotengine.org/download) (standard version, GDScript)

### Run from source

1. Clone this repository:
   ```bash
   git clone https://github.com/StevenWilliam46/The-Last-Knight-of-Camelot-Polisehed-.git
   ```
2. Open Godot, click **Import**, and select the `project.godot` file in the cloned folder.
3. Press **F5** (or the Play button) to start the game from the main menu.

### Build an executable

Use **Project → Export** in Godot. A Windows export preset is already included in `export_presets.cfg`.

## Project Structure

```
├── assets/          # Audio, fonts, icons, items, props, shaders, UI and story art
├── Asset/           # Tiny Swords sprite pack (Godot-ready)
├── resources/       # SpriteFrames (.tres) and the world tileset
├── scenes/
│   ├── entities/    # Player, enemies, NPCs, chests, doors, pickups
│   ├── interiors/   # Tavern, forge, apothecary, chapel, curio shop, throne room
│   ├── props/       # Trees, bushes, barrels, crates, torches, campfire, sheep
│   ├── story/       # Prologue
│   ├── ui/          # Main menu, HUD, dialogue box
│   ├── world/       # Village, Kingdom, Dungeon
│   └── dev/         # Test scenes (boss fight, dialogue preview)
├── scripts/
│   ├── autoload/    # Global singletons: Game, Items, Audio, Scenes, Dialogue
│   ├── entities/    # Player, enemy AI and interactable objects
│   ├── story/       # Prologue and cutscene runner
│   ├── ui/          # HUD, inventory, shop, pause menu, dialogue
│   └── world/       # Level and interior logic
└── project.godot
```

## Credits

- **Game design & programming**: Steven William
- **Art**: [Tiny Swords](https://pixelfrog-assets.itch.io/tiny-swords) by Pixel Frog
- **Fonts**: Pixelify Sans & Jersey 10 (SIL Open Font License)
- **Music**: RPG Village & RPG Battle themes, plus original menu & castle themes
- **Engine**: [Godot Engine](https://godotengine.org)
