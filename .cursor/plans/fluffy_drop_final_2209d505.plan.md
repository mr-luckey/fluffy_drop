---
name: Fluffy Drop Final
overview: "Final build-ready plan for a pixel-perfect Flutter replica of Fluffy Drop in /Users/naseerahmed/Projects/fluffy_drop: clean architecture, BLoC only (no setState), centralized theme, responsive UI, flutter_gen assets, 500 verified levels from easy to expert, and Play Store parity QA."
todos:
  - id: p0-foundation
    content: "Phase 0: Foundation — deps, DI, router, AppTheme, ScreenUtil, flutter_gen, setState lint ban"
    status: pending
  - id: p1-shell
    content: "Phase 1: Shell UI — Splash, Home, LevelSelect, Settings with Blocs + responsive widgets"
    status: pending
  - id: p2-domain
    content: "Phase 2: Pure Dart domain engine (move/absorb/clear/win) + unit tests"
    status: pending
  - id: p3-gameplay
    content: "Phase 3: GameplayBloc + board UI + Pause/Win + handcrafted levels 1-20"
    status: pending
  - id: p4-levels-500
    content: "Phase 4: level_gen + solver; generate and verify levels 21-500 (500/500 OK)"
    status: pending
  - id: p5-progress-boosters
    content: "Phase 5: Hive progress, sequential unlock 1-500, Magnet@30 Claw@60"
    status: pending
  - id: p6-meta
    content: "Phase 6: Shop, Events, Spin, mock interstitial, audio"
    status: pending
  - id: p7-qa-docs
    content: "Phase 7: Play Store parity QA + goldens; write docs/LEVELS_500.md, docs/WIREFRAMES.md, PLAY_STORE_PARITY.md; sync docs/FLUFFY_DROP_PLAN.md"
    status: pending
isProject: false
---

# Fluffy Drop — Final Build-Ready Plan

Single merged plan combining the full app replica architecture with the 500-level verified progression system.

