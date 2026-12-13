// Données de démonstration (synthétiques) : comptes, carte du Riad Zaafrane,
// avis, codes promo et commandes. Les restaurants voisins et la flotte de
// livreurs sont dans seed_marketplace.dart. Les noms, prix et avis sont
// inventés ; les photos viennent de banques d'images libres
// (voir assets/dishes/CREDITS.md).

import '../models/models.dart';
import '../state/password.dart';
import 'seed_marketplace.dart';

const String kDemoPassword = 'demo1234';

List<AppUser> seedUsers() => [
  AppUser(
    id: 'u-client',
    name: 'Inès Bennani',
    email: 'client@demo.fr',
    passwordHash: hashPassword(kDemoPassword),
    phone: '06 61 23 45 78',
    address: '18 avenue Yacoub El Mansour, Majorelle',
  ),
  AppUser(
    id: 'u-resto',
    name: 'Karim Alaoui',
    email: 'resto@demo.fr',
    passwordHash: hashPassword(kDemoPassword),
    role: UserRole.restaurateur,
    phone: '05 24 38 12 40',
    address: 'Riad Zaafrane, 14 rue Dar El Bacha, Mouassine, Médina',
    restaurantId: 'riad',
  ),
  AppUser(
    id: 'u-livreur',
    name: 'Youssef Haddad',
    email: 'livreur@demo.fr',
    passwordHash: hashPassword(kDemoPassword),
    role: UserRole.livreur,
    phone: '07 70 12 34 56',
  ),
  AppUser(
    id: 'u-ops',
    name: 'Kenza Berrada',
    email: 'ops@demo.fr',
    passwordHash: hashPassword(kDemoPassword),
    role: UserRole.operations,
    phone: '05 24 30 00 00',
  ),
];

String _img(String slug) => 'assets/dishes/$slug.jpg';

/// Toutes les cartes : le Riad Zaafrane puis les restaurants voisins.
List<Dish> seedDishes() => [..._riadDishes(), ...seedMarketplaceDishes()];

