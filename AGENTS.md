# Blank Wilds — development conventions

## Mandatory visual direction for all new models

- The creator approved the current faceted hare in `src/world/CreatureArt.client.luau` as the visual quality/style reference. All new creatures, vegetation, equipment and other custom models must fit that coherent stylized low-poly aesthetic.
- When the equivalent exists in Blank Pixel Game 7, inspect the actual original source/model before authoring the Roblox version. Use its proportions, palette, silhouette, meaningful details, and articulated pivots, rather than improvising unrelated shapes.
- For original organic creatures, use the flat-shaded `FacetedGeometry`/NatureArt-style pipeline, as used by the hare and corrected boar. Do not substitute a pile of smooth Roblox Ball parts for designed geometry. Use appropriate tapered/faceted shapes, recognizable silhouettes, deliberate colors and clean joins. Simple blocks or primitive shapes are acceptable only where they serve the intended object.
- Keep joint pivots suitable for believable, smooth animations, including relevant idle, locomotion, attacks, reactions and transitions. Preserve the collision and behavior independently of visual geometry.
- Existing official Roblox assets can be retained when they actually show the intended model and fit the art direction; verify actual mesh/textures, not just the asset title. Never import arbitrary executable asset scripts.
- Retain mobile performance: client-side decorative rigs, bounded detail with distance, no unnecessary collision/touch/query/shadows, and no unnecessary replicated decorative physics. Do not sacrifice silhouette to simplify distant models.
- Review each new model visually in Roblox Studio or the game when available. Compilation is not visual validation; disclose when a live visual or performance test could not be performed.

## Repository workflow

- Preserve existing saves, gameplay, and translations unless explicitly asked to change them.
- Use the connected GitHub repository, check current main before writing, record versions in README, and report verified deployment status rather than assuming publication.

## Release policy (mandatory)

- All gameplay changes go first to branch `devlog-private`, published only to the private Devlog experience (universe 10787517308, lobby 132722897772613). Never edit or publish main for unapproved changes.
- Test the private lobby and survival together; the publisher validates privacy and distinct universe ownership, injects test teleport routes into the build only, and enables free-mode testing without production purchases. DataStore and MemoryStore are universe-local; do not copy player saves.
- Promote the tested commit to main ONLY after the creator explicitly approves the release. The main workflow publishes only with a deliberate [release-approved] commit marker or explicit release_approved manual dispatch on main. Record the tested commit and release status. Do not promote test-only IDs, perks or old devlog assets.
- The historic trailer/thumbnail/prototype branch content is retained in Git history; the Devlog experience now hosts the complete game.

## Generator compatibility (mandatory)
- Use `GenerationHistory` per layer for new generator revisions; retain immutable implementations and existing version masks. Never edit a published generator in place if that would change protected terrain. Explicitly dispatch new revisions and add seamless transition logic, including surface climate/hydrology, entrances, resource site IDs and cartography. Existing surface natural/snow snapshots remain supported. Capture all member map/visit and modification evidence before migration; additive content may be inserted only when its footprint is safe. Test old and new saves, mixed seams, depletion and idempotence before publication.