**Project:** [`/Users/naseerahmed/Projects/fluffy_drop`](/Users/naseerahmed/Projects/fluffy_drop)  
**Source:** [Play Store — Fluffy Drop](https://play.google.com/store/apps/details?id=com.fluffydrop.op.gp&hl=en)  
**Docs mirror (after build starts):** [`docs/FLUFFY_DROP_PLAN.md`](/Users/naseerahmed/Projects/fluffy_drop/docs/FLUFFY_DROP_PLAN.md)

---

## 1. Product goal

Ship a portrait Flutter game that matches Fluffy Drop’s **mechanics, UI language, and progression feel** (store screenshots ss1–ss7), with:

- Exactly **500** levels, easy → expert
- Every level **machine-verified solvable**
- Strict stack: **no `setState`**, **BLoC**, **clean architecture**, **centralized theme**, **responsive widgets**, **`flutter_gen` assets**
- Original style-matched assets (no APK asset ripping)

---

## 2. Game mechanics (must match store)

1. Drag **colored wells** (Tetris-like polyominoes), not free balls.
2. Wells slide/collide; fluffies enter matching-color wells.
3. Capacity badge on well; full well clears.
4. Edge **queues** feed fluffies onto the board (count flags).
5. Clear all fluffies → win. **No timer**, no fail-by-time.
6. Specials: arrow-slide tiles, mystery `?` wells (mid+ tiers).
7. Boosters: **Magnet** (unlock after L30), **Claw** (after L60).
8. Meta: coins, shop, events, spin wheel, mock interstitial after win.
9. Offline: local JSON levels + Hive progress.

```mermaid
flowchart TD
  Splash[Splash] --> Home[Home]
  Home --> Levels[LevelSelect_1to500]
  Home --> Settings[Settings]
  Home --> Shop[Shop]
  Home --> Events[EventsHub]
  Levels --> Play[Gameplay]
  Play --> Pause[PauseOverlay]
  Play --> Win[LevelComplete]
  Win --> Ad[MockInterstitial]
  Ad --> Levels
  Win --> Next[NextLevel]
  Events --> Spin[SpinWheel]
  Pause --> Home
  Pause --> Play
```

---

## 3. Strict engineering rules

| Rule | Implementation |
|------|----------------|
| No `setState` | `BlocBuilder` / `BlocSelector` / `BlocListener` only; lint ban |
| BLoC | `flutter_bloc` + `equatable`/`freezed` |
| Theme | `AppTheme` + `AppColors` / `AppTypography` / `AppRadii` / `AppShadows` / `AppSpacing` |
| Responsive | `flutter_screenutil` design **1080×1920** + `LayoutBuilder` for board cell size |
| Architecture | Feature-first `data` / `domain` / `presentation` + `core` |
| Assets | `flutter_gen` only — no raw asset path strings |
| Domain purity | Gameplay rules in **pure Dart** (no Flutter) so CLI solver shares identical logic |

---

## 4. Architecture and folders

```mermaid
flowchart TB
  UI[Pages Widgets] --> Blocs[Cubits Blocs]
  Blocs --> UC[UseCases]
  UC --> RepoIf[Repository Interfaces]
  RepoIf --> Local[Local DS Hive JSON]
  Solver[tool/level_gen] --> Domain[Pure Domain Engine]
  Blocs --> Domain
```

```
lib/
  main.dart / app.dart / injection.dart
  core/          theme, responsive, router, widgets, extensions
  features/
    splash/ home/ level_select/ gameplay/ boosters/
    settings/ shop/ events/ progress/ audio/
  gen/           flutter_gen output
tool/level_gen/  generate + verify 500 levels
assets/images|levels|audio|fonts/
docs/            plan, LEVELS_500, PLAY_STORE_PARITY
```

**Packages:** `flutter_bloc`, `freezed`/`json_serializable`, `get_it`+`injectable`, `go_router`, `flutter_screenutil`, `hive_ce`, `flutter_gen_runner`, `build_runner`, `audioplayers`, `bloc_test`.

**Routes:** `/splash` `/home` `/levels` `/play/:levelId` `/shop` `/events` `/events/spin` `/settings`

**BLoCs:** `SplashCubit`, `HomeCubit`, `LevelSelectCubit`, `GameplayBloc`, `BoosterCubit`, `ProgressCubit`, `SettingsCubit`, `ShopCubit`, `EventsCubit`, `SpinCubit`, `AudioCubit`

---

## 5. Detailed build wireframes (AI build spec)

**Design canvas:** 1080 × 1920 (portrait). All sizes below are design-px; convert with `.w` / `.h` / `.sp` via ScreenUtil.  
**Safe area:** top inset ~88, bottom inset ~68 (respect `MediaQuery.padding`).  
**Rule for builder:** implement exactly these regions + file paths; do not invent alternate layouts.

### 5.0 Shared chrome components (`lib/core/widgets/`)

| Widget file | Role |
|-------------|------|
| `app_scaffold_bg.dart` | Full-bleed BG image + optional dim |
| `coin_chip.dart` | Pill: coin icon 48×48 + count text; height 72; padding H24 |
| `primary_cta_button.dart` | Height 120; radius 60; fill `bannerBlue`; yellow 6px stroke; white Fredoka Bold 56.sp |
| `secondary_cta_button.dart` | Height 96; radius 48; fill white/20; blue stroke |
| `icon_round_button.dart` | 88×88 circle; icon 48; used for settings/close/pause |
| `fluffy_mascot.dart` | Character sprite by color/pose |
| `panel_card.dart` | Rounded 32 panel with soft shadow |

---

### 5.1 SplashScreen

**File:** `lib/features/splash/presentation/pages/splash_page.dart`  
**Bloc:** `SplashCubit` → on `SplashReady` go `/home`  
**Route:** `/splash` (initial)

```
Y=0 ───────────────────────────────────────── 1080
│  [BG] Assets.images.backgrounds.bgLab full bleed
│
│  Y=280–520: LOGO STACK (center X=540)
│     - stars L/R
│     - yellow fluffy peek (120×120) above letters
│     - "FLUFFY" letter blocks row (~720×140)
│     - "DROP" blue pill (~420×110) under
│
│  Y=1700–1780: LoadingIndicator
│     - bar width 480, height 16, radius 8
│     - track grey, fill bannerYellowStroke
└───────────────────────────────────────────── Y=1920
```

**Widget tree:** `AppScaffoldBg` → `Stack` → `LogoComposite` + `SplashLoadingBar`  
**Timing:** min 1500ms OR until Hive+assets ready.

---

### 5.2 HomeScreen

**File:** `lib/features/home/presentation/pages/home_page.dart`  
**Bloc:** `HomeCubit` (coins, lastLevelId)  
**Route:** `/home`

```
Y=0 ─────────────────────────────────────────
│  BG: bgLab (same family as splash)
│
│  TOP BAR  Y=88–200
│  ┌──────────────────────────────────────┐
│  │ [⚙ 88]                         [🪙 N] │  settings left, CoinChip right
│  └──────────────────────────────────────┘  margin H=40
│
│  HERO  Y=260–900
│  - LogoComposite scale 0.85 centered
│  - Mascot yellow wave overlapping logo bottom
│
│  CTA STACK  Y=1000–1500  width=820 centered
│  [ PLAY ▶ ]     height 140  → /play/:lastUnlocked OR /levels
│  gap 28
│  [ LEVELS ]     height 110  → /levels
│  gap 40
│  ROW: [Shop 380×100]  gap24  [Events 380×100]
│
│  (no bottom nav)
└─────────────────────────────────────────────
```

**Actions:** Settings → `/settings`; Shop → `/shop`; Events → `/events`; Play → continue; Levels → select.

---

### 5.3 LevelSelectScreen

**File:** `lib/features/level_select/presentation/pages/level_select_page.dart`  
**Bloc:** `LevelSelectCubit`  
**Route:** `/levels`

```
│  TOP BAR Y=88–200
│  [← back]  "Levels" title 56.sp   [🪙 N]
│
│  GRID Y=240–bottom
│  - padding H=48 V=16
│  - crossAxisCount: 5 (phone), 8 (shortestSide>=600)
│  - main/cross spacing: 24
│  - childAspectRatio: 1
│
│  LevelNode (per cell)  ~168×168
│  ┌──────────┐
│  │  locked? │  grey + lock icon
│  │  else    │  blue circle, number 40.sp white
│  │  cleared │  check / star badge top-right
│  └──────────┘
│  onTap unlocked → context.go('/play/$id')
```

**States:** locked (id > currentUnlock), current (glow stroke yellow), cleared (checkmark).

---

### 5.4 GameplayScreen (pixel-critical)

**Files:**
- `.../pages/gameplay_page.dart`
- `.../widgets/game_hud.dart`
- `.../widgets/game_board_view.dart`
- `.../widgets/well_widget.dart`
- `.../widgets/fluffy_token.dart`
- `.../widgets/board_queue_rail.dart`
- `.../widgets/booster_tray.dart`
- `.../widgets/tutorial_hand_overlay.dart`

**Bloc:** `GameplayBloc`  
**Route:** `/play/:levelId`

```
│  HUD Y=88–200
│  [✕ close→Pause]   "Lv. {id}" 56.sp centered   [BoosterTray]
│  BoosterTray right: hint(optional) | magnet | claw   each 88×88
│  locked boosters: grey + lock; unlocked show count badge
│
│  BOARD REGION Y=240–1500  (centered, max width = min(1000, parentW-48))
│  ┌─────────────────────────────────────────┐
│  │  QueueTop rail (outside frame, centered) │
│  │  ┌───── board frame (radius 40) ─────┐  │
│  │  │ light-blue border 16px thick       │  │
│  │Q │  grid fill boardFill               │ Q│
│  │L │  cellSize = floor(inner/max(rows,cols))│R│
│  │  │  Wells: recessed colored polyomino │  │
│  │  │    capacity badge BR of well 28.sp │  │
│  │  │  Fluffies: sprite ~0.9*cell        │  │
│  │  │  Specials: ? well / arrow tile     │  │
│  │  └────────────────────────────────────┘  │
│  │  QueueBottom rail                        │
│  └─────────────────────────────────────────┘
│
│  L1–5 only: TutorialHandOverlay pointing at active well
│  NO store promo banner ("SWIPE & MATCH") in gameplay — tips via overlay only
```

**Drag interaction (exact):**
1. `onPanStart` on well hit-test → `DragWellStart(wellId)`
2. `onPanUpdate` → snap preview to nearest legal cell delta → `DragWellUpdate`
3. `onPanEnd` → `DragWellEnd` → absorb/clear animations → maybe `GameplayWon`

**Queue rail widget:** dock size = 1 cell strip; flag tab with color + badge number (store ss3).

**Well visual:** inset shadow (depth); fill = fluffy color at 70% opacity; when highlighted during drag, glow 8px.

---

### 5.5 PauseOverlay

**File:** `.../widgets/pause_overlay.dart`  
**Shown when:** `GameplayPaused`

```
│  Full-screen ModalBarrier opacity 0.55
│  Center panel 820×720 radius 40 white/lab panel
│  Title "PAUSED" 64.sp
│  gap 48
│  [Resume] primary  → Resume event
│  [Restart] secondary → Restart event
│  [Home] secondary → go /home
```

---

### 5.6 LevelCompleteOverlay

**File:** `.../widgets/level_complete_overlay.dart`  
**Shown when:** `GameplayWon`

```
│  Dim 0.5 + confetti particles (top)
│  Center panel 900×980
│  Yellow fluffy celebrate sprite 240×240
│  "LEVEL CLEAR!" 72.sp white w/ blue shadow
│  "+{coins} 🪙" 48.sp gold
│  [NEXT] primary → if last: /levels else /play/{id+1} then MockInterstitial
│  [LEVELS] secondary → /levels
```

---

### 5.7 MockInterstitial

**File:** `lib/features/gameplay/presentation/widgets/mock_interstitial.dart`  
Full-screen grey placeholder "Ad" + Close after 2s → continue navigation.

---

### 5.8 SettingsScreen

**File:** `lib/features/settings/presentation/pages/settings_page.dart`  
**Route:** `/settings`

```
│  TOP: [←] Settings
│  LIST padding H48
│  Row Music     [Switch]  ← SettingsCubit
│  Row SFX       [Switch]
│  Row Haptics   [Switch]
│  Divider
│  Tile Credits
│  Tile Reset Progress (confirm dialog)
```

Switches: no `setState` — `BlocBuilder<SettingsCubit>`.

---

### 5.9 ShopScreen

**File:** `lib/features/shop/presentation/pages/shop_page.dart`  
**Route:** `/shop`

```
│  TOP: [←] Shop  [🪙 N]
│  Vertical list cards (panel_card) height 160
│  1) Remove Ads (stub) — "Coming soon" snackbar
│  2) Coins 500 / 2000 / 10000 — local grant via ShopCubit mock
│  3) Booster pack Magnet×3 / Claw×3
│  Card layout: icon 96 left | title+subtitle | price pill right
```

---

### 5.10 EventsHubScreen (ss6)

**File:** `lib/features/events/presentation/pages/events_hub_page.dart`  
**Route:** `/events`

```
│  TOP: [←] Events
│  BG room blur
│  Stack of 4 rotated "polaroid" cards (white border 12, radius 16)
│  positions (approx center):
│    card0: offset(-120,-200) rot -8°  coin event
│    card1: offset(100,-80)   rot 6°   art event
│    card2: offset(-80,120)   rot -4°  adventure
│    card3: offset(140,200)   rot 10°  → tap opens /events/spin
│  Bottom banner curve CustomPaint height 280
│  Text "EXCITING EVENTS" 64.sp white on bannerBlue
```

---

### 5.11 SpinWheelScreen

**File:** `lib/features/events/presentation/pages/spin_wheel_page.dart`  
**Route:** `/events/spin`

```
│  TOP: [←] Lucky Spin
│  Wheel diameter 720 centered Y~700
│  Segments: magnet, claw, coins, x2, hat, 15min(stub)
│  Pointer triangle top-center
│  [SPIN] primary below — costs 1 ticket or 50 coins
│  Result dialog → grant reward via SpinCubit
```

---

### 5.12 Board cell composition (for GameBoardView)

```
Each cell (cellSize × cellSize):
┌─────────────────┐
│ optional gridline│
│                 │
│  [Well layer]   │  CustomPaint or positioned WellWidget spanning multi-cells
│  [Fluffy layer] │  centered sprite
│  [Special layer]│  arrow / ?
└─────────────────┘
Queues attach OUTSIDE frame by 12px gap, aligned to edge index.
```

**Mapper:** `LevelConfig` → widgets in `game_board_view.dart` using `LayoutBuilder` → `cellSize`.

---

### 5.13 File ↔ screen map (builder checklist)

| Screen | Page path | Bloc |
|--------|-----------|------|
| Splash | `features/splash/presentation/pages/splash_page.dart` | SplashCubit |
| Home | `features/home/presentation/pages/home_page.dart` | HomeCubit |
| Levels | `features/level_select/presentation/pages/level_select_page.dart` | LevelSelectCubit |
| Play | `features/gameplay/presentation/pages/gameplay_page.dart` | GameplayBloc |
| Settings | `features/settings/presentation/pages/settings_page.dart` | SettingsCubit |
| Shop | `features/shop/presentation/pages/shop_page.dart` | ShopCubit |
| Events | `features/events/presentation/pages/events_hub_page.dart` | EventsCubit |
| Spin | `features/events/presentation/pages/spin_wheel_page.dart` | SpinCubit |

During build, also copy this section into `docs/WIREFRAMES.md` for permanent reference.

---

## 6. Domain model and rules

```dart
enum FluffyColor { yellow, pink, blue, green, purple, red, orange, white, cyan }
class GridPos { int r, c; }
class Well { id, color, shape, origin, capacity, filled; }
class Fluffy { id, color, cell?, queueId?; }
class BoardQueue { id, edge, index, fluffies, badgeCount; }
class LevelConfig { id, rows, cols, wells, fluffies, queues, specials, blocked; }
```

Rules: `TryMoveWell` → `AbsorbFluffies` → `ClearWellIfFull` → `CheckWin`. No continuous gravity.

---

## 7. Five hundred levels (locked)

Files: `assets/levels/level_001.json` … `level_500.json`

```mermaid
flowchart LR
  T1[L1-20 Tutorial] --> T2[L21-80 Easy]
  T2 --> T3[L81-180 Normal]
  T3 --> T4[L181-300 Hard]
  T4 --> T5[L301-400 VeryHard]
  T5 --> T6[L401-500 Expert]
```

| Band | Levels | Colors | Board | Wells | Queues | Specials | Move budget |
|------|--------|--------|-------|-------|--------|----------|-------------|
| Tutorial | 1–20 | 1–2 | 4×4–5×5 | simple 1×1, 2×1 | 0–1 | none | 1–5 |
| Easy | 21–80 | 2–3 | 5×5–6×6 | short L | 1–2 | none | 4–10 |
| Normal | 81–180 | 3–4 | 6×6–7×7 irregular | L / T | 2–3 | arrow rare | 8–18 |
| Hard | 181–300 | 4–5 | 7×7–8×8 | L / cross | 3–4 | arrow + `?` | 12–25 |
| VeryHard | 301–400 | 5–6 | 8×8 crowded | interlocking | 4 edges | frequent | 18–35 |
| Expert | 401–500 | 6–8 | max density | tight pack | full | stacked | 25–45 |

**Production pipeline:**

1. Handcraft **1–20** (store tutorial feel, ss2 swipe/match).
2. `tool/level_gen` deterministic seed `fluffy_drop_$id` for **21–500**.
3. Offline BFS solver (same domain) must prove solvable within band move budget.
4. Reject/regenerate until pass; export JSON.
5. `dart run tool/level_gen/verify_all.dart` → **`500/500 OK`** required before ship.

Generator invariants: per-color fluffy count == well capacity sum; no overlaps; difficulty score inside band; tutorial/easy have a legal first move.

Example JSON shape:

```json
{
  "id": 142,
  "difficulty": "normal",
  "rows": 7,
  "cols": 7,
  "blocked": [[0,0]],
  "wells": [{ "id": "w1", "color": "pink", "origin": [2,2], "shape": [[0,0],[0,1],[1,0]], "capacity": 3 }],
  "fluffies": [{ "id": "f1", "color": "pink", "cell": [4,3] }],
  "queues": [{ "id": "qL", "edge": "left", "index": 2, "fluffyIds": ["f9"], "badge": 1 }],
  "specials": [{ "type": "arrowSlide", "cells": [[3,1],[3,2]], "axis": "horizontal" }]
}
```

---

## 8. Theme tokens

| Token | Value | Use |
|-------|-------|-----|
| `bgLabDeep` | `#1A2A5A` | splash/home |
| `boardFrame` | `#7EC8F5` | board border |
| `boardFill` | `#D8E6F0` | grid |
| `bannerBlue` | `#2B7FFF` | CTAs |
| `bannerYellowStroke` | `#FFD54A` | CTA stroke |
| `coinGold` | `#FFC107` | economy |
| Font | Fredoka (or Nunito) | titles |

No hardcoded colors in widgets.

---

## 9. Assets

```
assets/images/characters|ui|boards|backgrounds|logo|events/
assets/levels/level_001.json … level_500.json
assets/audio/ assets/fonts/
```

Access only via `Assets.*` from flutter_gen. Style-matched originals (lab, fluffies, magnet, coin, UI chrome).

---

## 10. Play Store parity checklist

| Area | Verify |
|------|--------|
| Core drag-well loop | Unit + play L1–5 vs ss2 |
| No timer | No timer UI/engine |
| Board chrome | Frame, wells, badges, queues vs ss2–ss5 |
| Specials | Appear in Normal+ |
| Boosters | Magnet@30, Claw@60; magnet FX vs ss5 |
| Meta | Shop, events, spin, mock ad after win |
| Progression | 500 levels, harder bands |
| Offline | No network required to play |

Sign-off file: `docs/PLAY_STORE_PARITY.md`

---

## 11. Build phases (execute in order)

| Phase | Deliverable |
|-------|-------------|
| **0 Foundation** | deps, DI, go_router, AppTheme, ScreenUtil 1080×1920, flutter_gen, setState lint ban |
| **1 Shell UI** | Splash, Home, LevelSelect shell, Settings — responsive + Blocs |
| **2 Domain engine** | Pure Dart move/absorb/clear/win + unit tests |
| **3 Gameplay UI** | Board renderer, GameplayBloc, Pause/Win, handcrafted L1–20 |
| **4 Level pipeline** | Generator + solver; emit/verify L21–500; `500/500 OK` |
| **5 Progress + boosters** | Hive progress, unlock 1…500, Magnet/Claw |
| **6 Meta** | Shop, Events, Spin, mock interstitial, audio |
| **7 QA** | Goldens vs screenshots; parity doc; device matrix phone/tablet |

---

## 12. Acceptance criteria (ship gate)

1. Pixel/UI language matches store screenshots for splash, board, win energy  
2. Exactly **500** level files; `verify_all` = **500/500**  
3. Difficulty rises across bands (spot-check L20 < L80 < L180 < L300 < L400 < L500)  
4. L1–5 teach swipe/match like store  
5. No `setState` in `lib/`  
6. Theme tokens only; flutter_gen only  
7. Board/HUD OK on ~5" and tablet  
8. Progress persists across restart  
9. `docs/PLAY_STORE_PARITY.md` fully checked  

---

## 13. Defaults locked

- Path: `/Users/naseerahmed/Projects/fluffy_drop`  
- 500 verified levels (not 50)  
- Mock ads + stub IAP  
- Original generated assets  
- Flutter widgets + BLoC board (**not** Flame)  
- Portrait Android/iOS  

**Ready to build:** confirm this plan, then execute Phase 0 → 7 in order.
