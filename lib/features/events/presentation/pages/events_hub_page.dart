import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/events/presentation/cubit/events_cubit.dart';
import 'package:fluffy_drop/features/events/presentation/widgets/event_polaroid_card.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class EventsHubPage extends StatelessWidget {
  const EventsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EventsCubit>(),
      child: const _EventsHubBody(),
    );
  }
}

class _EventsHubBody extends StatelessWidget {
  const _EventsHubBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppScaffoldBg(
      useRoomBlur: true,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      SizedBox(width: 16.w),
                      Text(
                        'Events',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 56.sp,
                          color: colors.textWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 720.w,
                      height: 720.h,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Transform.translate(
                            offset: Offset(-120.w, -200.h),
                            child: EventPolaroidCard(
                              image: Assets.images.events.polaroid1,
                              rotationDegrees: -8,
                              onTap: () => context
                                  .read<EventsCubit>()
                                  .select(0),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(100.w, -80.h),
                            child: EventPolaroidCard(
                              image: Assets.images.events.polaroid2,
                              rotationDegrees: 6,
                              onTap: () => context
                                  .read<EventsCubit>()
                                  .select(1),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(-80.w, 120.h),
                            child: EventPolaroidCard(
                              image: Assets.images.events.polaroid3,
                              rotationDegrees: -4,
                              onTap: () => context
                                  .read<EventsCubit>()
                                  .select(2),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(140.w, 200.h),
                            child: EventPolaroidCard(
                              image: Assets.images.events.polaroid4,
                              rotationDegrees: 10,
                              onTap: () => context.push(AppRoutes.spin),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 280.h),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 280.h,
                child: CustomPaint(
                  painter: _EventsBannerPainter(color: colors.bannerBlue),
                  child: Align(
                    alignment: Alignment(0, 0.35),
                    child: Text(
                      'EXCITING EVENTS',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 64.sp,
                        color: colors.textWhite,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventsBannerPainter extends CustomPainter {
  const _EventsBannerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.15,
        size.width,
        size.height * 0.35,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EventsBannerPainter oldDelegate) {
    return oldDelegate.color != color;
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
