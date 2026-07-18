# FLUFFY DROP — MASTER BUILD PLAN (COMPLETE)

> **THIS IS THE ONLY FILE YOU NEED TO BUILD THE ENTIRE APP.**  
> Do not use older split plans. Ignore `FLUFFY_DROP_PLAN.md`, `WIREFRAMES.md`, and `.cursor/plans/*` except as historical copies.  
> **Project:** `/Users/naseerahmed/Projects/fluffy_drop`  
> **Store reference:** https://play.google.com/store/apps/details?id=com.fluffydrop.op.gp&hl=en  
> **Status:** READY TO BUILD — execute Phase 0 → 7 in order. Nothing optional.

---

## TABLE OF CONTENTS

1. Goal & locked decisions  
2. Play Store parity (exact replica checklist)  
3. Strict engineering rules  
4. Architecture, folders, every file to create  
5. Packages & pubspec  
6. Navigation, routes, BLoCs (events/states)  
7. Theme tokens (centralized)  
8. Assets & flutter_gen  
9. Detailed wireframes (every screen)  
10. Domain engine (rules + models)  
11. 500 levels (bands + generator + verify)  
12. Boosters, progress, economy  
13. Audio  
14. Build phases (step-by-step)  
15. Tests & QA  
16. Ship acceptance criteria  

---

## 1. GOAL & LOCKED DECISIONS

Build a portrait Flutter replica of **Fluffy Drop** that matches store **mechanics + UI language + progression**.

| Decision | Locked value |
|----------|--------------|
| Levels | **Exactly 500**, easy → expert, each **solver-verified** |
| State | **flutter_bloc only** — **zero `setState`** |
| Architecture | Clean architecture, feature-first |
| Theme | Centralized tokens only |
| Responsive | `flutter_screenutil` **1080×1920** + `LayoutBuilder` for board |
| Assets | **flutter_gen** only |
| Board tech | Flutter widgets + BLoC (**not** Flame) |
| Ads / IAP | Mock interstitial + stub IAP interfaces |
| Art | Original style-matched assets (no APK ripping) |
| Platforms | Portrait Android + iOS |

---

## 2. PLAY STORE PARITY (EXACT REPLICA)

Replica = mechanics + visuals + flow of store game (screenshots ss1–ss7), not stolen APK assets.

| Area | Must match | Verify how |
|------|------------|------------|
| Core loop | Drag **colored wells** (polyominoes), absorb same-color fluffies, clear at capacity, clear all fluffies to win | Unit tests + play L1–5 vs ss2 |
| No timer | No fail-by-time | No timer in UI/engine |
| Board look | Light-blue rounded frame, recessed wells, capacity badge, edge queues + flags | Goldens vs ss2–ss5 |
| Specials | Arrow-slide tiles, mystery `?` wells | Normal+ bands |
| Boosters | Magnet + Claw unlock by progress | Magnet@30, Claw@60; FX vs ss5 |
| Meta | Coins, shop, events, spin, ad after board | Screens + mock ad |
| Progression | Hundreds of levels, harder over time | 500 bands below |
| Offline | Full play offline | JSON + Hive only |

Sign-off during Phase 7 in section 15 checklist.

---

## 3. STRICT ENGINEERING RULES

1. **No `setState`** anywhere in `lib/`. UI = `BlocBuilder` / `BlocSelector` / `BlocListener`. Animation tickers allowed only if they never call `setState`.  
2. Custom lint / CI grep: fail build if `setState(` found.  
3. No hardcoded `Color(0xFF...)` or raw font sizes in feature widgets — use theme extensions.  
4. No `Assets` string paths — only `Assets.images...` from flutter_gen.  
5. Gameplay **domain is pure Dart** (no Flutter imports) so `tool/level_gen` shares identical rules.  
6. Every page is `StatelessWidget`.  

---

## 4. ARCHITECTURE & FULL FILE TREE

```mermaid
flowchart TB
  UI[Pages and Widgets] --> Blocs[Cubits and Blocs]
  Blocs --> UC[Use Cases]
  UC --> RI[Repository Interfaces]
  RI --> DS[Local Data Sources]
  DS --> JSON[Level JSON]
  DS --> Hive[(Hive)]
  GenTool[tool/level_gen] --> Domain[Pure Domain]
  Blocs --> Domain
```

### Create these paths (complete)

