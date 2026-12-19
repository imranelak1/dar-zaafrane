import 'dart:convert';
import 'dart:io';

import 'package:dar_zaafrane/data/routes.dart';
import 'package:dar_zaafrane/data/seed.dart';
import 'package:dar_zaafrane/data/seed_marketplace.dart';
import 'package:dar_zaafrane/utils/geo.dart';

// Run from project root with: dart run tool/export_market.dart
void main() {
  final market = {
    'restaurants': seedRestaurants(),
    'dishes': seedDishes(),
    'reviews': seedReviews(),
    'promos': seedPromos(),
    'orders': seedOrders(),
    'couriers': seedCouriers(),
    'nextOrderId': 1042,
    'distances': kLegs.map(
      (key, path) => MapEntry(key, pathLength(path).round()),
    ),
  };
  File('backend/src/main/resources/market.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(market));
}
