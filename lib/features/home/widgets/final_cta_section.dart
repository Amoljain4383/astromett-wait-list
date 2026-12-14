import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_pill_button.dart';
import '../../../core/widgets/responsive_container.dart';

/// Final CTA / About section (`#about`) matching `home.html`.
class FinalCtaSection extends StatelessWidget {
  const FinalCtaSection({
    super.key,
    required this.onJoinWaitlistTap,
  });

  final VoidCallback onJoinWaitlistTap;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMdUp = screenWidth >= AppSpacing.breakpointMd;
    final verticalPadding = isMdUp ? 96.0 : 64.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withValues(alpha: 0.6),
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: ResponsiveContainer(
        maxWidth: AppSpacing.maxWidthNarrow,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin,
          vertical: verticalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Your cosmic connection starts here.',
              textAlign: TextAlign.center,
              style: isMdUp
                  ? AppTypography.headlineLg(color: AppColors.onSurface)
                  : AppTypography.headlineLgMobile(color: AppColors.onSurface),
            ),
            const SizedBox(height: 20),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 512),
              child: Text(
                'Be part of the first generation discovering a different way to connect.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyLg(color: AppColors.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryPillButton(
              label: 'Join the Waitlist',
              horizontalPadding: 32,
              verticalPadding: 14,
              onPressed: onJoinWaitlistTap,
            ),
          ],
        ),
      ),
    );
  }
}