```
lib/
  main.dart
  app.dart
  injection.dart
  injection.config.dart          # generated injectable
  core/
    theme/
      app_colors.dart
      app_typography.dart
      app_radii.dart
      app_shadows.dart
      app_spacing.dart
      app_theme.dart
      theme_extensions.dart
    responsive/
      screen_util_init_wrapper.dart
      responsive_gap.dart
      responsive_text.dart
    router/
      app_router.dart
      app_routes.dart
    constants/
      app_constants.dart         # totalLevels=500, magnetUnlock=30, clawUnlock=60
    extensions/
      context_extensions.dart
    widgets/
      app_scaffold_bg.dart
      coin_chip.dart
      primary_cta_button.dart
      secondary_cta_button.dart
      icon_round_button.dart
      fluffy_mascot.dart
      panel_card.dart
      logo_composite.dart
    errors/
      failures.dart
    utils/
      no_setstate_guard.dart     # optional assert helper
  features/
    splash/
      presentation/
        cubit/splash_cubit.dart
        cubit/splash_state.dart
        pages/splash_page.dart
        widgets/splash_loading_bar.dart
    home/
      presentation/
        cubit/home_cubit.dart
        cubit/home_state.dart
        pages/home_page.dart
    level_select/
      presentation/
        cubit/level_select_cubit.dart
        cubit/level_select_state.dart
        pages/level_select_page.dart
        widgets/level_node.dart
    gameplay/
      domain/
        entities/
          fluffy_color.dart
          grid_pos.dart
          well.dart
          fluffy.dart
          board_queue.dart
          special_tile.dart
          level_config.dart
          board_state.dart
        repositories/
          level_repository.dart          # interface
        usecases/
          load_level.dart
          try_move_well.dart
          absorb_fluffies.dart
          clear_well_if_full.dart
          check_win.dart
          use_magnet.dart
          use_claw.dart
        services/
          board_rules_engine.dart        # pure orchestration
      data/
        models/
          level_config_dto.dart
          level_config_mapper.dart
        datasources/
          level_local_datasource.dart
        repositories/
          level_repository_impl.dart
      presentation/
        bloc/
          gameplay_bloc.dart
          gameplay_event.dart
          gameplay_state.dart
        pages/gameplay_page.dart
        widgets/
          game_hud.dart
          game_board_view.dart
          well_widget.dart
          fluffy_token.dart
          board_queue_rail.dart
          booster_tray.dart
          tutorial_hand_overlay.dart
          pause_overlay.dart
          level_complete_overlay.dart
          mock_interstitial.dart
    boosters/
      domain/entities/booster_type.dart
      presentation/cubit/booster_cubit.dart
      presentation/cubit/booster_state.dart
    progress/
      domain/entities/player_progress.dart
      domain/repositories/progress_repository.dart
      data/datasources/progress_local_datasource.dart
      data/repositories/progress_repository_impl.dart
      presentation/cubit/progress_cubit.dart
      presentation/cubit/progress_state.dart
    settings/
      presentation/cubit/settings_cubit.dart
      presentation/cubit/settings_state.dart
      pages/settings_page.dart
      data/settings_local_datasource.dart
    shop/
      presentation/cubit/shop_cubit.dart
      presentation/cubit/shop_state.dart
      pages/shop_page.dart
      domain/repositories/purchase_repository.dart   # stub
      data/purchase_repository_stub.dart
    events/
      presentation/cubit/events_cubit.dart
      presentation/cubit/spin_cubit.dart
      pages/events_hub_page.dart
      pages/spin_wheel_page.dart
      widgets/event_polaroid_card.dart
      widgets/spin_wheel.dart
    audio/
      presentation/cubit/audio_cubit.dart
      data/audio_service.dart
  gen/                           # flutter_gen output (do not hand-edit)
tool/
  level_gen/
    pubspec.yaml                 # or use root package
    bin/generate.dart
    bin/verify_all.dart
    lib/
      band_params.dart
      level_generator.dart
      solvability_solver.dart
assets/
  images/
    characters/                  # fluffy_{color}_{pose}.png
    ui/                          # btn, icons, coin, magnet, claw, hand
    boards/                      # optional well skins
    backgrounds/                 # bg_lab, bg_room_blur
    logo/                        # logo letters / composite
    events/                      # polaroid art
  levels/
    level_001.json … level_500.json
  audio/
    bgm_main.mp3
    sfx_absorb.mp3
    sfx_clear.mp3
    sfx_win.mp3
    sfx_tap.mp3
  fonts/
    Fredoka-Bold.ttf
    Fredoka-Regular.ttf
docs/
  MASTER_BUILD_PLAN.md           # THIS FILE
test/
  domain/
    board_rules_engine_test.dart
    try_move_well_test.dart
  bloc/
    gameplay_bloc_test.dart
  goldens/                       # optional Phase 7
```

