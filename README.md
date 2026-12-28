# 0.1.112 — Restore the HUD after teleporting

- [Production publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52343891584) confirmed for `6c8b581`, Survival revision 120 and lobby revision 109.
- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52343737656) confirmed for `42698bc`, Survival version 114 and lobby version 93. All 42 local test files passed.
- Recheck HUD visibility when travel starts and ends, including free-mode teleports that close the terminal without a new spawn. Respect other open panels and spawn readiness.
- Includes the map, catacomb and enemy changes through 0.1.111. Live Roblox checks remain pending.

# 0.1.111 — Species-specific combat

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52222327377) confirmed for `52e79b6`, Survival version 113 and lobby version 93. All 41 local test files passed, plus collider validation and both Rojo builds.
- [Guia de comportamento por dificuldade e dicas de esquiva](docs/0.1.111.md).
- Retire the shared ground attack rotation and its remote event. Give each of the 13 hostile types movement, timing or targeting changes tied to its existing behavior, including the mummy’s linen pull.
- Preserve map pins, private chest swaps, swarm balance, mummy scaling and original boss attacks. The 0.1.110 pattern guide below is historical.
- Local checks include mocked movement and collisions, mummy pulls and evasions, and client joint transforms. Live Roblox visuals, touch, performance and multiplayer remain unverified.

# 0.1.110 — Map markers, catacomb swaps and enemy skills

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52220677118) confirmed for `26c4923`, Survival version 112 and lobby version 93.
- [Guia em português com os 39 desbloqueios, valores e áreas de impacto](docs/0.1.110.md).
- Keep map pins at the actual location, group collisions and restore station icons. Allow full-bag swaps in both directions with private, persistent catacomb rewards.
- Scale mummy health, damage, phases, summons and falling rocks. Add three cumulative, telegraphed moves for each of 13 hostiles, including the wild swarm, mummy and Forest King.
- All 40 local test files passed, including 78 simulated casts, plus collider validation and both Rojo builds. Live Roblox visuals, touch, mobile performance and multiplayer checks remain pending.

# 0.1.109 — Combat and storage fixes

- [Production publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52218229176) confirmed for `ea5542e`, Survival revision 119 and lobby revision 108.
- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52218110237) confirmed for `b7e4689`, Survival version 111 and lobby version 92. All 38 local test files passed, plus collider validation and both Rojo builds.
- Includes all of 0.1.108. Fix the Tree Launcher failing before release, align its flight with ballistic aim and skip targets beyond projectile lifetime.
- Remove the second flail recovery delay after a charged throw. Skip untargetable creatures and use the same dagger arc against wild bees.
- Keep split amounts on chest clicks and drags. Cancel stale transfers when another viewer changes a selected stack. Recheck sight for open frontier chests and refresh relocated structures.
- Preserve favorite stacks recovered from a grave even if their original slot is occupied. Update the map migration fixture and exercise shared storage in the inventory suite.
- Automated checks use simulated players. Live Roblox Studio, touch and multiplayer checks remain pending.

# 0.1.108 — Combat, cave chests and hunger

- [Private validation and publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52177843809) confirmed for `2da691a`. Survival version 110, lobby version 91. Production unchanged.
- Private Devlog balance pass. Daggers reach 11 studs with a wider arc. Faster flail charge deals 6 damage every 0.55 seconds to nearby exposed creatures. Minimum throw range increased to 12.
- Bows, crossbows and the tree launcher compensate for gravity when aiming near visible creatures. Projectiles still collide in flight.
- Match cave chest tool and torch checks to the interaction range. Validate the actual model and line of sight on the server.
- Lower movement, swimming, jumping and regeneration hunger costs. Starvation damage ticks every 12 seconds. Live touch and multiplayer checks pending.

# 0.1.107 — Hanging fruit and memorials

- [Production release](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52165860921) confirmed for `0e3a4a5` after creator approval. Survival revision 118 and lobby revision 107. Automated validation passed.
- [Private Devlog validation and publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52165148032) passed for `ddfa70c`. Survival version 109, lobby version 90.
- Fix the vine orientation call that interrupted local fruit rendering before parenting the model.
- Three persistent memorial silhouettes, cut gemstones and wildflowers. Style derives from the grave ID without additional save data. Studio visual and mobile performance checks pending.

# 0.1.106 — Discovery, cave vines and grave recovery

- [Private Devlog publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52164246159) confirmed for `0d627c6`. Survival version 108 and lobby version 90. Automated validation passed, including grave transfers, loan safeguards, expiry, map discovery and depletion. Production promotion pending creator approval.
- Seven map filters control discovered sites, passages, treasure, resources, stations, graves and players. Replaces the 0.1.105 chest compass.
- Personal Primordial Fruit grows on cave vines, including the starter chamber on old saves. Existing cave harvest keys remain valid.
- Survival difficulty determines what stays in each private grave. Two hours of active play, warnings at ten and one minute, partial recovery and Cataclysm loan protection. Respawn at full health and half hunger. Three new journal achievements.
- Studio checks pending for touch, simultaneous players, visual placement and frame cost.

# 0.1.105 — Cave treasure distribution and visibility

- [Private Devlog publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52140129014) confirmed for `7df4880`. Survival version 107 and lobby version 89. Both Rojo builds and 33 local Luau suites passed.
- Spread cave caches across suitable junctions while retaining the desert quota. Existing worlds keep placed chests, partial inventories and spent IDs. A one-time pass fills missing quota slots in safe unvisited chunks.
- The cave minimap indicates the nearest remaining treasure of the current biome within 80 metres. A red X follows its bearing at the map edge and the title shows horizontal distance. Glowing motes mark covered lids.
- In five Small world simulations the worst sampled horizontal distance to a rooted chest dropped from about 1,579 to 702 studs. These are distances from tropical chunk centres outside the protected test strip. Live Roblox testing is pending.

# 0.1.104 — Watchtowers, shelters and cave treasures

- [Private Devlog publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52138546391) confirmed for `ffcf41a`. Lobby version 89 and survival version 106. Both Rojo builds and 33 local Luau suites passed. Live visual, performance, PC, mobile and multiplayer testing in Roblox remains pending.
- Forest watchtowers, riverside fishing cabins and snowy shelters use a one-time additive placement pass on unvisited sites. Each cave biome uses the desert cache quota and standard chest. Hold a torch within 12 studs for 5 seconds, use an iron axe on roots or use a pickaxe on sandstone.
- Six exploration accessories have unique wearable models, effects and translated guide entries. Use G or the Return button to channel the ring. Hold jump while falling to glide. Absolute cooldown deadlines travel with each member’s saved inventory.
- Empty natural chests close for all viewers, dissolve and leave only a collected ID. Individual crypt rewards wait for the final claimant. Player storage remains permanent.
- Added twelve journal achievements and PT, EN and ES entries. New regression suites cover five terrain seeds, protected chunks, quotas, depletion on reload, multiplayer transfers, interrupted thawing, models, controls and cooldowns.

# 0.1.103 — Difficulty and Forest King damage

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52133184363) confirmed for commit `8567f5d`. Lobby version 88 and survival version 105. Both Rojo builds and 21 Luau suites passed locally. Live playtesting pending.
- Replaces 0.1.102 mitigation. Each DEF absorbs 0.40 / 0.48 / 0.54 / 0.60 damage. No percentage cap. Positive hits deal at least 1, while zero-damage actions stay harmless.
- Forest King pursuit base damage rises from 30 to 36 and grab from 38 to 42. At 200 HP with 25 DEF, pursuit takes 17 / 9 / 8 / 7 hits to defeat a player without healing. Heavy attacks and the five-projectile volley retain their damage.

# 0.1.102 — Armor and fishing progression

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52130964939) confirmed for commit `2f7991a`. Lobby version 88 and survival version 104. Both Rojo builds and 21 Luau suites passed. Live playtesting pending.
- Armor absorbs at most 65% per hit, including PvP. At 25 defense a raw 30 hit now deals 15.71 / 17.50 / 18.89 / 20 across increasing difficulties, before considering enemy difficulty multipliers.
- Fishing keeps 49 bites per 100 rolls. With common bait, wood / iron / abissalite offer 0 / 2 / 3 weapon rolls per 100 instead of 4 each. Excellent bait raises these to 0 / 4 / 5 instead of 9. Common bait chest rolls fall from 10 to 4. Fish absorb the difference.
- Piranha daggers now deal 7 every 0.28s (35 theoretical single-target DPS with bites, between iron and ruby). Tide trident base damage drops from 19 to 14 and glow staff from 21 to 15, retaining their extra projectiles.

# 0.1.101 — Fishing arsenal, sea guardian and turning pages

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52124758172) confirmed for commit `be85ae6`. Lobby version 87 and survival version 103.
- The Angler’s Book now turns in both directions, with a shaded fold, gilded trim and reduced-motion support. The first book award retires its bonus roll per player in that world. Existing books in inventory seed the saved flag.
- Harp seals surface with a tapered spotted body, paddling foreflippers and a paired swimming tail.
- Forward thrusts, two trident fish, a line of seven fossil spires, three glacial arrows per ammunition unit with a half-second slow, piranha bites and three descending orbs with 150% combined base damage. Server simulation controls impacts.
- Leviathan's Scroll inherits the old tropical cave trident ID. The guardian marks targets, fires bolts and can lift and throw small ground enemies into others.
- Private Devlog only. Local Luau compilation, both Rojo builds and fishing suites checked. Live Studio visuals and mobile performance remain unverified.

# 0.1.100 — Ice fishing and the Angler’s Book

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52117750357) confirmed for commit `d4f7f02`. Lobby version 86 and survival version 102.
- Surface revision 10 reserves seeded 8 × 8 fishing pools in deep, level stretches of new snowy rivers. Protected chunks retain historical ice. The pool has a solid landing strip and a jump assist. Cold slows movement by 30% for ten seconds after immersion.
- [Seal model study](docs/foca.png) shows the front projection. Nearby seal pups surface periodically, blink and dive around approaching swimmers.
- Each landed reward has an independent 5% chance to include the Angler’s Book. Seven habitat pages and a complete 28-fish spread reveal confirmed catches from this version onward, including catches before finding the book.
- Local coverage, migration and journal checks passed. Both places built. The existing crypt test lacks a service mock. Live swimming physics, device performance and appearance need Studio review.

# 0.1.99 — Cooking pots, healing and mana

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52050433738) confirmed for commit `cb85147`. Lobby version 85 and survival version 101.
- Empty pots have a black basin. Nearby pots fill with liquid and show one floating model per ingredient type, then the result until collection. The menu defaults to recipes supported by the bag and nearby supplies.
- Forge a flask from one abissalite at the anvil. Brew healing or mana with 5, 10 or 15 berries and a flask. Medium brews add one matching mineral. Large healing uses five abissalite and one manekita. Large mana uses six manekita.
- Each tier restores 25, 75 or 150 up to the current cap. Both potion families share sickness for 25, 40 or 60 seconds. Meal, poison and sickness badges show signs, arrival order and timed details.
- Local flask, recipe, model and server consumption checks passed. The existing crypt encounter fixture still lacks a service mock. In-game visuals and touch controls need live review.

# 0.1.98 — Flush fish reliefs

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52048996593) confirmed for commit `efd55c4`. Lobby version 84 and survival version 100.
- Plaques display the outward half of each fish with its center plane seated on the wood. Both tail lobes and the full lateral profile remain visible. Checked the 28 species and wall placement locally. Studio visual review pending.

# 0.1.97 — Wall-mounted fish trophies

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52048440684) confirmed for commit `6c3d0df`. Lobby version 83 and survival version 99. Production unchanged.
- Craft any of the 28 raw fish with four wood and one iron bar at the bench. The resulting trophy inherits the fish's rarity and mounts like a painting on either face of a wood or stone wall.
- Each walnut plaque has iron straps, colored inlays and one to four diamond studs. The client fits the original 3D fish to the plaque and displays nearby catches.
- Crafting and wall placement checks passed for every species. The existing crypt encounter fixture still fails on its missing service mock. In-game visuals and mobile performance need review.

# 0.1.96 — Fish silhouettes and meals

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52046763204) confirmed for commit `08e8acb`. Lobby version 82 and survival version 98. Production unchanged.
- [Compare all 28 fish](docs/peixes.png) in a side projection of the model geometry, before trophy scaling and lighting. Species have individual body sections, jaws, tails, fins and markings.
- Raw and roasted fish use the same display scale across campfires, nearby cooking pots and two-handed eating. Cooked rare, epic and legendary catches grant the existing 3%, 6% and 10% meal bonuses for two minutes. Stronger active buffs keep their remaining time.
- Both places built. Geometry, scale, pose and meal checks passed. The existing crypt encounter test still fails on its missing service mock. Studio lighting, hand contact and mobile performance need live review.

# 0.1.95 — Trophy fish

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52045754358) confirmed for commit `094bfbb`. Lobby version 81 and survival version 97. Production unchanged.
- Rare, epic and legendary raw catches use progressively larger two-handed displays with forked tails, shimmering scales and pearl particles. Upper tiers have biome-specific fins and legendary fish cast a soft light. Hooked fish scale by tier.
- Both places built. Fishing tests covered 21 trophy designs, palm anchors and requested scale factors. Studio pose and performance review pending.

# 0.1.94 — Fishing weapon effects, river plants and item rarity

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52043577277) confirmed for commit `e1a3383`. Lobby version 80 and survival version 96. Production unchanged.
- Piranha daggers now slash with both hands. Spears and tridents trace their thrusts, the fossil maul sends out an amber impact ring, and the bow and staff have distinct projectile trails.
- River plants vary by depth and biome. Shallows have cattails, floating lily clusters have layered flowers, and submerged grasses sway. Local rendering stays capped on mobile and desktop.
- All 444 item definitions have one of six rarities. Item names use the shared palette across inventory, crafting, shops, pickups and the Atelier. Tooltips also spell out the rarity.
- Added 16 achievements for a total of 232. Fishing across seven environments, cooking catches and fighting with fishing weapons count toward the journal. Corrected the cave respawn countdown after a kill.
- Both Rojo places built. 27 of 28 local tests passed, including the new weapon effects, rarity and achievement checks. The existing crypt encounter test lacks a ReplicatedStorage mock. In-game visuals and device performance still need review.

# 0.1.93 — Fishing motion and river habitats

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52041339696) confirmed for commit `0f5df2d`. Lobby version 79 and survival version 95. Production unchanged.
- The survival place now loads the shared character actions. Rods flex through a two-handed cast, reeling and landing. Spears and tridents thrust. Fishing daggers, maul, bow and staff use their weapon actions.
- Fish run out against a red line and weave when reeled in. Six seconds without successful reeling lets a catch escape. The pull button has no frame.
- Craft the fisher helmet, vest and boots at the bench. All three give 7 defense and slow the wearer's ambient hostile spawn timers by 40%. Wildlife, bosses and scripted encounters keep their existing timing.
- Local shoals, swaying plants, water lilies and underwater camera effects have bounded rendering budgets. In-game motion, visuals and device performance still need review.
- Both Rojo places built. Verified the action source inside the survival place. Fishing motion, idle escape and equipment tests passed. The existing crypt encounter fixture lacks a ReplicatedStorage mock and fails on the previous revision too.

# 0.1.92 — Fishing and merchant exchanges

- [Private publication](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/52038144659) confirmed for commit `3cc51e0`. Lobby version 78 and survival version 94.
- Private Devlog. Craft a wood rod at the bench with 5 wood and 2 thread. Forge iron with 4 bars and 1 chain or abissalite with 5 crystals and 1 hook. Roll intervals are 5, 2.5 and 1 seconds after landing.
- Trade 5 iron bars for 50 coins. Common, good and excellent bait cost 20, 50 and 100 coins. The best available bait is consumed on a bite. Good and excellent bait promote a successful roll one tier with 25% and 50% probability.
- Tap or click water. Hold PUXAR! when something bites and release during red-line splashes. Swapping away cancels. Cast on the liquid edges of frozen rivers for snow fish. Tropical caves have their own pool. All 28 species cook over fire or in pots.
- Local Luau checks and both Rojo builds passed. In-game visual, multiplayer and device performance review is pending. Production remains unchanged.

