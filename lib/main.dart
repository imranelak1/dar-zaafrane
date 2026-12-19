import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/models.dart';
import 'screens/auth/login_screen.dart';
import 'screens/client/client_shell.dart';
import 'screens/courier/courier_shell.dart';
import 'screens/ops/ops_shell.dart';
import 'screens/restaurant/restaurant_shell.dart';
import 'state/app_state.dart';
import 'state/cart.dart';
import 'theme/app_theme.dart';
import 'widgets/phone_frame.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  const api = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );
  final state = await AppState.load(
    apiBase: api == 'same-origin' ? Uri.base.origin : api,
    demoModes: const bool.fromEnvironment('DEMO_MODES'),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: state),
        ChangeNotifierProvider(create: (_) => Cart()),
      ],
      // Sur ordinateur, l'app s'affiche dans un téléphone (web uniquement).
      child: const PhoneFrame(child: DarZaafraneApp()),
    ),
  );
}

class DarZaafraneApp extends StatelessWidget {
  const DarZaafraneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dar Zaafrane',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _RoleGate(),
    );
  }
}

/// Aiguille vers l'espace du rôle connecté (client, restaurateur, livreur,
/// opérations).
class _RoleGate extends StatelessWidget {
  const _RoleGate();

  @override
  Widget build(BuildContext context) {
    final user = context.select<AppState, AppUser?>((s) => s.currentUser);
    final child = switch (user?.role) {
      null => const LoginScreen(),
      UserRole.client => const ClientShell(),
      UserRole.restaurateur => const RestaurantShell(),
      UserRole.livreur => const CourierShell(),
      UserRole.operations => const OpsShell(),
    };
    return AnimatedSwitcher(
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 280),
      child: KeyedSubtree(key: ValueKey(user?.id), child: child),
    );
  }
}
