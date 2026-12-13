// Simulation de la place de marché : restaurants, répartition des courses,
// livreurs simulés et livreur de démo.

import 'package:dar_zaafrane/data/routes.dart';
import 'package:dar_zaafrane/data/seed_marketplace.dart';
import 'package:dar_zaafrane/models/models.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:dar_zaafrane/state/cart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> quietCity() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load(ticker: false, traffic: false);
}

Order orderAt(AppState s, String restaurantId, {String dishId = ''}) {
  final r = s.restaurantById(restaurantId)!;
  final dish = dishId.isEmpty
      ? s.dishesOf(restaurantId).firstWhere((d) => d.available)
      : s.dishById(dishId)!;
  final cart = Cart()..add(dish, r, 2);
  return s.placeOrder(
    lines: cart.lines,
    address: s.currentUser!.address,
    payment: PaymentMethod.carteTest,
    cardLast4: '4242',
  );
}

void main() {
  group('Place de marché', () {
    test('sept restaurants, chacun avec sa carte et sa position', () async {
      final s = await quietCity();
      expect(s.restaurants, hasLength(7));
      for (final r in s.restaurants) {
        expect(s.dishesOf(r.id), isNotEmpty, reason: r.name);
        expect(kRestaurantPositions.containsKey(r.id), isTrue);
        for (var a = 0; a < kAreas.length; a++) {
          expect(deliveryLeg(r.id, a).length, greaterThan(1));
        }
        expect(s.restaurantRating(r.id), greaterThan(3));
      }
      s.dispose();
    });

    test('le quartier est déduit de l’adresse', () {
      for (var i = 0; i < kAreaAddresses.length; i++) {
        for (final address in kAreaAddresses[i]) {
          expect(AppState.areaForAddress(address), i, reason: address);
        }
      }
      expect(AppState.areaForAddress('Rue Yves Saint Laurent, Majorelle'), 0);
      expect(AppState.areaForAddress('Derb Dabachi, médina'), 1);
    });

    test('un panier ne mélange pas deux restaurants', () async {
      final s = await quietCity();
      final cart = Cart();
      final riad = s.restaurantById('riad')!;
      final kalimera = s.restaurantById('kalimera')!;
      cart.add(s.dishById('harira')!, riad);
      final souvlaki = s.dishById('kalimera-souvlaki')!;
      expect(cart.conflictsWith(souvlaki), isTrue);
      cart.add(souvlaki, kalimera);
      expect(cart.restaurant?.id, 'kalimera');
      expect(cart.lines.single.dish.id, 'kalimera-souvlaki');
      expect(cart.deliveryFeeCents, kalimera.deliveryFeeCents);
      // Code réservé à un autre restaurant.
      expect(
        cart.applyPromo(s.findPromo('ZAAFRANE30'), 'ZAAFRANE30'),
        'Ce code n’est pas valable dans ce restaurant.',
      );
      s.dispose();
    });
  });

  group('Livraison simulée', () {
    test(
      'restaurant automatique : de « reçue » à « livrée » sans personne',
      () async {
        final s = await quietCity();
        s.signIn('client@demo.fr', 'demo1234');
        final o = orderAt(s, 'beyrouth');
        expect(o.status, OrderStatus.recue);
        expect(
          o.deliveryFeeCents,
          s.restaurantById('beyrouth')!.deliveryFeeCents,
        );

        s.simulate(const Duration(seconds: 5));
        expect(o.status, OrderStatus.enPreparation);
        final courier = s.courierOf(o);
        expect(courier, isNotNull, reason: 'un livreur simulé est affecté');
        expect(courier!.isBot, isTrue);
        expect(courier.phase, CourierPhase.versRestaurant);

        final eta = s.etaMinutes(o);
        expect(eta, greaterThan(3));

        var guard = 0;
        while (o.status != OrderStatus.enLivraison && guard++ < 400) {
          s.simulate(const Duration(milliseconds: 500));
        }
        expect(o.status, OrderStatus.enLivraison);
        expect(o.ready, isTrue);
        expect(courier.phase, CourierPhase.versClient);

        final before = s.courierPosition(courier);
        s.simulate(const Duration(seconds: 3));
        expect(s.courierPosition(courier), isNot(before), reason: 'il roule');

        guard = 0;
        while (o.status != OrderStatus.livree && guard++ < 400) {
          s.simulate(const Duration(milliseconds: 500));
        }
        expect(o.status, OrderStatus.livree);
        expect(courier.phase, CourierPhase.disponible);
        expect(courier.area, o.area);
        expect(o.history.keys, containsAll(OrderStatus.values));
        s.dispose();
      },
    );

    test('restaurant manuel : rien ne bouge sans le restaurateur', () async {
      final s = await quietCity();
      s.signIn('client@demo.fr', 'demo1234');
      final o = orderAt(s, 'riad');
      s.simulate(const Duration(seconds: 30));
      expect(o.status, OrderStatus.recue);

      s.acceptOrder(o);
      expect(o.status, OrderStatus.enPreparation);
      s.simulate(const Duration(seconds: 90));
      expect(o.status, OrderStatus.enPreparation, reason: 'pas encore prête');
      final c = s.courierOf(o)!;
      expect(c.phase, CourierPhase.auRestaurant, reason: 'le livreur attend');

      s.markReady(o);
      s.simulate(const Duration(seconds: 3));
      expect(o.status, OrderStatus.enLivraison);
      s.dispose();
    });

    test('le livreur de démo reçoit l’offre, l’accepte et livre', () async {
      final s = await quietCity();
      s.signIn('livreur@demo.fr', 'demo1234');
      final me = s.myCourier!;
      expect(me.phase, CourierPhase.horsLigne);
      s.setOnline(true);
      expect(me.phase, CourierPhase.disponible);

      // Une commande arrive dans un restaurant automatique.
      s.signOut();
      s.signIn('client@demo.fr', 'demo1234');
      final o = orderAt(s, 'sfax');
      s.signOut();
      s.signIn('livreur@demo.fr', 'demo1234');

      s.simulate(const Duration(seconds: 5));
      expect(o.offeredTo, me.id, reason: 'offerte au livreur présent');
      expect(s.offerFor(me), o);
      s.acceptOffer(o);
      expect(o.courierId, me.id);
      expect(me.phase, CourierPhase.versRestaurant);

      var guard = 0;
      while (me.phase != CourierPhase.auRestaurant && guard++ < 400) {
        s.simulate(const Duration(milliseconds: 500));
      }
      guard = 0;
      while (!o.ready && guard++ < 400) {
        s.simulate(const Duration(milliseconds: 500));
      }
      s.simulate(const Duration(seconds: 5));
      expect(o.status, OrderStatus.enPreparation, reason: 'il doit confirmer');
      s.confirmPickup(o);
      expect(o.status, OrderStatus.enLivraison);

      guard = 0;
      while (me.phase != CourierPhase.chezClient && guard++ < 400) {
        s.simulate(const Duration(milliseconds: 500));
      }
      final earned = me.earningsCents;
      s.confirmDelivery(o);
      expect(o.status, OrderStatus.livree);
      expect(me.earningsCents, earned + s.payoutFor(o));
      s.dispose();
    });

    test('une offre refusée part à un livreur simulé', () async {
      final s = await quietCity();
      s.signIn('livreur@demo.fr', 'demo1234');
      s.setOnline(true);
      final r = s.restaurantById('kalimera')!;
      final cart = Cart()..add(s.dishesOf(r.id).first, r);
      final o = s.placeOrder(
        lines: cart.lines,
        address: '3 rue El Araich, Hivernage',
        payment: PaymentMethod.especes,
      );
      s.simulate(const Duration(seconds: 5));
      expect(o.offeredTo, s.myCourier!.id);
      s.declineOffer(o);
      s.simulate(const Duration(seconds: 1));
      expect(s.courierOf(o)?.isBot, isTrue);
      s.dispose();
    });

    test('le trafic de fond fait rouler la flotte', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await AppState.load(ticker: false, seed: 3);
      s.simulate(const Duration(minutes: 4));
      final delivered = s.allOrders
          .where((o) => o.background && o.status == OrderStatus.livree)
          .length;
      expect(delivered, greaterThanOrEqualTo(4));
      final couriersUsed = s.allOrders
          .where((o) => o.background && o.courierId != null)
          .map((o) => o.courierId)
          .toSet();
      expect(couriersUsed.length, greaterThanOrEqualTo(3));
      // « Vague de commandes » du tableau de bord opérations.
      final before = s.activeOrders.length;
      expect(s.spawnRush(), 4);
      expect(s.activeOrders.length, before + 4);
      s.dispose();
    });
  });
}
