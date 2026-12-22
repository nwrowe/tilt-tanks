# Campaign vertical slice — December 22, 2026

## Goal

The first playable, persistent loop is:

1. Open Campaign and play **Training Grounds**.
2. Win against realtime AI to earn **180 credits** once.
3. Unlock **Ridge Ambush**.
4. Open the Tank Garage and purchase **Reinforced Armor Mk I** for **140 credits**.
5. Start Ridge Ambush with **+18 starting HP** and **4% damage resistance**.
6. Win Ridge Ambush to collect a one-time **240-credit** reward.

Only the first two map nodes are playable in this milestone. Missions three through six remain planned placeholders.

## Implementation

- `CampaignProgressionSession` owns the local save profile, earned credits,
  completed levels, two-stage unlock policy, and currently supported purchases.
  Save file: `user://tilt_tanks_campaign_v1.json`. It uses a versioned JSON
  document. Active matches use copied `TankBuildState` instances.
- `CampaignMapView` displays unlocked nodes from this profile.
- `LevelRegistry` provides distinct Training Grounds and Ridge Ambush terrain,
  wind, pond, and weapon configurations. `_start_campaign_level` maps node
  index to the actual level definition instead of discarding the index.
- `TankGarageView` delegates purchases to the profile; it never mutates
  credits. Armor is the only enabled purchase for this slice. Other upgrades
  are visible previews until their gameplay modifiers are implemented.
- `MainGameProgressionFacade` gives campaign-only armor effects in the
  existing damage and match initialization hooks. Other modes retain the
  existing 100-HP and damage behavior; online authority is unchanged.
- Win rewards cannot be farmed by replaying cleared levels or by repeated
  end-popup invocations. No credits are granted for a loss or draw.

## Tests

```bash
godot --headless --path . --import
bash tests/check_godot_run.sh godot --headless --path . --script res://tests/campaign_progression.gd
```

The new test uses a dedicated temporary profile path, exercises JSON
round-tripping and launch through the active scene, applies actual registered
damage, checks upgraded starting HP and mode isolation, simulates a winning
match, and removes the temporary file.

## Deliberate follow-on work

- Android on-device testing: screen layout, accelerometer aiming, orientation,
  pause/rematch flows, and real input.
- Make the stabilized barrel and engine upgrades effective in actual combat,
  then expose them for purchase.
- Improve mission objectives and enemy behavior beyond terrain differences.
- Add UI feedback for save failures, audio/haptics, control calibration,
  Android export/release packaging.
- Higher campaign missions, class upgrades, crew training and online garage
  remain out of scope until the first loop is fun.

## Architecture guidance

Keep the six-layer active scene hierarchy. New campaign content should flow
through explicit level definitions and the session-owned save profile rather
than adding another runtime facade or mixing progress into network snapshots.