---

## 5. PACKAGES & PUBSPEC (exact)

Add to `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^9.1.0
  equatable: ^2.0.7
  freezed_annotation: ^3.0.0
  json_annotation: ^4.9.0
  get_it: ^8.0.3
  injectable: ^2.5.0
  go_router: ^15.1.0
  flutter_screenutil: ^5.9.3
  hive_ce: ^2.10.1
  hive_ce_flutter: ^2.2.0
  audioplayers: ^6.4.0
  flutter_animate: ^4.5.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.15
  freezed: ^3.0.0
  json_serializable: ^6.9.0
  injectable_generator: ^2.7.0
  flutter_gen_runner: ^5.10.0
  bloc_test: ^10.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/images/characters/
    - assets/images/ui/
    - assets/images/backgrounds/
    - assets/images/logo/
    - assets/images/events/
    - assets/levels/
    - assets/audio/
  fonts:
    - family: Fredoka
      fonts:
        - asset: assets/fonts/Fredoka-Regular.ttf
        - asset: assets/fonts/Fredoka-Bold.ttf
          weight: 700

flutter_gen:
  output: lib/gen/
  line_length: 80
```

`analysis_options.yaml` — add custom reject for setState via script in CI:

```
# scripts/check_no_setstate.sh
rg -n "setState\s*\(" lib && exit 1 || exit 0
```

---

## 6. NAVIGATION, ROUTES, BLOCS

```mermaid
flowchart TD
  Splash --> Home
  Home --> Levels
  Home --> Settings
  Home --> Shop
  Home --> Events
  Levels --> Play
  Play --> Pause
  Play --> Win
  Win --> AdMock
  AdMock --> Levels
  Win --> NextPlay
  Events --> Spin
  Pause --> Home
  Pause --> Play
```

| Path | Page |
|------|------|
| `/splash` | SplashPage (initialLocation) |
| `/home` | HomePage |
| `/levels` | LevelSelectPage |
| `/play/:levelId` | GameplayPage |
| `/shop` | ShopPage |
| `/events` | EventsHubPage |
| `/events/spin` | SpinWheelPage |
| `/settings` | SettingsPage |

### GameplayBloc — events

- `LoadLevel(int id)`
- `DragWellStart(String wellId, GridPos grab)`
- `DragWellUpdate(GridPos deltaOrTarget)`
- `DragWellEnd()`
- `UseBoosterMagnet(String wellId)`
- `UseBoosterClaw(String fluffyId, String wellId)`
- `PauseGame` / `ResumeGame` / `RestartLevel`
- `AckWinNavigation`

### GameplayBloc — states

- `GameplayInitial`
- `GameplayLoading`
- `GameplayPlaying(BoardViewModel board, …)`
- `GameplayAnimating(…)` (absorb/clear in progress)
- `GameplayPaused(…)`
- `GameplayWon({coinsEarned, levelId})`

### Other cubits

| Cubit | Responsibility |
|-------|----------------|
| SplashCubit | init Hive, preload, emit Ready |
| HomeCubit | coins, lastUnlockedLevel |
| LevelSelectCubit | 1..500 node states |
| ProgressCubit | persist unlock, coins, cleared set |
| BoosterCubit | magnet/claw counts + unlock flags |
| SettingsCubit | music, sfx, haptics |
| ShopCubit | mock purchases → Progress/Booster |
| EventsCubit | event cards |
| SpinCubit | spin cost + reward |
| AudioCubit | play/stop BGM/SFX gated by settings |

---

## 7. THEME TOKENS (CENTRALIZED)

| Token | Hex | Use |
|-------|-----|-----|
| bgLabDeep | `#1A2A5A` | splash/home lab |
| boardFrame | `#7EC8F5` | board border |
| boardFill | `#D8E6F0` | grid interior |
| bannerBlue | `#2B7FFF` | primary CTA / banners |
| bannerYellowStroke | `#FFD54A` | CTA stroke |
| coinGold | `#FFC107` | economy |
| textWhite | `#FFFFFF` | titles on blue |
| panelLight | `#F5F8FC` | overlays |
| lockedGrey | `#9AA3B2` | locked nodes |
| fluffyYellow | `#FFD400` | |
| fluffyPink | `#FF5AA5` | |
| fluffyBlue | `#3BA3FF` | |
| fluffyGreen | `#5ED66A` | |
| fluffyPurple | `#9B6BFF` | |
| fluffyRed | `#FF4D4D` | |
| fluffyOrange | `#FF9A3D` | |
| fluffyWhite | `#F4F6FA` | |
| fluffyCyan | `#2FE0D0` | |