# 0.1.91 — Pixel vitals and equipment portrait

- Private Devlog only. Ten partially filled pixel symbols per stat with numeric values, twilight colors and a raised amber hotbar selection.
- Equipment surrounds a local character snapshot. Inventory tools sit above the items. The world selector uses stepped landscapes behind its illustrations.
- Luau compilation and a small sprite check passed. In-game visual review on desktop, controller and mobile is pending.

# 0.1.90 — Simplified lobby and survival interface

- Private Devlog only. Removed decorative frames, corner brackets, tab underlines, button bevels, animated shine and loading ornaments. Kept progress indicators, achievement dependencies and controller focus.
- World selection uses the game illustrations on one background. Inventory tabs are grouped together. Hotbar selection lifts the item, recipe lists emphasize ingredients, and the wake action uses a single label.
- Reviewed Xbox Accessibility Guideline 101, Game Accessibility Guidelines on color cues and Nielsen Norman Group guidance on visual hierarchy. Local Luau compilation and a source audit passed. Live mobile, desktop and controller review pending.

# 0.1.89 — Roof joints, interface and Collections

- Private Devlog only. Wooden decks now fill their structural depth across the full span, including saved builds. Pillars snap to the underside within 0.35 studs. The old thin roof mesh is bypassed.
- Updated lobby, inventory, hotbar, status meters, clock, sleep control and achievements. Wake up with Levantar or jump.
- 77 new achievements bring the total to 216. Collections groups the new objectives separately from Journey. Pressure Core now explains its source and drop chances. Existing earned IDs are retained.
- Local checks covered Luau compilation, achievement order, icons, recipes, furniture placement and measured roof contact. Live visual, mobile and multiplayer checks pending.

# 0.1.88 — Home furnishings

- Private Devlog only. The loom makes beds, upholstered armchairs and woven rugs. The anvil makes antique clocks and chandeliers.
- Click or tap an unoccupied bed to save a personal respawn point in this world. Jump or use Levantar to wake. Damage interrupts sleep. Time advances at 12× while all active players sleep. Removed or obstructed beds fall back to the world spawn.
- Antique clocks have moving hands and display 24-hour world time under the objective tracker within 32 studs. Armchairs include a Roblox seat. Rugs support furniture, and chandeliers hang under ceilings with warm light.
- Focused checks covered recipe stations, sleep voting, model construction and simulated furniture placement. Live Roblox testing of poses, co-op respawn, lighting and mobile layout remains pending.

# 0.1.87 — Batch cooking and meal buffs

- Private Devlog only. Click or tap the cooking pot to open it. Cook up to five cuts of the same meat together in the original 4, 5 or 6 seconds. The recipe and collection buttons show the batch size. Saved single dishes still yield one item.
- Berry soup, meat skewers (any cooked meat and one red berry) and meat feasts (one of each cooked meat and two red berries) grant 3%, 6% and 10% respectively for two minutes. They improve health and mana regeneration, attack speed, movement and jump height. A weaker meal preserves the stronger effect and its original expiry.
- Tap the food icon below the last visible meter to check the bonus and time remaining. Tap again anywhere to dismiss the details or wait three seconds.
- Local checks cover batch sizes, storage withdrawals and meal priority. Live HUD, touch and multiplayer verification pending.

# 0.1.86 — Primordial fruits and the cooking pot

- Private Devlog only. Each player can harvest every Primordial Fruit site once per world. One is by spawn. Further fruit grows in caves. The three distinct fruits grant +10 maximum health (200 cap), +2 hunger (40 cap) or +20 mana (200 cap). Limits and harvests persist with each member.
- Build a cooking pot at the workbench with 5 iron bars and 8 stone. It cooks three meats, berry soup, Hunger Fruit and Arcane Fruit in 4–18 seconds. A single pending dish stays with the pot until collected. Ingredients can come from chests within two chunks.
- Strong Boots cost 10 ancestral wood and a Forest Heart. Double-tap a direction to dash with a two-second cooldown. Heart Necklaces in new forest camp and desert chests shorten the regeneration interval from six to four seconds.
- Incoming combat damage loses DEF divided by 2.5, 2, 1.5 or 1 in difficulty order, down to zero. Monsters and the Forest King are rebalanced. After victory monsters hit harder and new spawns have more health.
- Each damaging participant has a personal Sacred Fruit, Forest Heart and weapon. The player's fruit glows. Felling reserves unclaimed rewards for their owners, including offline players.
- Focused Luau checks cover defense, progression, cooking, crafting and personal rewards. In-game art, touch controls, co-op and combat tuning still need live verification.

# 0.1.85 — Frozen encounters, trading and nearby storage

- Private Devlog only. Frozen merchants appear outside the reported camera view on suitable ground 19–42 studs away. A roll occurs every two seconds. After ten seconds the search skips its chance roll until it finds a valid location. Leaving the area lets a new encounter start. Each player can complete one rescue per world under the new system.
- Use Negociar at a station to compare three offers next to the backpack. Five iron bars earn 50 gold coins, stacked up to 9,999.
- Inventory stars persist across saves and protect stacks from sorting, quick stacking and discarding. Backpack sorting preserves the hotbar. Quick stacking only deposits into chests already containing that item.
- Smart crafting spends bag ingredients first. Both storage actions use ordinary chests within 128 studs on the same layer, excluding personal rewards. Manual interaction distances are unchanged.
- Local Luau compilation, simulated encounter and focused trading and storage checks passed. Live camera, art, co-op and touch verification pending.

# 0.1.84 — Underground camps and the frozen merchant

- Private Devlog only. Mining camps use the expedition tent with a low mast, tools and a persistent cave supply chest. Sites use unvisited, dry cave floors outside mine routes and entrances.
- Hold a torch within 11 studs for about five seconds to free the R15 merchant in a snowy cave. Heat and rescue state persist. The rescuer gets an owner-only station drop.
- Place the station on suitable terrain or a floor. Trade two coal for six torches or four iron ore for one iron bar. Payments and rewards commit together.
- Local Luau compilation and the focused barter/save test passed. R15 posing, lighting, live co-op and mobile performance still need in-game review.

# 0.1.83 — Abandoned mines (private Devlog)

- Cave revision 9 adds 3, 6 or 12 saved routes in new Small, Medium or Large worlds. Older saves use only available unprotected corridors. Orange map lines appear during exploration.
- Choose a direction at a station. A friend can board during the four-second departure delay. Jump to leave. Fast carts damage creatures and opposing players in PvP. Loot is generated once per station.
- Equip the old lantern for a warm light, the sandbag for a second jump, skates for ice traction or the frog amulet for poison and acid immunity. Increased combat knockback.
- Local checks cover Luau compilation, mine layouts and cave migration. Roblox multiplayer, visual and mobile checks pending. Production remains on the approved release.

# 0.1.82 — Private survival regression fix

- Handle missing armor sets in Atelier cosmetic selection and isolate equipment refresh errors from the survival loop that controls sprint, crouch and item drops.
- Create ordinary tree stumps and register wood drops before achievement and jungle-specific callbacks. Preserve existing drop quantities, delays and saves.
- Private Devlog only. In-game validation pending.

# 0.1.80 — Private Atelier visual effects

- Rebuilt the 18 active effect cosmetics with distinct shapes and motion. The same client-side geometry and timing run in the Ateliê preview, lobby and survival. Foot effects follow the contact plane and travel direction; spawn effects start at the avatar’s feet.
- Pooled parts and whole-burst budgets preserve each design on touch devices. Test with `lune run tests/cosmetic_effects.luau`. Roblox visual and mobile performance checks pending.

# 0.1.79 — Private Atelier input fix

- Replace the previous page when entering a cosmetic preview or chest opening so its buttons cannot receive clicks.
- Private Devlog candidate. In-game validation pending.

# 0.1.78 — Private Atelier opening and reward animations

- Animate the chest during confirmation, light the lid by rarity and ease rewards into view, including construction sets. Reduced motion keeps a gentle hinge and fades without shakes or bursts.
- Private play check pending for lobby and survival. Check desktop and touch with reduced motion on and off, duplicates, inventory transfer and slow confirmations.

# 0.1.77 — Private spectral and abyss skin pass

- Reworked the existing ruby and void slimes, spectral king and companion, and simplified crystalline skeleton. Preserved the pressure pulse, throwing hand and catalog. No changes to effect cosmetics.
- Check the tilted ring through a slam, the companion during a mid-stride skin swap and the king's crown during a jump. Roblox visual review pending.

# 0.1.76 — Private creature skin pass

- Updated the existing moss and volcanic skeletons, mechanical bee, bioluminescent carnivore and cherry and celestial kings in Devlog. The celestial mesh also receives the articulated regalia. No catalog, drop, save or effect changes.
- Verify preview framing, wing and jaw movement, both skeleton rigs and the king's crown and wrists on mobile in private play. Live review pending.

# 0.1.75 — Private integration of production 61c6928

- Reconciled the production lobby, account rewards, gem display, achievements and building changes with private gameplay. The December account grant retains its original receipt and 90 catalog IDs in each independent store. Production grant source a1a9cfc was published in run 50952010994.
- Run tests/account_grant.luau for eligibility and retry checks. No promotion to production in this merge. Live multiplayer and animation review remains pending.

# 0.1.75 — Private mummy encounter revision

- The last living player leaving triggers a roar, burial of surviving summons, a walk around the columns and a return to the closed sarcophagus. A new fight starts at full health. Summoning and stomps have distinct windups, with a faster second phase at 250 HP.
- Run tests/crypt_encounter.luau and tests/crypt_return.luau with Lune. Live animation and multiplayer validation pending. A dry merge against production 61c6928 reported 13 conflicts, including account rewards. No promotion approved.

# Account grant — 2026-12-21 (private)

- Creator-authorized one-time credit of 50,000 gems and 90 current Atelier cosmetic IDs for TheLegendFoxy157 on account load. Atomic receipt prevents duplicate credit; existing progress, cosmetics counts and prior balances are retained. Published commit `30c46f2cdbfa20a129e9f49f8ac66e91ada19a7f`, Actions run 50951911333 succeeded; live receipt pending player login.

# 0.1.75 — Private adjustable pillars and class balance

- Lock the base, aim up or down and confirm a 1–22.4 stud pillar. The server fits the height below overhead floors and saves it. Test with Lune using tests/pillar_height.luau.
- Heavy iron gains defense, damage and knockback resistance during attacks. Scrap clothing gains movement speed. Hunter gear saves more ammo and speeds up bows and crossbows. Increased wood bow damage and mage regeneration, reduced abyss spore damage. Carnivores chase within 24 studs of their resting head while attached to the canopy. Studio playtest pending.

# 0.1.75 — Private ruin spacing and masonry update

- New desert layouts shuffle sites, target one courtyard per 120 desert chunks (one minimum from 30) and leave at least 384 studs between new courtyards and caches. Existing layouts and looted chests remain intact. Snow and sandstone masonry use separate surface heights. Run tests/ruin_faces.luau with Lune. Studio visual and performance checks pending.

# 0.1.75 — Private catacomb update

- Sealed entrance gaps. The 500 HP mummy resets on an empty arena, surrounds players with skeletons and triggers falling rocks. New victory chests in front of the tomb reserve one random accessory per contributor. Studio playtest and private deployment unverified.

# 0.1.75 — Individually crafted Atelier construction pieces (private candidate)

- Every owned construction kit unlocks its own separate item IDs and crafting recipes at the workbench. All unlocked sets coexist; no global skin selection, no hammer toggle. Materials and output quantities match the underlying piece. The inventory, recipe guide, placement preview and dismantling preserve each variant. Old buildings retain their saved appearance; old active construction preferences are retired without removing rewards.
- Recipes are filtered by account ownership on the client and checked again on the server. Players can trade or place already-crafted pieces irrespective of who originally unlocked the recipe. Original unskinned items and recipes remain available.

# 0.1.74 — Atelier equipment and modular finishes (private candidate)

- Account-owned construction, weapon and iron armor finishes may be activated or deactivated individually, with server-side ownership validation and persistent selections. Construction is one shared finish across wood and stone pieces; weapon choices are independent by underlying weapon. Legacy rewards and cosmetics for unsupported lab-only armor, creatures and effects remain visible but cannot yet be activated.
- The construction inspection now shows the actual separate foundation, wall, window, door, floor/roof, ramp, stairs, triangle, pillar, fence and gate (stone kits also show the stone doorframe). Each piece can be rotated independently. Shared material/trim/inlay recipes render both showroom and placed geometry; Abissalite features dark and medium blue with pink accents. Placed finishes are stored in the building record; existing buildings remain unchanged.
- Held weapons and iron armor use the same supported finish recipes as the preview. Stats, recipes, item IDs, collision and snap rules are unchanged. Live Studio/mobile verification pending. No production release.

# 0.1.73 — Central world selector (private candidate)

- The illustrated Play shortcut opens a centered, responsive three-option world selector. Large original transparent world scenes, subtle dimming, entrance animation, pointer/controller hover and press feedback. Landscape three columns; portrait three rows. Close or outside tap dismisses. Back from a Play-launched submenu returns to selection; physical lobby portals retain their direct routes.
- Removed rejected procedural achievement emblems and their catalog/test from both places. Lobby collection retains filtering and featured title with the existing general medal; individual lobby emblems and nameplate art are deferred. Survival restores the prior item-model thumbnails and completion notification. No achievement IDs, rewards or progress changed.
- Existing creation options, saved worlds and joining behavior retained. Private publication verified for both places. World selection illustration atlas uploaded as Roblox Image 113803100266240 (moderation Reviewing upon upload); existing shortcut images serve as fallback. No production release. Actual mobile visual/input testing remains pending.

# 0.1.72 — Illustrated honors and quick world creation (private candidate)

- Approved 16-icon transparent atlas in lobby and survival, shared sprite rectangles, with a compact code-rendered fallback if Roblox Assets API access or moderation prevents loading. No external dependencies at runtime beyond the optional Roblox image. Wallet uses the emerald sprite.
- 139 individual, semantically distinct achievement emblems built with neutral flat GUI geometry. Reuse the exact same renderer in the survival tree, detail, toast, lobby collection and featured player nameplate. Account list includes completed, available and all (hidden entries remain unknown); featured preview and display/remove preserve server validation.
- Quick create: world name, size, direct green create button, and optional personalization for survival/free, difficulty, access/invites and multiplayer. Same remote arguments and default rules; existing saved worlds, configuration, deletion and joins unchanged.
- Private Devlog only. CI confirmed all 139 semantic designs, passed Luau validation and published both places. Atlas uploaded as Roblox Image 75696560069862 (moderation Reviewing at upload); keep fallback until it loads. In-game touch/device visual verification still required.

# 0.1.71 — Illustrated expedition shortcuts (private candidate)

- Transparent, original low-poly viewport icons for Achievements, Cosmetics, Atelier, Play, create/saved/join worlds, backpack, pause, map, objective tracker, sprint, crouch, camera and Free terminal. Short captions with dark stroke replace large rectangular name buttons; compact layout on short landscape screens. Wallet balance floats beside its gem.
- Existing input events, keyboard bindings, click sounds, expanded minimap, cave distance text, objective tracking, contextual actions and translated captions remain intact. No external image IDs or server objects; fixed client-side art with no per-frame spins. Menus with forms and consequential controls keep readable text.
- Private Devlog only; actual device visual/input review required before promotion.

# 0.1.70 — Expedition interface (private candidate)

- Original charcoal/canvas/moss/brass visual language, serif display type and legible functional sans; square surfaces and restrained state/rarity accents. New field-kit vital symbols replace emoji. Focus uses a small underline instead of glowing outlines.
- Restyled lobby/world selection, inventory/hotbar, crafting/furnace/chest, pause/settings, cartography, achievements, recipe book, free-mode terminal, mobile buttons, loading, boss HUD, account wallet, collection and atelier. 3D item previews, rarity cues and existing input/translation logic retained.
- No save, economy, gameplay, generation, or remote-contract changes. Private Devlog only; Roblox desktop/mobile visual review required before promotion.

# 0.1.69 — Private atelier silhouettes

Wood epic+, iron rare+, gold all. Shared skeleton template and grounded poses. Avatar copies in animated previews. Unchanged odds, collection IDs and account data. Survival cosmetic equipping still pending.

