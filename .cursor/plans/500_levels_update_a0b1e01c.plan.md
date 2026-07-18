---
name: 500 Levels Update
overview: Update the Fluffy Drop replica plan to ship exactly 500 levels with a verified easy-to-hard difficulty curve, plus a Play Store parity checklist so gameplay and progression match https://play.google.com/store/apps/details?id=com.fluffydrop.op.gp&hl=en.
todos:
  - id: update-docs-500
    content: Update docs/FLUFFY_DROP_PLAN.md to 500 levels; add docs/LEVELS_500.md and docs/PLAY_STORE_PARITY.md
    status: pending
  - id: domain-engine-pure
    content: Implement pure-Dart gameplay domain (move/absorb/clear/win) shared by app and verifier
    status: pending
  - id: handcraft-1-20
    content: Handcraft tutorial/easy levels 1-20 matching store screenshot mechanics
    status: pending
  - id: gen-verify-21-500
    content: Build tool/level_gen generator + solvability solver; emit and verify levels 21-500
    status: pending
  - id: runtime-500-select
    content: LevelRepository + LevelSelect for 1..500 sequential unlock; booster unlocks at 30/60
    status: pending
  - id: parity-qa
    content: Complete Play Store parity checklist against store screenshots and progression feel
    status: pending
isProject: false
---

# Fluffy Drop — 500 Levels + Play Store Parity Plan

## Goal change

Replace the prior **50-level** scope in [`docs/FLUFFY_DROP_PLAN.md`](/Users/naseerahmed/Projects/fluffy_drop/docs/FLUFFY_DROP_PLAN.md) with **exactly 500 levels**, difficulty ramping from easy to hard, each level **machine-verified solvable**, while keeping the same Flutter constraints (no `setState`, BLoC, clean architecture, centralized theme, responsive widgets, `flutter_gen`).

