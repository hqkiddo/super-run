# Super-Run

An elemental adventure game for macOS — run, fight, learn math, and unlock superpowers!

Built with **Godot 4** (free and open source).

## Also in this repo

Two more Godot games live in subfolders — **Import** each folder separately in Godot (each has its own `project.godot`):

- [`corrupted-princess/`](corrupted-princess/) — Save the princess from 8 monster curses; weapon shop and potions
- [`thief/`](thief/) — Play as a cop; handcuff thieves across 18 levels and bring them to your police car

## How to Play

1. **Install Godot 4** from [godotengine.org/download](https://godotengine.org/download/macos/)
2. Open Godot → **Import** → select this folder (`super-run`)
3. Press **F5** (or click Play) to start!

### Controls

| Key | Action |
|-----|--------|
| A / D or Arrow keys | Move left / right |
| W / Space | Jump |
| Shift | Speed dash (Air power) |
| J | Punch (earn coins!) |
| K | Ice trap (unlock in Chapter 2) |
| L | Fire burst (unlock in Chapter 3) |

### Game Flow

1. Pick your **player profile** and **grade level** (K through 8th grade math)
2. **Run** through the zone — dodge obstacles, punch bots for coins
3. **Fight** in the arena — defeat bots and the boss
4. **Die?** Solve a math problem to respawn! Get 3 in a row for bonus coins
5. Visit the **Element Lab** to upgrade powers with coins
6. Unlock new chapters and powers as you progress!

## Chapters

1. **The Neutral Zone** — Speed (Air)
2. **Aqua District** — Ice Trap (Water)
3. **Ember Heights** — Fire Burst (Fire)

## For Parents

- Math is required to continue after dying
- Grade levels: Kinder, Early (1-2), Middle (3-4), Upper (5-6), Challenge (7-8)
- Wrong answers show hints, not punishment
- Edit `data/math_questions.json` to add your own problems!

## Project Structure

```
super-run/
├── project.godot       # Godot project file
├── scenes/             # Game scenes (menus, levels, UI)
├── scripts/            # GDScript game logic
├── data/               # Math questions & story dialogue
├── assets/             # Sprites and sounds (add your own!)
└── docs/               # Design specification
```

## Siblings

Up to 3 player profiles — each saves their own grade, coins, and progress.
