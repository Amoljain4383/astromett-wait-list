import 'package:material_ui/material_ui.dart';
import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../constants/app_spacing.dart';
import '../theme/app_typography.dart';
import 'responsive_container.dart';

/// Footer shared across Home, Privacy Policy, and Terms & Conditions pages.
class AstromettFooter extends StatelessWidget {
  const AstromettFooter({
    super.key,
    required this.currentRoute,
    required this.onNavigateRoute,
  });

  final String currentRoute;
  final void Function(String route) onNavigateRoute;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= AppSpacing.breakpointSm;

    final brandBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Image.asset(
                AppAssets.logo,
                width: 24,
                height: 24,
                fit: BoxFit.contain,
                semanticLabel: 'ASTROMETT logo',
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ASTROMETT',
              style: AppTypography.headlineTitleMd(
                color: AppColors.onSurface,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'A new way to connect, guided by the stars.',
          style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
        ),
      ],
    );

    final linksBlock = Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            _FooterLink(
              label: 'Privacy Policy',
              isActive: currentRoute == AppRoutes.privacyPolicy,
              onTap: () => onNavigateRoute(AppRoutes.privacyPolicy),
            ),
            _FooterLink(
              label: 'Terms & Conditions',
              isActive: currentRoute == AppRoutes.termsAndConditions,
              onTap: () => onNavigateRoute(AppRoutes.termsAndConditions),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '© 2026 ASTROMETT. All rights reserved.',
          style: AppTypography.labelSm(color: AppColors.onSurfaceVariant),
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: ResponsiveContainer(
        child: isWide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(child: brandBlock),
                  const SizedBox(width: AppSpacing.gutterLg),
                  linksBlock,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  brandBlock,
                  const SizedBox(height: AppSpacing.gutterLg),
                  linksBlock,
                ],
              ),
      ),
    );
  }
}

class _FooterLink extends StatefulWidget {
  const _FooterLink({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = (widget.isActive || _isHovered)
        ? AppColors.primary
        : AppColors.onSurfaceVariant;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: AnimatedDefaultTextStyle(
            duration: AppSpacing.stateChangeDuration,
            style: AppTypography.labelLg(color: color),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
