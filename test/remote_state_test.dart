import 'dart:async';
import 'dart:convert';

import 'package:dar_zaafrane/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response market(int rating) => http.Response(
  jsonEncode({
    'user': {
      'id': 'u1',
      'name': 'Lina',
      'email': 'lina@example.org',
      'role': 'client',
    },
    'reviews': [
      {
        'id': 'r1',
        'dishId': 'tajine-agneau',
        'userId': 'u1',
        'userName': 'Lina',
        'rating': rating,
        'comment': 'Excellent',
        'date': '2026-12-19T12:00:00Z',
      },
    ],
    'restaurants': [],
    'dishes': [],
    'orders': [],
    'couriers': [],
    'promos': [],
    'nextOrderId': 1043,
  }),
  200,
);

void main() {
  for (final newestFirst in [false, true]) {
    test(
      newestFirst ? 'Une réponse tardive ne remplace pas un avis plus récent' : 'L’avis est visible dès la confirmation malgré une lecture en cours',
      () async {
        SharedPreferences.setMockInitialValues({});
        final state = await AppState.load(apiBase: 'https://example.org');
        addTearDown(state.dispose);

        final started = Completer<void>();
        final confirmation = Completer<http.Response>();
        final background = Completer<http.Response>();
        Future<http.Response> handle(http.Request request) async {
          if (request.url.path == '/api/reviews') {
            expect(request.method, 'POST');
            return http.Response('{"ok":true}', 200);
          }
          expect(request.url.path, '/api/state');
          if (started.isCompleted) return background.future;
          started.complete();
          return confirmation.future;
        }

        await http.runWithClient(() async {
          final save = state.submitReviewAsync(
            dishId: 'tajine-agneau',
            rating: 5,
            comment: 'Excellent',
          );
          await started.future;
          // Même relecture que celle déclenchée par un signal WebSocket.
          final refresh = state.refreshMarket();
          if (newestFirst) {
            background.complete(market(4));
            await refresh;
          }
          confirmation.complete(market(5));
          await save;
          expect(
            state.myReviewFor('tajine-agneau')?.rating,
            newestFirst ? 4 : 5,
          );
          if (!newestFirst) {
            background.complete(market(4));
            await refresh;
          }
          expect(state.myReviewFor('tajine-agneau')?.rating, 4);
        }, () => MockClient(handle));
      },
    );
  }
}
