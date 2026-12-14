import 'package:material_ui/material_ui.dart';
import 'core/constants/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/home/screens/home_screen.dart';
import 'features/legal/screens/privacy_policy_screen.dart';
import 'features/legal/screens/terms_conditions_screen.dart';
import 'features/waitlist/services/waitlist_service.dart';

/// Root Astromett pre-launch web application.
class AstromettApp extends StatelessWidget {
  const AstromettApp({
    super.key,
    this.waitlistService,
  });

  final WaitlistService? waitlistService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASTROMETT — Your Stars. Your Connection. Your Story.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) => _onGenerateRoute(settings, waitlistService),
    );
  }

  static Route<dynamic> _onGenerateRoute(
    RouteSettings settings,
    WaitlistService? waitlistService,
  ) {
    switch (settings.name) {
      case AppRoutes.privacyPolicy:
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.privacyPolicy),
          builder: (_) => const PrivacyPolicyScreen(),
        );
      case AppRoutes.termsAndConditions:
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.termsAndConditions),
          builder: (_) => const TermsConditionsScreen(),
        );
      case AppRoutes.home:
      default:
        final target = settings.arguments is HomeSectionTarget
            ? settings.arguments as HomeSectionTarget
            : null;
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.home),
          builder: (_) => HomeScreen(
            initialTarget: target,
            waitlistService: waitlistService,
          ),
        );
    }
  }
}
