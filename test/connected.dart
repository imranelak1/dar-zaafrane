// À exécuter uniquement sur une base d'essai fraîche. Le scénario crée une commande.

import 'package:dar_zaafrane/models/models.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> until(bool Function() done, {int seconds = 4}) async {
  final stop = DateTime.now().add(Duration(seconds: seconds));
  while (!done() && DateTime.now().isBefore(stop)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  expect(done(), isTrue);
}

void main() {
  const base = String.fromEnvironment('TEST_API_BASE');
  test(
    'Commande intersessions, contrôle des rôles, retrait et remise',
    () async {
      expect(
        base,
        isNotEmpty,
        reason: 'Spécifier TEST_API_BASE pour une base de test.',
      );
      SharedPreferences.setMockInitialValues({});
      Future<AppState> login(String role) async {
        final s = await AppState.load(apiBase: base);
        addTearDown(s.dispose);
        await s.signInAsync('$role@demo.fr', 'demo1234');
        return s;
      }

      final client = await login('client');
      final kitchen = await login('resto');
      final courier = await login('livreur');
      final ops = await login('ops');
      expect(client.dishes.length, 47);
      expect(client.restaurants.length, 7);
      expect(kitchen.myRestaurant!.id, 'riad');
      await courier.setOnlineAsync(true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final created = await client.placeOrderAsync(
        lines: [CartLine(client.dishById('tajine-agneau')!, 2)],
        address: '18 avenue Yacoub El Mansour, Majorelle',
        payment: PaymentMethod.especes,
        promo: client.findPromo('ZAAFRANE30'),
      );
      expect(created.totalCents, 20500);
      final id = created.id;
      await until(
        () => kitchen.orderById(id) != null && ops.orderById(id) != null,
      );
      expect(courier.orderById(id), isNull);
      await expectLater(
        client.acceptOrderAsync(created),
        throwsA(isA<AuthException>()),
      );
      await kitchen.acceptOrderAsync(kitchen.orderById(id)!);
      await until(() => courier.offerFor(courier.myCourier!)?.id == id);
      await courier.acceptOfferAsync(courier.orderById(id)!);
      await until(
        () => client.orderById(id)?.courierId == courier.myCourier!.id,
      );
      await expectLater(
        courier.confirmPickupAsync(created),
        throwsA(isA<AuthException>()),
      );
      await kitchen.markReadyAsync(kitchen.orderById(id)!);
      await until(
        () => courier.myCourier!.phase == CourierPhase.auRestaurant,
        seconds: 50,
      );
      await courier.confirmPickupAsync(created);
      await until(
        () => client.orderById(id)?.status == OrderStatus.enLivraison,
      );
      await until(
        () => courier.myCourier!.phase == CourierPhase.chezClient,
        seconds: 50,
      );
      final before = courier.myCourier!.earningsCents;
      await courier.confirmDeliveryAsync(created);
      await until(() => client.orderById(id)?.status == OrderStatus.livree);
      expect(
        courier.myCourier!.earningsCents,
        before + courier.payoutFor(created),
      );
      await client.submitReviewAsync(
        dishId: 'tajine-agneau',
        rating: 5,
        comment: 'Excellent',
        orderId: id,
      );
      expect(client.myReviewFor('tajine-agneau')!.rating, 5);
      await courier.setOnlineAsync(false);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
