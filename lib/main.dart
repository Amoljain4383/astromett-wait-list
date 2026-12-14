import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'features/waitlist/repositories/supabase_waitlist_repository.dart';
import 'features/waitlist/services/waitlist_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final config = SupabaseConfig.fromEnvironment();
  final configError = config.validate();

  if (configError != null) {
    SupabaseBootstrapState.markFailed(configError);
    debugPrint('Supabase configuration error: $configError');
    debugPrint(
      'Provide compile-time defines: '
      '--dart-define=SUPABASE_URL=<your-supabase-url> '
      '--dart-define=SUPABASE_PUBLISHABLE_KEY=<your-publishable-key>',
    );
  } else {
    try {
      await Supabase.initialize(
        url: config.url.trim(),
        publishableKey: config.publishableKey.trim(),
      );
      SupabaseBootstrapState.markInitialized();
    } catch (error) {
      SupabaseBootstrapState.markFailed(
        'Failed to initialize Supabase client.',
      );
      debugPrint('Supabase initialization error: $error');
    }
  }

  runApp(
    AstromettApp(
      waitlistService: WaitlistService(
        repository: SupabaseWaitlistRepository(config: config),
      ),
    ),
  );
}
