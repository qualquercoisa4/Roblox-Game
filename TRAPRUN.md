# Trap Run 0.1.0

First multiplayer prototype, replacing the runtime of The Floor Is Lava. Original implementation is preserved in branch backup-floor-is-lava. Same place and universe; no old DataStore keys are written. Old monetization UI and flight gear are not loaded in this prototype. Existing purchases and passes are not migrated; do not sell legacy products until their treatment is defined.

## Gameplay
- Minimum two players. One controller, two at eight or more players. Role selection favors players with fewer controller turns.
- 12-second lobby countdown, 8-second preparation, 120-second race, 7-second result.
- Factory course with 15 manually activated traps, individual cooldowns, five checkpoints, and a separate controller walkway.
- Controllers press E, gamepad X, or the mobile ProximityPrompt; buttons are green when ready. HUD navigation jumps to neighboring stations or ahead of the leading runner.
- Runners use standard Roblox movement, respawn at the last checkpoint and compete for finishing rank. No lava rise, random events, shop, or new persistent progression yet.
- New arrivals wait in the lobby. A round ends early when everybody finishes or a role has no remaining players.

## Test checklist
Studio local server: two players and eight players; desktop and mobile emulation. Verify each trap's timing/collision, all checkpoint respawns, station travel, late joining, controller departure, finish order, countdown and reset. No Studio playtest has been performed. Existing experience name/icon/thumbnail still require separate rebranding.
