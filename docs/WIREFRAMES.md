# DEPRECATED — USE MASTER PLAN

> **All plans merged into one file:**
>
> **[docs/MASTER_BUILD_PLAN.md](MASTER_BUILD_PLAN.md)**
>
> Do not build from this file.

---

# Fluffy Drop — Detailed Build Wireframes

> AI build spec: exact regions, sizes (1080×1920 design-px), file paths, Blocs, interactions.
> Source plan: `.cursor/plans/fluffy_drop_final_2209d505.plan.md`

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