# 0.1.68 — Private atelier models

Shared survival creature builders, construction and equipment previews, Weapon Lab class shells, animated effect previews. Private account test grant on join. Cosmetic application in survival remains pending.

# 0.1.67 — Private atelier reveal

15 hinged cases, 90 new showcase models, odds per 10,000, masked sixth slot and persistent legacy IDs. Server grants before presentation. New skins are lobby collectibles pending survival integration.

# 0.1.66 — Private atelier prototype

Left shop and HUD share 15 cases. Private test balances only. Collection and item previews first, survival crafting and skin application pending.

# Blank Wilds 0.1.65 — Account rewards

- 139 objectives, including twelve new milestones. Keep the old IDs, edges and main path. Recover provable progress on load. Other milestones start tracking on the next action.
- WildsAccountRewards_v1 uses one account key per user in the current universe. Credit each objective once per immutable difficulty, excluding Free worlds. Levels 1–10 pay 5/10/20/35/50/75/110/160/250/400 gems × 0.5/1/1.5/2, rounded half up. Forest King is level 5. First visit to each old world reconciles its saved ledger.
- Lobby shows unique completions and one optional saved title, plus an empty cosmetic collection. No purchases or trades yet. Verify an old world twice, a second difficulty, a Free world, lobby respawn and mobile screen in Roblox.

# Blank Wilds 0.1.64 — integration candidate

### Production hotfix (main only)
- Replaced campfire audio with a long natural fire loop at normal playback speed.
- Bounded asynchronous pursuit paths and persistent obstacle detours; maul impacts follow avatar facing.
- River visuals use full-depth noncolliding strips without changing saved terrain or surface elevations.
- Reduced Forest King charge scans, redundant replication, projectile query allocations and distant rig updates; disabled decorative rig shadow/collision updates and cleared stale sacred-tree fall transforms.
- Private test branch unchanged by creator request. Live device performance, audio and old-world seams require in-game verification.


## 0.0.8
Fix dry inner coast, continuous ocean ring and shore slope; keep custom water parts. Common cave layer ported from Blank Pixel Game 7 0.9.9.28 cave_layout.gd and forest.gd: 28–46 m seeded room spacing, irregular lobed chambers, parent-linked backbone with 27% extra links, curved variable corridors, variable floor/crown, hub selection and 6x6 chunk entrance candidates. Godot FastNoiseLite replaced by Luau noise, terrain mesh adapted to Roblox 4-stud voxels. Persist entrance candidate plan, protect known explored/edited chunks and nearby bases, no subbiomes. Real circular shafts and ladders with automatic descent or F/touch prompt; return via same passage, separate streamed layer and saved position. No mining yet. Older pre-exploration saves have unknown historical visits, but recorded edits are protected. Runtime geometry and performance require actual Roblox tests.

## 0.0.8a
Adds one persisted starter cave site near original spawn to existing and new worlds. Prior explored terrain may receive this explicitly requested site; chunks with player edits or drops are excluded. If every candidate within four chunks is unavailable, no destructive overwrite is attempted. Starter entrance bypasses natural slope/tree rejection, clears procedural scenery only at the mouth, has a marked shaft, and guarantees landing clearance. Existing cave sites retained.

## 0.0.8b
Rebuilds the cave layer as a deterministic connected graph of chunk junctions with a spanning tree and extra loops, broad walkable cores and variable chambers/corridors. Every entrance lands on the same connected graph. Removes floating signs; stone shaft rim and noncolliding dark interior mask. Existing entrance plan and surface saves retained. Old subterranean geometry is regenerated and saved underground positions/drops relocated to safe junctions. Tests exercise graph connectivity and sampled corridor clearance; actual Roblox collision and appearance still require runtime verification.

## 0.0.9
Mining and first crafting pass, based on Blank Pixel Game 7 0.9.9.28 cave_layout.gd, forage.gd, progression_rules.gd, recipes.gd, stations.gd and craft_panel.gd. 3–8 deposit candidates per cave chunk, thresholds 15/40 on 0–100 rolls, HP 5/7/10, stone pickaxe required for iron. Persistent two-bitmask ore depletion per chunk. Hand recipe bench 10 wood, bench recipes stone pickaxe/axe 3 wood + 6 stone, sword 2 wood + 5 stone. Native custom inventory tabs, green/red bench preview, 90-degree rotation, server terrain checks, persistent placed benches and biome protection. Only first four recipes enabled, no furnace, torches or other recipes yet. No dismantling yet. Runtime visual and collision verification required.

## 0.0.9a
Ore models enlarged and contrasting, actual voxel-floor raycasts with footprint samples; cave site IDs and resource rolls remain deterministic. Surface decorative stones converted into mineable stone with a separate surface depletion key, no overlap with cave IDs. Axe and pickaxe swing in both layers; target selection constrained to active layer. Inventory warm dark square-framed UI, aligned nine-slot rows and selected-item detail. No new recipes or inventory size changes.

## 0.1.0
Higher cave ore density, 9–13 target deposits per chunk subject to actual free terrain; old candidate RNG and depletion IDs retained. No surface stone models. Furnace copied from BPG7 0.9.9.35 rules: bench recipe 10 stone, 6 seconds per iron ore, wood/charcoal 1 energy and coal 2, 99 per slot, one queued fuel type, no offline advance, persistent mid-cycle state. Physical fire and light only while smelting. Placement and station state use existing saved station records. Inventory tab with ingredient, fuel, output and progress; touch and drag deposit; tap or selected destination withdrawal. Charcoal is supported but not obtainable until cooking exists. No anvil or additional iron tools yet.

## 0.1.1
Client-side prediction of inventory moves, split, selection, crafting and furnace transfers; server authoritative revision/ack, rate-limit with response. Furnace reverse drag from any role and output to exact slots, plus two taps for automatic withdrawal. Furnace state only redraws furnace controls, idle updates suppressed. Smaller background generation/eviction batches. Pause menu: resume, save, save and exit, settings (language preference and world header visibility). World simulation continues during menu. Lobby is a woodland expedition camp with timber shelters, faceted trees, seating, crates, lamps, direct menu and original portals. Manual PT/EN/ES UI localization based on Player.LocaleId, optional override for current teleport session; other languages rely on Roblox settings. No dashboard translation permissions verified. User world names preserved. No save schema changes. Runtime performance/UX require device tests.

## 0.1.1a
Lobby-only visual and menu update: permanent midnight lighting, stars and layered green/blue native Beam aurora without external assets, warmer brighter campfire and lanterns, and a compact initially collapsed Play menu with mobile-sized button. Create, saved and join dialogs, physical portal prompts, teleport and world storage are unchanged. No survival or save format changes. Aurora is static and has no per-frame scripting; actual appearance and mobile performance require Roblox device testing.

## 0.1.1b
Lobby: replaces geometric Beams with Creator Store skybox candidates 3740611261, 340909375, 16951612844; only six Sky textures are copied, never imported scripts. If Roblox restricts third-party model loading, uses public aurora image 110170832236629 from the Roblox Developer Forum tutorial (3929731). Expanded continuous valley floor, double perimeter hills, distant trees and 22-stud lobby camera limit. Survival: fixes missing transaction ACK on successful and rejected inventory actions (previously waited for 1.5-second sync), predicts discard, removes redundant UI-open sync and avoids blocking initial input on cosmetic assets. Autosave every 300 seconds since last successful write, retries after 15 seconds on failure; manual save, save-and-exit, native Roblox menu (15s debounce), disconnect and shutdown preserved. Session lease 420 seconds to span new autosave interval; existing data schema and generator unchanged. Initial required migration save remains. Runtime visual asset availability, device FPS and latency still require Roblox testing.

## 0.1.2
Wood construction first port from supplied Blank Pixel Game 7 0.9.9.34: foundation, wall, door/window wall, flat roof, ramp, triangle, stairs, pillar, table, chair, 27-slot chest, torch, wooden/stone hammers. Original costs, output counts, stack limits and module dimensions at 4 studs/m; torch uses existing coal. Shared BuildModels/BuildRules for local preview and server-recomputed snap, 15-degree rotation, triangular inversion, floor/furniture/wall mounting, door interaction, seating, chest transfer, hammer dismantling and returns. Compact indexed building records persist with original save schema; legacy benches/furnaces retained and can be placed on new floors or dismantled. Mobile center aim, rotate/invert buttons and existing inventory integration. This is a first Roblox adaptation, not verified parity: native collision, door hinge, terrain/cave joins, chest interaction and UI require live testing; no other material kits, editor-only features or gameplay systems added.

## 0.1.2a
Parity and stability follow-up: original plank colors, stable triangle pivot, animated hinged door with player obstruction check, terrain-following foundation posts, bounded six-model streaming batches, restored spawn on constructed floors, building-chunk protection in future biome migrations. Shared chest transfer rules implement 27 spaces, exact swaps, merge, internal rearrangement, bidirectional drag, quick transfer and local prediction; nearby chest tab, carried torch light and shift/control rotation. Original 18-slot Roblox player inventory and existing save format preserved. Actual playtest still needed for collision, visuals, mobile usability and placement edge cases.

## 0.1.3
Multiplayer beta: worlds default to solo (N/); owner configures PvE/PvP and invited usernames, friends or public when creating or editing a closed saved world. Active reserved instances advertised via MemoryStore (45s TTL, 12s heartbeat); access codes remain server-side, server checks permission and caps at five including owner. Owner opens world; guests can remain after owner leaves. Shared terrain, constructions, drops and furnace state, individual inventories/positions/health within existing world save. Per-player chunk unions and build streaming. Maximum health 50; starter sword 5 damage, stone sword 8, server-validated reach and line of sight, PvP only, respawn with inventory retained. Five-minute autosave preserved. Offline guest startup not supported; first 100 active instances listed, Roblox experience access permissions still apply. Runtime tests required for teleport, simultaneous join, independent cave travel, storage and mobile UI.

Multiplayer terrain radius is reduced to 3 chunks per player (retain 5) to bound server load. Invitations use Roblox usernames, not display names. Configuration edits require all players to leave the world. Existing application-level access does not override experience-level privacy.

## 0.1.3a
Multiplayer resource hotfix: one authoritative magnet target per drop (nearest eligible player, stable until out of range or full inventory), with independent inventory validation for host and guests. Server scans drops once per tick and batches inventory notifications; no competing per-player pivot resets. Tree fall, shake, ore hit motion and magnetic attraction are cosmetic client-rendered effects driven by replicated timestamps/attributes; server alone records resources, damage and pickups. Spawn up to 12 nearby drop models per tick. No save schema, resource quantities or progression changes. Live two-player testing still required.

### Playtest feedback — pending design discussion
- Early gameplay feels repetitive/boring: mostly chopping trees and mining rocks. Future planning should add meaningful objectives, exploration rewards and gameplay variety. No progression changes in this hotfix.

## 0.1.4 — Achievements and progression
16 per-world, per-player achievements with server-verified counters, dependency tree, compact objective tracker below pause, native scroll/pan and zoom controls, item-model icons, details and pin/unpin, optional auto-pin next objective (default on), completion toast and local sound, PT/EN/ES localization. No material or cosmetic rewards. Old worlds start achievement tracking upon first entry in this version (no retroactive inference). Progress can accrue before its prerequisites are complete; unlocks cascade when dependencies are satisfied. Wood counts magnetic pickups, iron counts mined deposits, iron bars count retrieval from furnace output (shared furnaces cannot uniquely attribute production), construction counts successful placement operations, exploration counts 50 distinct surface chunks. Progress and display preferences persist through existing member records and five-minute/manual/exit saves. No client-authoritative counter changes or save-schema migration. Live touch UI and multiplayer tests still required.

## 0.1.4a — UI and individual chest interaction
Blank Pixel-inspired dark green full-screen inventory modal with fixed logical layout scaled to the viewport; 9 hotbar + 9 usable backpack slots, 18 reserved visually locked slots and 3 armor/3 accessory placeholders, no new storage capacity or equipment functionality. Inventory stays visible alongside crafting, furnace and selected chest. Compact achievement toast, fit-to-view tree zoom, desktop drag and touch scrolling; hide health/title/pause/other game HUD during modals and suspend character controls. Chest tabs only appear after opening the specific physical chest by click/tap or prompt; server binds one chest session per player, validates range/layer and closes it on departure or destruction. Shared chest changes sent only to its viewers. No save schema changes. Live mobile layout and chest switching still require playtesting.

## 0.1.4b — Compact HUD and capacity-aware inventory
Removed all inactive backpack cells and future-slot labels. Only Items.Slots minus the nine hotbar slots are rendered; additional capacity defined by the inventory catalog automatically creates centered rows, and the panel scales to its content height. Equipment placeholders remain unchanged. The pinned-objective tracker starts collapsed on touch devices, expanded on desktop; independent header opens the achievement tree, while the +/− button smoothly expands or collapses details (220ms TweenService transition). No XP, rewards, currencies, unlocks, capacity changes or save changes in this patch. Mobile visual tests still required.

### Future progression discussion
Consider one-time XP from achievements, character or account levels, and meaningful level rewards. Initial idea: 10 XP for a normal achievement, 100 XP to reach level 2. Decide scope, reward curve and whether progression should influence biome access before implementation.

## 0.1.5 — Forest fauna, melee and cooking
First surface creatures from BPG7 0.9.9.35: green forest slime (15 HP, 4 contact damage once per leap, 1–3 gel) and hare (9 HP, 1 raw meat, 65% leather, 80% 1–2 fur). Slimes investigate, chase with sight, wander, sometimes retreat, use 25–34 m spawn distance (100–136 studs), normal 28s/17s day/night cadence, nearby cap 4 and light/roof avoidance; hares wander, idle, flee at 2.6m, spawn every 3.5–6s, nearby cap 8. Server-owned physics and bounded global caps 12/20. No flower sniffing until flowers exist, no difficulty modes added. Sword slash .58s cooldown, .085s contact, 3.45m forward cone and divided damage across all eligible visible targets; PvP only for players. Campfire craft by hand: 5 wood, 3 stone, 1 coal or charcoal; persistent construction with native fire/light/sparks. Hold Use/F/right mouse near fire, facing it with arm extended; 5s cooks one hare meat, 8s burns to charcoal; cooked meat restores 10 HP (provisional), no hunger. Furnace wood input produces charcoal in 6s, keeps legacy iron saves and fuel rules. No XP or level systems. Runtime mobile, creature physics, combat and cooking tests still needed.

## 0.1.5a
Trajectory gravity adapted to the original 18 m/s² at 4 studs/m; creatures no longer despawn merely on steep slopes, area damage ignores intervening eligible creatures while walls still block. Continuous fire-facing and movement cancellation during cooking, local progressive raw-to-roasted-to-charred tint on held meat, preview without live fire effects. No save changes.

## 0.1.5b — Creature art and combat feedback
Replace rigid-body fauna movement with server-controlled kinematic movement and floor/obstacle casts, independent of physics sleep and collider corner contact. 20 Hz movement target; cosmetic client animation and interpolation. Restore original faceted, faceless slime silhouette and hare proportions/articulation from BPG7 forest_slime.gd, hare.gd and nature_art.gd. Sword uses view aim and immediate local wind-up, authoritative contact and damage feedback; no change to HP, drops, spawn cadence, damage-sharing or saves. Objective tracker starts expanded on all devices. Achievement redesign deferred. Live mobile testing required.

Original-style geometry is generated locally from triangulated ellipsoids (no asset permissions or smooth Ball parts). Faceless single-body slimes with squash/stretch; articulated hares with separate body/head/ears/legs, original colors and dimensions. Four nearest creatures receive high detail, others use lower tessellation; art is removed beyond 145 studs. Server-confirmed damage numbers, short hit flash, health bar, recoil, impact particles and sound, with camera-space crescent on first person and world-space sweep otherwise. Local attack animation predicts immediately; hit feedback is never predicted. No new achievement objectives.

