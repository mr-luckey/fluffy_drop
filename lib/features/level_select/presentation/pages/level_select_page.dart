import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/level_select/presentation/cubit/level_select_cubit.dart';
import 'package:fluffy_drop/features/level_select/presentation/widgets/level_node.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class LevelSelectPage extends StatelessWidget {
  const LevelSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<LevelSelectCubit>()..refresh(),
      child: const _LevelSelectBody(),
    );
  }
}

class _LevelSelectBody extends StatelessWidget {
  const _LevelSelectBody();

  @override
  Widget build(BuildContext context) {
    final crossAxisCount =
        MediaQuery.sizeOf(context).shortestSide >= 600 ? 8 : 5;

    return AppScaffoldBg(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(40.w, 8.h, 40.w, 0),
              child: Row(
                children: [
                  _BackButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.home);
                      }
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Levels',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 56.sp,
                        color: context.colors.textWhite,
                      ),
                    ),
                  ),
                  BlocBuilder<LevelSelectCubit, LevelSelectState>(
                    builder: (context, state) =>
                        CoinChip(coins: state.coins),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40.h),
            Expanded(
              child: BlocBuilder<LevelSelectCubit, LevelSelectState>(
                builder: (context, state) {
                  return GridView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 48.w,
                      vertical: 16.h,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 24.h,
                      crossAxisSpacing: 24.w,
                      childAspectRatio: 1,
                    ),
                    itemCount: state.nodes.length,
                    itemBuilder: (context, index) {
                      final node = state.nodes[index];
                      return Center(
                        child: LevelNode(
                          node: node,
                          onTap: () => context.push(AppRoutes.playPath(node.id)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: colors.bgLabDeep.withValues(alpha: 0.35),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 88.w,
          height: 88.w,
          child: Icon(
            Icons.arrow_back_ios_new,
            size: 36.sp,
            color: colors.bannerBlue,
          ),
        ),
      ),
    );
  }
}
