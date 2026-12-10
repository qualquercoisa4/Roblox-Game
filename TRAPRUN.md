# Trap Run 0.2.1 — Hazard readability
- Active dangerous contact parts are bright red; collision checks use the visible parts (sphere/cylinder approximations and body samples) rather than generic trap boxes. Red contact displays the cause and a brief flash before checkpoint return, no Humanoid death.
- Fan, cannon, boxing glove, boulder, pendulum, rotating bar, falling crate and water wave use physical knockback, with temporary server network ownership and bounded per-trap repeat rate. Falls and actual exits reset, not contact itself.
- Wind streaks indicate direction, moving blue glove and padded ends distinguish impacts. Floor drops animate and show red pit edges. Electric floor has a visible red field. Warning time 0.65 seconds.
- Solo controller bot now animates a simplified knockback arc. Real multiplayer uses character physics.
- Same map, randomized pool, UI layout and checkpoints. Test mobile and desktop, each trap, landing after push, fall attribution, network ownership and respawn. Automated syntax/build checks are not live gameplay verification.
