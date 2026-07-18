# DEPRECATED — USE MASTER PLAN

> **All plans merged into one file:**
>
> **[docs/MASTER_BUILD_PLAN.md](MASTER_BUILD_PLAN.md)**
>
> Do not build from this file.

---

# Fluffy Drop — Pixel-Perfect Flutter Replica Plan

> Open this file in your editor: `docs/FLUFFY_DROP_PLAN.md`  
> Project root: `/Users/naseerahmed/Projects/fluffy_drop`

## Overview

Build a pixel-perfect Flutter replica of **Fluffy Drop** (`com.fluffydrop.op.gp`) in the existing Flutter scaffold using:

- Clean architecture
- `flutter_bloc` only (**zero `setState`**)
- Centralized theming
- Responsive widgets everywhere
- `flutter_gen` for assets

---

## Source of truth

- Play Store: https://play.google.com/store/apps/details?id=com.fluffydrop.op.gp&hl=en
- 7 portrait 1080×1920 store screenshots (splash/title, swipe tutorial, complex boards, power-ups, events, rewards)
- Target project: `/Users/naseerahmed/Projects/fluffy_drop`
- **Legal default:** recreate **original style-matched assets** inspired by screenshots — do **not** extract copyrighted art from the APK

---

## Product understanding (mechanics)

1. Board is a **grid** of cells with **movable colored wells (areas)** shaped like Tetris polyominoes (1×1, 2×1, L, cross, etc.).
2. Player **drags wells** (not free-floating balls). Wells collide like sliding blocks.
3. **Fluffies** (colored furry balls) sit on cells or in edge **queues** (side docks with count badges).
4. When a well gathers enough same-color fluffies to meet its **capacity number**, the well clears.
5. Clear **all fluffies** → level win. **No timer**, no fail penalty.
6. Boosters: **Magnet**, **Claw**.
7. Meta: coins, shop, events (spin wheel), mock interstitial after levels.

---

## Strict engineering rules

| Rule | Implementation |
|------|----------------|
| No `setState` | UI via `BlocBuilder` / `BlocSelector` / `BlocListener` only. Custom lint forbid `setState`. |
| BLoC only | `flutter_bloc` + `equatable` / `freezed`. |
| Centralized theming | `AppTheme` + tokens (`AppColors`, `AppTypography`, `AppRadii`, `AppShadows`, `AppSpacing`). |
| Every widget responsive | `flutter_screenutil` design size **1080×1920** + `LayoutBuilder` for board. |
| Clean architecture | Feature-first: `data` / `domain` / `presentation` + shared `core`. |
| Assets generation | `flutter_gen` — never raw string paths. |

---

## Architecture

```mermaid
flowchart TB
  subgraph presentation [Presentation]
    Pages[Pages and Dialogs]
    Widgets[Responsive Widgets]
    Blocs[Cubits and Blocs]
  end
  subgraph domain [Domain]
    Entities[Entities]
    Usecases[Use Cases]
    Repos[Repository Interfaces]
  end
  subgraph data [Data]
    LocalDS[Local Data Sources]
    LevelJson[Level JSON Assets]
    Models[DTOs and Mappers]
  end
  Pages --> Blocs
  Widgets --> Blocs
  Blocs --> Usecases
  Usecases --> Repos
  Repos --> LocalDS
  LocalDS --> LevelJson
  LocalDS --> Hive[(Hive Progress)]
```

### Folder structure

```
lib/
  main.dart
  app.dart
  injection.dart
  core/
    theme/
    responsive/
    router/
    constants/
    extensions/
    widgets/
    errors/
  features/
    splash/
    home/
    level_select/
    gameplay/
    boosters/
    settings/
    shop/
    events/
    progress/
    audio/
  gen/
assets/
  images/
  levels/
  audio/
  fonts/
docs/
```

### Key packages

- `flutter_bloc`, `equatable` / `freezed`, `json_serializable`
- `get_it` + `injectable`
- `go_router`
- `flutter_screenutil`
- `hive_ce` / `shared_preferences`
- `flutter_gen_runner`, `build_runner`
- `audioplayers`

---

## Navigation flow

```mermaid
flowchart TD
  Splash[SplashScreen] --> Home[HomeScreen]
  Home --> LevelSelect[LevelSelectScreen]
  Home --> Settings[SettingsSheet]
  Home --> Shop[ShopScreen]
  Home --> Events[EventsHubScreen]
  LevelSelect --> Gameplay[GameplayScreen]
  Gameplay --> Pause[PauseOverlay]
  Gameplay --> Win[LevelCompleteOverlay]
  Win --> AdMock[MockInterstitial]
  AdMock --> LevelSelect
  Win --> Next[Next Level Gameplay]
  Events --> Spin[SpinWheelScreen]
  Pause --> Home
  Pause --> Gameplay
```

### Routes

| Path | Screen |
|------|--------|
| `/splash` | Splash |
| `/home` | Home |
| `/levels` | Level select |
| `/play/:levelId` | Gameplay |
| `/shop` | Shop |
| `/events` | Events hub |
| `/events/spin` | Lucky spin |
| `/settings` | Settings |

---


---

## Wireframes (detailed)

Full per-screen build specs (Y positions, widget files, Blocs, drag rules):

**→ [docs/WIREFRAMES.md](WIREFRAMES.md)**

