import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/responsive_container.dart';
import '../services/waitlist_service.dart';
import '../widgets/waitlist_form_card.dart';

/// Standalone wrapper for rendering the waitlist card if needed.
class WaitlistSection extends StatelessWidget {
  const WaitlistSection({
    super.key,
    required this.fullNameFocusNode,
    this.waitlistService,
  });

  final FocusNode fullNameFocusNode;
  final WaitlistService? waitlistService;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      maxWidth: AppSpacing.maxWidthFormCard,
      child: WaitlistFormCard(
        fullNameFocusNode: fullNameFocusNode,
        waitlistService: waitlistService,
      ),
    );
  }
}