Radii: button 60, panel 40, board 40, chip 36.  
Font family: `Fredoka`. Title weights Bold; body Regular.

`AppTheme.light` wires `ThemeData` + `ThemeExtension<AppColors>`.

---

## 8. ASSETS & FLUTTER_GEN

Minimum asset list to generate/place before UI polish:

**Characters:** `fluffy_yellow_idle.png`, `fluffy_yellow_wave.png`, `fluffy_yellow_celebrate.png`, same for pink/blue/green/purple/red/orange/white/cyan (idle minimum).  
**UI:** `coin.png`, `icon_magnet.png`, `icon_claw.png`, `icon_settings.png`, `icon_pause.png`, `icon_lock.png`, `tutorial_hand.png`.  
**BG:** `bg_lab.png`, `bg_room_blur.png`.  
**Logo:** `logo_fluffy_drop.png` (or letter blocks).  
**Events:** 4 polaroid images.

After adding assets:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Code must use `Assets.images...` only.

---

## 9. DETAILED WIREFRAMES (EVERY SCREEN)

**Canvas:** 1080×1920. Sizes = design-px → `.w/.h/.sp`.  
**Safe area:** top ~88, bottom ~68.  
**Builder rule:** implement exactly; do not invent layouts.

### 9.0 Shared widgets (`lib/core/widgets/`)

| File | Spec |
|------|------|
| app_scaffold_bg.dart | Full-bleed BG + optional dim |
| coin_chip.dart | H72, icon 48, padding H24 |
| primary_cta_button.dart | H120, R60, bannerBlue, yellow stroke 6, white 56.sp Bold |
| secondary_cta_button.dart | H96, R48 |
| icon_round_button.dart | 88×88, icon 48 |
| fluffy_mascot.dart | color+pose sprite |
| panel_card.dart | R32 + soft shadow |
| logo_composite.dart | FLUFFY blocks + DROP pill + peek fluffy |

### 9.1 SplashPage — `/splash` — SplashCubit

```
BG: bg_lab full bleed
Y=280–520: LogoComposite centered X=540
  - peek fluffy 120×120
  - FLUFFY row ~720×140
  - DROP pill ~420×110
Y=1700–1780: loading bar W480 H16 R8
Timing: max(1500ms, init complete) → /home
Tree: AppScaffoldBg > Stack > LogoComposite + SplashLoadingBar
```

### 9.2 HomePage — `/home` — HomeCubit

```
TOP Y=88–200: [settings 88] left | CoinChip right | margin H40
HERO Y=260–900: LogoComposite 0.85 + mascot wave
CTA Y=1000–1500 W820 center:
  PLAY H140 → /play/{lastUnlocked}
  gap28 LEVELS H110 → /levels
  gap40 row: Shop 380×100 | Events 380×100
```

### 9.3 LevelSelectPage — `/levels` — LevelSelectCubit

```
TOP: back | "Levels" 56.sp | CoinChip
GRID from Y=240: padding H48, crossAxisCount 5 (phone) / 8 (tablet)
spacing 24, aspect 1
LevelNode ~168: locked=grey+lock; unlocked=blue+number; cleared=check; current=yellow glow
tap unlocked → /play/{id}
```

### 9.4 GameplayPage — `/play/:levelId` — GameplayBloc

```
HUD Y=88–200: [X→Pause] | "Lv. N" | BoosterTray (magnet, claw) 88 each
BOARD Y=240–1500 centered maxW=min(1000, parent-48):
  QueueTop / QueueLeft / QueueRight / QueueBottom outside frame +12
  Frame R40 border 16 boardFrame, fill boardFill
  cellSize = floor(inner / max(rows,cols))
  Wells recessed + capacity badge BR 28.sp
  Fluffies sprite 0.9*cell
  Specials ? / arrow
L1–5: TutorialHandOverlay
NO store marketing banner in-app
```

**Drag:** PanStart→DragWellStart; PanUpdate→DragWellUpdate (snap); PanEnd→DragWellEnd→absorb/clear→maybe Won.

### 9.5 PauseOverlay — on GameplayPaused