List<Dish> _riadDishes() => [
  // Entrées
  Dish(
    id: 'harira',
    restaurantId: 'riad',
    name: 'Harira',
    category: DishCategory.entree,
    description: 'La soupe des soirs de fête : tomates, lentilles et pois chiches, relevée de coriandre fraîche et servie avec une datte.',
    ingredients: [
      'Tomate',
      'Lentilles',
      'Pois chiches',
      'Céleri',
      'Coriandre',
      'Gingembre',
    ],
    priceCents: 2500,
    image: _img('harira'),
    vegetarian: true,
  ),
  Dish(
    id: 'salade-marocaine',
    restaurantId: 'riad',
    name: 'Salade marocaine',
    category: DishCategory.entree,
    description: 'Tomates, concombre et oignon rouge taillés fin, citron, cumin et persil plat.',
    ingredients: [
      'Tomate',
      'Concombre',
      'Oignon rouge',
      'Persil',
      'Citron',
      'Cumin',
    ],
    priceCents: 3000,
    image: _img('salade_marocaine'),
    vegetarian: true,
  ),
  Dish(
    id: 'zaalouk',
    restaurantId: 'riad',
    name: 'Zaalouk',
    category: DishCategory.entree,
    description: 'Caviar d’aubergines fumées à la tomate, ail et paprika doux, servi avec du pain khobz.',
    ingredients: [
      'Aubergine',
      'Tomate',
      'Ail',
      'Paprika',
      'Huile d’olive',
      'Pain khobz',
    ],
    priceCents: 3000,
    image: _img('zaalouk'),
    vegetarian: true,
  ),
  Dish(
    id: 'briouates',
    restaurantId: 'riad',
    name: 'Briouates au fromage',
    category: DishCategory.entree,
    description: 'Quatre triangles croustillants de feuille de brick, farcis au fromage frais et à la menthe.',
    ingredients: ['Feuille de brick', 'Fromage frais', 'Menthe', 'Œuf'],
    priceCents: 4000,
    image: _img('briouates'),
    vegetarian: true,
  ),
  // Plats
  Dish(
    id: 'tajine-agneau',
    restaurantId: 'riad',
    name: 'Tajine d’agneau aux pruneaux',
    category: DishCategory.plat,
    description: 'Épaule d’agneau mijotée trois heures, pruneaux confits au miel, amandes grillées et graines de sésame.',
    ingredients: [
      'Agneau',
      'Pruneaux',
      'Amandes',
      'Miel',
      'Cannelle',
      'Sésame',
    ],
    priceCents: 11000,
    image: _img('tajine_agneau'),
  ),
  Dish(
    id: 'tajine-poulet',
    restaurantId: 'riad',
    name: 'Tajine de poulet au citron confit',
    category: DishCategory.plat,
    description: 'Poulet fermier, citron confit maison, olives violettes et sauce safranée.',
    ingredients: [
      'Poulet',
      'Citron confit',
      'Olives',
      'Safran',
      'Oignon',
      'Gingembre',
    ],
    priceCents: 8500,
    image: _img('tajine_poulet'),
  ),
  Dish(
    id: 'couscous-royal',
    restaurantId: 'riad',
    name: 'Couscous royal',
    category: DishCategory.plat,
    description: 'Semoule roulée à la main, merguez, poulet et brochette d’agneau, bouillon aux sept légumes.',
    ingredients: [
      'Semoule',
      'Merguez',
      'Poulet',
      'Agneau',
      'Carotte',
      'Courgette',
      'Pois chiches',
    ],
    priceCents: 12000,
    image: _img('couscous_royal'),
    spicy: true,
  ),
  Dish(
    id: 'couscous-legumes',
    restaurantId: 'riad',
    name: 'Couscous aux sept légumes',
    category: DishCategory.plat,
    description: 'La version végétarienne : légumes de saison, tfaya d’oignons aux raisins secs.',
    ingredients: [
      'Semoule',
      'Carotte',
      'Navet',
      'Courgette',
      'Potiron',
      'Pois chiches',
      'Raisins secs',
    ],
    priceCents: 7500,
    image: _img('couscous_legumes'),
    vegetarian: true,
  ),
  Dish(
    id: 'pastilla',
    restaurantId: 'riad',
    name: 'Pastilla au poulet',
    category: DishCategory.plat,
    description: 'Feuilletée, sucrée-salée : poulet effiloché, amandes, œufs et cannelle, saupoudrée de sucre glace.',
    ingredients: [
      'Feuille de brick',
      'Poulet',
      'Amandes',
      'Œuf',
      'Cannelle',
      'Sucre glace',
    ],
    priceCents: 9000,
    image: _img('pastilla'),
  ),
  Dish(
    id: 'tajine-kefta',
    restaurantId: 'riad',
    name: 'Tajine kefta aux œufs',
    category: DishCategory.plat,
    description: 'Boulettes de bœuf au cumin dans une sauce tomate, œufs cuits au four dans le tajine.',
    ingredients: [
      'Bœuf haché',
      'Tomate',
      'Œufs',
      'Cumin',
      'Coriandre',
      'Piment',
    ],
    priceCents: 7000,
    image: _img('tajine_kefta'),
    spicy: true,
  ),
  // Desserts
  Dish(
    id: 'cornes-gazelle',
    restaurantId: 'riad',
    name: 'Cornes de gazelle',
    category: DishCategory.dessert,
    description: 'Quatre croissants de pâte fine fourrés à la pâte d’amande et à la fleur d’oranger.',
    ingredients: ['Amandes', 'Fleur d’oranger', 'Farine', 'Beurre'],
    priceCents: 3500,
    image: _img('cornes_gazelle'),
    vegetarian: true,
  ),
  Dish(
    id: 'chebakia',
    restaurantId: 'andalous',
    name: 'Chebakia',
    category: DishCategory.dessert,
    description: 'Fleurs de pâte au sésame, frites puis trempées dans le miel parfumé à l’anis.',
    ingredients: ['Farine', 'Sésame', 'Miel', 'Anis', 'Safran'],
    priceCents: 3000,
    image: _img('chebakia'),
    vegetarian: true,
  ),
  Dish(
    id: 'msemen',
    restaurantId: 'andalous',
    name: 'Msemen au miel',
    category: DishCategory.dessert,
    description:
        'Crêpes feuilletées dorées à la poêle, beurre fondu et miel de thym.',
    ingredients: ['Farine', 'Semoule fine', 'Beurre', 'Miel'],
    priceCents: 2000,
    image: _img('msemen'),
    vegetarian: true,
  ),
  Dish(
    id: 'oranges-cannelle',
    restaurantId: 'riad',
    name: 'Oranges à la cannelle',
    category: DishCategory.dessert,
    description: 'Rondelles d’oranges, cannelle et eau de fleur d’oranger. Frais et léger.',
    ingredients: ['Orange', 'Cannelle', 'Fleur d’oranger', 'Menthe'],
    priceCents: 2500,
    image: _img('oranges_cannelle'),
    vegetarian: true,
  ),
  // Boissons
  Dish(
    id: 'the-menthe',
    restaurantId: 'riad',
    name: 'Thé à la menthe',
    category: DishCategory.boisson,
    description: 'Thé vert gunpowder et menthe fraîche, servi sucré. 50 cl.',
    ingredients: ['Thé vert', 'Menthe fraîche', 'Sucre'],
    priceCents: 2000,
    image: _img('the_menthe'),
    vegetarian: true,
  ),
  Dish(
    id: 'jus-orange',
    restaurantId: 'riad',
    name: 'Jus d’orange pressé',
    category: DishCategory.boisson,
    description: 'Pressé à la commande. 33 cl.',
    ingredients: ['Orange'],
    priceCents: 2000,
    image: _img('jus_orange'),
    vegetarian: true,
  ),
  Dish(
    id: 'jus-avocat',
    restaurantId: 'riad',
    name: 'Jus d’avocat',
    category: DishCategory.boisson,
    description: 'Avocat, lait et une touche de miel, mixés minute. 33 cl.',
    ingredients: ['Avocat', 'Lait', 'Miel'],
    priceCents: 3000,
    image: _img('jus_avocat'),
    vegetarian: true,
  ),
];