## 0.1.5c — Combat responsiveness and achievement progression
Remove server-side character rotation during sword use; use validated aim for hits and visual sweep, preserve locomotion, 0.12s contact and 0.58s cooldown. Preallocate five sweep and ten impact pools, batch confirmed damage events, no per-attack instance construction. Alternate arm poses, compact confirmation marker, particles, distinct hit/kill sound and cosmetic recoil. Idle slime facets cache shape and use BulkMoveTo. Rebuild 34 achievement nodes in recipe/collection order (tree, wood, craft/place workbench, cave, stone, stone pickaxe, iron, furnace, bars), independent building, hunting, cooking, exploration and social branches. Separate crafting from placement, track confirmed actions server-side, migrate old progress without inventing new actions and preserve previously completed nodes. Compact animated completion toast with a four-note chime and glint; graph canvas derives from catalog and shows missing prerequisites. No XP, rewards, recipes, damage or save format changes other than additive achievement version metadata. Actual mobile FPS, audio and visuals need playtesting.

## 0.1.5d — Single sword sweep and impact audio
Removed duplicated legacy SwordEffects render loop. Own sword pose and visual effect play from local input only, never restart on server acknowledgement; removed second elastic arm recoil. Server authoritative damage and 0.58s cooldown unchanged. Horizontal cone reduced from about ±55° to ±47°; independent vertical reach increased from ±7.5 to ±10.5 studs, horizontal reach remains 13.8 studs, with line-of-sight checks. New Creator Store ProSoundEffects assets: Tentacle Slime 1 (9119990100), Sharp Body Hit 6 (9119060148), Stomach Punch 3 (9119641536). One impact per confirmed sweep; preserved swing and achievement audio. Runtime playback and asset permission not verified in a live session. Added pure hitbox tests. No save or progression changes.

## 0.1.5e — Construction reliability, lighting, furnace UI and permanent achievements
- Achievement schema v3 has append-only earned IDs, independent of current dependencies and even temporarily absent catalog nodes; v1/v2 historical graph migrations, old legacy IDs, and cumulative counters are retained. Server sends earned IDs to the UI (fixes a v2 regression where prior earned achievements appeared locked). Snapshot includes every active member, departure captures the departing member and saves even while other players remain, and atomic member writes preserve historical IDs/counter maxima and missing member records. Completed UI shows full progress. No reset of existing IDs. If historical records were truly erased before this update, the patch cannot reconstruct evidence that no longer exists.
- Added craft/place wooden foundation as the first structural branch milestones, before general construction; old completed achievements remain earned. 36 nodes; no rewards or XP. New structural counters exclude chests and other stations.
- Hammer uses actual clicked/tapped ray rather than camera center. The server must validate the same model, distance, layer, and line of sight; never substitutes another building. Chest, furnace, workbench and campfire require a server-issued 20s confirmation bound to the exact model and character; cancellation has no effect on structures. Preserve contained items as drops; existing support rules and drop limits remain. No destructive migration of world data.
- Furnace panel separates slots, titles, progress and fuel bars; status gets its own row. Reduced baseline light brightness/range for torches, campfires and furnaces; local spatial light budget reduces additive glare when clustered without changing spawning or saved structures. No iron progression yet. Runtime multiplayer, lighting, touch confirmation, audio and visual layout still require playtesting.

## 0.1.6 — Cave stabilization and loading
Cave mineral population now uses a deterministic 0–4 site quota chosen before terrain raycasts, no fallback replenishment. Existing mined-site bitsets retained and merged monotonically at save; old excess deposits may disappear. Cave rooms widened into seeded vaults and alcoves without closing existing corridors or changing floor heights. Fullscreen generation mosaic driven by generation progress; cave fade is acknowledged by the client before terrain preparation and remains until the streaming request finishes. Actual client rendering/streaming and old-world traversal require live testing.

### 0.1.6 — Iron equipment
Craft anvil at bench (8 iron bars + 4 stone); forge iron pickaxe/axe/sword/hammer and helmet/chestplate/leggings at nearby anvil. Iron pickaxe tier/power 3, axe power 3, sword 12 damage; helmet 4%, chestplate 6%, legs 5% damage reduction (15% total), applied to creature and PvP damage. Three equipment slots function via tap/drag, click equipped piece to remove into free inventory space. Equipped IDs persist with each player's inventory; previous saves have empty armor slots. Armor plates scaled to individual R6/R15 limb dimensions and welded with massless, noncolliding parts; unusual UGC avatars may clip and need testing. Stone and iron tool models use hand-built faceted geometry, distinct materials and grip bindings. Seven additive achievements preserve all v3 ledger IDs. No XP or new biomes. Recipes, equipment slots and defense match original Blank Pixel Game 7 0.9.9.35 data/recipes.gd, data/items.gd and tests/armor_survey.gd. Sword damage 12 is a Roblox-specific balance value. Live visual and avatar compatibility tests required.

## 0.1.6a — Replanting, foundations, full-screen passages and daylight
- Hammering the exact stump removes it permanently and drops one seed. Natural sites use compact removed-stump bitsets; planted trees use separate persistent per-chunk records. Plant a selected seed on firm soil, away from occupied space. Growth lasts 1200 active world seconds (two full day/night cycles), with 20 growth increments. Growth continues for unloaded chunks while the world is active, and resumes from the saved clock on reopen; no offline growth. Trees become harvestable at maturity. Existing tree and achievement records are unchanged. 2500 concurrent planted-tree records per world.
- Side-snapped foundations keep the adjacent deck elevation, even over deep downhill ground. Individual timber supports extend to the terrain rather than the old 11.2-stud maximum; preview uses the same support geometry. Terrain above the target deck and underwater terrain remain invalid rather than burying the floor or modifying terrain.
- Passage fade uses a plain full-screen frame with ScreenInsets.None and device-safe clipping disabled; 0.85 s fade to opaque, acknowledged by the client, 3-chunk radius prewarm, streaming requests and 1 s additional hold, then 1.2 s fade out. Physical streaming completion is best effort; verify on phones.
- Persisted 600 s day/night cycle (300 s each), dawn starts at 06:00. Interpolated local lighting, atmosphere, sun rays, moon/stars and global shadows. Caves retain darkness. Night slimes spawn more frequently (12 s vs 28 s base), with higher caps; hares spawn less often (15–23 s vs 3.5–6 s), with reduced caps. Existing creatures are not abruptly removed. No changes to combat or achievements.

## 0.1.6b — Avatar cosmetics and night sky
Temporarily detach classic clothing and avatar accessories (including layered clothing) whenever armor is equipped; restore the originals after the last armor piece is removed. Preserve body, face, game backpack and held items. Recheck cosmetics even when armor geometry is cached to handle late avatar appearance. Disable the default moon disc and hide celestial bodies at night/in caves to mitigate the reported black rendering artifact; preserve daytime sun, stars and dynamic lighting. No changes to saves, equipment stats or achievements. Live mobile visual confirmation is required.

Development workflow: implement requested changes directly in this repository on main via the GitHub integration, and verify the GitHub Actions publish run. Planning-only requests do not change code.

## 0.1.6c — Independent armor cosmetic visibility
Hide avatar cosmetics only in the region covered by the equipped armor: head (hats, hair, face accessories), chest (classic shirts, T-shirts, layered tops and torso accessories), legs (classic pants, layered bottoms, footwear and waist accessories). Restore each uncovered region immediately, even while other armor remains equipped. Unknown accessories use attachment/weld classification, otherwise remain visible. Body, face decals, game backpack, saves, equipment statistics and achievements unchanged. Runtime layered clothing restoration still requires avatar testing.


## 0.1.7 — Hunger
Port BPG7 0.9.9.35 normal survival: 20 hunger, .4 drain multiplier, movement/sprint/swim/jump costs, below 25% no sprint and .65 attack rate; at zero .65 movement, .55 attack rate and 1 HP every 6s with 25% HP floor. Cooked hare restores 6 hunger after 1.65s animated eating. Regeneration after 8s without damage, 5 HP every 6s at cost of 1 hunger. Disable default Roblox regeneration. Persist fractional hunger per world member, full on new/respawned players, no offline drain. Sprint Shift/gamepad/mobile. One additive achievement, same v3 ledger. Live tests required.

### 0.1.7 — Desert and river valleys
Add immutable desert and river-valley patches via existing layout planner, preserving explored/edited terrain, buildings, member positions, planted trees, starter entrance and drops. Desert has seeded dunes, sand and sparse branching cacti; no forest fauna in its core, boar deferred. River valley has a seed-dependent curved main course, tributary and inland source/end pools, graded banks and merged custom swim water strips. This is an inland adaptation rather than continent-wide coastal drainages; no existing coast is cut. Old worlds may expand or defer placement when no safe region is available. No changes to base generator or existing underground network. Unvisited candidate cave entrances inside river valley are suppressed to avoid flooding. No deep caves yet. Two additional achievement nodes, same append-only v3 ledger. Ocean achievement no longer triggers in rivers. Runtime appearance, terrain and water alignment and migrations need live verification.

### 0.1.7a — Eating feedback
Three .40s bites progressively shrink the cooked meat mesh while retaining the bone, with lightweight local crumbs at the mouth. Restore original mesh size on cancellation or completion. No new sound asset assumed; animation requires R6/R15 and mobile live testing.


## 0.1.8 — Natural world generation and coastline fixes
Continuous climate nuclei with noise-warped desert boundaries, broad dune regions and vegetation based on the local climate rather than a square patch. Four to seven seed-dependent radial rivers, with sources near spawn, meanders, branches, variable widths and mouths extending through the shore to the ocean; graded beds and custom swimming water. Existing worlds freeze explored/edited chunks, buildings, planted trees, member positions, drops and starter cave at migration. Unprotected regions use the natural generator; old saved patch profiles remain available inside protected chunks and fade into new terrain. Legacy worlds without exploration history keep original land; previously explored terrain is deliberately not overwritten, so some old square desert or interrupted river courses can remain in old saves. Frozen snapshot is immutable after migration. Creature movement now accepts loaded dry coast, rejects actual water rather than nonland chunks; cached terrain ray. Cave entrance sites reject flooded terrain. Unit tests cover climate diversity, source proximity, channel depth, and migration. Live Roblox terrain visuals and controls still require playtesting.

### 0.1.8a — Follow-up audit
Bound climate/river spatial caches, memoize per-chunk heights, avoid cloning trees rejected by climate, and roll back failed chunk decoration so the streamer can retry. Allow dry beach traversal even adjacent to desert. Preserve previously suppressed entrances in frozen river patches. Swimming now stops during transitions and does not activate while standing on a dock/foundation at the waterline. Hunger HUD shows tenths instead of misleading rounded-up integers; distinguish eating from hold-to-cook; reset hunger on death even if the player disconnects before respawn, preserve sprint request during temporary saves and ignore stale health callbacks. Multi-seed and size procedural survey added. No achievement IDs or inventory format changes.


### 0.1.8b — Adaptive visibility
Replace Atmosphere with local distance fog (Roblox hides FogStart/FogEnd when Atmosphere exists). Surface fog blends with existing dawn/day/dusk/night lighting keys, darkens at night, and is pure black underground. Cap at 140 studs outside (128 at night), 84 underground; shorten instantly when the server reports missing chunks nearby or camera moves back, expand gradually as loading catches up. Server reports nearest ungenerated/invalid chunk per player; client subtracts camera offset, sample movement and margin. StreamingMinRadius 192 (was 128), target unchanged 384; extra client memory may be needed, verify mobile performance. Normal Roblox camera range .5–32 studs (first person to third person); no forced camera angle. No save/achievement/generator changes. Tests verify fog math and chunk distance; actual visual blending, client streaming and FPS require Roblox playtest.


### 0.1.8c — Atmospheric horizon correction
Replace the surface linear fog with local Atmosphere scattering. Use Roblox's newly announced StartDistance property (guarded by pcall) to keep 88–112 studs of foreground clear, density .58–.68 with low positive Offset, muted time-dependent colors and low haze/glare. If unavailable on a client, use a gentle .26 density rather than the broken solid-color fog. Cave retains separate black fog starting up to 55 studs, ending up to 124, minimum end 76. Restore visible sky. No exact surface fog end is exposed by Roblox Atmosphere; hiding all distant terrain and low-quality mobile rendering must be visually verified. Raise initial surface radius to 4, multiplayer surface radius to 4 and retention 6; stream min/target 256/448, prioritize actual distance to tiles. Higher client/server memory and initial generation cost are possible; no save, biome, camera limit, or achievement changes.


## 0.1.9 — Cartography (server foundation)
Persistent per-member surface/cave discovery, sampled palette from BPG7 field_map.gd, server-derived height/biome/water/clearance; 128/64 stud discovery radii and 16–32+ stud map cells. Compact 16x16 tiles; only changed tiles sent after initial sync. Legacy owner surface exploration imported gradually from previous shared chunk mask; no prior cave mask exists. Mark known entrances/exits only after discovery, never generate terrain to query a marker. Active multiplayer positions are transmitted within the current world. Map data stored in existing member save records; no achievement reset.

### 0.1.9 — Map interface
North-up miniature at upper right, collapsible independently of objective tracker; tap or M opens full map. Two selectable layers, automatic layer switch on passage, zoom 1–12, wheel or +/−, mouse/touch drag and recenter. Yellow own heading arrow, cyan other player arrows and names on full map, gold entrance/exit marks. Map colors follow original BPG7 palette, black-blue unknown and gold border. Bounded pooled horizontal runs instead of an asset-dependent image; reduced overview resolution at low zoom, full sample detail on zoom. Full map suspends local movement, inventory, attack and sprint inputs, not the server simulation. Translated labels. Free mode and paid pass deferred; no changes to achievements or world modes. Live UI/mobile/multiplayer validation still needed.


### 0.1.9a — Mobile cartography polish
Shared safe-area HUD sizing, compact collapsible minimap/goal stack at top right, pause beside map, mobile action reserve, separate custom hold-to-sprint button, narrower hotbar and independent food action. On extremely short screens the map/goal body can be automatically folded. Full map now fills a rectangular viewport with aspect-correct coordinates, opens zoomed toward player, more detailed pooled color runs merged vertically, grouped zoom controls and legend. No repeating cave labels, passage markers clustered by screen cells. Saved map codes remain compatible. No game mode or save changes. Automated layout math tests; physical device and native Roblox touch-control validation still required.


## 0.1.10 — Free world foundation
Separate immutable freeWorld eligibility from active gameMode and multiplayer mode. Server validates pass ownership at creation; no achievements in free-origin worlds even after mode switch. Studio-only testing allowed. FreePass.Id defaults to 0 until a real pass ID is configured; production remains locked. Free construction, full health and hunger, catalog grant server function, batched reveal, toggle sprint on left.

### 0.1.10 — Terminal and Free mode
BPG7 original catalog and command workflow adapted to existing Roblox items, with original numeric ID aliases. T opens terminal, history and Enter, V toggles collision-based flight; touch fly/land/up/down. Personal grants/reveal/teleport require free mode, global mode/time owner only. Read-only commands work in survival; original structures, construction-world editor and water resizing are not yet present and return explicit unavailable messages. Free-world eligibility is permanent and achievements never accrue. Pass ID remains zero pending real Creator Dashboard ID. Flight/cave physics, safe teleport, UI and real purchase require live tests.

### 0.1.10a — Free mode cleanup
Upright flight orientation, layer-specific altitude limits, save flight state before cleanup on departure, use requested cave Y within safe clearance, lazy-load free catalog models and item grant notices. Unconfigured pass displays Em breve rather than a purchase button that cannot work. Mobile sprint stays above the joystick area where space permits. No new content or structures.

### 0.1.10b — Free mode pass activation
Configure the creator-provided Game Pass ID 2121694597. The lobby prompts purchase for non-owners and the server verifies ownership before creating a Free world. Existing saves unchanged. Sale status, price and purchase flow must be verified on Roblox.

### 0.1.10c — Multiplayer Free mode
Per-member persistent active mode. Free-world guests inherit the world's existing default unless they have an individual saved mode. Only the world owner changes modes or targets other players; owner retains admin commands even in Survival within a Free-origin world. Guests in Free can use self commands; normal worlds never permit advantages. /mode me|@username|all free|f|0|creative|c|survival|s|1; /give, /heal, /reveal, /spawn with optional selectors; /tp source destination or coordinates (relative to each player). All targets currently ready in the server; exact case-insensitive usernames, not display names. /players lists usernames/modes. English primary commands, legacy Portuguese aliases retained. /mode all affects current players only, not future joins. Achievement isolation unchanged. Live multiplayer/teleport validation required.

