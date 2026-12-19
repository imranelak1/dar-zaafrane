part of 'app_state.dart';

typedef _Json = Map<String, dynamic>;

/// Une session = un jeton en mémoire. Les événements ne transportent aucune
/// donnée de commande. Le serveur filtre chaque relecture selon l'utilisateur.
class _Remote {
  _Remote(this.base);
  final String base;
  String? token;
  int generation = 0;
  int lastRead = 0;
  int lastAppliedRead = 0;
  Timer? retry;
  WebSocketChannel? channel;
  bool refreshing = false;

  void disconnect() {
    generation++;
    lastAppliedRead = ++lastRead;
    token = null;
    retry?.cancel();
    channel?.sink.close();
    channel = null;
  }

  Future<_Json> request(
    String path, {
    String method = 'GET',
    _Json? body,
  }) async {
    final headers = {
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$base/api/$path');
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.bodyBytes = utf8.encode(jsonEncode(body));
      final response = await request
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      final text = utf8.decode(response.bodyBytes);
      final data = text.trimLeft().startsWith('{')
          ? jsonDecode(text) as _Json
          : <String, dynamic>{};
      if (response.statusCode >= 400) {
        if (response.statusCode == 401 && !path.startsWith('auth/')) {
          throw _SessionExpired();
        }
        throw AuthException(
          data['message'] ?? 'Requête refusée (${response.statusCode}).',
          field: data['field'],
        );
      }
      return data;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException(
        'Serveur inaccessible. Vérifiez votre connexion et réessayez.',
      );
    }
  }

  void watch(Future<void> Function() refresh) {
    final session = generation;
    Future<void> background() async {
      if (session != generation || refreshing) return;
      refreshing = true;
      try {
        await refresh();
      } on AuthException {
        // Les lectures seront réessayées. Ne jamais rejouer une commande.
      } finally {
        refreshing = false;
      }
    }

    void open() {
      if (generation != session) return;
      final uri = Uri.parse(base);
      final ch = WebSocketChannel.connect(
        uri.replace(
          scheme: uri.scheme == 'https' ? 'wss' : 'ws',
          path: '${uri.path}/ws',
        ),
      );
      channel = ch;
      ch.ready.then((_) => background()).catchError((Object _) {});
      ch.stream.listen(
        (_) => background(),
        onError: (Object _) {},
        onDone: () {
          if (generation == session) channel = null;
        },
      );
    }

    open();
    retry = Timer.periodic(const Duration(seconds: 5), (_) {
      if (channel == null) open();
      background();
    });
  }
}

class _SessionExpired extends AuthException {
  _SessionExpired() : super('Session expirée. Reconnectez-vous.');
}

extension RemoteActions on AppState {
  void _emptyMarket() {
    _currentUser = null;
    _users = [];
    _restaurants = [];
    _dishes = [];
    _promos = [];
    _reviews = [];
    _orders = [];
    _couriers = [];
  }

  Future<_Json> _send(String path, {String method = 'GET', _Json? body}) async {
    final server = _remote!;
    final generation = server.generation;
    try {
      final result = await server.request(path, method: method, body: body);
      if (server.generation != generation) throw _SessionExpired();
      return result;
    } on _SessionExpired {
      if (server.generation == generation) signOut();
      rethrow;
    }
  }

  Future<void> refreshMarket() async {
    final server = _remote!;
    final sequence = ++server.lastRead;
    final data = await _send('state');
    // Un signal WebSocket peut lancer une autre lecture pendant celle qui
    // confirme une écriture. Seul un état déjà appliqué peut la rendre obsolète.
    if (sequence <= server.lastAppliedRead) return;
    List<T> read<T>(String key, T Function(_Json) deserialize) =>
        (data[key] as List).cast<_Json>().map(deserialize).toList();
    final user = AppUser.fromJson({
      ...data['user'] as _Json,
      'passwordHash': '',
    });
    _users = [user];
    _currentUser = user;
    _restaurants = read('restaurants', Restaurant.fromJson);
    _dishes = read('dishes', Dish.fromJson);
    _reviews = read('reviews', Review.fromJson);
    _promos = read('promos', PromoCode.fromJson);
    _couriers = read('couriers', Courier.fromJson);
    _orders = read('orders', Order.fromJson);
    _nextOrderId = data['nextOrderId'];
    server.lastAppliedRead = sequence;
    _updated();
  }

  Future<void> _authenticate(String path, _Json credentials) async {
    final server = _remote!;
    final data = await _send(path, method: 'POST', body: credentials);
    server.disconnect();
    server.token = data['token'] as String;
    await refreshMarket();
    server.watch(refreshMarket);
  }

  Future<void> signInAsync(String email, String password) async {
    if (!connectedMode) {
      signIn(email, password);
      return;
    }
    await _authenticate('auth/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  Future<void> signUpAsync({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!connectedMode) {
      signUp(name: name, email: email, password: password);
      return;
    }
    await _authenticate('auth/register', {
      'name': name,
      'email': email.trim(),
      'password': password,
    });
  }

