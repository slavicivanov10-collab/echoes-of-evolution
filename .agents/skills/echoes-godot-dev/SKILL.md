---
name: echoes-godot-dev
description: Develop, debug, and verify the Echoes of Evolution Godot project. Use whenever changing GDScript, scenes, project settings, movement, combat, enemies, evolution, racial forms, world systems, or when the user reports a Godot error.
---

# Echoes of Evolution — Godot development workflow

## Project constraints
- This is a 2D dark-fantasy action Metroidvania made in Godot 4.x with GDScript.
- Core pillars: responsive movement/combat, hybrid monster evolution, switchable racial forms, and a world whose ecology, welfare, economy, and social stability react to player decisions.
- Preserve the existing architecture unless a refactor is clearly justified. Inspect related scenes/scripts before changing them.
- Keep the project runnable after each focused change. Never claim runtime verification unless a Godot test actually completed successfully.
- Check licenses, size, import requirements, and necessity before adding external assets or plugins.

## Required verification workflow
1. Inspect relevant scripts, scenes, project settings, and the current Git diff before editing.
2. Make the smallest coherent change. Do not overwrite unrelated user work.
3. Use the `echoes_godot` MCP tools when available:
   - `godot_project_info` to confirm the local project and engine.
   - `godot_validate_project` after script, scene, or project-setting changes.
   - `godot_run_smoke_test` after behavior changes.
   - `godot_test_scene` for a targeted scene test.
   - `godot_last_test_report` to inspect full logs after a failed run.
4. If MCP tools are unavailable, use the installed Godot executable with `--headless --editor --path <project> --quit` and `--headless --path <project> --quit-after 240`, or clearly state that local runtime testing could not be performed.
5. Inspect output for `SCRIPT ERROR`, `Parse Error`, `ERROR`, failed resource loads, and warnings. Distinguish warnings from errors.
6. Review the final diff and report exactly which files changed, which tests ran, and which tests passed or failed.

## Gameplay implementation guidance
- Movement should use acceleration/deceleration, air control, coyote time, jump buffering, jump cutting, dash recovery, and consistent collision behavior. Never erase a newly assigned jump velocity just because `is_on_floor()` still reflects the previous physics frame.
- Combat needs readable startup/active/recovery windows, hit feedback, and enemy telegraphs. Avoid unlimited attack-cancel loops.
- Mutations must visibly change the body and meaningfully affect abilities or movement. Preserve build trade-offs.
- Racial forms should change appearance and social interactions without erasing the chosen mutation build. Appearance must not automatically equal trust.
- SDG-inspired world changes need trade-offs and visible consequences; avoid simplistic one-button solutions.

## Safety and change management
- Do not run arbitrary shell commands through the MCP server. Its tools are restricted to the configured Godot project and fixed test operations.
- Do not expose a local Godot editor, filesystem, or command shell through a public tunnel.
- Never force-push, reset, or overwrite the user's branch. Prefer a feature branch and pull request for shared Git history.