### 0.1.10d — Complimentary Free mode entitlement
Server-only grant for the creator-authorized exact Roblox username carlaolegalzao, resolved via Players:GetUserIdFromNameAsync and pinned atomically to its numeric UserId in a separate entitlement DataStore. Lobby checks server-side access for both purchases and grants; no client-side privilege assertion. No actual Roblox pass transfer, no price change, no survival save changes. Production user resolution and entitlement need live verification.

### 0.1.11 — Forest skeletons, desert boars and berry bushes
Boars use a lightweight local articulated model adapted from BPG7 boar.gd and neutral behavior (cactus sniffing, digging, lying/rising, escape, charge windup/recovery, fear of armor/low HP). Skeletons spawn at night in forest, sword telegraph and melee with wall checks. Official Roblox Skeleton 53604463 loaded once through InsertService, sanitized six R6 limb visuals; built-in skeletal fallback if asset unavailable. New monsters use existing loot IDs provisionally; berry bushes decorative, separate deterministic RNG, no old tree ID changes. Construction streaming avoids repeated spatial scans when player chunk signatures unchanged, caches distance sorting; redundant optional save fields omitted without schema change. No existing construction cap, map or progression reset. Visual fidelity and mobile performance need live tests.

### 0.1.11a — Fauna integration
Boar drops its own raw meat (cooks at campfire, restores 8 hunger) and existing leather/fur. Skeleton drops bones. Generalize raw-food cooking through cooksTo while retaining hare behavior. Nearby caps of three boars and two skeletons per player region; dead creatures cannot divide melee damage. Adjust R6 visual limb placement. Still requires live asset/animation validation. Save compaction is structural, not a new compression codec; Roblox performs storage compression.

### 0.1.11b — Official skeleton mesh correction
The old 53604463 import copied a legacy R6 shell without the skeletal mesh transformation. Apply the six original Roblox SkullSword (105351572) mesh/texture pairs directly, removing the default face and plain black body. Client preloads and checks the eight unique content IDs before using the official mesh set; procedural skeletal fallback remains if unavailable. Flight button aligned next to Sprint instead of overlapping it. No gameplay or save changes. Live visual/asset validation remains necessary.

### 0.1.11c — Skeleton sword and targeting
Reverse sword pitch from +90 to -90 degrees so the blade points forward. Skeleton perception and chase/attack animation now include Free players; actual damage still explicitly excludes Free players on the server. Ignore other creature hitboxes in skeleton sight rays, preserving terrain/building occlusion. No other mobs, spawn rates, modes or saves changed. To test real damage in a Free-origin world, owner can use /time night and /mode me survival; return using /mode me free.

### 0.1.11d — Original-style boar remodel
Port the original BPG7 boar.gd proportions and palette through the same FacetedGeometry/attach pipeline already used for the hare. Replace all smooth body spheres with flat-shaded geometry; preserve body, head, ears, four legs and tail pivots, existing animations, AI, hitbox, loot and saves. Near/far detail remains bounded by the existing client LOD system. See AGENTS.md for the mandatory art direction for subsequent models. Live visual and mobile performance validation still required.

### Deep caves (foundation, pending UI integration)
Separate deterministic deep layer below normal caverns. New gate data stored in existing cavePlan.deep, no old terrain changes. 30% mining power (power>=3) resistant stone; persistent shared unlock. New large vaults, branching and rejoining veins, decorative colored crystals. No new mineable ore. Additional integrations follow.

### 0.1.12 — Cavernas Profundas
A third persistent layer, separate blue cavern lighting, up to 220-stud fog distance, giant irregular vaults and branching vein-like passages; crystal groups with budgeted lights and a local spatial chime (Creator Store asset 158050602; availability checked by client). Normal cave gates require at least iron mining power (3 = 30%), 24 resistance, shared permanent unlock in cavePlan.deep. Existing normal cave terrain and mineral placement preserved. Three new progression achievements, map/minimap third layer, building/bench support and Free commands. New ores deferred. Live geometry, audio asset permissions and device performance still require validation.

### 0.1.12a — Deep shaft and death-loop fix
Set Workspace.FallenPartsDestroyHeight to -800 in Rojo and guard at server startup; default -500 was above playable deep floor. Validate physical landing with terrain raycasts, recover invalid older deep saves without discarding inventory, reset velocity on out-of-bounds recovery. Opened gates carve actual normal-cave terrain within their chunk, with recessed shaft, landing and ladder. Enter by jumping down or using the existing prompt; regenerate shaft from existing opened bit. Faceted luminous small crystals embedded in gate rock, with one budgeted light. Existing gate hardness remains 24 and 30% minimum pickaxe strength. Live validation required.

### 0.1.13 — Abissalite and return navigation
Opened deep exits have a visible ladder, illuminated arch, sign and map marker; nearest exit indicated on minimap with distance (straight line). Crystal sites mine with 30% strength, 12 HP, drop 2–4 Abissalite, persist compact site bits in cavePlan.deep. Lantern at anvil: 4 Abissalite + 2 coal + 2 iron bars; wearable in any of three accessory slots, or held, one wearable model/light. Glass: 1 Abissalite per pane, 6 seconds in furnace, applies to an existing wood window, collidable and persisted, recovered on demolition. Colored torch: 1 torch + 1 Abissalite by hand, random saved color on placement and reroll prompt. Five progression achievements and Abissalite discovery icon. No save reset. Live testing pending.

### 0.1.13a — Free-only terminal
Terminal button, T shortcut, command submission and server command authorization require the active individual Free mode in a Free-origin world. Closing or changing mode clears input focus and hides flight controls. To avoid locking the owner out after /mode me survival, only the owner of a Free-origin world can return to Free through Pause > Settings; this dedicated server action cannot operate in ordinary Survival worlds. Guest mode changes still require the Free owner. No save reset.

### 0.1.13b — Unified crafting
One persistent Crafting tab replaces Hand/Workbench/Anvil tabs. Show a recipe only while at least one ingredient is in the player's current inventory, regardless of station proximity. Category filters, ingredient counts, required station and actionable craft status. Lazy-load visible recipe previews. Server keeps full ingredient and station validation; furnace and chest retain dedicated contextual interfaces. No recipe costs, save schema or building cap changes.

### 0.1.14 — Snow, foraging and hidden progression
Seeded snow climate overlay on unprotected natural forest regions; existing explored/edited chunks frozen at migration, no river or terrain-height changes. Full-depth ice strips align with the original water cells, low friction and local momentum control, snowy pine templates, map palette. Larger faceted berry bushes yield 2–4 red berries on tool or weapon hits, 90-second session regrowth shared by players; berries restore 2 hunger in 0.85s. Achievement nodes and links appear only when earned or prerequisites satisfied; food goal accepts cooking OR gathering berries. Snow/penguin original source inspected; penguin port deferred to dedicated fauna update. Live snow/ice and UI validation pending.

### Penguin fauna
Port BPG7 penguin.gd faceted proportions and articulated animation; snow-only neutral wildlife, seek ice, belly slide, waddle, flee and recoil. 4 HP, leather and cookable meat. Snowball item deferred until throwable system. Bounded server population and client LOD.

### 0.1.14a — Penguin fauna and organic cave networks
Ported original BPG7 penguin geometry, neutral AI, seeking ice and sliding. Organic cave geometry v2 uses irregularly placed junctions, diagonal connections, sparser loops, variable tunnel widths, larger asymmetric vaults and small pockets. Deep halls vary substantially in scale and position; gate nodes stay in their original designated chunks. Existing worlds with underground structures, drops, mined deposits, saved underground players or opened/blocked gates retain legacy geometry. Unmodified worlds can migrate, with underground cartography reset to avoid stale colors. Surface saves retained. No live Studio validation yet.

Organic normal cave vault ceilings are capped below the upper terrain boundary; added sampled tunnel clearance and ceiling tests.

### 0.1.15 — Persistent region generator history
Track discovered chunks by surface/normal/deep layer; import legacy member map pixels, saved positions, buildings, drops, exhausted ores, and deep gate evidence before choosing the new cave revision. Existing protected regions retain their baseline generator, unknown normal/deep chunks use organic geometry with new-side blended passage transitions. Preserve existing surface natural/snow snapshots. Add a persistent supplemental deep entrance near the starter cave when a safe unoccupied candidate and walkable deep landing exist. Existing gates remain unchanged; no inventory or construction reset. Later terrain revisions must register immutable generator implementations, use the region history, and provide seam logic; not all future generator changes are automatically safe. Live migration/geometry verification still required.

Surface revisions now also record the pre-natural, natural and snow snapshots. Future generator changes must provide and register a new immutable implementation and compatible transitions; save history cannot infer an implementation automatically.

### 0.1.16 — Wooden fences, gates, loom and paintings
Wood fences connect automatically to neighboring posts or aligned gate endpoints across at most 4 studs of clear span; server derives rails from saved positions and rebuilds on placement/removal. Gates use persistent hinged open state. Loom station: 12 wood + 3 fur at workbench. Both wall paintings: 4 wood + 2 fur + 1 leather at loom; sunset uses a 40×26 palette sample from creator photograph, landscape is a saved pixel-art perspective render sampling the actual world terrain, biomes and water, with stylized foliage (not an actual screenshot); fallback is a fixed original landscape if the render fails. Nearby painting GUI is client-rendered and capped. Crafting defaults to craftable recipes only, ordered ahead of unavailable recipes; station proximity required even with unavailable filter on. Hand recipes always eligible. Walking 13 studs/s, sprinting 29, hunger/swimming rules retained. No world reset or generator changes. Live placement, visual, touch, movement and multiplayer validation pending.

### 0.1.17 — Snow ruins and night enemies
Additive persistent snow ruins with shared saved building pieces and non-refilling chest loot, placed only on safe unvisited snow. Targets 1/2/4 for available sizes (6 reserved for Colossal). Stone construction kit, frost charm (35% snowball mitigation), trail boots (+25% sprint after 2s), frozen skeletons (20 HP, 8 snowball damage), normal skeletons (9 melee damage), no new slimes at night. Frozen skeletons rise near players, gather and throw swept server projectiles, retreat, and defend ruins any time. Live visual and collision verification pending.

Ruins avoid existing cave entrance sites; interior lighting is client-local under intact roofs. Normal skeletons investigate their last known target position. Original BPG7 repositories were empty, so existing Blank Wilds skeleton proportions and rigs were reused.

### 0.1.17a
Free terminal `/locate ruins` reports nearest saved ruin coordinates, count and horizontal distance in metres; `/tp ruins` (including existing authorized selectors) loads the surface and arrives outside its entrance. Empty plans report no generated ruin rather than inventing coordinates. Existing worlds and loot unchanged.

### 0.1.18 — Snow ruins rebuild and chest UI resilience
25-module footprint (64×64 studs), complete roof and perimeter with entrance, interior partitions, rear crypt, pillars, staircase and seven torch positions. Legacy ruin replacement preserves surviving chest IDs and contents, avoids conflicting player records and unsuitable terrain; blocked legacy sites are retained. No new loot in migrated chests. Removed global ruin color correction; torch shadows and stable dedicated lights. Chest data normalized, failed model icons fall back to text, UI errors release the modal, out-of-reach feedback. Runtime testing pending.

### 0.1.19 — Ice rendering, item inspection and accessories
Opaque merged ice slabs retain solid full depth and slippery physics. Item hover/touch details; trail boots 30% after 2 seconds walking/running, excavation gloves 30% faster pickaxe/axe use, old cloak 70% transparency after 2 seconds crouching with detection radius 35% of normal, crouch 7.5, run 24. Fitted gear with particles. Legacy frost charm becomes gloves; lantern remains craftable but removed from new ruin loot. Runtime checks pending.

### 0.1.20 — Accessory polish and crouch
Cloak uses a strong per-character activation snapshot, applies fixed 70% transparency once, restores original transparency on stand/unequip/removal, and handles equipment changes. Crouch overrides R15 lower-body joints with bent knees, ankles, lowered pelvis and slow step cycle; R6 fallback due to missing knees. Distinct fitted boots and reinforced gloves share icon geometry; bright speed trails, more dust and brief ground-contact grace. Sprint hunger drain raised by about 24.4% at constant movement; walking unchanged. No change to the 30% boots speed bonus. In-game avatar and particle verification pending.

### 0.1.21 — Achievement organization
18 new achievements for snow ruins, loot, skeletons, boars, accessories, stone building, fences, loom, paintings and planting. Reorganized coordinates by progression, retained IDs and earned ledger, preserved hidden prerequisites, server-only events. No achievements in free worlds.

### 0.1.22 — Underground combat and ranged weapons
Small cave slime groups, mineral-bearing slimes, rare large abyssal slimes with ballistic crystal volleys, abyssal gel and pressure core. Wooden bow, stone/iron/tusk arrows (4/7/10 combined damage), server-authoritative ammunition and projectiles, draw/release pose and 10 hidden achievements. Jungle next, not in this patch. Runtime cave spawning, poses and balance need playtests.

## Roadmap (planned, not implemented)
- Prioritize main survival game: underground enemies and alternative weapons; jungle biome with dense tall trees, monkeys and jungle temples (design pending); desert temple, Forest King, magic, new minerals/equipment, second boss, agriculture and animal domestication.
- Metaprogression later: **Gemas** account-wide, first completion of each achievement per difficulty; no repeated awards for farming worlds. Record global achievement claims transactionally and maintain a persistent account collection. No power/stat advantage; cosmetics require the original item.
- Themed cosmetic boxes: Gelada (ice building set, snowy skins), Solar (solar chest, desert skins), later Abissal and Ancestral. Disclosed rarity odds, duplicate copies tradeable, direct acquisition route, rare/exclusive cosmetics. Gemas earned through play, no paid random boxes planned.
- Persistent public SMP-style worlds, separate inventories from private worlds, PvE/PvP options, ownership/protection, groups, scalable player caps after load tests. Repeatable Gemas through public events, daily/weekly challenges and eligible PvP with anti-farming. Renewable currency addresses finite achievement rewards.
- Account-bound cosmetic inventory and equipped appearances, skins for gear/construction/animals, secure server-authoritative trades with unique copy IDs, double confirmation, durable transaction/anti-duplication logs. No implementation of economy or public servers yet.

### 0.1.23 — Abyssal elite and crystal weapons
Abyssal slime 12×8.6×12 studs, 140 HP, stronger jump, 26 contact damage, nine varied ballistic shards directed at the predicted player position, 12 damage per shard, cyan/pink emissive armor and core. Abissalite arrow (1 stone + 1 abissalite -> 12, 8 ammo damage + bow, fast draw .36 s, 170 studs/s). Abissalite maul (8 abissalite, 1 pressure core, 6 iron bars at anvil): 24 center damage, 12 shockwave damage, 20-stud radius, 2.25 s cooldown, articulated windup and slam. Four new achievements; no generation changes. Runtime visuals, attack pose and combat difficulty need playtest.

### 0.1.24 — World difficulty and boss scaling foundation
Four permanent world difficulties: explorer, survivor, relentless, cataclysm. Legacy worlds default to survivor. Server validates and persists difficulty in settings; configuring multiplayer cannot change it. BossScaling.capture/apply uses server player count once at summons, +75% solo health per additional player, no headcount damage scaling. No summoned boss exists yet. Exclusive rewards/accessories deliberately pending design approval; normal material loot and core chance increase on higher difficulties. Future Gemas claims must use immutable world difficulty. Runtime UI and combat require playtests.

Difficulty mechanics: Explorer fewer hostile spawns, non-aggressive forest/cave slimes until provoked, fleeing boars, no abyssal projectiles, gentler hunger. Relentless predictive slimes, cave pack alerts, chained boar charges and skeleton combos, triple snowballs, two abyssal crystal waves. Cataclysm adds stronger prediction/flanking, steering boar charges, triple skeleton combos with lunges, temporary frost slowing, abyssal landing shockwaves dodgeable by jumping or distance. Passive fauna stays passive, alerting nearby animals on harder modes. Normal enemy behavior remains the baseline. Higher loot quantities and pressure core odds; exclusive items reserved for later approval.

Cataclysm forest slimes additionally chain two consecutive jumps with a short warning, then pause. Explorer avoids directed initial slime investigations. No accessories or exclusive drops added without approval.

