import 'package:dar_zaafrane/data/seed.dart';
import 'package:dar_zaafrane/models/models.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:dar_zaafrane/state/cart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> freshState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load(ticker: false, traffic: false);
}

void main() {
  group('Comptes', () {
    test('inscription puis connexion', () async {
      final s = await freshState();
      s.signUp(
        name: 'Lina Amrani',
        email: 'Lina@Exemple.ma',
        password: 'motdepasse',
      );
      expect(s.currentUser?.name, 'Lina Amrani');
      expect(s.currentUser?.role, UserRole.client);
      s.signOut();
      s.signIn('lina@exemple.ma', 'motdepasse');
      expect(s.currentUser?.email, 'lina@exemple.ma');
      s.dispose();
    });

    test('e-mail déjà utilisé et mauvais mot de passe', () async {
      final s = await freshState();
      expect(
        () =>
            s.signUp(name: 'X', email: 'client@demo.fr', password: '12345678'),
        throwsA(isA<AuthException>().having((e) => e.field, 'field', 'email')),
      );
      expect(
        () => s.signIn('client@demo.fr', 'faux'),
        throwsA(
          isA<AuthException>().having((e) => e.field, 'field', 'password'),
        ),
      );
      s.dispose();
    });
  });

  group('Panier et codes promo', () {
    test('totaux, quantités et remise en pourcentage', () async {
      final s = await freshState();
      final riad = s.restaurantById('riad')!;
      final cart = Cart();
      final tajine = s.dishById('tajine-agneau')!; // 110 DH
      final the = s.dishById('the-menthe')!; // 20 DH
      cart.add(tajine, riad);
      cart.add(the, riad, 2);
      cart.setQuantity(tajine, 2);
      expect(cart.count, 4);
      expect(cart.subtotalCents, 2 * 11000 + 2 * 2000);
      expect(
        cart.applyPromo(s.findPromo('bienvenue10'), 'bienvenue10'),
        isNull,
      );
      expect(cart.discountCents, 2600);
      expect(cart.deliveryFeeCents, riad.deliveryFeeCents);
      expect(cart.totalCents, 26000 + riad.deliveryFeeCents - 2600);
      expect(cart.missingForMinimumCents, 0);
      s.dispose();
    });

    test('code inconnu, expiré ou sous le minimum', () async {
      final s = await freshState();
      final cart = Cart()
        ..add(s.dishById('harira')!, s.restaurantById('riad')!); // 25 DH
      expect(
        cart.applyPromo(s.findPromo('NOPE'), 'NOPE'),
        'Ce code n’existe pas.',
      );
      expect(
        cart.applyPromo(s.findPromo('RAMADAN20'), 'RAMADAN20'),
        'Ce code a expiré.',
      );
      expect(
        cart.applyPromo(s.findPromo('ZAAFRANE30'), 'ZAAFRANE30'),
        contains('dès 200\u00a0DH'),
      );
      expect(cart.promo, isNull);
      // 25 DH : sous le minimum de 80 DH du Riad.
      expect(cart.missingForMinimumCents, 5500);
      s.dispose();
    });
  });

  group('Commandes', () {
    test('cycle de vie : reçue → préparation → livraison → livrée', () async {
      final s = await freshState();
      s.signIn('client@demo.fr', kDemoPassword);
      final cart = Cart()
        ..add(s.dishById('pastilla')!, s.restaurantById('riad')!);
      final order = s.placeOrder(
        lines: cart.lines,
        address: '18 avenue Yacoub El Mansour, Majorelle',
        payment: PaymentMethod.especes,
      );
      expect(order.status, OrderStatus.recue);
      expect(s.myActiveOrder?.id, order.id);
      expect(s.canReview('pastilla'), isFalse);

      expect(order.restaurantId, 'riad');
      expect(order.area, 0, reason: 'Majorelle');

      s.acceptOrder(order);
      expect(order.status, OrderStatus.enPreparation);
      s.simulate(const Duration(seconds: 1));
      expect(order.courierName, isNotNull, reason: 'un livreur est assigné');
      expect(s.etaMinutes(order), greaterThan(0));

      s.markReady(order);
      var guard = 0;
      while (order.isActive && guard++ < 600) {
        s.simulate(const Duration(milliseconds: 500));
      }
      expect(order.status, OrderStatus.livree);
      expect(order.history.keys, containsAll(OrderStatus.values));
      expect(s.myActiveOrder, isNull);
      expect(s.canReview('pastilla'), isTrue);
      s.dispose();
    });

    test('un avis par client et par plat, la moyenne suit', () async {
      final s = await freshState();
      s.signIn('client@demo.fr', kDemoPassword);
      // Le client démo a déjà reçu un tajine d'agneau (commande 1038).
      expect(s.canReview('tajine-agneau'), isTrue);
      final before = s.ratingCountOf('tajine-agneau');
      s.submitReview(dishId: 'tajine-agneau', rating: 2, comment: 'Trop sucré');
      s.submitReview(
        dishId: 'tajine-agneau',
        rating: 4,
        comment: 'Finalement bon',
      );
      expect(s.ratingCountOf('tajine-agneau'), before + 1);
      expect(s.myReviewFor('tajine-agneau')?.rating, 4);
      s.dispose();
    });
  });
}
