import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/responsive_container.dart';

/// "Special Early-Access Benefit" card section matching `home.html`.
class EarlyAccessBenefitSection extends StatelessWidget {
  const EarlyAccessBenefitSection({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMdUp = screenWidth >= AppSpacing.breakpointMd;
    final isLgUp = screenWidth >= AppSpacing.breakpointLg;

    final verticalPadding = isMdUp ? 64.0 : 56.0;
    final cardPadding = isMdUp ? 40.0 : 32.0;

    final leftContent = Column(
      crossAxisAlignment:
          isLgUp ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          'EARLY-ACCESS BENEFIT',
          textAlign: isLgUp ? TextAlign.left : TextAlign.center,
          style: AppTypography.labelSm(
            color: AppColors.secondary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Your Stars Have More to Tell.',
          textAlign: isLgUp ? TextAlign.left : TextAlign.center,
          style: AppTypography.headlineMd(color: AppColors.onSurface),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 576),
          child: Text(
            'Join the ASTROMETT founding community and get complimentary astrological guidance from real astrologers during our early launch, subject to availability.',
            textAlign: isLgUp ? TextAlign.left : TextAlign.center,
            style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ),
      ],
    );

    final bulletList = Container(
      decoration: BoxDecoration(
        border: isLgUp
            ? Border(
                left: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.6),
                ),
              )
            : Border(
                top: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
      ),
      padding: isLgUp
          ? const EdgeInsets.only(left: 40)
          : const EdgeInsets.only(top: 24),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BenefitRow(
            icon: Icons.auto_awesome_outlined,
            iconColor: AppColors.primary,
            text: 'Guidance from real astrologers.',
          ),
          SizedBox(height: 16),
          _BenefitRow(
            icon: Icons.verified_outlined,
            iconColor: AppColors.secondary,
            text: 'Exclusive early-access benefit.',
          ),
          SizedBox(height: 16),
          _BenefitRow(
            icon: Icons.person_outline,
            iconColor: AppColors.primary,
            text: 'A more personal astrology experience.',
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: ResponsiveContainer(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin,
          vertical: verticalPadding,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          padding: EdgeInsets.all(cardPadding),
          child: isLgUp
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 7, child: leftContent),
                    const SizedBox(width: 48),
                    Expanded(flex: 5, child: bulletList),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    leftContent,
                    const SizedBox(height: 32),
                    bulletList,
                  ],
                ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMd(color: AppColors.onSurface),
          ),
        ),
      ],
    );
  }
}
