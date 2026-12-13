// Test de démonstration : le scénario de la soutenance, joué de bout en bout
// dans la vraie interface (rôle par rôle), avec un temps simulé déterministe.
//
//   flutter test test/demo_scenario_test.dart
//
// 1. Client : choisir un restaurant, commander, suivre le livreur, noter.
// 2. Restaurateur : accepter une commande, l'annoncer prête, la remettre.
// 3. Livreur : passer en ligne, accepter une course, la livrer, être payé.
// 4. Opérations : voir la flotte, lancer une vague de commandes.

import 'package:dar_zaafrane/main.dart';
import 'package:dar_zaafrane/models/models.dart';
import 'package:dar_zaafrane/state/app_state.dart';
import 'package:dar_zaafrane/state/cart.dart';
import 'package:dar_zaafrane/widgets/live_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lance l'application sur un téléphone de 412 × 892, sans réseau ni horloge :
/// le test fait avancer la ville lui-même avec [AppState.simulate].
Future<AppState> boot(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  CartoTiles.enabled = false;
  await initializeDateFormatting('fr_FR');
  tester.view
    ..physicalSize = const Size(1236, 2676)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = await AppState.load(ticker: false, traffic: false);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: state),
        ChangeNotifierProvider(create: (_) => Cart()),
      ],
      child: const DarZaafraneApp(),
    ),
  );
  await settle(tester);
  return state;
}

/// Laisse passer les transitions (pas de pumpAndSettle : certaines barres de
/// progression tournent en continu).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Avance la simulation jusqu'à [done] (au plus [limit] de temps simulé).
Future<void> runUntil(
  WidgetTester tester,
  AppState state,
  bool Function() done, {
  Duration limit = const Duration(minutes: 4),
}) async {
  var t = Duration.zero;
  while (!done() && t < limit) {
    state.simulate(const Duration(seconds: 1));
    t += const Duration(seconds: 1);
  }
  expect(done(), isTrue, reason: 'non atteint après $limit simulées');
  await settle(tester);
}

/// Laisse disparaître les messages (snackbars) qui pourraient couvrir un bouton.
Future<void> clearSnacks(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await clearSnacks(tester);
  final f = find.text(text);
  // Le premier exemplaire touchable (ex. l'onglet plutôt que le titre).
  var hit = f.hitTestable();
  if (hit.evaluate().isEmpty) {
    await tester.ensureVisible(f.first);
    await tester.pump();
    hit = f.hitTestable();
  }
  await tester.tap(hit.evaluate().isEmpty ? f.first : hit.first);
  await settle(tester);
}

/// Le bouton retour de l'application (infobulle française « Retour »).
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Retour').hitTestable().first);
  await settle(tester);
}

Future<void> switchRole(
  WidgetTester tester,
  AppState state,
  String demo,
) async {
  state.signOut();
  await settle(tester);
  await tapText(tester, demo);
}