**Play Store source:** [Fluffy Drop](https://play.google.com/store/apps/details?id=com.fluffydrop.op.gp&hl=en)

---

## Play Store parity verification (exact replica checklist)

Replica means matching the **mechanics + UI language + progression feel** of the store game (screenshots ss1–ss7), not copying proprietary APK assets.

| Area | Must match store game | How we verify |
|------|----------------------|---------------|
| Core loop | Drag **colored wells** (polyomino areas), collect same-color fluffies, clear when capacity met, clear all fluffies to win | Unit tests + manual play of tutorial levels vs screenshots |
| No timer | Stress-free; no fail-by-time | UI has no timer; rules engine has none |
| Board look | Light-blue rounded frame, recessed colored wells, capacity badge, edge queues with count flags | Golden/screenshot compare vs store frames |
| Specials | Mystery `?` wells, arrow-slide tiles (ss4) | Levels introduce them in mid tiers |
| Boosters | Magnet + Claw unlock by progress (store/GameWith) | Unlock gates at defined level thresholds |
| Meta | Coins, shop, events, spin, ads after board | Mock interstitial after win; Events/Shop screens |
| Progression | Hundreds of levels, gets harder | 500 levels with scored difficulty tiers below |
| Offline | Full play offline | Local JSON + Hive only |

Parity gate before ship: side-by-side QA of Splash/Home/Gameplay/Win against the 7 store screenshots; checklist signed off in `docs/PLAY_STORE_PARITY.md`.

---

## 500-level difficulty curve (locked)

Levels are stored as `assets/levels/level_001.json` … `level_500.json`. Difficulty score increases every band:

```mermaid
flowchart LR
  T1[L1-20 Tutorial] --> T2[L21-80 Easy]
  T2 --> T3[L81-180 Normal]
  T3 --> T4[L181-300 Hard]
  T4 --> T5[L301-400 VeryHard]
  T5 --> T6[L401-500 Expert]
```

| Band | Levels | Colors | Board | Wells / shapes | Queues | Specials | Est. moves |
|------|--------|--------|-------|----------------|--------|----------|------------|
| Tutorial | 1–20 | 1–2 | 4×4–5×5 rectangular | 1–3 simple (1×1, 2×1) | 0–1 | none | 1–5 |
| Easy | 21–80 | 2–3 | 5×5–6×6 | more wells, short L | 1–2 | none | 4–10 |
| Normal | 81–180 | 3–4 | 6×6–7×7 irregular | L / T | 2–3 | arrow rare | 8–18 |
| Hard | 181–300 | 4–5 | 7×7–8×8 irregular | L / cross / long | 3–4 | arrow + `?` | 12–25 |
| VeryHard | 301–400 | 5–6 | 8×8 crowded | interlocking polyominoes | 4 edges | frequent specials | 18–35 |
| Expert | 401–500 | 6–8 | max density, blocked cells | tight packing | full queues | stacked constraints | 25–45 |

Booster unlock (matches store “unlock by progress”):

- Magnet: after level **30**
- Claw: after level **60**

---

## How 500 levels are produced (concrete pipeline)

Hand-authoring 500 unique boards by hand is not viable. Locked approach:

1. **Handcraft levels 1–20** to mirror store tutorial feel (ss2 “SWIPE & MATCH”, simple pink/blue wells).
2. **Deterministic generator** `tool/level_gen/` (Dart CLI) builds levels 21–500 from seed `fluffy_drop_$id` and band params above.
3. **Solvability verifier** runs an offline search (BFS with well-move encoding + absorb/clear rules from domain) on every generated level.
4. Reject and regenerate until **solvable within move budget** for that band.
5. Export JSON into `assets/levels/`.
6. CI script `dart run tool/level_gen/verify_all.dart` must pass **500/500** before release.

```mermaid
flowchart TD
  Params[BandParams for levelId] --> Gen[LevelGenerator]
  Gen --> Solver[SolvabilitySolver]
  Solver -->|fail| Gen
  Solver -->|pass| Json[assets/levels/level_XXX.json]
  Json --> App[LevelRepository loads at runtime]
```

Generator constraints (always):

- Exact color accounting: sum of fluffy counts per color equals sum of well capacities for that color
- No overlapping wells/fluffies/blocked cells at start
- At least one legal first move for tutorial/easy bands
- Difficulty score = f(colors, cells, wellComplexity, queueDepth, specialCount, packingDensity) must fall inside band min/max

---

## Level JSON schema (unchanged shape, scaled volume)

```json
{
  "id": 142,
  "difficulty": "normal",
  "rows": 7,
  "cols": 7,
  "blocked": [[0,0],[0,6]],
  "wells": [{ "id": "w1", "color": "pink", "origin": [2,2], "shape": [[0,0],[0,1],[1,0]], "capacity": 3 }],
  "fluffies": [{ "id": "f1", "color": "pink", "cell": [4,3] }],
  "queues": [{ "id": "qL", "edge": "left", "index": 2, "colorHint": "blue", "fluffyIds": ["f9","f10"], "badge": 2 }],
  "specials": [{ "type": "arrowSlide", "cells": [[3,1],[3,2]], "axis": "horizontal" }]
}
```

`LevelRepository` indexes 1..500; `LevelSelectCubit` shows scrollable grid with lock until previous cleared.

---

## Engine + architecture impact

No change to clean architecture / BLoC rules from the existing plan. Additions:

| Piece | Location | Role |
|-------|----------|------|
| Domain rules | `features/gameplay/domain/` | move, absorb, clear, win (single source of truth for app + solver) |
| Level gen CLI | `tool/level_gen/` | generate + verify 500 JSON files |
| Verifier | same package, imports domain | proves solvability |
| Progress | `ProgressCubit` | currentLevel up to 500, unlock next |
| Docs | update [`docs/FLUFFY_DROP_PLAN.md`](/Users/naseerahmed/Projects/fluffy_drop/docs/FLUFFY_DROP_PLAN.md) + add `docs/LEVELS_500.md` + `docs/PLAY_STORE_PARITY.md` |

Gameplay domain must be **pure Dart** (no Flutter) so the CLI verifier reuses identical logic — critical for “verified” 500 levels.

---

## Implementation order (updated)

1. Foundation (theme, BLoC, router, no setState) — as before  
2. Pure domain engine + unit tests  
3. Handcraft levels 1–20 + Gameplay UI parity vs screenshots  
4. Build generator + solver; generate and commit levels 21–500  
5. Run verify_all → must print `500/500 OK`  
6. Meta (shop/events/boosters unlocks) + parity QA doc  

---

## Acceptance criteria (replaces 50-level criteria)

- Exactly **500** level files present and loadable
- `verify_all` reports **500 solvable**, each within its band move budget
- Difficulty score is non-decreasing across band boundaries (spot-check: L20 < L80 < L180 < L300 < L400 < L500)
- Levels 1–5 teach swipe/match like store tutorial screenshot
- Mid/late levels include irregular boards, queues on multiple edges, Magnet/Claw usage as intended
- Play Store parity checklist in `docs/PLAY_STORE_PARITY.md` fully checked
- Still: no `setState`, BLoC, centralized theme, responsive widgets, `flutter_gen` only
