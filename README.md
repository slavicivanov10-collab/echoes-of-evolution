# ECHOES OF EVOLUTION — Godot Prototype 01

A self-contained 2D dark-fantasy action-platformer prototype. Built for **Godot 4.3+** (recommended: current stable Godot 4.8). It uses GDScript and procedurally drawn placeholder art, so no external asset packs or plugins are required to open the project.

## Open the project

1. Download and extract `Echoes_of_Evolution_Godot_Prototype.zip`.
2. Open Godot.
3. In the Project Manager, choose **Import** and select the extracted `project.godot` file.
4. Open the project and press **F6/F5** (or the Play button).

You do not need to copy or paste any code.

## Controls

| Action | Keyboard |
|---|---|
| Move | A / D or Left / Right |
| Jump | Space or W (release early for a short hop) |
| Dash | Left Shift |
| Light attack | J |
| Heavy attack | K |
| Evolution ability | F |
| Cycle unlocked mutation | Q |
| Switch unlocked racial form | R |
| Interact with the water conduit | E |
| Restart after defeat | Enter |

## What is playable in this prototype

- Side-scrolling movement with acceleration, air control, coyote time, jump cutting, wall jumps, and dash.
- Light and heavy attacks with forward hit checks and knockback.
- Three mutation concepts: Shadow Claws, Venom Gland, and Carapace Heart.
- Three racial patterns: Unbound, Elf, and Demon. The latter two are unlocked by finding their imprints.
- Mutation abilities: Shadow Step, Venom Burst, and Carapace Guard.
- Basic enemy encounters and a larger boss encounter.
- A small exploration route with platforms and collectible evolution imprints.
- One world-state interaction: restoring a contaminated water conduit changes the environment and HUD.
- A camera-following player, health UI, status messages, and restart flow.

## Current prototype limitations

This is an early mechanics prototype, not a finished commercial game. Character and environment art are procedural placeholders; the project does not yet contain final sprite sheets, frame-by-frame animation, audio, save/load, a full map, dialogue trees, or the complete five-kingdom campaign. The combat, enemy AI, and world-state system are intentionally small so they can be tested before expanding the game.

## Project structure

- `project.godot` — project configuration and main scene setting.
- `scenes/main.tscn` — main entry scene.
- `scripts/game.gd` — world construction, HUD, pickups, and world interaction.
- `scripts/player.gd` — movement, combat, mutations, racial patterns, and procedural character drawing.
- `scripts/enemy.gd` — basic enemy and boss behavior.
- `scripts/pickup.gd` — collectible evolution imprints.

## Recommended next development milestone

Replace the procedural placeholder character with a designed sprite sheet and proper animation state machine; then add hitboxes/hurtboxes, attack animation timing, enemy telegraphs, and a more complete boss encounter.
