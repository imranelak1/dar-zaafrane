import 'package:dar_zaafrane/main.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:dar_zaafrane/state/cart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'La démo démarre en local et isole le panier et les identifiants du serveur',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final state = await AppState.load(
        apiBase: 'http://127.0.0.1:8080',
        demoModes: true,
        ticker: false,
        traffic: false,
      );
      addTearDown(state.dispose);
      final cart = Cart();
      addTearDown(cart.dispose);
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: state),
            ChangeNotifierProvider.value(value: cart),
          ],
          child: const DarZaafraneApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(state.connectedMode, isFalse);
      final dish = state.dishes.first;
      cart.add(dish, state.restaurantById(dish.restaurantId)!);
      await tester.enterText(find.byType(TextFormField).first, 'local@demo.fr');
      await tester.enterText(find.byType(TextFormField).last, 'confidentiel');
      await tester.tap(find.text('Serveur'));
      await tester.pumpAndSettle();
      expect(state.connectedMode, isTrue);
      expect(state.dishes, isEmpty);
      expect(state.currentUser, isNull);
      expect(cart.isEmpty, isTrue);
      expect(find.text('local@demo.fr'), findsNothing);
      expect(find.text('confidentiel'), findsNothing);
      await tester.tap(find.text('Démo locale'));
      await tester.pumpAndSettle();
      expect(state.connectedMode, isFalse);
      expect(state.dishById(dish.id), isNotNull);
      expect(cart.isEmpty, isTrue);
      state.signIn('client@demo.fr', 'demo1234');
      state.selectDemoMode(online: true);
      expect(state.connectedMode, isFalse);
      expect(state.currentUser, isNotNull);
    },
  );
}
