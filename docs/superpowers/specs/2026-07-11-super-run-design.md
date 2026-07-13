# Super-Run Design Specification

**Date:** 2026-07-11  
**Status:** Approved  
**Platform:** macOS desktop (Godot 4)

## Overview

Super-Run is a 2D elemental adventure game where the player starts as a **Noobie** with no element and progresses through story chapters to unlock powers themed around Air, Water, Fire, Earth, and Storm. Gameplay alternates between a side-scrolling run phase and an arena fight phase. Death triggers a math challenge at the player's selected grade level.

## Design Decisions

| Decision | Choice |
|----------|--------|
| Game style | Hybrid — run zones, then fight at the end |
| Character | Start as neutral Noobie; powers map to elements |
| Multiplayer | Solo vs computer players |
| Story | Story chapters with cutscenes |
| Math | 1 problem to respawn + streak bonus for 3 correct in a row |
| Powers | Beat chapters to discover; spend coins to upgrade |

## Story Chapters

1. **The Neutral Zone** — Speed (Air). Tutorial boss: rock-bot.
2. **Aqua District** — Ice Trap (Water). Canals and bridges theme.
3. **Ember Heights** — Fire Burst (Fire). Warm city theme.
4. **Terra Gardens** — Earth Wall (Earth). Parks theme.
5. **Storm Spire** — Storm Stun. Cloud/wind theme.
6. **Elemental Crossroads** — Final boss with mixed elements.

Mentor character: **Coach Gale**. Cutscenes use text boxes with portraits.

**IP:** Original names and art only — Elemental-inspired vibe, no Disney/Pixar trademarks.

## Gameplay Loop

### Run Phase
- Side-scrolling auto-run through zone
- Dodge obstacles and rival bots with Speed dash
- Punch bots for coins without stopping

### Arena Phase
- Small arena vs 2–3 CPU bots, then boss
- Powers have cooldowns
- Win awards coins and chapter progress

### Death and Math
- Death pauses game → math screen at saved grade → 1 correct answer → respawn with brief invincibility
- 3 correct answers in a row (across deaths) → bonus coins + celebration VFX
- Wrong answers show hints, allow retry

### Grade Profiles

| Profile | Grades | Example problems |
|---------|--------|------------------|
| Kinder | K | Count objects, simple shapes |
| Early | 1–2 | Addition/subtraction within 20 |
| Middle | 3–4 | Multiplication, fractions intro |
| Upper | 5–6 | Decimals, PEMDAS, word problems |
| Challenge | 7–8 | Pre-algebra, ratios, negatives |

Each sibling gets a save slot with independent grade, coins, and progress.

## Power System

| Power | Element | Unlock | Upgrades (coins) |
|-------|---------|--------|------------------|
| Speed | Air | Start | Faster dash, longer dodge |
| Ice Trap | Water | Beat Ch. 2 | Bigger trap, longer freeze |
| Fire Burst | Fire | Beat Ch. 3 | Wider flame, shorter cooldown |
| Earth Wall | Earth | Beat Ch. 4 | Taller wall, blocks more |
| Storm Stun | Storm | Beat Ch. 5 | Longer stun radius |

Coins earned by punching bots. Powers cost cooldown during fights. Upgrades purchased in **Element Lab** between levels.

## Architecture

```
super-run/
├── project.godot
├── scenes/          # menus, levels, math quiz, shop
├── scripts/         # player, bots, math bank, saves
├── assets/          # sprites, sounds
└── data/
    ├── math_questions.json
    └── story_dialogue.json
```

### Autoloads
- `GameManager` — global state, scene transitions, streak tracking
- `MathBank` — question loading and generation by grade
- `SaveData` — profile persistence (JSON file in user data)

### Scenes
- `main_menu` — profile/grade selection, chapter select
- `cutscene` — dialogue between chapters
- `level` — orchestrates run → arena flow
- `run_phase` — side-scrolling segment
- `arena_phase` — fight segment
- `math_quiz` — overlay on death
- `element_lab` — shop between levels

## Build Phases

### Phase 1 — Playable Prototype
One run segment, arena fight, speed + punch, math on death, one bot.

### Phase 2 — Story + Progression
Chapters 1–3, cutscenes, Ice + Fire powers, grade picker, save profiles, Element Lab.

### Phase 3 — Full Polish
All 6 chapters, all powers, streak bonus, sounds, particles, menu polish.

## Parent-Facing Learning Goals

- Math required to continue after death
- Grade levels align with K–8 curriculum
- Hints on wrong answers, no punitive failure
- Streak bonus rewards sustained focus
- Editable `math_questions.json` for game engineering practice
