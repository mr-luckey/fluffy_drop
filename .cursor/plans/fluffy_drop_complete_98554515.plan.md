---
name: Fluffy Drop Complete
overview: "Execute docs/MASTER_BUILD_PLAN.md end-to-end on the fresh Flutter scaffold: Phase 0 foundation through Phase 7 QA, delivering a portrait Fluffy Drop replica with clean architecture, BLoC-only UI, 500 solver-verified levels, and full meta loop (shop/events/spin/ads/audio)."
todos:
  - id: phase-0-foundation
    content: "Phase 0: pubspec, folder tree, theme tokens, ScreenUtil+go_router+DI, placeholder assets, flutter_gen, no-setState script"
    status: completed
  - id: phase-1-shell-ui
    content: "Phase 1: shared widgets + Splash/Home/LevelSelect/Settings (wireframes 9.0-9.3, 9.8) with Cubits, zero setState"
    status: completed
  - id: phase-2-domain
    content: "Phase 2: pure Dart entities, usecases, board_rules_engine; unit tests green (move/absorb/clear/win/magnet/claw)"
    status: completed
  - id: phase-3-gameplay
    content: "Phase 3: GameplayBloc + board widgets + Pause/Win overlays; handcraft L1-20 JSON; bloc_test load-drag-win"
    status: completed
  - id: phase-4-levels
    content: "Phase 4: tool/level_gen generator+BFS solver; generate L21-500; verify_all 500/500 OK"
    status: completed
  - id: phase-5-progress
    content: "Phase 5: Hive progress/economy; sequential unlock; Magnet@30 Claw@60 + UI/logic"
    status: completed
  - id: phase-6-meta
    content: "Phase 6: Shop stub IAP, Events hub, Spin wheel, MockInterstitial, AudioCubit BGM/SFX"
    status: completed
  - id: phase-7-qa
    content: "Phase 7: full test suite, no-setState CI, phone+tablet parity checklist, ship acceptance"
    status: completed
isProject: false
---

# Fluffy Drop — Complete App Build

Source of truth: [docs/MASTER_BUILD_PLAN.md](docs/MASTER_BUILD_PLAN.md) only. Ignore [docs/FLUFFY_DROP_PLAN.md](docs/FLUFFY_DROP_PLAN.md), [docs/WIREFRAMES.md](docs/WIREFRAMES.md), and `.cursor/plans/*`.

**Starting point:** fresh Flutter app (`lib/main.dart` Hello World, empty `pubspec`, no `assets/` or `test/`).

**Locked stack:** `flutter_bloc` only (zero `setState`), clean feature-first architecture, `flutter_screenutil` 1080×1920, `flutter_gen`, Hive progress, pure Dart domain shared with `tool/level_gen`, mock ads + stub IAP, portrait Android+iOS.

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

---

## Phase 0 — Foundation

1. Update [pubspec.yaml](pubspec.yaml) exactly per section 5 (deps, assets, Fredoka fonts, `flutter_gen` → `lib/gen/`).
2. Create full folder tree from section 4 (`lib/core`, `lib/features/*`, `tool/level_gen`, `assets/*`, `test/*`, `scripts/`).
3. Implement theme tokens ([app_colors.dart](lib/core/theme/app_colors.dart) through [app_theme.dart](lib/core/theme/app_theme.dart)) with hex values from section 7; `ThemeExtension<AppColors>`; no raw colors in features.
4. Wire [main.dart](lib/main.dart) + [app.dart](lib/app.dart): `ScreenUtilInit(designSize: Size(1080,1920))`, `go_router` routes from section 6, get_it/injectable in [injection.dart](lib/injection.dart).
5. Place minimum placeholder PNGs (characters idle×9 colors, UI icons, BGs, logo, 4 event polaroids) + Fredoka fonts + silent/stub MP3s; run `build_runner` for flutter_gen + injectable.
6. Add [scripts/check_no_setstate.sh](scripts/check_no_setstate.sh) (`rg -n "setState\s*\(" lib && exit 1`).

**Hard rules baked in from day one:** every page `StatelessWidget`; UI via `BlocBuilder`/`BlocSelector`/`BlocListener`; assets only via `Assets.images...`.

---

## Phase 1 — Shell UI

Implement wireframes 9.0–9.3 and 9.8 exactly (design-px → `.w/.h/.sp`):

| Screen | Route | Cubit |
|--------|-------|-------|
| Splash | `/splash` (initial) | SplashCubit — max(1500ms, init) → `/home` |
| Home | `/home` | HomeCubit — PLAY/LEVELS/Shop/Events |
| LevelSelect | `/levels` | LevelSelectCubit — 5-col grid, nodes 1–500 (empty/locked UI) |
| Settings | `/settings` | SettingsCubit — Music/SFX/Haptics, credits, reset |

Shared widgets per section 9.0: `AppScaffoldBg`, `CoinChip`, CTAs, `IconRoundButton`, `FluffyMascot`, `PanelCard`, `LogoComposite`.

---

