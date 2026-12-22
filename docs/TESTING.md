# Headless gameplay integration tests

Tests run under Godot **4.6.3** in GitHub Actions for pull requests and pushes
to `main`. `tests/smoke.gd` checks standalone policy/data contracts;
the other suites exercise the actual six-layer active scene and real ENet transport.

Locally, with Godot in your PATH:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/smoke.gd
godot --headless --path . --script res://tests/runtime_integration.gd
godot --headless --path . --script res://tests/campaign_progression.gd
godot --headless --path . --script res://tests/network_contracts.gd
godot --headless --path . --quit-after 3
```

## What these tests actually cover

- `runtime_integration.gd`: loads and enters the real six-layer game scene,
  navigates single player > campaign > garage > campaign, checks level nodes,
  sends a screen-drag event to the campaign map, launches Level 1, then enters
  hotseat, alternates turns, verifies each player's selected weapon, passes the
  Start Turn gate, fires a Heavy projectile, steps it to impact, confirms the explosion and
  advances to the next hotseat turn after the simulated explosion hold.
- `network_contracts.gd`: checks pack/unpack of vectors, snapshot field
  contracts and monotonic snapshot/fire-event ordering with the active online
  facade methods, without opening sockets.
- `smoke.gd`: class/registry/controller contracts independent of the active
  scene.

These tests use live scene construction and real methods, but disable automatic
per-frame processing after scene initialization to avoid nondeterministic timers
and input during assertions.

## Explicit gaps

- Many weapon, terrain, damage, AI, campaign-progress and winner-state paths
  have active-scene assertions. Actual touchscreen hardware, visual appearance,
  and long-duration game balance are **not** verified by headless CI.
- Snapshot contract tests are separate from the real two-process ENet transport
  regression already included in CI. Rendered screenshot tests remain future work.
- Android sensor and packaging checks still need emulator/device coverage.
- Test failures should block a refactor PR until fixed; avoid weakening an
  assertion merely to obtain a green build.
