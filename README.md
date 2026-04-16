# Space Tower Defense MVP

Godot 4.6 faith-era demo for an open-map core-defense game.

## Current demo

- One large map with free tower placement
- One full `Faith Era` run with 15 waves
- Five tower archetypes:
  - `Oracle Tower`: single target
  - `Censer Array`: area damage
  - `Judgment Lattice`: chain damage
  - `Ascension Spire`: gains power on kills
  - `Choir Beacon`: buffs nearby towers
- Three enemy types for the faith-era invasion
- Wave stipends plus enemy kill rewards to support long-form building
- Tower selection panel with name, description, and key stats

## Controls

- `Left Click`: place the currently selected tower
- `WASD / Arrow Keys`: move camera
- `Mouse Wheel`: zoom camera

## Run

1. Open this folder with Godot 4.6
2. Run `res://scenes/main.tscn`
3. Pick a tower from the right-side panel
4. Place towers on legal ground and defend the core for 15 waves

## Notes

- The long-term story direction is darker than the current presentation: the player faction is meant to evolve from apparent guardians into hidden rulers and conquerors.
- Art is intentionally placeholder-heavy in this demo so the combat loop and structure can be tuned first.
