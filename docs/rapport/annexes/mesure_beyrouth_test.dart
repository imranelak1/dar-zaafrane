// Mesure complémentaire du rapport sur Dar Zaafrane (simulation autonome).
// Depuis la racine du dépôt, lancer la commande suivante.
// flutter test docs/rapport/annexes/mesure_beyrouth_test.dart --reporter expanded
// Les secondes sont celles des pas de simulation depuis placeOrder().
// L'estimation en minutes est celle du modèle, à l'échelle accélérée ×15.
import 'package:dar_zaafrane/data/seed.dart';
import 'package:dar_zaafrane/models/models.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:dar_zaafrane/state/cart.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

String decimal(num value, int digits) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

String dh(int cents) => '${decimal(cents / 100, 2)} DH';

void main() {
  test('Beyrouth Mezze → Majorelle, paiement en espèces', () async {
    // Ce test Flutter se trouve dans les annexes pour accompagner le rapport.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(ticker: false, traffic: false);
    addTearDown(state.dispose);
    state.signIn('client@demo.fr', kDemoPassword);
    final client = state.currentUser!;
    final restaurant = state.restaurantById('beyrouth')!;
    final cart = Cart()
      ..add(state.dishById('beyrouth-houmous')!, restaurant)
      ..add(state.dishById('beyrouth-falafel')!, restaurant);
    addTearDown(cart.dispose);

    // Comparer les tarifs sans créer une seconde commande.
    final total = cart.totalCents;
    expect(cart.subtotalCents, 7500);
    expect(cart.deliveryFeeCents, 900);
    expect(cart.missingForMinimumCents, 0);
    expect(total, 8400);
    const code = 'MEZZE15';
    expect(cart.applyPromo(state.findPromo(code), code), isNull);
    expect(cart.discountCents, 1125);
    expect(cart.totalCents, 7275);
    final journal = StringBuffer()
      ..writeln('1 Houmous + 1 Falafels (6) chez ${restaurant.name}')
      ..writeln('Sous-total : ${dh(cart.subtotalCents)}')
      ..writeln('Livraison : ${dh(cart.deliveryFeeCents)}')
      ..writeln('Sans remise : ${dh(total)}')
      ..writeln(
        'Avec $code : ${dh(cart.totalCents)} (remise de ${dh(cart.discountCents)})',
      );
    cart.clearPromo();

    final order = state.placeOrder(
      lines: cart.lines,
      address: client.address,
      payment: PaymentMethod.especes,
    );
    expect(order.totalCents, total);
    expect(order.promoCode, isNull);
    expect(order.destination.name, 'Majorelle');
    expect(order.status, OrderStatus.recue);
    final km = state.distanceKm(restaurant, order.area);
    journal
      ..writeln('Commande n° ${order.id} sans remise pour ${client.name}')
      ..writeln('Adresse : ${order.address}')
      ..writeln('Distance restaurant → quartier : ${decimal(km, 3)} km')
      ..writeln('Pas de 500 ms, minuterie et trafic de fond désactivés.')
      ..writeln('Temps écoulé | Estimation restante | Événement');

    const step = Duration(milliseconds: 500);
    var elapsed = Duration.zero;
    final seen = <String>{};
    void record(String event) {
      if (!seen.add(event)) return;
      final seconds = decimal(elapsed.inMilliseconds / 1000, 1);
      final minutes = state.etaMinutes(order);
      journal.writeln(
        '${seconds.padLeft(10)} s | ${minutes.toString().padLeft(15)} min | $event',
      );
    }

    int? initialEarnings;
    record('Commande reçue');
    while (order.isActive && elapsed < const Duration(minutes: 5)) {
      state.simulate(step);
      elapsed += step;
      final courier = state.courierOf(order);
      if (order.status == OrderStatus.enPreparation) {
        record('Commande acceptée');
      }
      if (courier != null) {
        initialEarnings ??= courier.earningsCents;
        record('Affectation de ${courier.name} (${courier.vehicle.label})');
      }
      if (courier?.phase == CourierPhase.auRestaurant) {
        record('Arrivée au restaurant');
      }
      if (order.ready) record('Commande prête');
      if (order.status == OrderStatus.enLivraison) {
        record('Retrait de la commande');
      }
      if (courier?.phase == CourierPhase.chezClient) {
        record('Arrivée chez la cliente');
      }
      if (order.status == OrderStatus.livree) record('Commande livrée');
    }
    expect(order.status, OrderStatus.livree);
    expect(seen, hasLength(8));
    final gain = state.courierOf(order)!.earningsCents - initialEarnings!;
    expect(gain, state.payoutFor(order));
    journal.writeln('Gain crédité pour cette course : ${dh(gain)}');
    debugPrintSynchronously(journal.toString().trimRight());
  });
}