```
Barrier 0.55; panel 820×720 R40
PAUSED 64.sp
Resume primary | Restart secondary | Home secondary
```

### 9.6 LevelCompleteOverlay — on GameplayWon

```
Dim 0.5 + confetti; panel 900×980
Celebrate fluffy 240; LEVEL CLEAR! 72.sp; +coins
NEXT → next level then MockInterstitial; LEVELS → /levels
```

### 9.7 MockInterstitial

Full-screen placeholder "Ad"; close enabled after 2s; then continue nav.

### 9.8 SettingsPage — `/settings` — SettingsCubit

```
back + Settings
Rows: Music, SFX, Haptics switches (BlocBuilder only)
Credits tile; Reset Progress (confirm)
```

### 9.9 ShopPage — `/shop` — ShopCubit

```
back + Shop + CoinChip
Cards H160: Remove Ads stub; Coin packs 500/2000/10000; Booster packs ×3
layout: icon96 | texts | price pill
```

### 9.10 EventsHubPage — `/events` — EventsCubit

```
4 polaroids rotated (offsets/rots as final plan)
Bottom curved banner H280 "EXCITING EVENTS" 64.sp
One card → /events/spin
```

### 9.11 SpinWheelPage — `/events/spin` — SpinCubit

```
Wheel Ø720; segments magnet/claw/coins/x2/hat/15min-stub
Pointer top; SPIN costs 50 coins or 1 ticket; result dialog grants reward
```

### 9.12 Board cell layers

Well layer → Fluffy layer → Special layer. Queues outside frame.

---

## 10. DOMAIN ENGINE

### Models

```dart
enum FluffyColor { yellow, pink, blue, green, purple, red, orange, white, cyan }
class GridPos { final int r, c; }
class Well { id, color, List<GridPos> shape, GridPos origin, int capacity, int filled; }
class Fluffy { id, color, GridPos? cell, String? queueId; }
class BoardQueue { id, edge, index, List<Fluffy> fluffies, int badgeCount; }
class SpecialTile { type: arrowSlide|mystery; cells; axis?; }
class LevelConfig { id, difficulty, rows, cols, blocked, wells, fluffies, queues, specials; }
class BoardState { LevelConfig config; List<Well> wells; List<Fluffy> fluffies; ... }
```

### Rule order (always)

1. `TryMoveWell` — translate shape if in-bounds, not blocked, no well collision; matching fluffy cells absorb.  
2. `AbsorbFluffies` — same color → filled++, remove fluffy, SFX.  
3. `ClearWellIfFull` — filled >= capacity → remove well, SFX.  
4. `CheckWin` — no fluffies on board or in queues.  
5. No continuous gravity / no timer.

Magnet: pull all same-color reachable fluffies into chosen well (capacity permitting).  
Claw: move one fluffy into chosen matching well.

---

## 11. FIVE HUNDRED LEVELS

Files: `assets/levels/level_001.json` … `level_500.json`

| Band | Levels | Colors | Board | Wells | Queues | Specials | Move budget |
|------|--------|--------|-------|-------|--------|----------|-------------|
| Tutorial | 1–20 | 1–2 | 4×4–5×5 | 1×1,2×1 | 0–1 | none | 1–5 |
| Easy | 21–80 | 2–3 | 5×5–6×6 | short L | 1–2 | none | 4–10 |
| Normal | 81–180 | 3–4 | 6×6–7×7 irreg | L/T | 2–3 | arrow rare | 8–18 |
| Hard | 181–300 | 4–5 | 7×7–8×8 | L/cross | 3–4 | arrow+? | 12–25 |
| VeryHard | 301–400 | 5–6 | 8×8 crowded | interlocking | 4 edges | frequent | 18–35 |
| Expert | 401–500 | 6–8 | max density | tight | full | stacked | 25–45 |

**Pipeline:**

1. Handcraft L1–20 (ss2 swipe/match).  
2. `tool/level_gen` seed `fluffy_drop_$id` for L21–500.  
3. BFS solver (same domain) must solve within band budget.  
4. Reject/regenerate until pass.  
5. `dart run tool/level_gen/bin/verify_all.dart` → **`500/500 OK`**.

**Invariants:** per-color fluffies == well capacities; no overlaps; difficulty in band; tutorial/easy have legal first move.

**JSON example:**

