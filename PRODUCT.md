# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack
Flutter (Dart), Material 3 as the base widget layer, one codebase for Android/iOS/web. The connected application uses a Spring Boot REST API and WebSocket updates. The following design notes describe the original offline mode only (see README.md). Its data source is a local in-app mock store (seeded restaurants and dishes, local auth, a simulated city: restaurant autopilot, courier dispatch, couriers riding precomputed OSRM routes, background orders) with no external backend. Map tiles: CARTO with a build-time key (`--dart-define=CARTO_KEY`), OpenStreetMap fallback without one. Verified with Flutter web in Chrome at phone viewport, because no Android/iOS simulator is installed on the dev machine.

## Users
- **Client (customer):** someone hungry at home or at work who picks a restaurant among several on their phone, browses its menu, pays, and watches the courier ride to the restaurant and then to their door.
- **Restaurateur:** staff of one partner restaurant (the demo account runs Riad Zaafrane) who maintains its menu and promo codes, accepts orders and announces them ready during service.
- **Livreur (courier):** one of a fleet; goes online, accepts offered runs, picks up at the restaurant and delivers. Their position drives the client's live map.
- **Opérations:** platform staff watching the whole city live: every courier, every active order.
- **Evaluator:** this is a school/course project. A teacher or jury will run the app and walk through every user story, so each story must be reachable and demonstrable in a few taps with demo accounts.

## Product Purpose
A multi-restaurant meal-delivery marketplace (delivery-platform use case): browse restaurants by cuisine, open a menu (photos, prices, ingredients, ratings), search restaurants and dishes, build a single-restaurant cart, check out, track the courier live on a map, then rate and review the dishes. Each restaurant has a back-office for dishes, promos and order statuses (reçue → en préparation → en livraison → livrée); a courier app handles offers and runs; an operations view shows the fleet. Success means every listed user story works end-to-end in a live demo, and the automated demo test (`test/demo_scenario_test.dart`) replays it.

## Positioning
A city marketplace for Maghreb and Mediterranean kitchens in Marrakech (Guéliz, the Médina, Hivernage, Majorelle), priced in dirhams, under one platform name (Dar Zaafrane). Several restaurants, one fleet of couriers: the client follows their order from the kitchen pass to their door, and the jury can watch the whole city move.

## Operating Context
- Seven fictional partner restaurants: Moroccan (Riad Zaafrane), Lebanese, Turkish, Tunisian, an oriental pastry shop, Greek and Mediterranean vegetarian. Names, menus and couriers are authored placeholders (see Evidence on Hand).
- UI language is French throughout.
- Categories required by the spec: Entrées, Plats, Desserts (plus Boissons allowed).
- Order statuses: reçue, en préparation, en livraison, livrée.
- Demo flow: a jury switches between the client, restaurateur, livreur and opérations roles on one device. Time runs ×15 so a run lasts about two minutes.

## Capabilities and Constraints
Core (required):
1. Sign-up (name, e-mail, password) and log-in (e-mail, password).
2. Menu with photos, prices, descriptions, ingredients and ratings.
3. Search by name; filter by category; filter/sort by rating.
4. Cart with quantity changes; order placement.
5. Real-time delivery tracking on a map.
6. Ratings and comments on dishes the user has ordered.
7. Profile editing and order history.
8. Restaurant back-office: dish CRUD and order status updates.

Optional (confirmed in scope):
- Online payment in test mode (simulated card; no real charge).
- Promo codes at checkout, managed by the restaurant.
- Courier (livreur) mode: accept a ready order and drive its delivery.

Constraints: no real backend; data lives in memory (persisted locally where practical). Map tiles come from OpenStreetMap.

## Evidence on Hand
- No real restaurant, logo, photos, prices or reviews were supplied. Restaurant names, dishes, prices, couriers, customers and seed reviews are synthetic demo content and must be labelled as such in the README. Food photos are stock images from Unsplash and Pexels (assets/dishes/CREDITS.md).
- No real payment processing exists; the payment screen is test mode only.

## Product Principles
1. Every user story is reachable in three taps or fewer from where a jury would look for it.
2. The order's status is never ambiguous: one source of truth shared by client, kitchen and courier views.
3. Food leads: real dish photography and honest prices carry the menu, not decoration.
4. French copy that sounds like a restaurant, not a template.

## Accessibility & Inclusion
WCAG AA contrast, 48dp touch targets, labelled form fields with inline errors, screen-reader labels on icon buttons, and respect for reduced motion and large text.
