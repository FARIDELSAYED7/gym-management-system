import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/config/env.dart';
import 'core/router/app_router.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/decor/ui_settings.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'features/membership/data/membership_repository.dart';
import 'features/booking/data/booking_repository.dart';
import 'features/admin/data/admin_repository.dart';
import 'features/schedule/data/schedule_repository.dart';
import 'features/trainer/data/trainer_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  bool supabaseReady = false;
  String? initError;
  if (Env.isConfigured) {
    try {
      await SupabaseService.init();
      supabaseReady = true;
    } catch (e) {
      initError = e.toString();
    }
  } else {
    initError = 'Supabase is not configured. Copy .env.example to .env and set SUPABASE_URL and SUPABASE_ANON_KEY (or SUPABASE_PUBLISHABLE_KEY).';
  }
  runApp(GymApp(supabaseReady: supabaseReady, initError: initError));
}

class GymApp extends StatelessWidget {
  final bool supabaseReady;
  final String? initError;
  const GymApp({super.key, required this.supabaseReady, this.initError});

  @override
  Widget build(BuildContext context) {
    if (!supabaseReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: ConfigErrorScreen(message: initError ?? 'Configuration error'),
      );
    }
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthRepository(SupabaseService.client)),
        Provider(create: (_) => MembershipRepository(SupabaseService.client)),
        Provider(create: (_) => BookingRepository(SupabaseService.client)),
        Provider(create: (_) => AdminRepository(SupabaseService.client)),
        Provider(create: (_) => ScheduleRepository(SupabaseService.client)),
        Provider(create: (_) => TrainerRepository(SupabaseService.client)),
        ChangeNotifierProvider(create: (_) => UiSettings()),
        ChangeNotifierProvider(create: (c) => AuthViewModel(c.read<AuthRepository>())..refresh()),
      ],
      child: Builder(builder: (context) {
        final router = AppRouter(context.read<AuthViewModel>()).router;
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Gym & Fitness Club',
          theme: AppTheme.light,
          routerConfig: router,
        );
      }),
    );
  }
}

class ConfigErrorScreen extends StatelessWidget {
  final String message;
  const ConfigErrorScreen({super.key, required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children:[
            const Icon(Icons.settings_suggest_outlined, size: 56),
            const SizedBox(height:16),
            const Text('Setup required', style: TextStyle(fontSize:28,fontWeight: FontWeight.w800)),
            const SizedBox(height:12),
            Text(message),
            const SizedBox(height:16),
            const Text('1. Create a Supabase project.\n2. Copy gym_app/.env.example to gym_app/.env.\n3. Set SUPABASE_URL and SUPABASE_ANON_KEY (or SUPABASE_PUBLISHABLE_KEY).\n4. Run SQL migrations in supabase/migrations.\n5. Fully restart the app (hot restart does not reload .env).'),
          ]),
        ),
      ),
    );
  }
}
