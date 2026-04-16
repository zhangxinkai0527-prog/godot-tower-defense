# Manual Test Plan

## Flow

1. The project opens in Godot 4.6 without parser errors.
2. `main.tscn` runs and shows the open battlefield plus the right-side tower panel.
3. The HUD shows era, gold, base health, wave count, status, tower information, inspector panel, and settings button.

## Building

1. Clicking a tower button enters build mode and shows a cursor-following build preview.
2. Right-click cancels the current build preview without placing a tower.
3. Left-clicking valid ground builds the selected tower and deducts its cost.
4. Clicking too close to the map edge, core, or another tower does not build and shows feedback.
5. Clicking an enemy or an existing tower while build mode is active opens inspection only and does not accidentally place a new tower.

## Inspection and language

1. Clicking a tower opens inspector details for that tower.
2. Clicking an enemy opens inspector details for that enemy.
3. Clicking the settings button opens the language panel.
4. Switching between English and Chinese updates the visible UI labels and entity names/descriptions.

## Towers

1. `Oracle Tower` attacks one target reliably.
2. `Censer Array` damages all enemies inside its full attack range on each pulse.
3. `Judgment Lattice` chains between nearby enemies.
4. `Ascension Spire` becomes stronger after landing kills, and its inspector damage value updates after growth.
5. `Choir Beacon` buffs nearby offensive towers.
6. All tower ranges feel noticeably larger than before.

## Effects and enemy abilities

1. Single-target towers show a short beam to their target.
2. `Censer Array` shows a visible impact ring when its splash attack lands.
3. `Judgment Lattice` shows a chained lightning line through multiple targets.
4. `Choir Beacon` continuously emits a visible support pulse.
5. `Heretic Scout` periodically sprints and visibly pulses while accelerating.
6. `Shield Cruiser` takes reduced damage and shows an armored ring.
7. `Void Priest` emits a support pulse that heals or hastes nearby enemies.

## Economy and waves

1. The run contains 15 waves.
2. Early waves begin with only a few weak enemies and ramp up gradually instead of overwhelming the player immediately.
3. Armored and support enemies appear later in the run rather than at the very start.
4. Each wave grants a stipend of faith resources.
5. Enemy kills also grant faith.
6. The player can reasonably afford to expand defenses throughout the full run.

## Win / loss

1. If the core health reaches zero, the game ends in defeat.
2. If all 15 waves are cleared and no enemies remain, the game ends in victory.