List<Review> seedReviews() {
  final now = DateTime.now();
  var n = 0;
  Review r(String dish, String who, int rating, String text, int daysAgo) =>
      Review(
        id: 'seed-${n++}',
        dishId: dish,
        userId: 'seed-$who',
        userName: who,
        rating: rating,
        comment: text,
        date: now.subtract(Duration(days: daysAgo)),
      );
  return [
    r(
      'tajine-agneau',
      'Kenza',
      5,
      'La viande se défait à la fourchette, les pruneaux sont parfaits.',
      2,
    ),
    r('tajine-agneau', 'Omar', 5, 'Généreux et bien chaud à l’arrivée.', 6),
    r('tajine-agneau', 'Nadia', 4, 'Très bon, un peu sucré à mon goût.', 12),
    r(
      'couscous-royal',
      'Reda',
      5,
      'La semoule est légère, le bouillon a du goût. On recommande.',
      3,
    ),
    r('couscous-royal', 'Leïla', 4, 'Merguez excellentes, portion énorme.', 9),
    r(
      'pastilla',
      'Sofiane',
      5,
      'Croustillante même après la livraison. Bravo.',
      1,
    ),
    r('pastilla', 'Ghita', 5, 'Le sucré-salé est très bien dosé.', 15),
    r(
      'tajine-poulet',
      'Hamza',
      4,
      'Le citron confit fait toute la différence.',
      5,
    ),
    r('tajine-poulet', 'Amel', 5, 'Comme chez ma grand-mère.', 20),
    r('tajine-kefta', 'Ilyas', 4, 'Bien relevé, les œufs sont coulants.', 4),
    r(
      'couscous-legumes',
      'Zineb',
      4,
      'Parfait pour les végétariens, la tfaya est top.',
      8,
    ),
    r('harira', 'Yanis', 5, 'Réconfortante, épaisse comme il faut.', 2),
    r(
      'harira',
      'Imane',
      4,
      'Bonne soupe, j’aurais aimé un peu plus de coriandre.',
      11,
    ),
    r('salade-marocaine', 'Anas', 4, 'Fraîche et bien assaisonnée.', 7),
    r('zaalouk', 'Sara', 5, 'Le goût fumé est incroyable.', 3),
    r(
      'briouates',
      'Reda',
      4,
      'Croustillantes, la menthe apporte de la fraîcheur.',
      10,
    ),
    r('cornes-gazelle', 'Nadia', 5, 'Fondantes, pas trop sucrées.', 4),
    r('chebakia', 'Omar', 4, 'Très bonnes avec le thé.', 13),
    r('msemen', 'Kenza', 5, 'Le miel de thym, quel bonheur.', 6),
    r('oranges-cannelle', 'Leïla', 4, 'Simple et frais après un tajine.', 9),
    r('the-menthe', 'Sofiane', 5, 'Bien mentholé, comme il faut.', 1),
    r('the-menthe', 'Ghita', 4, 'Un peu trop sucré pour moi.', 14),
    r('jus-orange', 'Hamza', 4, 'Vraiment pressé, ça se sent.', 5),
    r('jus-avocat', 'Amel', 5, 'Onctueux, une découverte.', 2),
    ...seedMarketplaceReviews(seedMarketplaceDishes()),
  ];
}