Also in Cursor plan: `.cursor/plans/fluffy_drop_final_2209d505.plan.md` section 5.


## Screen wireframes (summary — see WIREFRAMES.md)

Design canvas: **1080 × 1920**.

### 1) SplashScreen

```
┌─────────────────────────┐
│     lab BG (full bleed) │
│      [FLUFFY DROP]      │
│       logo composite    │
│    loading bar / dots   │
└─────────────────────────┘
```

### 2) HomeScreen

```
┌─────────────────────────┐
│ ⚙        coins 🪙 N     │
│      logo + mascot      │
│     [  PLAY ▶  ]        │
│     [ LEVELS ]          │
│  [Shop] [Events]        │
└─────────────────────────┘
```

### 3) LevelSelectScreen

```
┌─────────────────────────┐
│ ← Levels        🪙 N    │
│  grid of level nodes    │
│  locked / unlocked      │
└─────────────────────────┘
```

### 4) GameplayScreen

```
┌─────────────────────────┐
│ ✕  Lv.12      💡 🧲 🦾  │
│      ┌─ queue ─┐        │
│   ┌──┤ board   ├──┐     │
│ q │  │ wells + │  │ q   │
│   └──┤ fluffies├──┘     │
│      └─ queue ─┘        │
└─────────────────────────┘
```

### 5) PauseOverlay / 6) LevelCompleteOverlay / 7) Settings / 8) Shop / 9) Events / 10) Spin

See full acceptance criteria below. Include Pause, Win (+ mock ad), Settings toggles, Shop stubs, Events hub (ss6), Spin wheel.

---

## Gameplay domain model

```dart
enum FluffyColor { yellow, pink, blue, green, purple, red, orange, white, cyan }

class GridPos { int r, c; }

class Well {
  String id;
  FluffyColor color;
  List<GridPos> shape;
  GridPos origin;
  int capacity;
  int filled;
}

class Fluffy {
  String id;
  FluffyColor color;
  GridPos? cell;
  String? queueId;
}

class BoardQueue {
  String id;
  Direction edge;
  int index;
  List<Fluffy> fluffies;
  int badgeCount;
}

class LevelConfig {
  int id;
  int rows, cols;
  List<Well> wells;
  List<Fluffy> fluffies;
  List<BoardQueue> queues;
  List<SpecialTile> specials;
  List<GridPos> blocked;
}
```

### Movement rules

1. `TryMoveWell` — translate polyomino if valid; fluffies enter matching wells.
2. `AbsorbFluffies` — same color overlap → fill well, remove fluffy.
3. `ClearWellIfFull` — `filled >= capacity` → remove well.
4. `CheckWin` — no fluffies left.
5. No continuous gravity physics.

**Content:** 500 levels (tutorial→expert). See final plan + LEVELS bands.

---

## Theme tokens

| Token | Approx | Use |
|-------|--------|-----|
| `bgLabDeep` | `#1A2A5A` | splash/home |
| `boardFrame` | `#7EC8F5` | board border |
| `boardFill` | `#D8E6F0` | grid |
| `bannerBlue` | `#2B7FFF` | CTAs |
| `bannerYellowStroke` | `#FFD54A` | CTA stroke |
| `coinGold` | `#FFC107` | economy |
| Font | Fredoka / Nunito | titles |

---

## BLoC map

| Bloc/Cubit | Responsibility |
|------------|----------------|
| `SplashCubit` | boot |
| `HomeCubit` | CTA / last level |
| `LevelSelectCubit` | unlock map |
| `GameplayBloc` | board simulation |
| `BoosterCubit` | inventory |
| `ProgressCubit` | level, coins |
| `SettingsCubit` | audio/haptics |
| `ShopCubit` | catalog |
| `EventsCubit` / `SpinCubit` | events |
| `AudioCubit` | BGM/SFX |

---

## Assets pipeline

```
assets/images/
  characters/
  ui/
  boards/
  backgrounds/
  logo/
  events/
assets/levels/
assets/audio/
assets/fonts/
```

Use `Assets.images...` from `flutter_gen` only.

---

## Implementation phases

### Phase 0 — Foundation
Deps, DI, router, theme, ScreenUtil, flutter_gen, setState lint ban.

### Phase 1 — Shell screens
Splash, Home, Level Select, Settings.

### Phase 2 — Board engine
Domain + GameplayBloc + renderer + levels 1–5.

### Phase 3 — Levels + boosters
Levels 6–50, Magnet/Claw, Pause/Win, Hive progress.

### Phase 4 — Meta
Shop, Events, Spin, mock interstitial, audio.

### Phase 5 — Pixel QA + docs
Golden tests vs screenshots; keep this docs set updated.

---

## Defaults locked

- Project: `/Users/naseerahmed/Projects/fluffy_drop`
- **500** verified levels (easy → expert)
- Mock ads + stub IAP
- Original generated assets
- Flutter + BLoC board (not Flame)
- Portrait Android/iOS

---

## Acceptance criteria

1. Splash/home matches lab + multicolor logo treatment
2. Gameplay board frame, wells, badges, queues match screenshot language
3. Drag well → absorb fluffies with soft motion; magnet matches ss5
4. No `setState` in `lib/`
5. All colors/typography from theme tokens
6. Readable on 5" and 10" screens
7. Assets only via `flutter_gen`
8. Progress survives restart