### 0.1.25 — Alternative weapons before the first boss
Abissalite sword, iron daggers, ruby wall deposits in deep caves (separate mined site bit, existing terrain unchanged), ruby staff and mana, two-step wooden crossbow. Summoner weapons intentionally deferred. Forest King remains the first major milestone. Provisional damage/recipes and runtime animation balance require testing.

### 0.1.26 — Combat animation polish
Anatomical joint-space poses with eased windup, strike and recovery; dagger hand alternation; bow draw and crossbow support IK on R15 with R6 fallback; smoother maul and staff poses, slash timing aligned with hit windows. No weapon damage, recipes or attack intervals changed. Live avatar/animation rendering requires playtest.

### 0.1.27 — Jungle and summoner
Surface revision 4 adds jungle climate without altering terrain heights/rivers or previously protected regions. Tall iron-axe-only jungle trees, vines, persistent hives, wild bees with nonstacking venom, one summoned bee per scroll wielder, target marking, charge and stinger attacks. No monkeys. Forest King next. Weapon balance revisited (daggers 8 damage), provisional values. Performance refactors retain existing simulation rates, render distances and quality; no measured benchmark yet.

### 0.1.28 — Rainforest art and defensive swarms
Jungle visual rebuild at the same revision-4 sites: double-height trees, thicker trunks, buttress roots, overlapping faceted forest-style crowns, long hanging vines, dense noncolliding ferns and shrubs, elevated hives. Original site RNG, tree/hive IDs, terrain, climate, tree health and yields retained. Existing recorded construction chunks and neighbors keep original collision footprint and omit new ground foliage. First axe contact alerts one dark particle swarm, including an insufficient axe; one in-range melee swing defeats it, or it stings once and falls one second later. Grouped stinger drop, honey when hive breaks, completed swarm marker in existing resource ledger; abandoned swarms can retry while hive remains. Summoned bee uses distance-bounded client-side faceted geometry with hinged wings; targeting, charge and projectile rules unchanged. Runtime visuals, collision, migration and FPS pending live test.

### 0.1.29 — Forest King art review
Art only: two inspectable static lobby exhibits, Ancestral Tree and Forest King. Reusable shared ForestKingArt module available in both places. Reference image determines the king silhouette: compact wooden torso, canopy concealing upper face, clenched teeth, enormous bent arms and ground-level fists. Flat-shaded lofts use existing forest Wood and LeafyGrass materials, independent shoulder/elbow/wrist and torso pivots, no physics on decorative parts. Nominal height 19.25 studs (~3.5 times a 5.5-stud avatar); tree crown ~49 studs, twisted trunk, spreading boughs and buttress roots. Warm fill lights preserve the lobby's nighttime atmosphere. No boss AI, summoning, drops, generation, inventory or save changes. Original Godot repository was not available with boss source; user reference and live forest art used instead. Compilation is not a visual check; Roblox playtest required.

### 0.1.30 — Forest King animation exhibit
Read the supplied BlankPixelGame7-0.9.9.35 source (systems/combat/forest_king.gd and ETAPA_09915/09916): staggered emergence, rest, roar, hand-supported gait, three slam jumps, pursuit leap, uproot, ground-roll and direct tree throws, swallow and five spit projectiles, charge, grab/launch, phase roar and death. Shared deterministic ForestKingMotion timeline, clickable Portuguese world-space panel in lobby, server-validated selection and synchronized start time, client-side cached rigid-region transforms with two-bone IK and articulated jaw. Grounded fist poses, visual tree and training dummy, harmless projectiles and landing dust. Walk/charge preview in place; jump height adapted to exhibit. Godot shader deformation approximated by torso movement/tilt and connected rigid arms, original roar audio not imported. No player damage, AI, summons, terrain edits, rewards or save changes. Timeline tests and compile in CI; runtime visual, touch and performance testing still needed.

### 0.1.31 — Forest King animation polish
User visual feedback and actual BPG7 0.9.9.35 forest_king.gd reference: staged reverse-FK emergence (fist then forearm, then upper arm/trunk); continuous crouch, parabolic flight, tucked hands, landing compression; supported stagger and connected forward collapse with dust and fade; tree anchored at actual contact, lifted around its grip and released from sampled wrist pose; visible feeding, four chewing cycles and five distinct larger wood projectiles from the animated mouth, with trails and stage counter. Original Godot swallow is .95 seconds; extended for readability per user request. Motion and continuity tests added. All changes remain preview-only; no combat or save changes. Live art verification pending.

### 0.1.32 — Forest King progression
Archived approved lobby animation preview in source; removed its display and controls from active lobby. Ancestral tree now has embedded luminous heart; additive deterministic forest sites with saved locations, iron axe only, 16–24 ancestral wood plus one forest core, no stump or seed. Strange miniature recipe uses 1 forest core, 1 pressure core and 20 ordinary wood at workbench. Region sites target at least one per 5x6 forest chunks where dry, safe land exists; protected construction regions are excluded. Existing terrain and tree IDs unchanged.

Forest King server encounter: original solo HP tiers 1000/1500/2000/3000, +75% HP per additional nearby participant; original raw damage and difficulty modifiers. Uses common creature registry for weapons, server-owned phases and projectiles, one active encounter per world, persistent active HP/position, crater and sacred tree records. Sacred Tree client art grows in seven seconds in staged roots, trunk, branches, five expanding mint/gold crowns, twin gold halo and glowing motes. Runtime boss art reuses approved motion solver at 30.25 studs, miniature on crown, centered HUD, landing markers and attack props. No sacred fruit or rewards yet.

Runtime implementation decisions: one active encounter per world; forest-only dry placement with construction exclusion; free-mode players may test while immune to damage. Sacred fruit, felling and post-boss rewards are intentionally not implemented. Boss model, animation preview and reference choreography retained in repository. Craters are actual streamed terrain depressions with luminous fissures. Exact live animation alignment, mobile performance, save/reload and full multiplayer combat still need Roblox playtest.

Integration review: corpse animation finishes before sacred growth, boss title replaces world title during encounters, existing creature spawn queries include boss feet, charge clears ordinary trees, grab releases network ownership, tree attacks abort if the selected resource disappears, crater floor reflected in surface height queries. Forest King mini recipe regression test added.

### 0.1.33 — Forest King follow-up fixes
Boss walks facing its locked destination, aligns for tree interaction, faces jump travel and publishes explicit heading for clients. Iron armor wraps torso, shoulders, forearms, hands, hips, legs and boots with solid lining and rear plates; keeps avatar face and unrelated cosmetics visible; defense unchanged. Surface slimes can cross forest, jungle, snow, desert and ice; cave species, spawn cadence and liquid-water restrictions unchanged. Sacred Tree foliage uses 9 solid angular parts per lobe instead of 48–56 triangular wedges; original crown arrangement and growth length preserved. Cached per-part growth transforms at 12 Hz, single bulk move, mature geometry static, nearby halo 5 Hz, streaming hysteresis and one build per tick. Full live FPS and R15/R6 fitting tests still required.

### 0.1.34 — Forest King reward art and progression
Six ancestral weapon models recreated with low-poly wood/beveled edges, root wraps, moss and luminous sap. Sacred tree has one fruit after one in-game day (600 seconds), one permanent fourth accessory slot per player per world, iron axe felling, 24 ancestral wood + Forest Heart + one weapon based on actual class damage (legacy victories without history default to sword). Ripe unharvested fruit drops when felled. Class damage attributed to original attack source across melee, ranged, magic, maul and bee. Tree and fruit depletion persisted. Special attacks integrated with server damage attribution, bounded projectiles, and one minion per active summoner.

Weapon balance (initial): sword 21 + 28 projectile, fists 40 impact/20 area, launcher 30 + six 8-damage splinters (one ordinary wood per shot), stakes 13 + three 6-damage splinters per hit, Rooter 24 area/10 mana/.5s root, Autoseeder 18 punch/13 spore, up to three marks +30% minion damage. Mark oldest replaced by fourth; summons require held rune. New special attacks target creatures only; ordinary melee retains existing PvP. Fruit can be collected by clicking trunk with no iron axe selected or obtained by felling mature tree. One unlock per player per world, one fruit per tree. Old sacred trees start maturation on upgrade; old victories without recorded damage default to sword. No live visual or FPS verification yet.

### 0.1.35 — Forest King achievements, compact mobile HUD and onboarding
15 additive hidden-until-prerequisite achievements for ancestral felling, cores, miniature crafting/summoning, victory (online damage contributors), sacred fruit and slot, sacred felling, heart and all six weapons. No fabricated retrospective boss or felling credit. Touch HUD uses compact bars/hotbar and text, world title hidden by default on touch (setting retained), save status suppressed on touch, objectives folded by default, smaller minimap, clearer separation of flight/sprint controls. Initial natural surface hostile spawning held for the first 120 seconds of world time, then timer rate 40% with one nearby per species until 600 seconds or stone pick progression. No immediate investigation toward novice players. Normal cave slime groups capped at two in onboarding, timers slowed; deep caves, ruin defenders, passive food sources and mature-world difficulty unchanged. Existing enemies are not deleted. Live phone fit/performance and combat still require playtesting.

### 0.1.36 — Inventory tooltip and targeted publishing
Item details are shown only while the inventory panel is open, on mouse and touch; close clears active tooltip state immediately. Survival-only release keeps the successfully published lobby from 0.1.34 unchanged and validates the existing survival destination. Publishing still requires explicit Roblox confirmation; normal full releases remain the default, with improved operation error diagnostics. No gameplay or save changes.

### 0.1.37 — Playtest polish
Solid full-body hare LOD, anchored batched hare geometry, atomic creature root models, no welded paper-thin-only distant limbs. Skeleton recoil direction decoupled from facing. Hare/penguin first-hit stun .7 s, subsequent .15 s, reduced knockback and gradual escape speed. Lobby sign moved before camp, spawn at entry, world cabins behind camp, test ancestral tree archived. Shift/Ctrl hold on desktop (both sides); mobile toggles retained. Softer two-note EQ-filtered achievement chime with cooldown (no new external audio asset). Seven new ancestral ability achievements, thematic graph lanes, stable existing IDs/prerequisites, main boss goals added to auto-track. Live mobile rendering, audio and lobby layout still require testing.

### 0.1.38 — Lobby redesign
Entrance timber arch over a stone-edged path, campfire plaza retained, rustic wood/green creation portal, blue/pink Abissalite saved-world portal, orange volcanic join portal, two decorative shopfronts marked coming soon. Existing ProximityPrompt actions and world routing preserved. Exact near tree prototypes from survival ForestV1; simplified far silhouettes from same source. Reduced warm-light ranges and limited portal particle rates. No gameplay, save, purchases or generation changes. Visual quality and actual mobile performance require live Roblox testing.

### 0.1.39 — Shopfront and presentation fixes
Shop signs raised 1.3 studs and brought 1.45 studs forward, both shop models rotated inward by 90 degrees with connected approach paths. Hare detail now upgrades within 90 camera studs and downgrades beyond 105; six nearest detailed hares (seven with rank hysteresis) are budgeted separately, full-model culling remains 145. Achievement sound replaced with Creator Store Success (97881181065416) at original pitch, Pro Sound Effects Synth Chime (9119802009) as loaded fallback, no overlap and four-second cooldown. Audio availability and sound quality must be confirmed in a live client. No changes to gameplay or saves.

### 0.1.40 — Achievement audio
Use the owner-selected audio asset 127039883737564 at original pitch, volume 0.22, with the existing fallback and anti-overlap cooldown. Survival-only update; no lobby, gameplay or save changes. Audio permissions and playback require live verification.

### 0.1.41 — Desktop sprint input
Disable Roblox's default Shift Lock in the survival place and bind both Shift/Ctrl keys above normal PlayerModule input priority, consuming them only during active ground gameplay. Clear held state when gameplay is blocked or focus is lost. Preserve mobile toggles, gamepad, inventory modifiers, creative flight and server hunger/speed rules. Survival-only deployment; live desktop playtest pending.

### 0.1.42 — Equal biome distribution (new worlds)
New worlds opt into surface revision 5: exactly one quarter of land chunk centres assigned to forest, desert, snow and jungle using seed-dependent continuous noise fields calibrated once at initialization. Boundaries are evaluated at actual terrain coordinates, not hard chunk rectangles. A protected beginner forest near the original spawn counts toward the forest quota; existing starter cave, hydrology routes, difficulty, recipes and progression unchanged. River water/ice, vegetation and reveal use the same biome classifier. Existing worlds retain their previous surface revisions and map/saves without reallocation. Quotas exclude beaches/ocean outside land bounds; actual coloured pixel area varies with curved edges, rivers and map shading. Automated tests added across three seeds and all world sizes; live terrain, map appearance and startup profiling require Roblox playtest.

### 0.1.43 — Organic rivers (new worlds)
Surface revision 6 retains the exact revision-5 biome allocation fields. Seeded multi-scale domain-warped meanders replace the repeating sinusoid; variable wavelengths, amplitudes, channel widths and tributary positions, shorter continuous segments and a coarse spatial index. Endpoints stay connected and water level, banks, ice, map sampling and underground generation retain their existing rules. Existing revision 1–5 worlds keep their exact river geometry; no migration of previously saved worlds. Automated tests cover several seeds/sizes, curvature, continuity, width, water and unchanged biome classifications. Live map/terrain and performance verification pending.

### 0.1.44 — Playtest feedback
Manual discard launches a cosmetic arc immediately to a server-validated landing, checks walls, blocks pickup during flight, and persists a per-drop original-owner lock until that owner leaves 14 studs or changes layers. Other players and naturally generated drops retain existing magnet behavior. Crafting ingredients independently show green/red quantities with PT/EN/ES localization. Stone/iron forged tools receive individual attachment pitch and shaft rotation; no damage/recipe changes. Abissalite lantern hangs from lower torso/hip rather than upper torso. Lobby lanterns are smaller/dimmer, fewer path lights and portal accents, layout and portal interactions retained. Abyss Slime uses independent, telegraphed crystal volleys or leaps selected by distance and limited repetition; existing projectile damage, difficulty rules and Cataclysm landing wave retained. No world generation changes. New pure regression checks; visual grip/lantern/animation, physics, mobile and multiplayer live tests still required.

### 0.1.45 — Abyss Slime landing combo
Alternates the existing aimed crystal spike volley on a normal landing with a telegraphed higher jump, faster descent and heavy landing. Survivor: two opposing narrow gel spits, weaker 22-stud shockwave (7 damage, 15 push). Relentless: 12 radial shots, 34-stud shockwave (11 damage, 28 push). Cataclysm: 16 radial shots, 40-stud shockwave (14 damage, 36 push). Explorer retains no crystal/spit/wave damage, but both jump motions. Existing health, loot, collision/defense and projectile difficulty multipliers retained; ambient hops do not attack or advance the combo. No other changes. Live ceiling clearance, telegraphs, visual timing and combat balance require playtesting.

### 0.1.46 — Large biome regions and safe surface migration
Surface revision 7 uses low-frequency warped regional boundaries calibrated to equal chunk-centre quotas, with a contiguous starter forest and seed-dependent orientation. No repeated small climate patches. Stronger broad-scale river meanders, retaining continuous path samples, width variation and the spatial index. Existing worlds capture the previous surface version and freeze explored/cartographed terrain, edits, player positions, cached ancestral sites, saved ruin/boss footprints and nearby explored coastline; the unexplored side blends over 192 studs into the new height field and tapers old/new channels. Existing underground revisions remain unchanged. Previously persisted /reveal coverage cannot reliably be distinguished from actual discoveries and is conservatively retained; future /reveal uses a session-only overlay, not exploration history. Existing ruins and their inventories stay where saved. Tests include connectivity, quotas, immutable old heights/biomes/rivers and mixed seams; runtime visual and startup checks remain necessary.

### 0.1.47 — Complimentary Free mode access
Add creator-authorized entitlement for the exact Roblox username eunascifeio, resolved and pinned to its numeric UserId by the existing server-side grant mechanism. Existing grant and paid pass remain unchanged.

