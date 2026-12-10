import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/features/splash/presentation/widgets/splash_brand_section.dart';
import 'package:vgreen_mobile/features/splash/presentation/widgets/splash_progress_section.dart';

/// Initial splash screen displayed while the app initializes.
class SplashPage extends StatefulWidget {
  const SplashPage({
    this.nextPageBuilder,
    this.resolveNextPage,
    this.duration = const Duration(milliseconds: 2200),
    super.key,
  }) : assert(
         nextPageBuilder != null || resolveNextPage != null,
         'Either nextPageBuilder or resolveNextPage must be provided.',
       );

  /// Synchronous builder for the destination page shown after the splash finishes.
  final WidgetBuilder? nextPageBuilder;

  /// Asynchronous resolver for the destination page (e.g. checking auth/onboarding).
  final Future<WidgetBuilder> Function()? resolveNextPage;

  /// How long the splash screen stays visible before navigating.
  final Duration duration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _progressAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutBack),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    );

    _entryController.forward();
    _progressController.forward();

    final resolveNextPage = widget.resolveNextPage;
    if (resolveNextPage != null) {
      unawaited(_waitAndNavigate(resolveNextPage));
    } else {
      _navigationTimer = Timer(widget.duration, () {
        final builder = widget.nextPageBuilder;
        if (builder != null) {
          _navigateWithBuilder(builder);
        }
      });
    }
  }

  Future<void> _waitAndNavigate(
    Future<WidgetBuilder> Function() resolveNextPage,
  ) async {
    final results = await Future.wait<Object?>([
      Future<void>.delayed(widget.duration),
      resolveNextPage(),
    ]);
    final builder = results[1] as WidgetBuilder;
    _navigateWithBuilder(builder);
  }

  void _navigateWithBuilder(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entryController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: SplashBrandSection(
                  fadeAnimation: _fadeAnimation,
                  scaleAnimation: _scaleAnimation,
                  pulseAnimation: _pulseController,
                ),
              ),
              const Spacer(),
              SplashProgressSection(progressAnimation: _progressAnimation),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
