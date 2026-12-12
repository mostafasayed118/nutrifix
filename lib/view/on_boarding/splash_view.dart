import 'dart:async';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 700), () async {
      FlutterNativeSplash.remove();
      if (!mounted) return;
      bool isVisited = ref
              .read(storageProvider)
              .getRaw(AppConstants.onBoardingkey) as bool? ??
          false;
      var route = isVisited ? AppRoutes.login : AppRoutes.started;
      if (LocalAuth.hasSession) {
        route = AppRoutes.mainTab;
        try {
          final verified = await ref
              .read(authenticationRepositoryProvider)
              .refreshEmailVerification();
          if (!mounted) return;
          if (!verified) {
            route = AppRoutes.login;
          }
        } catch (error) {
          AppLogger.error('SplashScreen.verifySession', error);
        }
      }
      if (!mounted) return;
      AppRoutes.replace(context, route);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final logoSize = mediaQuery.size.width * 0.6;

    return Scaffold(
      backgroundColor: context.appColors.splash,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Image.asset(
            AppAssets.logoSplash,
            width: logoSize,
            height: logoSize,
          ),
        ),
      ),
    );
  }
}