List<PromoCode> seedPromos() => [
  PromoCode(
    code: 'BIENVENUE10',
    description: '10 % sur votre commande',
    percent: 10,
  ),
  PromoCode(
    code: 'ZAAFRANE30',
    description: '30 DH offerts dès 200 DH d’achat',
    amountCents: 3000,
    minSubtotalCents: 20000,
    restaurantId: 'riad',
  ),
  PromoCode(
    code: 'MEZZE15',
    description: '15 % sur les mezze',
    percent: 15,
    restaurantId: 'beyrouth',
  ),
  PromoCode(
    code: 'RAMADAN20',
    description: '20 % pendant le Ramadan (expiré)',
    percent: 20,
    active: false,
  ),
];

/// Commandes passées et en cours pour que chaque rôle ait quelque chose à montrer.
List<Order> seedOrders() {
  final now = DateTime.now();
  DateTime ago(Duration d) => now.subtract(d);
  OrderItem item(String id, String name, int cents, int qty) =>
      OrderItem(dishId: id, name: name, unitPriceCents: cents, quantity: qty);
  void stamp(Order o, int prep, int pickup, int done) => o.history
    ..[OrderStatus.enPreparation] = o.createdAt.add(Duration(minutes: prep))
    ..[OrderStatus.enLivraison] = o.createdAt.add(Duration(minutes: pickup))
    ..[OrderStatus.livree] = o.createdAt.add(Duration(minutes: done));

  final o0 = Order(
    id: 1036,
    userId: 'u-client',
    customerName: 'Inès Bennani',
    restaurantId: 'beyrouth',
    restaurantName: 'Beyrouth Mezze',
    items: [
      item('beyrouth-falafel', 'Falafels (6)', 4000, 1),
      item('beyrouth-chawarma', 'Assiette chawarma poulet', 7500, 1),
      item('beyrouth-houmous', 'Houmous', 3500, 1),
    ],
    subtotalCents: 15000,
    deliveryFeeCents: 900,
    discountCents: 0,
    address: '18 avenue Yacoub El Mansour, Majorelle',
    area: 0,
    payment: PaymentMethod.carteTest,
    cardLast4: '4242',
    createdAt: ago(const Duration(days: 6, hours: 1)),
    status: OrderStatus.livree,
    courierId: 'c-nadia',
    courierName: 'Nadia K.',
    ready: true,
  );
  stamp(o0, 2, 14, 22);

  final o1 = Order(
    id: 1038,
    userId: 'u-client',
    customerName: 'Inès Bennani',
    restaurantId: 'riad',
    restaurantName: 'Riad Zaafrane',
    items: [
      item('tajine-agneau', 'Tajine d’agneau aux pruneaux', 11000, 1),
      item('harira', 'Harira', 2500, 2),
      item('the-menthe', 'Thé à la menthe', 2000, 2),
    ],
    subtotalCents: 11000 + 5000 + 4000,
    deliveryFeeCents: 1500,
    discountCents: 0,
    address: '18 avenue Yacoub El Mansour, Majorelle',
    area: 0,
    payment: PaymentMethod.carteTest,
    cardLast4: '4242',
    createdAt: ago(const Duration(days: 3, hours: 2)),
    status: OrderStatus.livree,
    courierId: 'u-livreur',
    courierName: 'Youssef H.',
    ready: true,
  );
  stamp(o1, 3, 21, 34);

  final o2 = Order(
    id: 1039,
    userId: 'u-client',
    customerName: 'Inès Bennani',
    restaurantId: 'riad',
    restaurantName: 'Riad Zaafrane',
    items: [
      item('couscous-royal', 'Couscous royal', 12000, 2),
      item('cornes-gazelle', 'Cornes de gazelle', 3500, 1),
    ],
    subtotalCents: 24000 + 3500,
    deliveryFeeCents: 1500,
    discountCents: 3000,
    promoCode: 'ZAAFRANE30',
    address: '18 avenue Yacoub El Mansour, Majorelle',
    area: 0,
    payment: PaymentMethod.especes,
    createdAt: ago(const Duration(days: 1, hours: 4)),
    status: OrderStatus.livree,
    courierId: 'u-livreur',
    courierName: 'Youssef H.',
    ready: true,
  );
  stamp(o2, 2, 19, 31);

  // Commandes d'autres clients au Riad, pour le back-office du restaurateur.
  final o3 = Order(
    id: 1040,
    userId: 'seed-client-2',
    customerName: 'Omar Tazi',
    restaurantId: 'riad',
    restaurantName: 'Riad Zaafrane',
    items: [
      item('pastilla', 'Pastilla au poulet', 9000, 1),
      item('zaalouk', 'Zaalouk', 3000, 1),
    ],
    subtotalCents: 12000,
    deliveryFeeCents: 1500,
    discountCents: 0,
    address: 'Riad Dar Lalla, derb Dabachi, Médina',
    area: 1,
    payment: PaymentMethod.carteTest,
    cardLast4: '4242',
    createdAt: ago(const Duration(minutes: 14)),
    status: OrderStatus.enPreparation,
    prepRemaining: 20,
  );
  o3.history[OrderStatus.enPreparation] = o3.createdAt.add(
    const Duration(minutes: 2),
  );

  final o4 = Order(
    id: 1041,
    userId: 'seed-client-3',
    customerName: 'Sara El Fassi',
    restaurantId: 'riad',
    restaurantName: 'Riad Zaafrane',
    items: [
      item('tajine-poulet', 'Tajine de poulet au citron confit', 8500, 2),
      item('jus-orange', 'Jus d’orange pressé', 2000, 2),
    ],
    subtotalCents: 21000,
    deliveryFeeCents: 1500,
    discountCents: 2100,
    promoCode: 'BIENVENUE10',
    address: '9 rue Ibn Aicha, Guéliz',
    area: 2,
    payment: PaymentMethod.especes,
    note: 'Immeuble Atlas, 3e étage. Appelez en arrivant.',
    createdAt: ago(const Duration(minutes: 4)),
  );

  return [o0, o1, o2, o3, o4];
}