## Phase 2 — Domain engine (pure Dart)

No Flutter imports under `lib/features/gameplay/domain/`.

**Entities:** `FluffyColor`, `GridPos`, `Well`, `Fluffy`, `BoardQueue`, `SpecialTile`, `LevelConfig`, `BoardState`.

**Use cases (rule order fixed):**
1. `TryMoveWell` — bounds, blocked, no well collision; matching cells absorb
2. `AbsorbFluffies` — same color → filled++, remove fluffy
3. `ClearWellIfFull` — filled ≥ capacity → remove well
4. `CheckWin` — no fluffies on board or queues
5. `UseMagnet` / `UseClaw`

Orchestrate in [board_rules_engine.dart](lib/features/gameplay/domain/services/board_rules_engine.dart).

**Tests green:** [board_rules_engine_test.dart](test/domain/board_rules_engine_test.dart), [try_move_well_test.dart](test/domain/try_move_well_test.dart) — collision, absorb, clear, win, magnet, claw, color accounting.

---

## Phase 3 — Gameplay UI + L1–20

- Data: DTOs/mapper, `LevelLocalDatasource`, `LevelRepositoryImpl` loading `assets/levels/level_XXX.json`.
- [GameplayBloc](lib/features/gameplay/presentation/bloc/gameplay_bloc.dart) events/states per section 6 (`LoadLevel`, drag start/update/end, boosters, pause/resume/restart, `AckWinNavigation`).
- Widgets: `GameHud`, `GameBoardView` (`LayoutBuilder` + cellSize), `WellWidget`, `FluffyToken`, `BoardQueueRail`, `BoosterTray`, `TutorialHandOverlay` (L1–5), `PauseOverlay`, `LevelCompleteOverlay`.
- Handcraft [assets/levels/level_001.json](assets/levels/level_001.json)–`level_020.json` (Tutorial band: 1–2 colors, 4×4–5×5, teach swipe/match).
- [bloc_test](test/bloc/gameplay_bloc_test.dart): load → drag → win.

Drag: PanStart/Update/End → absorb/clear → maybe `GameplayWon`. **No timer.**

---

## Phase 4 — 500-level pipeline

[tool/level_gen](tool/level_gen/):

- `band_params.dart` — bands from section 11 table (Tutorial handcrafted; Easy 21–80 … Expert 401–500)
- `level_generator.dart` — seed `fluffy_drop_$id`
- `solvability_solver.dart` — BFS using same domain rules; reject until within move budget
- `bin/generate.dart` + `bin/verify_all.dart` → must print **`500/500 OK`**

Invariants: per-color fluffies == well capacities; no overlaps; tutorial/easy legal first move. Commit all JSON under `assets/levels/`.

---

## Phase 5 — Progress + boosters

Hive via [progress_local_datasource.dart](lib/features/progress/data/datasources/progress_local_datasource.dart):

| Field | Rule |
|-------|------|
| Unlock | sequential: N iff N==1 or N-1 cleared |
| Magnet | unlock after clear 30; grant 2 free |
| Claw | unlock after clear 60; grant 2 free |
| Coins | start 100; win = 10 + band bonus (0…+40) |
| Counts | `magnetCount`, `clawCount`, `clearedIds`, `currentUnlock` |

Wire `ProgressCubit` + `BoosterCubit` into Home, LevelSelect, Gameplay (Magnet/Claw UI + domain use cases).

---

## Phase 6 — Meta (shop, events, audio, ads)

- **Shop** (`/shop`): Remove Ads stub; coin packs 500/2000/10000; booster ×3; `PurchaseRepository` stub → Progress/Booster.
- **Events** (`/events`): 4 rotated polaroids; banner; one card → Spin.
- **Spin** (`/events/spin`): Ø720 wheel; cost 50 coins or 1 ticket; segments magnet/claw/coins/x2/hat/15min-stub.
- **MockInterstitial:** full-screen "Ad"; close after 2s; Win → Ad → Levels/Next.
- **AudioCubit** + [audio_service.dart](lib/features/audio/data/audio_service.dart): BGM on Home/Gameplay; SFX tap/absorb/clear/win; gated by Settings.

Nav graph:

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

---

## Phase 7 — QA & ship gate

- Run unit + bloc tests; `verify_all` = 500/500.
- `scripts/check_no_setstate.sh` pass.
- Manual parity vs store (Splash/Home/Board/Win; no timer; Magnet@30 Claw@60; specials Normal+; offline).
- Phone + tablet (`shortestSide >= 600`, level grid 8 cols).
- Tick section 15 checklist and section 16 acceptance before considering done.

---

## Asset strategy (locked)

Original style-matched placeholders (solid-color sprites + simple shapes matching theme tokens) — no APK ripping. Replace later with final art without code changes (flutter_gen paths stay stable). Stub short MP3s for audio wiring.

---

## Execution order (non-negotiable)

Phase 0 → 1 → 2 → 3 → 4 → 5 → 6 → 7. Do not skip. Do not invent alternate architecture or layouts.