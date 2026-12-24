import 'package:flutter/material.dart';

import '../../core/constants/app_images.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_image.dart';
import '../home/main_shell.dart';
import '../onboarding/onboarding_screen.dart';

/// Reveals the wordmark with a left-to-right wipe (rather than a fade or a
/// scale bounce) and draws an accent underline beneath it — deliberately a
/// different technique from the icon-scale/background-iris splash used
/// elsewhere, so the two brands don't feel like the same template.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _wipe;
  late final Animation<double> _lift;
  late final Animation<double> _underline;

  static const Duration _animationDuration = Duration(milliseconds: 1600);
  static const Duration _holdBeforeNavigating = Duration(milliseconds: 2200);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _animationDuration);

    _wipe = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.easeInOutCubic),
    );
    _lift = Tween<double>(begin: 14, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );
    _underline = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic),
    );

    _controller.forward();
    _navigateWhenReady();
  }

  Future<void> _navigateWhenReady() async {
    final accessTokenFuture = SecureStorageService.readAccessToken();
    await Future.delayed(_holdBeforeNavigating);
    if (!mounted) return;

    final accessToken = await accessTokenFuture;
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => accessToken != null ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _lift.value),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRect(
                    clipper: _WipeClipper(_wipe.value),
                    child: AppImage(
                      AppImages.logo,
                      height: context.scale(56),
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: context.scale(14)),
                  SizedBox(
                    width: context.scale(120),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _underline.value,
                      child: Container(
                        height: context.scale(3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Clips to a rect that grows from the left edge — the logo appears to be
/// drawn on, rather than fading or scaling in.
class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(covariant _WipeClipper oldClipper) => oldClipper.fraction != fraction;
}