  Future<_Json> _change(
    String path,
    _Json? data, [
    String method = 'POST',
  ]) async {
    final result = await _send(path, method: method, body: data);
    try {
      await refreshMarket();
    } on _SessionExpired {
      rethrow;
    } on AuthException {
      // L'écriture est confirmée. Une lecture temporairement indisponible
      // ne doit pas déclencher une deuxième écriture.
    }
    return result;
  }

  Future<void> updateProfileAsync({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) async {
    if (!connectedMode) {
      updateProfile(name: name, email: email, phone: phone, address: address);
      return;
    }
    await _change('me', {
      'name': ?name,
      'email': ?email,
      'phone': ?phone,
      'address': ?address,
    }, 'PATCH');
  }

  Future<void> changePasswordAsync(String current, String next) async {
    if (!connectedMode) {
      changePassword(current, next);
      return;
    }
    await _authenticate('me/password', {'current': current, 'next': next});
  }

  Future<Order> placeOrderAsync({
    required List<CartLine> lines,
    required String address,
    required PaymentMethod payment,
    String? cardLast4,
    PromoCode? promo,
    String note = '',
  }) async {
    if (!connectedMode) {
      return placeOrder(
        lines: lines,
        address: address,
        payment: payment,
        cardLast4: cardLast4,
        promo: promo,
        note: note,
      );
    }
    final data = await _change('orders', {
      'lines': [
        for (final line in lines)
          {'dishId': line.dish.id, 'quantity': line.quantity},
      ],
      'address': address,
      'area': AppState.areaForAddress(address),
      'payment': payment.name,
      'cardLast4': ?cardLast4,
      if (promo != null) 'promoCode': promo.code,
      'note': note,
    });
    final order = Order.fromJson(data);
    if (orderById(order.id) == null) {
      _orders.add(order);
      _updated();
    }
    return order;
  }

  Future<void> _write(
    void Function() demo,
    String path, [
    _Json? data,
    String method = 'POST',
  ]) async {
    if (!connectedMode) {
      demo();
      return;
    }
    await _change(path, data, method);
  }

  Future<void> acceptOrderAsync(Order o) =>
      _write(() => acceptOrder(o), 'orders/${o.id}/accept');
  Future<void> markReadyAsync(Order o) =>
      _write(() => markReady(o), 'orders/${o.id}/ready');
  Future<void> setOnlineAsync(bool online) =>
      _write(() => setOnline(online), 'courier/online', {'online': online});
  Future<void> acceptOfferAsync(Order o) =>
      _write(() => acceptOffer(o), 'orders/${o.id}/claim');
  Future<void> declineOfferAsync(Order o) =>
      _write(() => declineOffer(o), 'orders/${o.id}/decline');
  Future<void> confirmPickupAsync(Order o) =>
      _write(() => confirmPickup(o), 'orders/${o.id}/pickup');
  Future<void> confirmDeliveryAsync(Order o) =>
      _write(() => confirmDelivery(o), 'orders/${o.id}/deliver');
  Future<void> setAutoPilotAsync(Restaurant r, bool v) =>
      _write(() => setAutoPilot(r, v), 'restaurant', {'autoPilot': v});
  Future<void> setRestaurantOpenAsync(Restaurant r, bool v) =>
      _write(() => setRestaurantOpen(r, v), 'restaurant', {'open': v});
  Future<int> spawnRushAsync([int count = 4]) async {
    if (!connectedMode) return spawnRush(count);
    return (await _change('rush', {}))['count'] as int;
  }

  Future<void> submitReviewAsync({
    required String dishId,
    required int rating,
    required String comment,
    int? orderId,
  }) => _write(
    () => submitReview(
      dishId: dishId,
      rating: rating,
      comment: comment,
      orderId: orderId,
    ),
    'reviews',
    {
      'dishId': dishId,
      'rating': rating,
      'comment': comment,
      'orderId': orderId,
    },
  );
  Future<void> saveDishAsync(Dish d) =>
      _write(() => saveDish(d), 'dishes', d.toJson(), 'PUT');
  Future<void> deleteDishAsync(Dish d) => _write(
    () => deleteDish(d),
    'dishes/${Uri.encodeComponent(d.id)}',
    null,
    'DELETE',
  );
  Future<void> restoreDishAsync(Dish d, int i) =>
      _write(() => restoreDish(d, i), 'dishes', d.toJson(), 'PUT');
  Future<void> toggleDishAvailabilityAsync(Dish d) => _write(
    () => toggleDishAvailability(d),
    'dishes',
    {...d.toJson(), 'available': !d.available},
    'PUT',
  );
  Future<void> savePromoAsync(PromoCode p) =>
      _write(() => savePromo(p), 'promos', p.toJson(), 'PUT');
  Future<void> deletePromoAsync(PromoCode p) => _write(
    () => deletePromo(p),
    'promos/${Uri.encodeComponent(p.code)}',
    null,
    'DELETE',
  );
  Future<void> togglePromoAsync(PromoCode p) => _write(
    () => togglePromo(p),
    'promos',
    {...p.toJson(), 'active': !p.active},
    'PUT',
  );
}
