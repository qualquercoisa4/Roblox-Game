# Weapons Lab — 0.1.0

Dedicated branch, based on main at the time of creation. Build with `rojo build weapons-lab.project.json -o WeaponsLab.rbxl`. Open the result in Studio and publish as a **new private experience**. Never replace the production or Devlog places. No saves, world generation or teleports. LAB button / F6 opens the panel. Existing item definitions, combat and visual modules are reused; lab-specific forks provide explicit spawn/equip controls. Fixed four-surface arena. Live Studio validation pending.

### Bone daggers, stone maul and Grimório dos Mortos
Lab-only prototypes. Bone daggers retain iron dagger motion, 5 damage. Stone maul: 16 direct, radius 7, outer ring repels without damage. Necromancy has one regenerating skeleton and one captured hostile soul, server-owned, with no PvP or boss capture. Recipes are lab-specific. No persistent saves.

### Ancestral fists animation polish
Replace unstable dual hand IK with symmetric anatomical joint curves. Latch descent on the server and blend through impact and recovery. No change to launch velocity, damage, range, cooldown, or other weapon animation. Live visual verification still required.

### Manekita and Cajado de Gambiarra
Lab-only starter mage prototype; 8 damage, 4 mana, .8 s cooldown, short unstable curved projectile. Two mineable Manekita samples near (19,22). Cave ore selection opt-in prepared in lab Minerals, not activated in natural saved worlds; future promotion requires generation history revision and compatibility checks. No production changes.

### Dagger and crystal audio polish
Bone daggers register the same visual palette and swish as iron. Both use mirrored single-arm sword-like cuts, retaining damage, impact time and attack interval; ancestral stakes remain unchanged. Crystal mining uses distinct Creator Store recordings (9114588782 Glass Boom 2, 9114890176 Juice Glass Smashes 2), short fades, preloading and no duplicated hit on final fracture. Audio playback and animation require live verification.
