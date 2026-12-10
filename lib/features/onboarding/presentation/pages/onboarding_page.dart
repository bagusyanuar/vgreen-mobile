import 'package:material_ui/material_ui.dart';

import 'package:vgreen_mobile/core/theme/bento_tokens.dart';
import 'package:vgreen_mobile/shared/widgets/g_button.dart';
import 'package:vgreen_mobile/features/onboarding/domain/entities/onboarding_slide.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/widgets/onboarding_dots_indicator.dart';
import 'package:vgreen_mobile/features/onboarding/presentation/widgets/onboarding_slide_card.dart';

/// Branding carousel shown after the splash screen before login.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    required this.nextPageBuilder,
    this.onCompleted,
    super.key,
  });

  /// Builder for the destination page (LoginPage) when onboarding completes.
  final WidgetBuilder nextPageBuilder;

  /// Optional callback invoked when the user finishes or skips onboarding.
  final Future<void> Function()? onCompleted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const List<OnboardingSlide> _slides = [
    OnboardingSlide(
      id: 'mapping',
      badge: 'Pemetaan Lokasi EV',
      title: 'Petakan Titik Charging Motor & Mobil Listrik',
      description: 'Catat koordinat, jenis konektor, dan kapasitas daya stasiun charging di seluruh Indonesia secara akurat.',
      metricLabel: 'Cakupan Survei',
      metricValue: 'Motor & Mobil EV',
    ),
    OnboardingSlide(
      id: 'lifecycle',
      badge: 'Monitoring Siklus Penuh',
      title: 'Pantau dari Konstruksi hingga Maintenance',
      description: 'Ikuti progres pembangunan fasilitas, status operasional harian, serta jadwal perawatan di lapangan.',
      metricLabel: 'Status Siklus',
      metricValue: 'Konstruksi → Aktif',
    ),
    OnboardingSlide(
      id: 'bento',
      badge: 'Siap Kerja di Lapangan',
      title: 'Input Survei Cepat dengan Tampilan Terstruktur',
      description: 'Dirancang untuk petugas survei lapangan agar pencatatan data tetap ringkas, jelas, dan mudah dibaca.',
      metricLabel: 'Workflow',
      metricValue: 'Cepat & Rapi',
    ),
  ];

  late final PageController _pageController;
  int _currentIndex = 0;

  bool get _isLastSlide => _currentIndex == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToNextPage() async {
    await widget.onCompleted?.call();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: widget.nextPageBuilder));
  }

  void _handlePrimaryAction() {
    if (_isLastSlide) {
      _goToNextPage();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BentoTokens.screenPadding),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'vgreen',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  if (!_isLastSlide)
                    GButton(
                      label: 'Lewati',
                      variant: GButtonVariant.text,
                      size: GButtonSize.small,
                      isFullWidth: false,
                      onPressed: _goToNextPage,
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return OnboardingSlideCard(slide: _slides[index]);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OnboardingDotsIndicator(
                    count: _slides.length,
                    currentIndex: _currentIndex,
                  ),
                  GButton(
                    label: _isLastSlide ? 'Masuk' : 'Lanjut',
                    size: GButtonSize.medium,
                    isFullWidth: false,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(128, 48),
                    ),
                    onPressed: _handlePrimaryAction,
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