### 0.1.48 — Natural macro-climate provinces
Surface revision 8 uses 8/10/13 well-spaced seeded province centres by world size, two-scale continuous boundary warping, approximate area balancing and climate preferences for snow, desert and jungle. At least one principal province per biome, plus secondary provinces that can merge or recur naturally; exact 25% quotas intentionally relaxed. Central forest remains beginner-friendly. Revision-7 river paths and water rules are retained. Existing worlds migrate only unprotected chunks, reconstructing the actual previous mixed surface (including revision-6/7 seams) before blending over 192 studs. Old reveal protection remains conservative. No new biomes, resource recipes, caves, or entitlement changes. Automated macro-region, hydrology and migration checks; runtime map appearance requires playtest.

### 0.1.49 — Jungle carnivore and river tint
A deterministic subset of tall jungle trees hosts an articulated hanging predator. Telegraph, lunge, bite, retract and recovery; 48 base health, 90 base bite damage before difficulty and armor. Water and Free mode prevent bites; solid geometry blocks the lunge. Killing the plant or felling its host claims the same persistent resource and drops 4–8 vines before difficulty loot scaling. Ordinary jungle trees no longer drop vines. Additive tree attributes preserve terrain, tree/hive IDs and saved structures. Client-side faceted head, two independent jaws, teeth, leaves and segmented flexible stem. Jungle river strips gradually blend blue to green without changing water height, river routes or ice. Bee scroll marks only within 28 studs and releases beyond 32; autonomous seek and damage unchanged. Live visual, combat and multiplayer verification still needed.

## Development and release environments

Private playtest: https://www.roblox.com/games/132722897772613 — branch `devlog-private`, full lobby and survival. Test saves/sessions are separate by universe. Free mode available in the private build without purchases. Main is stable production; publish only after explicit creator approval with `[release-approved]` or manual `release_approved`. The publish script validates private universe ownership and injects staging routes into the temporary build, never into promoted gameplay source.

### 0.1.50 — Asset-only SFX pass (private playtest)
Owner-selected UI, backpack, selection, anvil, tree/stone mining, pickups/discards, sword and hit, Forest King emergence/roar/death IDs. Synchronized boss impacts and staged tree fall, material-specific ore/crystal cues, local UI/audio event pool, catalog magic, campfire and bees. No generated audio. Reversed zipper is not supported by runtime; separate supplied zipper clip used for closing. Provisional craft/invalid/bow cues reuse catalog recordings. Creature-specific movement/death, footsteps, eating and remaining bespoke assets still need a further pass; asset permission/audibility and live playtest not yet verified. Production unchanged.

Private SFX follow-up: added catalog-based local terrain footsteps (grass, sand, snow candidate 8453425942, stone) with native fallback when unavailable; eating, slime/abyss slime landing and death, skeleton locomotion/swing/death, abyss crystal burst and bee sting. Skeleton dry clicks/crack and bow swish are provisional reused recordings, not custom generated clips. All asset permissions and sound quality require in-experience review. No level system was added.

### 0.1.51 — Private polish pass
Lowered tree fall, stone/ore break and backpack close volume; normal/ancestral tree motion 4.8s, fade by 4.7s after felling, cleanup 5s. Melee uses character forward on client and server. Cooking release label waits for server confirmation; second press releases cooking. Cave entrance rim collision, health/hunger icons, selected slot green outline, craft press feedback and player damage flash. Catalog ambience beds, arrow whoosh, wood creak chest/door, slime movement, magic chime; ambience crossfade and equipment/move cues. Requires live listening and collision/weapon/mobile review. No terrain generator, stamina or level changes. Production untouched.

Private 0.1.51 follow-up: explicit nearby recovery prompt for owner-discarded items while retaining existing magnet behavior; same 4.8-second sacred tree fall; merge adjacent equal-height/equal-tint river cells in both directions (identical wet cell coverage, no changes to terrain or saved generator decisions); fix coast ambience biome detection. Water seam reduction is a visual mitigation, not a verified complete fix.

### Private animation pass — 0.1.52
Restored original discard pickup (walk away beyond 14 studs, approach again within 12); removed only the new recovery prompt. Character presentation: directional ground gait with speed-sensitive walk/run blends and breathing, revised crouch, alternate sword/dagger cuts, separate pickaxe/axe/hammer choreography, fists/maul/casting/eating/cooking poses, preserves bow/crossbow IK and native special-state animations. Animation-only client joint transforms; no movement stats, hitbox timing, resource rates, sound mix, or content changes. Requires in-game visual review on R15, mobile, and multiplayer.

### Private animation revision — 0.1.53
More pronounced running arm pump. R15 two-arm attachment-space IK solves shoulders, elbows and wrists against shared weapon grip trajectories: overhead/backward maul windup, face-first ground contact, two-handed alternating sword cuts, axe blade-first chop and two-handed pickaxe/hammer strikes. Fists raise both arms behind/above head, follow through, and receive a cosmetic server landing stamp for impact recovery. Imported starter tool axes inferred from existing grip/geometry; actual model assets remain unchanged. No damage, timing, physics, SFX or progression changes. Visual review still required in Roblox, especially official starter mesh axes and different avatar proportions.

### Private 0.1.54 — native R15 animation revision
Removed procedural walk/run arm and leg overrides; default Roblox R15 walk 507777826 and run 507767714 selected through Animate. Native tool carry 507768375, slash 522635514, Roblox-migrated two-hand sword 13978504790 and dual slash 13978510688 (fallback to classic slash when unavailable). Native animator tracks replace bespoke ordinary melee trajectories; supporting left-hand IK limited by reach, never forces model or wrist orientation. Approved maul/fist attack curves retained; carry now uses native hold instead of two-arm solver. No stats/gameplay or production change. Clip access and visual behavior in the private experience require playtest.

### Private 0.1.55 — restore complete weapon swings
User rejected the generic imported tool strike in 0.1.54. Restored the full sword/dagger/axe/pickaxe/hammer choreography from the preceding private 0.1.53 validated revision, including axe preparation, pickaxe overhead windup, downstroke and recovery. Removed generic strike assets from runtime. Native walking/running and ready clip remain; suppress support IK and hold animation during active swings. Maul and fists attack paths unchanged. Carry support target follows the model shaft; needs visual verification. No gameplay or main branch changes.

### Private 0.1.56 — anatomical gait and ready-stance correction
Restored the complete pre-0.1.54 authored walk/run lower-body cycle, removed forced default locomotion clips and generic tool-hold clip. New pure CharacterGait arm phase: contralateral swing, bounded shoulders, forward-positive elbow flexion, neutral wrists. Ready stance uses natural right-arm flexion and reach-limited left IK with a torso elbow pole and actual grip attachment; support disabled in sprint/attacks. Reduced excessive sword hand travel and corrected dagger elbow direction. Axe/pickaxe/hammer, maul and fist attack trajectories retained verbatim. Added automated cycle symmetry/range test to validation. References: Roblox Creator Hub Animation Editor, Procedural Animation, Inverse Kinematics; Adobe Run Cycle and Animation Mentor dynamic run cycles. Tests verify numeric curves and compilation, not rendered appearance; Roblox Studio visual playtest still required. No balance or production change.

### Production 0.1.50 — Forest King sacred-tree reward hotfix
Explicitly requested production-only fix; no private animation/audio changes. Each positive-damage contributor receives one persistent owner-reserved class reward based on their own class damage; even disconnected contributors can return and collect. Shared wood, heart and ripe fruit remain. Each sacred drop uses its own terrain height and visible model clearance. Legacy felled trees are eligible for a one-time restoration on chunk load, only if their recorded footprint is free; fruitTaken remains intact and legacy encounters without saved individual contributors keep one shared class reward. Existing uncollected drops are reused instead of duplicated. Numeric policy tests added to publication validation. Actual in-game multiplayer visual test not available.

### Private 0.1.57 — Character movement and visual effects

The lobby and survival world now share a client-side pose driver. Movement follows actual velocity, with alternating foot contacts, direction changes, a crouched walk, landing compression, a swimming stroke and flight. R6 uses a shorter straight-limb stride. The survival layer animates held items, meals, cooking, construction and planting. The cloak swings from the collar and the boots leave shorter trails. Ground contacts react to the material, including ice, and custom water gets splashes and wakes.

Slashes sample the same curve as the hands. Confirmed contacts drive the material fragments and ground waves. The client shares a fixed pool of fragments across effects, with a lower cap on touch devices. Wildlife, swarms, the tree companion, the Forest King and the sacred tree have new poses and reactions. The lobby portals, loading screens, HUD, menus, map and achievement notices share short transitions. Reduced motion suppresses optional movement and particles. Existing sound choices remain, with the native splash on custom water entry and the existing summon cue on the autoseeder.

Based on private 1b51d03 with production reward fix 26c04fe integrated into the test branch. No promotion to production. Lune tests cover foot timing, crouch rest, joint limits, grip restoration, Forest King timing and personal rewards. Both places built with Rojo. Headless simulations cannot verify the appearance of avatar bundles, audio levels, multiplayer interpolation or frame rate on a device.

