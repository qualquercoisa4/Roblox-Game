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

### Six class armor sets (lab only)
Iron 10% base +3 percentage points 3/3, heavy 20% +10% Smasher damage, rogue 10% -25% detection, witch 8% +30% mana regen, hunter 7% 10% ammo conservation, necromancer 4% +1 minion. Distinct themed cloth pieces avoid ambiguous mixed sets. Lab Armaduras tab equips complete sets; inventory shows defense and set progress. No main changes.

### Class armor art pass
Five individually authored low-poly sets: forged heavy plate, asymmetric stitched rogue outfit, faceted bent witch hat and robe, scout vest and foliage hood, sculpted skull and tattered necromancer mantle. Wedge panels and limb-relative fits; no imported assets. Original iron geometry and all recipes/stat values unchanged. Visual validation in Roblox still required.

### Early-tier mage, bone mask and companion spacing
Mage clothing is deliberately patched, muted, short and handmade. Bone set names change without changing IDs; mask uses a recessed leather backing, faceted ivory brow/cheek/nasal panels, teeth and leather lashings. Necromancy has independent slots and radius-aware spawn and post-movement separation; bee and tree pairs use opposite approaches and soft separation. Existing stats and recipes unchanged. Runtime visual/AI playtest pending.

### Deep and intermediate progression prototypes (lab only)
Ruby daggers: 10 base damage; +5% attack speed per consecutive hit on one target, up to +50%, expires after 2 s. Frost staff: 2 damage, nominal 6/s, 5 mana/s, non-stacking 20% horizontal slow on ordinary creatures, hold PC/mobile attack. Abyss staff: one orbit per use up to equipment capacity; 12 damage per spore, .8 s interval per orb, follows selected-weapon summon convention. Climbing hook: 60 stud reach, server raycast and AlignPosition, toggle or change selected item to release. Added snowball drop and provisional recipes for all three weapons, thread, iron chain, iron hook, grapple and flail. No jungle changes. Runtime validation and numerical balance pending.

### Desert ruins preview (lab only)
Fixed 2 x 2 desert chunks using the existing 128 x 128 stud sand quadrant; original sandstone masonry, jars, cactus, a standard loot chest and a smaller marked cache. Main chest guarantees all four test items plus patches, iron, wood, a treasure map and supplies. Equipment: bronze bracelet +10% movement (duplicates do not stack); sunglasses cosmetic; tank top +5% weapon/tool use cadence; flip-flops +15% movement; three clothing pieces give an additional +20 percentage points on actual sand. No defense. Bonuses add (+45% with all four on sand). Map marks a lab-only cache using a client-side X; patches are preview loot, backpack upgrade is not ported. LAB Ajustes offers direct travel and bracelet; Armaduras offers the complete desert outfit. Static jars; no live generator, persistence, or production changes. Runtime visual and balance validation pending.

### Desert preview refinement (lab only)
The desert now spans 4 x 2 chunks (256 x 128 studs), four extra chunks east of the original ruins; the extension is reserved for the future Lost Catacomb, not implemented yet. All ruin geometry and both standard chests are aligned to sampled terrain and the chests have exposed stone slabs. The tank top uses thin curved garment panels; the sandal slot preserves pants and supplies lightweight shorts for unclothed avatars. Sunglasses preserve hair; item IDs, stats and loot unchanged. The lab uses the game's map styling, surface-only with the full arena visible and a private red X upon using the treasure map; no floating world marker. LAB Ajustes has a shortcut to the new area. Automated checks cover chunk count, arena boundaries, map colours and equipment bonuses; live avatar and terrain appearance still require Roblox testing.
