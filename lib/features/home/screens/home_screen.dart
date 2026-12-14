import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/astromett_footer.dart';
import '../../../core/widgets/astromett_navbar.dart';
import '../../waitlist/services/waitlist_service.dart';
import '../widgets/early_access_benefit_section.dart';
import '../widgets/final_cta_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/how_it_works_section.dart';

/// Main Astromett pre-launch landing page recreating all sections of `home.html`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.initialTarget,
    this.waitlistService,
  });

  final HomeSectionTarget? initialTarget;
  final WaitlistService? waitlistService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _waitlistFormKey = GlobalKey();
  final _howItWorksKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _fullNameFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.initialTarget != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToTarget(widget.initialTarget!);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fullNameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _scrollToTarget(HomeSectionTarget target) async {
    if (!mounted) return;
    switch (target) {
      case HomeSectionTarget.top:
        if (_scrollController.hasClients) {
          await _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      case HomeSectionTarget.waitlistForm:
        await _ensureSectionVisible(
          _waitlistFormKey,
          alignment: 0.25,
        );
        if (mounted) {
          _fullNameFocusNode.requestFocus();
        }
      case HomeSectionTarget.howItWorks:
        await _ensureSectionVisible(_howItWorksKey, alignment: 0.0);
      case HomeSectionTarget.about:
        await _ensureSectionVisible(_aboutKey, alignment: 0.0);
    }
  }

  Future<void> _ensureSectionVisible(
    GlobalKey key, {
    required double alignment,
  }) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: alignment,
    );
  }

  void _navigateToRoute(String route) {
    if (route == AppRoutes.home) {
      _scrollToTarget(HomeSectionTarget.top);
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AstromettNavbar(
            onBrandTap: () => _scrollToTarget(HomeSectionTarget.top),
            onHowItWorksTap: () =>
                _scrollToTarget(HomeSectionTarget.howItWorks),
            onAboutTap: () => _scrollToTarget(HomeSectionTarget.about),
            onJoinWaitlistTap: () =>
                _scrollToTarget(HomeSectionTarget.waitlistForm),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroSection(
                    waitlistFormKey: _waitlistFormKey,
                    fullNameFocusNode: _fullNameFocusNode,
                    waitlistService: widget.waitlistService,
                  ),
                  KeyedSubtree(
                    key: _howItWorksKey,
                    child: const HowItWorksSection(),
                  ),
                  const EarlyAccessBenefitSection(),
                  KeyedSubtree(
                    key: _aboutKey,
                    child: FinalCtaSection(
                      onJoinWaitlistTap: () =>
                          _scrollToTarget(HomeSectionTarget.waitlistForm),
                    ),
                  ),
                  AstromettFooter(
                    currentRoute: AppRoutes.home,
                    onNavigateRoute: _navigateToRoute,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
