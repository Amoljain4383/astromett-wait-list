import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/astromett_footer.dart';
import '../../../core/widgets/astromett_navbar.dart';
import '../../../core/widgets/responsive_container.dart';

/// Shared page shell for Privacy Policy and Terms & Conditions screens.
class LegalPageLayout extends StatelessWidget {
  const LegalPageLayout({
    super.key,
    required this.currentRoute,
    required this.lastUpdated,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String currentRoute;
  final String lastUpdated;
  final String title;
  final String subtitle;
  final List<Widget> sections;

  void _navigateHome(BuildContext context, [HomeSectionTarget? target]) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
      arguments: target,
    );
  }

  void _navigateRoute(BuildContext context, String route) {
    if (route == currentRoute) return;
    if (route == AppRoutes.home) {
      _navigateHome(context, HomeSectionTarget.top);
      return;
    }
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMdUp = screenWidth >= AppSpacing.breakpointMd;
    final cardPadding =
        isMdUp ? AppSpacing.gutterXl : AppSpacing.gutterLg;

    return Scaffold(
      body: Column(
        children: [
          AstromettNavbar(
            onBrandTap: () => _navigateHome(context, HomeSectionTarget.top),
            onHowItWorksTap: () =>
                _navigateHome(context, HomeSectionTarget.howItWorks),
            onAboutTap: () => _navigateHome(context, HomeSectionTarget.about),
            onJoinWaitlistTap: () =>
                _navigateHome(context, HomeSectionTarget.waitlistForm),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.surfaceContainerLow.withValues(alpha: 0.6),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.section,
                    ),
                    child: ResponsiveContainer(
                      maxWidth: AppSpacing.maxWidthNarrow,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastUpdated,
                            style: AppTypography.labelSm(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            title,
                            style: isMdUp
                                ? AppTypography.headlineLg(
                                    color: AppColors.onSurface,
                                  )
                                : AppTypography.headlineLgMobile(
                                    color: AppColors.onSurface,
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            subtitle,
                            style: AppTypography.bodyMd(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusXl),
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            padding: EdgeInsets.all(cardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < sections.length; i++) ...[
                                  sections[i],
                                  if (i < sections.length - 1)
                                    const SizedBox(
                                      height: AppSpacing.gutterLg,
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AstromettFooter(
                    currentRoute: currentRoute,
                    onNavigateRoute: (route) =>
                        _navigateRoute(context, route),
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

/// Reusable numbered section inside legal documents.
class LegalSectionBlock extends StatelessWidget {
  const LegalSectionBlock({
    super.key,
    required this.heading,
    required this.children,
  });

  final String heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: AppTypography.headlineTitleLg(color: AppColors.onSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Standard paragraph inside a legal section.
class LegalParagraph extends StatelessWidget {
  const LegalParagraph(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
    );
  }
}

/// Bullet point with bold lead-in label used in Privacy Policy section 2.
class LegalBulletItem extends StatelessWidget {
  const LegalBulletItem({
    super.key,
    required this.leadIn,
    required this.body,
  });

  final String leadIn;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9, right: 10),
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
                children: [
                  TextSpan(
                    text: leadIn,
                    style: AppTypography.bodyMd(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: ' $body'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contact paragraph with a clickable `mailto:connect@Astromett.com` link.
class LegalContactParagraph extends StatefulWidget {
  const LegalContactParagraph({
    super.key,
    required this.prefixText,
    this.email = 'connect@Astromett.com',
  });

  final String prefixText;
  final String email;

  @override
  State<LegalContactParagraph> createState() => _LegalContactParagraphState();
}

class _LegalContactParagraphState extends State<LegalContactParagraph> {
  late final TapGestureRecognizer _tapRecognizer;

  @override
  void initState() {
    super.initState();
    _tapRecognizer = TapGestureRecognizer()..onTap = _launchEmail;
  }

  @override
  void dispose() {
    _tapRecognizer.dispose();
    super.dispose();
  }

  Future<void> _launchEmail() async {
    final uri = Uri(scheme: 'mailto', path: widget.email);
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
        children: [
          TextSpan(text: widget.prefixText),
          TextSpan(
            text: widget.email,
            recognizer: _tapRecognizer,
            style: AppTypography.bodyMd(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ).copyWith(decoration: TextDecoration.underline),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
