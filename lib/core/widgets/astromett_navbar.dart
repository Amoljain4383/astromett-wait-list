import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../theme/app_typography.dart';
import 'primary_pill_button.dart';
import 'responsive_container.dart';

/// Sticky top navigation bar shared across Home, Privacy Policy, and Terms pages.
class AstromettNavbar extends StatelessWidget {
  const AstromettNavbar({
    super.key,
    required this.onBrandTap,
    required this.onHowItWorksTap,
    required this.onAboutTap,
    required this.onJoinWaitlistTap,
  });

  final VoidCallback onBrandTap;
  final VoidCallback onHowItWorksTap;
  final VoidCallback onAboutTap;
  final VoidCallback onJoinWaitlistTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showCenterLinks = screenWidth >= AppSpacing.breakpointSm;
    final isCompactMobile = screenWidth < 380.0;
    final horizontalMargin =
        isCompactMobile ? AppSpacing.gutterMd : AppSpacing.pageMargin;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.95),
            border: Border(
              bottom: BorderSide(
                color: AppColors.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
          child: ResponsiveContainer(
            padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: _BrandButton(
                    onTap: onBrandTap,
                    compact: isCompactMobile,
                  ),
                ),
                if (showCenterLinks) ...[
                  const SizedBox(width: AppSpacing.gutterLg),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NavLink(
                        label: 'How It Works',
                        onTap: onHowItWorksTap,
                      ),
                      const SizedBox(width: AppSpacing.gutterXl),
                      _NavLink(
                        label: 'About',
                        onTap: onAboutTap,
                      ),
                    ],
                  ),
                ],
                SizedBox(
                  width: isCompactMobile
                      ? AppSpacing.gutterSm
                      : AppSpacing.gutterMd,
                ),
                Flexible(
                  flex: 0,
                  child: PrimaryPillButton(
                    label: 'Join Waitlist',
                    minHeight: 40,
                    horizontalPadding: isCompactMobile ? 14 : 20,
                    verticalPadding: 10,
                    onPressed: onJoinWaitlistTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandButton extends StatelessWidget {
  const _BrandButton({
    required this.onTap,
    this.compact = false,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  AppAssets.logo,
                  width: compact ? 28 : 32,
                  height: compact ? 28 : 32,
                  fit: BoxFit.contain,
                  semanticLabel: 'ASTROMETT logo',
                ),
              ),
              SizedBox(width: compact ? 6 : 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ASTROMETT',
                    maxLines: 1,
                    style: AppTypography.headlineTitleMd(
                      color: AppColors.onSurface,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: AnimatedDefaultTextStyle(
            duration: AppSpacing.stateChangeDuration,
            style: AppTypography.labelLg(
              color: _isHovered
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
