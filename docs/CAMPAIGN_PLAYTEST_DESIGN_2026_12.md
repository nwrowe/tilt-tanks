# Tilt Tanks campaign design — playtest pass (December 2026)

## Decision: stars and a bounded economy

Mission victories grant 1 to 3 stars:
- 1 star for defeating the enemy.
- +1 star for ending at or above 55% of the tank's **starting** HP.
- +1 star for clearing within 120 seconds (Training Grounds) or
  165 seconds (Ridge Ambush). Pausing stops the timer.

Credits are a **cumulative best-score entitlement**, not payment on every
replay. The first clear pays for its achieved tier. A later higher star
rating pays only the positive difference to its new tier. Lower or equal
stars do not award further credits.

| Mission | 1 star | 2 stars | 3 stars |
| --- | ---: | ---: | ---: |
| Training Grounds | 180 | 270 | 360 |
| Ridge Ambush | 240 | 360 | 480 |

Examples:
- 1-star Training Grounds yields 180. A 3-star replay yields 180 more.
- A second 3-star replay yields 0 additional credits.
- Failure and a draw yield 0 credits.
- Legacy v1 saves are migrated as one-star clears *without changing credits*
  so existing players do not receive duplicate first-clear rewards.

The health/time numbers are **playtest starting values**, not final balance.
Recheck completion distributions and the affordability of future upgrades
once there are three or more distinct missions.

## Campaign-specific UX

- Game over: show stars, incremental credits and the health/time conditions.
- End actions: `Retry Level` and `Campaign Map`; no generic Player 2 win
  messages for an AI opponent.
- Hamburger pause: freeze all local gameplay, including existing enemy
  projectiles, AI cooldowns and mission timer. Present a desaturated overlay.
- Garage: a readable workshop with an equipped tank, swipable previews of
  future chassis and explicitly disabled upgrade previews.
- Campaign map: a distinctive vector chapter map, progress indicators and
  mission stars.

## Next worlds: content structure, not content volume

Keep the current six-node **World 01: The Frontier** as an early prototype,
with only the first two nodes playable. A fully developed world should
probably have **8–12 deliberately different missions**. A proposed cadence:

1. 2 introductory missions teaching new mechanics;
2. 4–6 escalating encounters featuring terrain, wind, water, snow,
   elevation, special objectives or tactical enemies;
3. 1–2 optional challenge missions for score-focused replays;
4. 1 recognizable finale / boss encounter.

Later world concepts could include **Frozen Front**, **Industrial Siege**
and **The Badlands**, each with a distinct palette, physics/terrain mix,
enemy roster and progression reward. Do **not** implement these worlds
before at least three real Frontier missions have unique objectives and
the credit economy has been playtested.

When scaling beyond the prototype, build data-defined WorldDefinition,
MissionDefinition and clear objectives rather than hardcoding per-world
conditionals into the main game runtime.

## Known limitations

- Chassis preview is not chassis ownership or purchase functionality;
  only Reinforced Armor Mk I currently has applied gameplay behavior.
- The new grayscale effect and swipe gestures require manual Android/device
  validation; headless Godot CI validates behavior and script parsing but
  does not validate pixels or touch ergonomics.
- There is no repeatable credit faucet yet. If later tiers require long-term
  currency generation, add a limited resource mode or daily challenge
  instead of unrestricted farming of the same introductory mission.
