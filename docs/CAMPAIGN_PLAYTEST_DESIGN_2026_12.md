# Tilt Tanks campaign design — playtest pass (December 2026)

## Decision: stars and a bounded economy

Mission victories grant a rating based **only on remaining health**:
- **3 stars** for a perfect 100% HP victory.
- **2 stars** for a victory with 50% to less than 100% HP.
- **1 star** for a victory with more than 0% but less than 50% HP.
- Losses and draws grant no stars or credits. There are no timed-star bonuses
  or in-game star/timer widgets. Stars are shown on the campaign map only.
- The denominator is the tank's starting health for that battle, including
  any purchased armor (+18 HP with Reinforced Armor Mk I). Use an integer
  comparison so the threshold is exact.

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

These health tiers are the new design; monitor the frequency of perfect
victories as upgrades and more mission types are introduced.
Recheck completion distributions and the affordability of future upgrades
once there are three or more distinct missions.

## Campaign-specific UX

- Game over: show incremental credits and remaining HP, but not earned stars.
  Star ratings are visible on the campaign map.
- End actions: `Retry Level` and `Campaign Map`; no generic Player 2 win
  messages for an AI opponent.
- Hamburger pause: freeze all local gameplay, including existing enemy
  projectiles and AI cooldowns. Present a desaturated overlay.
- Garage: place the equipped tank directly in the hangar foreground, with
  side stats and upgrade rack. Arrow buttons and swipe animate an eased
  horizontal tank transition. Unowned tanks remain hidden behind "?".
- Campaign map: the experimental overhead terrain rendering was rejected
  in hands-on playtest. Return to the earlier flatter Frontier presentation
  as a temporary, less distracting baseline. Preserve progress/mission
  selection and star ratings; do not commit to the next art direction
  without comparing specific concept treatments side by side.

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
- Grayscale pause, swipe transitions and overlay readability require manual
  Android/device validation; headless Godot CI validates behavior and script
  parsing but does not validate pixels or touch ergonomics.
- There is no repeatable credit faucet yet. If later tiers require long-term
  currency generation, add a limited resource mode or daily challenge
  instead of unrestricted farming of the same introductory mission.

## Art direction checkpoint — map alternatives to compare before coding

Rather than iterating random polygons into a weak composition, keep the
stage-selection controls as a separate layer and develop comparable visual
mockups for one identical six-stop Frontier route:

1. **Retro side-scrolling landscape.** Layered parallax cliffs and hills,
   sparse hand-placed landmarks; matching artillery combat's side-on silhouette.
   Strongest continuity with classic Tanks gameplay and the previous map.
2. **Military operations table.** A hand-painted paper relief map, ink
   coastlines, contour lines, roads, outposts, folded paper edges, and brass
   mission pins. Strongest contrast to the battle view, easy to scale to
   distinct future worlds.
3. **Miniature campaign diorama.** A carefully art-directed 2.5D tabletop with
   sculpted ridges and model vehicles. Highest potential production cost and
   hardest to keep uncluttered on a mobile display.

**Recommended first comparison:** retro landscape versus operations table.
Use the same viewport, mission positions, stars, selection state and color
palette; ask the player to choose based on two actual rendered mockups,
not descriptions. Do not increase camera angle again before this checkpoint.
