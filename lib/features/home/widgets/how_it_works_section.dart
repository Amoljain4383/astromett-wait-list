import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/responsive_container.dart';

class _HowItWorksItem {
  const _HowItWorksItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
}

/// "How It Works" section detailing the 5 steps from `home.html`.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static const List<_HowItWorksItem> _items = [
    _HowItWorksItem(
      icon: Icons.person_outline,
      iconColor: AppColors.primary,
      title: 'Create Your Profile',
      description: 'Tell us a little about yourself.',
    ),
    _HowItWorksItem(
      icon: Icons.flare_outlined,
      iconColor: AppColors.secondary,
      title: 'Discover Compatibility',
      description: 'Explore connections guided by astrology.',
    ),
    _HowItWorksItem(
      icon: Icons.favorite_border,
      iconColor: AppColors.primary,
      title: 'Connect Meaningfully',
      description: 'Meet people whose energies align with yours.',
    ),
    _HowItWorksItem(
      icon: Icons.auto_awesome_outlined,
      iconColor: AppColors.secondary,
      title: 'Real Astrologer Guidance',
      description: 'Get free guidance from real astrologers.',
    ),
    _HowItWorksItem(
      icon: Icons.redeem_outlined,
      iconColor: AppColors.primary,
      title: 'Astrological Products',
      description:
          'Get astrological products using free tokens or referral tokens.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMdUp = screenWidth >= AppSpacing.breakpointMd;
    final verticalPadding = isMdUp ? 80.0 : 64.0;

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
        child: Column(
          crossAxisAlignment:
              isMdUp ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Text(
              'HOW IT WORKS',
              textAlign: isMdUp ? TextAlign.left : TextAlign.center,
              style: AppTypography.labelSm(
                color: AppColors.secondary,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Simple by design. Guided by alignment.',
              textAlign: isMdUp ? TextAlign.left : TextAlign.center,
              style: AppTypography.headlineMd(color: AppColors.onSurface),
            ),
            const SizedBox(height: 48),
            if (isMdUp) _buildDesktopGrid() else _buildMobileColumn(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopGrid() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _StepTile(item: _items[0], centered: false)),
            const SizedBox(width: 48),
            Expanded(child: _StepTile(item: _items[1], centered: false)),
            const SizedBox(width: 48),
            Expanded(child: _StepTile(item: _items[2], centered: false)),
          ],
        ),
        const SizedBox(height: 48),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _StepTile(item: _items[3], centered: false)),
            const SizedBox(width: 48),
            Expanded(child: _StepTile(item: _items[4], centered: false)),
            const SizedBox(width: 48),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileColumn() {
    return Column(
      children: [
        for (var i = 0; i < _items.length; i++) ...[
          _StepTile(item: _items[i], centered: true),
          if (i < _items.length - 1) const SizedBox(height: 40),
        ],
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.item, required this.centered});

  final _HowItWorksItem item;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Icon(
            item.icon,
            size: 20,
            color: item.iconColor,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          item.title,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: AppTypography.titleMd(color: AppColors.onSurface),
        ),
        const SizedBox(height: 12),
        Text(
          item.description,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: AppTypography.bodyMd(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
