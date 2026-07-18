import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:fluffy_drop/features/boosters/presentation/cubit/booster_cubit.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/game_session_datasource.dart';
import 'package:fluffy_drop/features/gameplay/domain/repositories/level_repository.dart';
import 'package:fluffy_drop/features/gameplay/presentation/bloc/gameplay_bloc.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/game_board_view.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/game_hud.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/color_quota_bar.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/level_complete_overlay.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/level_failed_overlay.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/pause_overlay.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/tutorial_hand_overlay.dart';
import 'package:fluffy_drop/features/home/presentation/cubit/home_cubit.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class GameplayPage extends StatelessWidget {
  const GameplayPage({super.key, required this.levelId});

  final int levelId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GameplayBloc(
            levelRepository: getIt<LevelRepository>(),
            session: getIt<GameSessionDatasource>(),
          )..add(LoadLevel(levelId)),
        ),
        BlocProvider.value(value: getIt<BoosterCubit>()),
      ],
      child: _GameplayView(levelId: levelId),
    );
  }
}

class _GameplayView extends StatelessWidget {
  const _GameplayView({required this.levelId});

  final int levelId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<GameplayBloc, GameplayState>(
          listenWhen: (p, c) =>
              c is GameplayPlaying && (c.lastAbsorbed > 0 || c.lastCleared),
          listener: (context, state) {
            if (state is GameplayPlaying) {
              final audio = getIt<AudioCubit>();
              if (state.lastAbsorbed > 0) audio.absorb();
              if (state.lastCleared) audio.clear();
            }
          },
        ),
        BlocListener<GameplayBloc, GameplayState>(
          listenWhen: (p, c) => c is GameplayWon && p is! GameplayWon,
          listener: (context, state) async {
            if (state is GameplayWon) {
              getIt<AudioCubit>().win();
              await getIt<ProgressCubit>().clearLevel(
                state.levelId,
                difficulty: state.difficulty,
              );
              getIt<HomeCubit>().refresh();
            }
          },
        ),
        BlocListener<GameplayBloc, GameplayState>(
          listenWhen: (p, c) =>
              (c is GameplayFailed && p is! GameplayFailed) ||
              (c is GameplayPlaying && p is GameplayLoading),
          listener: (context, state) {
            getIt<HomeCubit>().refresh();
          },
        ),
      ],
      child: BlocBuilder<GameplayBloc, GameplayState>(
        builder: (context, state) {
          return AppScaffoldBg(
            useRoomBlur: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (state is GameplayLoading || state is GameplayInitial)
                  const Center(child: CircularProgressIndicator()),
                if (state is GameplayPlaying ||
                    state is GameplayPaused ||
                    state is GameplayWon ||
                    state is GameplayFailed)
                  _buildPlaySurface(context, state),
                if (state is GameplayPlaying ||
                    state is GameplayPaused ||
                    state is GameplayWon ||
                    state is GameplayFailed)
                  FloatingGameHud(
                    levelId: levelId,
                    onPause: () =>
                        context.read<GameplayBloc>().add(const PauseGame()),
                    onHint: () {
                      getIt<AudioCubit>().tap();
                      context.read<GameplayBloc>().add(const UseHint());
                    },
                    onMagnet: () {
                      final board = switch (state) {
                        GameplayPlaying(:final board) => board,
                        GameplayPaused(:final board) => board,
                        GameplayWon(:final board) => board,
                        GameplayFailed(:final board) => board,
                        _ => null,
                      };
                      final well =
                          board != null && board.wells.isNotEmpty
                              ? board.wells.first.id
                              : null;
                      if (well == null) return;
                      getIt<ProgressCubit>().consumeMagnet().then((ok) {
                        if (ok && context.mounted) {
                          context
                              .read<GameplayBloc>()
                              .add(UseBoosterMagnet(well));
                        }
                      });
                    },
                    onClaw: () {
                      final board = switch (state) {
                        GameplayPlaying(:final board) => board,
                        GameplayPaused(:final board) => board,
                        GameplayWon(:final board) => board,
                        GameplayFailed(:final board) => board,
                        _ => null,
                      };
                      if (board == null) return;
                      final well =
                          board.wells.isNotEmpty ? board.wells.first.id : null;
                      final fluffy = board.fluffies.isNotEmpty
                          ? board.fluffies.first.id
                          : null;
                      if (well == null || fluffy == null) return;
                      getIt<ProgressCubit>().consumeClaw().then((ok) {
                        if (ok && context.mounted) {
                          context
                              .read<GameplayBloc>()
                              .add(UseBoosterClaw(fluffy, well));
                        }
                      });
                    },
                  ),
                if (state is GameplayPaused)
                  PauseOverlay(
                    onResume: () =>
                        context.read<GameplayBloc>().add(const ResumeGame()),
                    onRestart: () =>
                        context.read<GameplayBloc>().add(const RestartLevel()),
                    onHome: () {
                      getIt<HomeCubit>().refresh();
                      context.go(AppRoutes.home);
                    },
                  ),
                if (state is GameplayWon)
                  LevelCompleteOverlay(
                    coinsEarned: state.coinsEarned,
                    onNext: () {
                      final next = state.levelId + 1;
                      if (next <= AppConstants.totalLevels) {
                        context.pushReplacement(AppRoutes.playPath(next));
                      } else {
                        context.go(AppRoutes.levels);
                      }
                    },
                    onLevels: () => context.go(AppRoutes.levels),
                  ),
                if (state is GameplayFailed)
                  LevelFailedOverlay(
                    onRetry: () =>
                        context.read<GameplayBloc>().add(const RestartLevel()),
                    onHome: () {
                      getIt<HomeCubit>().refresh();
                      context.go(AppRoutes.home);
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaySurface(BuildContext context, GameplayState state) {
    final board = switch (state) {
      GameplayPlaying(:final board) => board,
      GameplayPaused(:final board) => board,
      GameplayWon(:final board) => board,
      GameplayFailed(:final board) => board,
      _ => null,
    };
    if (board == null) return const SizedBox.shrink();
    final activeWellId = state is GameplayPlaying ? state.activeWellId : null;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-screen board camera (fills viewport).
        Padding(
          padding: const EdgeInsets.only(bottom: 96),
          child: GameBoardView(
            board: board,
            activeWellId: activeWellId,
            onDragStart: (id) =>
                context.read<GameplayBloc>().add(DragWellStart(id)),
            onDragUpdate: (dr, dc) => context
                .read<GameplayBloc>()
                .add(DragWellUpdate(deltaRows: dr, deltaCols: dc)),
            onDragEnd: () =>
                context.read<GameplayBloc>().add(const DragWellEnd()),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ColorQuotaBar(board: board),
        ),
        if (levelId <= 2)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 120,
            child: TutorialHandOverlay(),
          ),
      ],
    );
  }
}