```json
{
  "id": 142,
  "difficulty": "normal",
  "rows": 7,
  "cols": 7,
  "blocked": [[0,0]],
  "wells": [{"id":"w1","color":"pink","origin":[2,2],"shape":[[0,0],[0,1],[1,0]],"capacity":3}],
  "fluffies": [{"id":"f1","color":"pink","cell":[4,3]}],
  "queues": [{"id":"qL","edge":"left","index":2,"fluffyIds":["f9"],"badge":1}],
  "specials": [{"type":"arrowSlide","cells":[[3,1],[3,2]],"axis":"horizontal"}]
}
```

---

## 12. BOOSTERS, PROGRESS, ECONOMY

| Item | Rule |
|------|------|
| Unlock Magnet | after clearing level 30 |
| Unlock Claw | after clearing level 60 |
| Coins on win | base 10 + band bonus (easy+0 … expert+40) |
| Progress | Hive: `currentUnlock`, `clearedIds`, `coins`, `magnetCount`, `clawCount` |
| Sequential unlock | level N unlocked iff N==1 OR N-1 cleared |
| Starting coins | 100 |
| Starting boosters | 0 until unlock, then grant 2 free each on unlock |

---

## 13. AUDIO

| Asset | When |
|-------|------|
| bgm_main | Home + Gameplay (loop), respect Music toggle |
| sfx_tap | buttons |
| sfx_absorb | fluffy enters well |
| sfx_clear | well clears |
| sfx_win | level complete |

AudioCubit checks SettingsCubit before play.

---

## 14. BUILD PHASES (EXECUTE IN ORDER)

### Phase 0 — Foundation
1. Open project `/Users/naseerahmed/Projects/fluffy_drop`  
2. Update pubspec (section 5); `flutter pub get`  
3. Create folder tree (section 4)  
4. Implement AppColors/AppTheme/ScreenUtilInit(designSize:1080,1920)  
5. go_router + injection (get_it/injectable)  
6. flutter_gen config; placeholder PNGs; build_runner  
7. Add `scripts/check_no_setstate.sh`  

### Phase 1 — Shell UI
Splash, Home, LevelSelect (empty nodes 1–500 UI), Settings — wireframes 9.1–9.3, 9.8 — all Blocs, no setState.

### Phase 2 — Domain
Pure Dart entities + usecases + board_rules_engine + unit tests green.

### Phase 3 — Gameplay UI
GameplayBloc + board widgets + Pause/Win + handcrafted JSON L1–20 playable.

### Phase 4 — Level pipeline
Implement generator+solver; generate L21–500; verify_all **500/500 OK**; commit JSON.

### Phase 5 — Progress + boosters
Hive progress; unlock flow; Magnet/Claw UI+logic; unlock gates 30/60.

### Phase 6 — Meta
Shop, Events, Spin, MockInterstitial, AudioCubit.

### Phase 7 — QA
Goldens/manual vs store screenshots; parity checklist; phone+tablet; no setState script pass.

---

## 15. TESTS & QA

**Unit:** move collision, absorb, clear, win, magnet, claw, color accounting.  
**Bloc:** load → drag → win sequence with `bloc_test`.  
**Verify CLI:** 500/500.  
**Manual parity:** Splash/Home/Board/Win vs store frames.  
**Devices:** small phone + tablet shortestSide>=600.  

Parity checklist (tick all):

- [ ] Drag-well loop matches store  
- [ ] No timer  
- [ ] Board chrome matches ss2–ss5  
- [ ] Specials in Normal+  
- [ ] Magnet@30 Claw@60 + magnet FX  
- [ ] Shop/Events/Spin/mock ad  
- [ ] 500 levels harder bands  
- [ ] Offline play  
- [ ] No setState in lib  
- [ ] flutter_gen only  
- [ ] Theme tokens only  

---

## 16. SHIP ACCEPTANCE

1. UI language matches store splash/board/win  
2. Exactly 500 levels; verify_all = 500/500  
3. Difficulty rises across bands (L20<L80<L180<L300<L400<L500)  
4. L1–5 teach swipe/match  
5. No setState; BLoC; clean arch; responsive; flutter_gen  
6. Progress persists  
7. Full app flow: Splash→Home→Levels→Play→Win→Ad→Next works  

---

## QUICK START FOR BUILD AGENT

```
Read THIS FILE only: docs/MASTER_BUILD_PLAN.md
Project: /Users/naseerahmed/Projects/fluffy_drop
Execute Phase 0, then 1, 2, 3, 4, 5, 6, 7 without skipping.
Follow wireframes in section 9 exactly.
Do not create alternate architectures.
```

**END OF MASTER BUILD PLAN — COMPLETE & READY TO BUILD**
