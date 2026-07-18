import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/features/shop/presentation/cubit/shop_cubit.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShopCubit>(),
      child: BlocListener<ShopCubit, ShopState>(
        listenWhen: (previous, current) =>
            current.message != null && current.message != previous.message,
        listener: (context, state) {
          final message = state.message;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          }
        },
        child: const _ShopBody(),
      ),
    );
  }
}

class _ShopBody extends StatelessWidget {
  const _ShopBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppScaffoldBg(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(40.w, 8.h, 40.w, 24.h),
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
                      'Shop',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 56.sp,
                        color: colors.textWhite,
                      ),
                    ),
                  ),
                  BlocBuilder<ProgressCubit, ProgressState>(
                    bloc: getIt<ProgressCubit>(),
                    builder: (context, state) =>
                        CoinChip(coins: state.progress.coins),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 48.w),
                children: [
                  _ShopCard(
                    icon: Assets.images.ui.iconPause,
                    title: 'Remove Ads',
                    subtitle: 'Enjoy ad-free play',
                    priceLabel: '\$2.99',
                    onTap: () => context.read<ShopCubit>().buyRemoveAds(),
                  ),
                  SizedBox(height: 24.h),
                  _ShopCard(
                    icon: Assets.images.ui.coin,
                    title: '500 Coins',
                    subtitle: 'Starter pack',
                    priceLabel: '\$0.99',
                    onTap: () => context.read<ShopCubit>().buyCoins(500),
                  ),
                  SizedBox(height: 24.h),
                  _ShopCard(
                    icon: Assets.images.ui.coin,
                    title: '2,000 Coins',
                    subtitle: 'Value pack',
                    priceLabel: '\$2.99',
                    onTap: () => context.read<ShopCubit>().buyCoins(2000),
                  ),
                  SizedBox(height: 24.h),
                  _ShopCard(
                    icon: Assets.images.ui.coin,
                    title: '10,000 Coins',
                    subtitle: 'Mega pack',
                    priceLabel: '\$9.99',
                    onTap: () => context.read<ShopCubit>().buyCoins(10000),
                  ),
                  SizedBox(height: 24.h),
                  _ShopCard(
                    icon: Assets.images.ui.iconMagnet,
                    title: 'Booster Pack',
                    subtitle: 'Magnet ×3  ·  Claw ×3',
                    priceLabel: '\$1.99',
                    onTap: () => context.read<ShopCubit>().buyBoosterPack(),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.onTap,
  });

  final AssetGenImage icon;
  final String title;
  final String subtitle;
  final String priceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: PanelCard(
        height: 160,
        child: Row(
          children: [
            Image(
              image: icon.provider(),
              width: 96.w,
              height: 96.w,
            ),
            SizedBox(width: 24.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 36.sp,
                      color: colors.bgLabDeep,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w500,
                      fontSize: 28.sp,
                      color: colors.lockedGrey,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: colors.bannerBlue,
                borderRadius: BorderRadius.circular(32.r),
              ),
              child: Text(
                priceLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: 28.sp,
                  color: colors.textWhite,
                ),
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
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 88.w,
        height: 88.w,
        decoration: BoxDecoration(
          color: colors.panelLight.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.arrow_back_ios_new,
          size: 36.sp,
          color: colors.bgLabDeep,
        ),
      ),
    );
  }
}