void main() {
  group('Démo de soutenance', () {
    testWidgets('1. Client : de l’accueil à l’avis, en suivant le livreur', (
      tester,
    ) async {
      final state = await boot(tester);
      await tapText(tester, 'Client');

      // Accueil : la place de marché.
      expect(find.text('Dar Zaafrane'), findsWidgets);
      expect(find.text('Riad Zaafrane'), findsOneWidget);

      // Filtre par cuisine.
      await tapText(tester, 'Libanais');
      expect(find.text('Beyrouth Mezze'), findsOneWidget);
      expect(find.text('Riad Zaafrane'), findsNothing);

      // Le restaurant et sa carte.
      await tapText(tester, 'Beyrouth Mezze');
      expect(find.textContaining('Minimum 60\u00a0DH'), findsOneWidget);
      await tester.tap(find.byTooltip('Ajouter Houmous au panier'));
      await settle(tester);
      await tester.tap(find.byTooltip('Ajouter Falafels (6) au panier'));
      await settle(tester);
      final cart = tester.element(find.byType(DarZaafraneApp)).read<Cart>();
      expect(cart.count, 2);
      expect(cart.restaurant?.id, 'beyrouth');

      // Recherche : un autre restaurant. Son plat ne se mélange pas au panier.
      await goBack(tester);
      await tapText(tester, 'Tout');
      await tapText(tester, 'Restaurant, plat, ingrédient…');
      await tester.enterText(find.byType(TextField), 'kalim');
      await settle(tester);
      await tapText(tester, 'Kalimera');
      await tester.tap(find.byTooltip('Ajouter Tzatziki au panier'));
      await settle(tester);
      expect(find.text('Commencer un nouveau panier ?'), findsOneWidget);
      await tapText(tester, 'Garder mon panier');
      expect(cart.restaurant?.id, 'beyrouth');
      await goBack(tester); // carte → recherche
      await goBack(tester); // recherche → accueil

      // Panier puis paiement en espèces.
      await tapText(tester, 'Panier');
      expect(find.text('Votre commande chez'), findsOneWidget);
      await tester.tap(find.textContaining('Valider la commande'));
      await settle(tester);
      await tapText(tester, 'Espèces à la livraison');
      await tester.tap(find.textContaining('Commander ·'));
      await tester.pump(const Duration(milliseconds: 1300)); // paiement simulé
      await settle(tester);

      // Suivi : le restaurant doit accepter.
      final order = state.myActiveOrder!;
      expect(order.restaurantId, 'beyrouth');
      expect(
        find.text('Beyrouth Mezze doit confirmer votre commande.'),
        findsOneWidget,
      );

      // Pilote automatique : acceptée, un livreur part vers le restaurant.
      await runUntil(tester, state, () => state.courierOf(order) != null);
      expect(order.status, OrderStatus.enPreparation);
      final courier = state.courierOf(order)!;
      expect(find.text('Votre livreur : ${courier.shortName}'), findsOneWidget);
      expect(find.textContaining('se rend au restaurant'), findsOneWidget);

      // Le livreur récupère la commande puis roule vers le client.
      await runUntil(
        tester,
        state,
        () => order.status == OrderStatus.enLivraison,
      );
      expect(
        find.text('${courier.firstName} est en route vers vous.'),
        findsOneWidget,
      );
      final eta = state.etaMinutes(order);
      expect(find.text('$eta'), findsWidgets);
      await runUntil(
        tester,
        state,
        () => state.courierOf(order)!.progress > .5,
      );
      expect(state.etaMinutes(order), lessThan(eta), reason: 'il se rapproche');

      // Livrée : on note les plats.
      await runUntil(tester, state, () => order.status == OrderStatus.livree);
      expect(find.text('Commande livrée. Bon appétit !'), findsOneWidget);
      await tapText(tester, 'Noter mes plats');
      await tester.tap(find.byTooltip('5 étoiles sur 5').first);
      await settle(tester);
      await tapText(tester, 'Publier');
      expect(state.myReviewFor('beyrouth-houmous')?.rating, 5);
      expect(order.history.keys, containsAll(OrderStatus.values));
    });

    testWidgets('2. Restaurateur : accepter, préparer, remettre au livreur', (
      tester,
    ) async {
      final state = await boot(tester);
      await tapText(tester, 'Restaurateur');
      expect(find.text('Riad Zaafrane'), findsWidgets);

      // La commande n° 1041 attend : on l'accepte.
      final waiting = state.orderById(1041)!;
      expect(waiting.status, OrderStatus.recue);
      await tapText(tester, 'Accepter la commande');
      expect(waiting.status, OrderStatus.enPreparation);

      // Un livreur est appelé et s'affiche sur la fiche.
      await runUntil(tester, state, () => state.courierOf(waiting) != null);
      final courier = state.courierOf(waiting)!;
      expect(find.textContaining(courier.shortName), findsWidgets);

      // N° 1040 : le livreur attend au comptoir, on annonce « prête ».
      final atCounter = state.orderById(1040)!;
      expect(find.textContaining('est au comptoir'), findsOneWidget);
      await clearSnacks(tester);
      final ready = find.text('Commande prête');
      expect(ready, findsNWidgets(2), reason: 'n° 1041 et n° 1040');
      await tester.ensureVisible(ready.last); // la plus ancienne : n° 1040
      await settle(tester);
      await tester.tap(ready.last);
      await settle(tester);
      expect(atCounter.ready, isTrue);
      await runUntil(
        tester,
        state,
        () => atCounter.status == OrderStatus.enLivraison,
      );
      expect(find.text('En livraison (1)'), findsOneWidget);

      // Pilote automatique : la cuisine se débrouille seule.
      await tester.tap(find.byType(Switch).last);
      await settle(tester);
      expect(state.restaurantById('riad')!.autoPilot, isTrue);
    });

    testWidgets('3. Livreur : en ligne, offre acceptée, course livrée', (
      tester,
    ) async {
      final state = await boot(tester);
      await tapText(tester, 'Livreur');
      expect(find.text('Vous êtes hors ligne'), findsOneWidget);
      await tapText(tester, 'Passer en ligne');
      expect(find.text('En attente d’une course…'), findsOneWidget);

      // Une commande arrive dans un restaurant voisin : elle nous est proposée.
      state.spawnRush(1);
      await runUntil(
        tester,
        state,
        () => state.offerFor(state.myCourier!) != null,
      );
      expect(find.text('Nouvelle course'), findsOneWidget);
      final job = state.offerFor(state.myCourier!)!;
      await tapText(tester, 'Accepter la course');
      expect(find.text('Étape 1 sur 2 · retrait'), findsOneWidget);

      // Au comptoir, commande prête : on confirme le retrait.
      await runUntil(
        tester,
        state,
        () => state.myCourier!.phase == CourierPhase.auRestaurant && job.ready,
      );
      final earned = state.myCourier!.earningsCents;
      await tapText(tester, 'Commande récupérée');
      expect(job.status, OrderStatus.enLivraison);
      expect(find.text('Étape 2 sur 2 · livraison'), findsOneWidget);

      // Chez le client : on livre et on est payé.
      await runUntil(
        tester,
        state,
        () => state.myCourier!.phase == CourierPhase.chezClient,
      );
      await tapText(tester, 'Commande livrée');
      expect(job.status, OrderStatus.livree);
      expect(state.myCourier!.earningsCents, earned + state.payoutFor(job));
      await tapText(tester, 'Gains');
      expect(find.textContaining('${job.restaurantName} →'), findsOneWidget);
    });

    testWidgets(
      '4. Opérations : la flotte en direct et une vague de commandes',
      (tester) async {
        final state = await boot(tester);
        // Écran plus haut : toute la flotte tient dans la liste.
        tester.view.physicalSize = const Size(1236, 3900);
        await switchRole(tester, state, 'Opérations');
        expect(find.text('La ville en direct'), findsOneWidget);
        expect(find.text('livreurs en ligne'), findsOneWidget);

        final before = state.activeOrders.length;
        await tester.tap(find.byTooltip('Lancer une vague de commandes').first);
        await settle(tester);
        expect(state.activeOrders.length, before + 4);

        // Plusieurs livreurs simulés partent en même temps.
        state.simulate(const Duration(seconds: 8));
        await settle(tester);
        final riding = state.couriers.where((c) => c.phase.busy).length;
        expect(riding, greaterThanOrEqualTo(4));

        await tapText(tester, 'Livreurs');
        for (final c in state.couriers.where((c) => c.isBot)) {
          expect(find.text(c.name), findsOneWidget);
        }
      },
    );
  });
}
