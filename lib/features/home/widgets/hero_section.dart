import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../waitlist/services/waitlist_service.dart';
import '../../waitlist/widgets/waitlist_form_card.dart';

/// Hero section containing the editorial headline, gradient subcopy,
/// circular celestial map illustration (desktop), and waitlist signup card.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.waitlistFormKey,
    required this.fullNameFocusNode,
    this.waitlistService,
  });

  final GlobalKey waitlistFormKey;
  final FocusNode fullNameFocusNode;
  final WaitlistService? waitlistService;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMdUp = screenWidth >= AppSpacing.breakpointMd;
    final isLgUp = screenWidth >= AppSpacing.breakpointLg;

    final topPadding = isMdUp ? 80.0 : 48.0;
    final bottomPadding = isMdUp ? 96.0 : 64.0;

    final headlineStyle = isMdUp
        ? AppTypography.displayLg(color: AppColors.onSurface)
        : AppTypography.displayLgMobile(color: AppColors.onSurface);

    final leftColumn = Column(
      crossAxisAlignment:
          isLgUp ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (isLgUp) const SizedBox(height: 16),
        Text(
          'Your Stars. Your Connection. Your Story.',
          textAlign: isLgUp ? TextAlign.left : TextAlign.center,
          style: headlineStyle,
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 512),
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.secondary,
                AppColors.cosmicCoral,
              ],
            ).createShader(
              Rect.fromLTWH(0, 0, bounds.width, bounds.height),
            ),
            child: Text(
              'Discover meaningful connections through astrology-powered compatibility.',
              textAlign: isLgUp ? TextAlign.left : TextAlign.center,
              style: AppTypography.bodyLg(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (isLgUp) ...[
          const SizedBox(height: 32),
          Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.ambientShadow,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                AppAssets.celestialMap,
                width: 320,
                height: 320,
                fit: BoxFit.cover,
                semanticLabel:
                    'Celestial solar system map over an open astronomy book',
              ),
            ),
          ),
        ],
      ],
    );

    final formColumn = KeyedSubtree(
      key: waitlistFormKey,
      child: WaitlistFormCard(
        fullNameFocusNode: fullNameFocusNode,
        waitlistService: waitlistService,
      ),
    );

    return ResponsiveContainer(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        topPadding,
        AppSpacing.pageMargin,
        bottomPadding,
      ),
      child: isLgUp
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: leftColumn),
                const SizedBox(width: 48),
                Expanded(child: formColumn),
              ],
            )
          : Column(
              children: [
                leftColumn,
                const SizedBox(height: 40),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxWidthFormCard,
                  ),
                  child: formColumn,
                ),
              ],
            ),
    );
  }
}