**Private playtest** — Start at [Devlog](https://www.roblox.com/games/132722897772613), walk through the lobby and enter a Free Mode world. Try a diagonal sprint, stop while crouching, jump into water, then test tool swaps, harvesting, eating and building. Check several consecutive hits, the boss landing cues and personal drops with a second player. Compare touch controls, first person and reduced motion.

### Private 0.1.58 — Audio refinement and trail boots
Replaced the old eating and beach recordings with recorded chew and surf assets, with intermittent daytime gulls on beaches. Dedicated spatial cues for the rooter cast and emergence, tree launcher launch and splinter impact, ancestral sword projectile, stakes and companion spores. Worn or held Abissalite lantern has a quiet filtered crystal-like chime bed; boots and cloak have one-shot activation cues. Trail boots keep the original two-second charge and maximum 30% bonus, easing into it over one further second. Grass uses a short cadence-driven recording with a fallback; frozen river colliders are explicitly recognized as ice despite their SmoothPlastic material, with separate ice audio and fallback. Native footsteps remain when custom clips fail to load. No production, animation, save or combat-balance changes. New asset metadata selected from Creator Store and public audio references; live audio permissions, mixing and gameplay need verification.

### Private 0.1.59 — Smooth ambience and post-iron weapon tuning
All biome/day/night beds crossfade from actual loaded playback, with a 3.2 s smooth envelope, a quieter five-second beach fade-in, 0.85 s boundary debounce and quiet coastal birds that fade when leaving. Deep crystal cues and lantern loading also respect smooth entry/exit. The Abissalite sword now deals 14 direct damage and launches one short-range cyan/pink energy crescent per confirmed swing (6 damage, 30 studs, single target, may add to direct contact damage; no mana or ammunition). The existing swept server projectile solver enforces walls, layers, player transitions and PvP rules; crystal hits do not earn magic achievements. Ruby staff: 18 damage (was 13), range 90 (was 80), speed 105 (was 95), same 5 mana, 0.55 s interval and two-enemy penetration. Other weapons unchanged pending balance playtest. New values and translations are shared; no save migration, no main publication. Audio mix and projectile appearance require Roblox testing.

### Private 0.1.60 — Camera-facing toggle, shaft collision and cooking control
Independent camera-facing toggle (L or a HUD button on touch/desktop) locks avatar yaw to horizontal camera direction while retaining native orbit/zoom and directional movement; Shift remains sprint. Menus, transitions, swimming, climbing, sitting, cooking, flight and nonphysical avatar states suspend the override and restore previous Humanoid.AutoRotate. Surface and deep entrance wall segments now have overlapping solid collision beneath the existing rim, without changing saved sites or voxel cuts; black depth masks remain noncolliding. Food action button now toggles cooking on a tap and releases on the next tap instead of canceling as soon as the finger leaves; F retains hold/release cooking, right mouse reserved for orbiting the camera. No production or save changes. Device input, visual behavior and collision require live Roblox tests.

### Private 0.1.61 — World spawn, Forest King miss, cooking and individual furnaces
Permanent surface spawn (0,0) independent of rejoin and recovery position. Death resets saved position immediately, prewarms spawn and returns to surface. Forest King validates the original target, frontal reach and line of sight; missed grabs have a dedicated empty-handed recovery clip. Camera lock yields during confirmed grabs. Cooking tolerates brief obstruction and server gating without client keepalive; explicit food control only. Furnaces open by click or prompt, bind exact station and validate range/layer/session on transfer; no automatic nearest station switching. No production or save schema changes. Live gameplay remains to be verified.

### Private 0.1.62 — Expedition update, first pass
Additive deterministic dry-forest camp sites in previously unprotected chunks, persistent shared chests, old canvas, cobwebs, an unlit decorative campfire and one-time outward slime ambush. Per-client entrance curtain fades when entering, restores on exit. Camp loot guarantees a treasure map, reusable recipe book and patches, plus varied supplies and 18% accessory chance; new snow ruin loot also includes patches (existing looted chests are not refilled). Treasure map consumed only after selecting an actual unmarked Snow Ruin with remaining chest contents; red X stored in individual cartography, opens surface map without revealing terrain. Reinforced backpack crafted on loom (6 patches, 2 fur, 2 leather), usable once per member/world; persistent 18 to 22 total slots, brown patched backpack model. Book opens read-only reverse recipe browser, all distinct owned item types, all matching recipes including processing, required station and ingredients vs possession. No production changes. Existing protected chunks are untouched; camp count and nearest distance depend on safe land. Live tent fit, mob movement, UI and mobile playtest remain required.

### Private 0.1.63 — Expedition readability and charcoal parity
Coal/charcoal interchangeable in all crafting costs via shared recipe accounting (mixed stacks accepted; charcoal consumed first); duplicate campfire recipe removed, both fuel types now provide equal furnace energy. Recipe guide and crafting ingredient display use combined quantities. Camps stream up to 320 studs when the chunk is loaded, use lighter canvas, slightly wider vegetation clearing within their own chunk, and a small amber lantern on a weathered signal mast above ordinary foliage; actual lamp brightness .55 and no text waypoint. Treasure marker is X only, including saved markers. Natural snowy tree candidates reduced to one third deterministically without changing RNG draws, surviving IDs, terrain, forest/jungle density, or planted trees. Existing worlds see new vegetation on chunk regeneration. Private test only; live visibility and art fit still require playtesting.

### Combat hotfix — private validation
Ancestral fists send avatar-forward aim. Preserve maul server-authoritative facing and all damage values. Regression tests validate attack dispatch; live gameplay remains to be checked.

Preserved the private branch’s pre-existing maul camera dispatch; no production-only maul behavior is promoted into the private branch.

### Ancestral fists animation polish
Replace unstable dual hand IK with symmetric anatomical joint curves. Latch descent on the server and blend through impact and recovery. No change to launch velocity, damage, range, cooldown, or other weapon animation. Live visual verification still required.


### Private 0.1.64 — Building levels, forest meadows, historical rivers
- Roof/foundation on a wall uses its module orientation and a flush walkable top; direct stacked walls share that level. Intentional rim intersection is allowed, unrelated collisions remain rejected. Existing raised floors are respected when possible; no saved building positions are rewritten.
- Surface revision 9 adds smooth broad grassy forest clearings with sparse existing tree candidates, only on previously unprotected land. It wraps the historical revision-8 model without changing climate, protected terrain, river routes, cave versions or resource IDs. Shared forest classification keeps encounters and maps consistent. River banks and coast are excluded and protected edges fade over 192 studs.
- Remove full-depth visible liquid blocks (private branch already uses .12-stud surfaces); use a single water generation path even for protected historical river-valley chunks, shared with map samples. Existing terrain geometry remains intact; some historically disconnected channels cannot be reshaped without affecting saved terrain.
- Devlog only; automated migration tests added to world_layout. Pending CI and live Roblox verification of old saves, walls-first/roof-first builds, meadow appearance and mobile performance. Production not approved.
- Initial private CI compiled every Luau source and passed the new revision-9 world-layout test. Updated the separate cave-layout regression's expected current surface revision to 9 (cave/deep revisions remain 2). Re-run pending.


### Production 0.1.61 — Approved full release
Creator explicitly approved promotion on 2026-12-16. Promote the full tested private tree at `db52589eefb135e6a3da4fcc79a6f0d6e3f29fb6` (private workflow 49841594431 succeeded), including animation/UI/audio polish, post-iron weapon tuning, camera facing lock, cave collision, respawn, Forest King missed grab, cooking and independent furnace sessions. Production routes and Free Mode entitlement unchanged; private routing and perks remain build-time-only in the test publisher. No save copying. Production deployment pending workflow confirmation. Automated validation and private publication passed; live device and multiplayer validation not independently performed.

### Production combat hotfix — Ancestral fists
Fix confirmed attack-dispatch failure: ancestral fists transmit avatar-forward aim. Validated in private commit 6ca3141fb3b8bbec172c2ed8377b7e1c3808e674, workflow 49973227698. Existing maul behavior and damage preserved. Abyss wave layer fix is lab-only. Live gameplay not independently tested.

### Production hotfix — Ancestral fists motion
Creator requested animation repair for both production and lab. Apply only fist motion changes tested in private commit 113679eb220e68440b44c2141612fdac75e20785 (workflow 49978097439 succeeded), also published independently in Weapons Lab version 11. No launch physics, damage, range, cooldown, other weapon, or save changes. Live visual verification remains outstanding.


### 0.1.64 — Reconciliation before production
Preserve production-only campfire, bounded pathfinding, maul facing, Forest King and sacred-tree performance changes in private staging. Preserve camp slime ambush, expanded inventory, recipe guide, expedition content and optimized trees/tools from private. Deliberately retain thin river visuals and revision-9 world generation instead of the prior full-depth production water. Private publish and complete CI required before promoting; no test IDs or perks promoted.

### Production 0.1.64 — Creator-approved full release
Approved on 2026-12-19. Promote validated private commit `141be614fff8da773cbbc68cb7054485f8492d31` (workflow 50482553627: successful CI and full private publication). The production tree is identical to that candidate except for this release note. Includes the complete expedition, inventory, construction, surface generation, river, combat and performance updates with previous production hotfixes preserved. Production publication confirmed: workflow 50482766980 succeeded (release commit d8550df51b098950f285065555b499ddddb0ff0f). Survival place 130653778869946 revision 113 and lobby place 106517157314333 revision 103 published. Production routing and entitlements unchanged; no save copying. Visual/device and multiplayer playtest still not independently performed.

### 0.1.76 — Private test: LAB combat and cave progression
- Integrate weapons, armor sets, summon effects, grapple and flail with the survival inventory and stations. Preserve production release and independent building kit recipes.
- Manekita uses cave generation revision 3; older explored mineral sites keep their previous rolls. Desert structures are a separate generation update.

### 0.1.77 — Desert structures on private test
- Sandstone ruins: independent 1-in-20 candidate sampling of eligible dry, safe desert chunks, with chest loot and a nearby cache when available.
- Lost Catacombs: same quota as snow ruins (1/2/4 for S/M/L), not sandstone frequency. Adapt the LAB trap corridor, mummy and relics to independently streamed world sites; defeated bosses and generated chest contents persist. Old explored/modified chunks are excluded. Returning players inside a catacomb are restored at its entrance.
- Test-only publication; no production release.


### 0.1.78 — Private test: living cosmetics and modular kit rebuild
- Creature and effect rewards equip and unequip in the lobby; server-authoritative, ownership-checked independent slots replicate to the test world. Wild creatures use the viewer's finish, summoned allies use the summoner's finish. Summoned and wild bees have separate slots.
- Creature appearance changes share palettes and lightweight articulated ornaments with the Ateliê. Effects follow actual foot contacts/running, server-confirmed hits, character deaths and spawn readiness; cosmetic only, with distance and mobile budgets.
- All 18 construction kits have independent architectural finishes and matching individual-piece previews, retaining the existing crafting IDs, foundations, hinges, collision and saves. Client detail streams near the player; the server keeps the base finish. No production release.



### 2026-12-21 — baked mesh banks (private Devlog, first migration)
Calibrated original source geometry: 3 boar palettes × 2 LODs; 2 penguin and 2 hare palettes × 2 LODs; 5 ForestV1 tree variants including snow. Boar 1,488/1,312 triangles, penguin 672/356, hare 2,160/2,078, trees 908–1,872 per variant. Hare nose offset 0.048 studs to eliminate parallel surface interference. Tree native Wood/LeafyGrass color splits, reduced cylinder radial segments and coplanar dissolution; zero overlapping near-parallel faces in audited rest poses. Four approved Roblox model assets, calibrated using four axes and exact mesh bounds. Creature root animation routines are unchanged; meshes pose directly with BulkMoveTo. Existing creature cosmetic, spectral and scaled ally geometry falls back to original for correctness; tree colliders, pivots, generation RNG, IDs, saves and harvest rules unchanged. Distant decorative lobby silhouettes retained. Original source preserved on failed calibration or asset availability. This is only the first batch: further creature, boss, equipment, building and structure mesh conversions are pending. Live visual, animation and mobile FPS validation still required.


Second mesh-bank batch: captured 613 procedural art constructor entries using an isolated Lune inventory workflow; the count includes previews/build aliases and variants, not distinct optimized runtime assets. Highest source part counts: Forest King 2,312, ancestral tree 2,302, sacred tree 1,602. Source-facet exterior conversion: Forest King 21 visible meshes / 1,936 triangles (original articulated regions and existing motion, cosmetic skins retain original), ancestral tree 6 visible meshes / 1,726 triangles (original heart, pivot hierarchy and trunk collision retained), sacred tree 7 meshes / 870 triangles for trunk/roots/branches only (existing crown groups, motes, rotating halo and growth preserved because full crown Boolean was rejected). Rest-pose overlap audit passed; live animation and mobile profiling remain required. Imported approved private-test bank 91794004322503. Remaining models are inventoried, not converted.


Third batch: carnivorous plant rigid head and jaws 3 palette meshes / 334 high, 180 low triangles; original articulated stems, leaf plates and separate teeth/sepals retained. Slime one mesh / 80 high, 24 low triangles, same live gel scaling and original variant tint. Summoned bee body 1 mesh / 330 triangles with original wings, stinger, socket and pollen preserved. Native server tree banks are not eagerly preloaded by every client and only tree assets load in the lobby. All six banks approved by Roblox; visual/mobile validation still required. The corrected source-capture workflow inventories 623 model entries including aliases, variants and preview art; these entries are NOT all converted or live. Source OBJ/FBX files, GLBs, manifests and original geometry inventory are archived on mesh-bank-dev.

### Private Dev — December 21: catacomb entrance and slime winding
The reserved catacomb entrance now uses the LAB's open masonry stairway, portal and torches; a covered switchback connects to the unchanged saved chamber and rewards. Voxel excavation is restricted to the reserved footprint and reapplied after each surface chunk regeneration. No generator or site-selection version changed. Both slime mesh LODs use outward winding and corrected normals (80/24 triangles, unchanged geometry); corrected minor bank model 81908745906442. Main untouched; live appearance and traversal require Roblox playtesting.


### 2026-12-21 — Devlog: vegetation performance phase 1 (review pending)
- Existing mesh-bank forest/snow models remain untouched. Jungle crown and ground-cover CSG templates are created during initialization, not while populating chunks; failed template creation retains the source parts. Berry slope templates are likewise clone-only during generation. This is not yet a zero-CSG-at-startup conversion.
- Surface and coastal voxel buffers yield between columns on a 5 ms work budget; same-coordinate requests wait on one build. Terrain write and population remain intact, and spawn/teleport surface prewarm yields between missing chunks. Chunk sizes, retain/generate radii, save schema, resource IDs and generator RNG are unchanged.
- Client-only adaptive distant shadow LOD for tree and cactus components. No visual geometry is culled and no collisions are changed. It changes distant lighting only; nearby shadows are restored with hysteresis. Device-specific frame measurements are logged every 8 seconds in Dev/Studio (`[WildsPerf]` in F9), including p95 frame time, slow-frame fraction, tracked shadow parts, instance/primitive counts where available, surface chunk wall/voxel-write/populate time and queue length. No client benchmark has been collected yet.
- Removed persistent neon fissures and point light from Forest King craters; terrain depressions, depleted trees, saved crater records and transient attack effects are unchanged.
- `assets/mesh-bank/vegetation/bank.glb`: 10 calibrated review assets, including three normalized jungle crowns (224 triangles each), fern (268), shrub (16), cactus high/low (368/200), three berry crowns (214 each). Generated by `deploy/export_mesh_bank.py -- ... vegetation`. Each closed candidate passed manifold/outward winding, triangle-budget and near-coplanar overlap checks; minor deterministic offsets on crown/fern/berry source solids avoid coplanar boolean failures. `comparison.glb` contains source on left, candidate on right, without text. These are candidates, not approved live art. Crown dimensions vary procedurally; unchanged source trunk/vines/roots remain in place. Grass blades and entire procedural tree bodies still require a safe conversion; no palm generator found in current Dev branch.
- Candidate integrations fail closed with `vegetation=0` until actual Roblox mesh calibration/material/visual review; colliders/query and berry behavior remain source-driven. Optional one-time private creator asset import on explicitly marked Dev push; comparison remains ready for LAB import, not a LAB publication. The LAB has its own branch, which was not changed. No production publish.
- For mobile comparison: use the same seed/location (forest, dense jungle, rapid travel and standing still), graphics quality and device; wait for streaming to settle, collect three 8-second console windows per case; compare FPS, p95, instance counts and stage timing; repeat with baseline Dev build. Do not interpret server chunk time as GPU time. Test harvest, collision and reload on old saves, and check model/material appearance in LAB before enabling bank IDs.

Validation: commit 703cd40b829a7d5478504acfa2c845c50cdb6b3a (workflow 50896221665) passed Luau compilation, regression tests and vegetation mesh audit. Private survival 90904272748479 version 52 and lobby 132722897772613 version 47 published. Roblox creator bank model 132232365038666 and text-free comparison model 137049787309823 both moderation Approved; this is moderation, not creative approval. Runtime vegetation asset ID remains zero pending calibration and LAB visual review. Main and weapons-lab unchanged. No real device FPS result yet.



### 2026-12-21 — Construction and jungle mesh staging (Devlog only)
- Source snapshot: devlog-private 477006e25eae5afabb689ffc3c58db9ee397f8de. Capture-only commit cf2303fb1eee5eb837b29ac75aaa0388f2708cba passed Actions run 50899109176; 452 models captured (241 registered build types, decorated variants, three king cosmetics), zero capture failures.
- Offline exact box exterior exporter emits calibrated GLB banks with outward normals and no internal box faces. Local run: 239 build types / 4042 visible source parts -> 355 candidate meshes, 97488 triangles. Anvil and campfire rejected (mixed wedge/rotated geometry). This is a REVIEW candidate, not a performance guarantee: raw box budget is 48504 triangles, so further triangle optimization and material/visual checks are required before activating these banks. Decorative details and creature skins captured but not yet baked/activated.
- Jungle: removed startup/runtime CSG, retained source fallback and density/seed. Existing candidate vegetation asset 132232365038666 enabled in Dev source for review. Trunk collider uses an invisible box with visible cylinder; protected historical footprints retain their prior cylinder. Existing baked regular tree primary trunk collider is a box. Straight wall collider is a single invisible box; openings, moving elements, ramps, stairs, seats etc retain existing shapes.
- [stage-construction] runs Luau regressions, offline exporter and both Rojo builds, attaches candidate GLBs and builds as private GitHub artifacts, and exits before Roblox publication. No mobile profiler/Studio visual approval yet. Do not promote to main or publish unvalidated construction candidates.

- Follow-up: three current Forest King skins baked from exact captured art. Spectral and Celestial passed strict near-coplanar overlap audit using seed 17 (72 and 81 material meshes, respectively). Cherry Blossom still fails around crown petals and is not enabled/imported. The two certified GLB candidates and compressed geometry audits are stored under assets/mesh-bank/king-cosmetics. [upload-king-review] only imports these models under the verified private Dev creator, exits without place publication, and retains existing gameplay art. Visual review still necessary.
- Construction stage commit e3e3cc7506d79cb4069d34e35e61beebf62997a3: Actions 50900724627 successful, both Rojo builds and Lua regressions; artifact 17479823329. No place publish; main unchanged.

- Special construction candidates: campfire (4 static render meshes; dynamic Embers kept), anvil (6 material meshes; 0.012-stud hidden foot seam closed offline). Both passed near-coplanar audit; stored under assets/mesh-bank/construction-special. All 241 registered build types now have candidate geometry, but they are not activated; mobile triangle/material and Studio testing still needed.
- King cosmetic upload run 50901446964: source tests passed but Roblox returned completed operation without a Model ID for Spectral, so Celestial upload was not attempted. No places were published. Recover the operation error before retry; no duplicate upload.

- Roblox operation recovery 50901753383 confirmed the original Spectral import failed with Unknown Error and produced no model ID. Compact alternative groups colors by native surface/rigid region (12 meshes each instead of 72/81), both pass overlap audit, 2456/2468 triangles. Embedded palette and per-material descriptor need Studio visual verification. [upload-king-compact] imports these different smaller review files only, not the original failed file, and never publishes places.

- Compact skin import 50902107155 succeeded: Spectral 134917012749401 and Celestial 108197679154623, both Roblox moderation Approved. Dev source selects these only for their exact skin IDs, with original painted sculpt fallback on missing/unavailable/uncalibrated assets. Material palettes preserved by surface descriptor. Cherry blossom still uses original. [stage-construction] validates Luau and both builds without publishing; visual and mobile profiling pending.

- **Private Dev publication, 2026-12-21:** tested commit `fb056f52ac28f6dd2b2586488ff125b996fa8c5c`; GitHub Actions run 50905448899 completed successfully. Roblox private universe 10787517308: Survival 90904272748479 v53, Lobby 132722897772613 v48. Integrated vegetation, straight-wall/tree collider changes and compact Spectral/Celestial king cosmetic banks; construction mesh candidates remain inactive. Live mobile FPS and visual validation are pending. Main and weapons-lab are excluded.

### Dev construction batch

The last confirmed baseline was Survival v53 and Lobby v48. Import commit
`7b5be1f` (Actions 50916997751) returned approved Model 73152173619342.
Run the Lune construction capture, then
`python deploy/export_construction_boxes.py mesh-capture/construction.json /tmp/banks`
with NumPy, Pillow and Shapely 2.1+ in a fresh directory. Check with
`python tests/check_construction_bank.py /tmp/banks` and
`lune run deploy/capture_construction_catalog.luau --test-colliders`.
The shipped bank is tied to its manifest and the imported asset. Reimport and
update both runtime files together after geometry changes.

86 of 241 types qualify for the optional render path. The other 155 keep
originals, including both audited special models. Across the original 239
types the hybrid estimate is 41,656 triangles and 2,918 visual parts versus
48,504 and 4,042. Counts assume one eligible placement per type, exclude
dynamic content and count the visible geometry separately from physics.
The server keeps 583 of 1,333 source parts for the 86 types including two
canvases. Clients add 207 visuals from 62 templates after preload.
Inverted placements, extra repaints and placements before calibration keep
their source models. Check streaming, hinges, steps, atlas appearance, saved
worlds and performance on hardware in Dev before considering promotion.

- Private Dev release 2026-12-21, tested commit `4c4b9659d1bac5650ec65345b142eb9916b9e821`, [Actions 50917577638](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/50917577638) succeeded. Universe 10787517308, Survival 90904272748479 v54 and Lobby 132722897772613 v49. Live visual, movement and mobile FPS checks remain pending.

### Private Dev, 2026-12-22

[Actions 50938384043](https://github.com/qualquercoisa4/Roblox-Game/actions/runs/50938384043) published `c42a1fe` to private Survival v58 and Lobby v51. Desert layout v4 restores missing sites from generated chests and preserves existing loot. It targets one courtyard per 30 desert chunks with safe placement and 384 studs between new caches and courtyards. Old caches stay put if no safe destination exists. Five small-world simulations produced 33–35 courtyards each. Verify reconnect timing, migrated worlds and torch contact in Roblox.
# 0.1.81 — Atelier armor cosmetics in Devlog

- Equip all six Atelier armor cosmetics on their matching armor sets in the private Devlog. The inventory no longer marks five supported sets as Lab-only. Existing ownership and save data stay intact.
- Run `lune run tests/atelier_equipment.luau` and compile the lobby and survival projects.
