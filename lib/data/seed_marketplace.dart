// Données de démonstration de la place de marché : restaurants partenaires,
// leurs cartes, la flotte de livreurs et les clients simulés.
// Tous les noms sont inventés ; les photos viennent de banques d'images libres
// (voir assets/dishes/CREDITS.md).

import '../models/models.dart';

String _img(String slug) => 'assets/dishes/$slug.jpg';

List<Restaurant> seedRestaurants() => [
  Restaurant(
    id: 'riad',
    name: 'Riad Zaafrane',
    monogram: 'RZ',
    cuisine: Cuisine.marocain,
    tagline: 'Tajines, couscous et pastilla faits maison',
    cover: _img('tajine_agneau'),
    address: '14 rue Dar El Bacha, Mouassine, Médina',
    prepMinutes: 15,
    deliveryFeeCents: 1500,
    minOrderCents: 8000,
    priceLevel: 2,
    // Restaurant du compte de démo : on accepte et on prépare à la main.
    autoPilot: false,
  ),
  Restaurant(
    id: 'beyrouth',
    name: 'Beyrouth Mezze',
    monogram: 'BM',
    cuisine: Cuisine.libanais,
    tagline: 'Mezze, chawarma et manakish au four',
    cover: _img('chawarma'),
    address: '21 rue de la Liberté, Guéliz',
    prepMinutes: 10,
    deliveryFeeCents: 900,
    minOrderCents: 6000,
    priceLevel: 2,
  ),
  Restaurant(
    id: 'anatolia',
    name: 'Anatolia Grill',
    monogram: 'AG',
    cuisine: Cuisine.turc,
    tagline: 'Grillades au charbon, pide et lahmacun',
    cover: _img('adana_kebab'),
    address: '8 avenue Echouhada, Hivernage',
    prepMinutes: 12,
    deliveryFeeCents: 1200,
    minOrderCents: 7000,
    priceLevel: 2,
  ),
  Restaurant(
    id: 'sfax',
    name: 'Sfax Street Food',
    monogram: 'SF',
    cuisine: Cuisine.tunisien,
    tagline: 'Lablabi, méchouia et makroud comme à Sfax',
    cover: _img('lablabi'),
    address: '5 rue Tensift, Semlalia',
    prepMinutes: 8,
    deliveryFeeCents: 0,
    minOrderCents: 4000,
    priceLevel: 1,
  ),
  Restaurant(
    id: 'andalous',
    name: 'Pâtisserie Al Andalous',
    monogram: 'AA',
    cuisine: Cuisine.douceurs,
    tagline: 'Pâtisseries orientales et thé à la menthe',
    cover: _img('chebakia'),
    address: '33 rue Bab Agnaou, Médina',
    prepMinutes: 6,
    deliveryFeeCents: 900,
    minOrderCents: 4000,
    priceLevel: 1,
  ),
  Restaurant(
    id: 'kalimera',
    name: 'Kalimera',
    monogram: 'K',
    cuisine: Cuisine.grec,
    tagline: 'Souvlaki, mezzés et douceurs au miel',
    cover: _img('souvlaki'),
    address: '112 avenue Hassan II, Guéliz',
    prepMinutes: 10,
    deliveryFeeCents: 1500,
    minOrderCents: 8000,
    priceLevel: 2,
  ),
  Restaurant(
    id: 'atlas',
    name: 'Jardin d’Atlas',
    monogram: 'JA',
    cuisine: Cuisine.vegetarien,
    tagline: 'Bowls et plats végétariens de la Méditerranée',
    cover: _img('bowl_mediterraneen'),
    address: '7 rue Yves Saint Laurent, Majorelle',
    prepMinutes: 8,
    deliveryFeeCents: 1200,
    minOrderCents: 6000,
    priceLevel: 2,
  ),
];

Dish _dish(
  String restaurantId,
  String slug,
  String name,
  DishCategory category,
  int priceCents,
  String description,
  List<String> ingredients, {
  bool vegetarian = false,
  bool spicy = false,
  String? image,
}) => Dish(
  id: '$restaurantId-${slug.replaceAll('_', '-')}',
  restaurantId: restaurantId,
  name: name,
  category: category,
  description: description,
  ingredients: ingredients,
  priceCents: priceCents,
  image: _img(image ?? slug),
  vegetarian: vegetarian,
  spicy: spicy,
);

/// Cartes des restaurants voisins (le Riad garde sa carte historique ; ses
/// chebakia et son msemen sont vendus par la Pâtisserie Al Andalous).
List<Dish> seedMarketplaceDishes() {
  const e = DishCategory.entree,
      p = DishCategory.plat,
      d = DishCategory.dessert,
      b = DishCategory.boisson;
  return [
    // Beyrouth Mezze
    _dish(
      'beyrouth',
      'houmous',
      'Houmous',
      e,
      3500,
      'Pois chiches écrasés au tahini, citron et huile d’olive, servi avec du pain pita.',
      ['Pois chiches', 'Tahini', 'Citron', 'Ail', 'Huile d’olive', 'Pain pita'],
      vegetarian: true,
    ),
    _dish(
      'beyrouth',
      'taboule',
      'Taboulé libanais',
      e,
      3500,
      'Beaucoup de persil, un peu de boulgour : tomate, menthe, citron et huile d’olive.',
      ['Persil', 'Boulgour', 'Tomate', 'Menthe', 'Citron'],
      vegetarian: true,
    ),
    _dish(
      'beyrouth',
      'falafel',
      'Falafels (6)',
      e,
      4000,
      'Croquettes de pois chiches et de fèves aux herbes, sauce tahini.',
      ['Pois chiches', 'Fèves', 'Coriandre', 'Cumin', 'Tahini'],
      vegetarian: true,
    ),
    _dish(
      'beyrouth',
      'fattouche',
      'Fattouche',
      e,
      4000,
      'Salade croquante, pain pita grillé, radis, sumac et mélasse de grenade.',
      ['Laitue', 'Tomate', 'Radis', 'Pain pita', 'Sumac', 'Grenade'],
      vegetarian: true,
    ),
    _dish(
      'beyrouth',
      'chawarma',
      'Assiette chawarma poulet',
      p,
      7500,
      'Poulet mariné aux sept épices, toum à l’ail, pickles et riz vermicelle.',
      ['Poulet', 'Sept épices', 'Ail', 'Pickles', 'Riz'],
    ),
    _dish(
      'beyrouth',
      'manakish',
      'Manakish zaatar',
      p,
      4500,
      'Galette cuite au four, zaatar et huile d’olive, tomate et menthe fraîche.',
      ['Farine', 'Zaatar', 'Sésame', 'Huile d’olive', 'Tomate', 'Menthe'],
      vegetarian: true,
    ),
    // Anatolia Grill
    _dish(
      'anatolia',
      'mercimek',
      'Soupe de lentilles corail',
      e,
      3000,
      'Mercimek çorbası : lentilles corail, cumin, citron et piment d’Alep.',
      ['Lentilles corail', 'Oignon', 'Cumin', 'Citron', 'Piment d’Alep'],
      vegetarian: true,
    ),
    _dish(
      'anatolia',
      'lahmacun',
      'Lahmacun',
      p,
      4000,
      'Galette fine au bœuf haché, tomate, persil et oignon, à rouler avec du citron.',
      ['Farine', 'Bœuf haché', 'Tomate', 'Persil', 'Oignon', 'Citron'],
    ),
    _dish(
      'anatolia',
      'pide',
      'Pide fromage et sucuk',
      p,
      6500,
      'Pain en barque cuit au four, fromage kaşar fondu et saucisse épicée sucuk.',
      ['Farine', 'Fromage kaşar', 'Sucuk', 'Œuf', 'Poivron'],
      spicy: true,
    ),
    _dish(
      'anatolia',
      'adana_kebab',
      'Adana kebab',
      p,
      9000,
      'Brochette d’agneau haché au piment, grillée au charbon, boulgour et salade de berger.',
      ['Agneau', 'Piment', 'Boulgour', 'Tomate', 'Oignon', 'Persil'],
      spicy: true,
    ),
    _dish(
      'anatolia',
      'baklava',
      'Baklava à la pistache',
      d,
      3500,
      'Pâte filo, pistaches et sirop léger. Quatre pièces.',
      ['Pâte filo', 'Pistaches', 'Beurre', 'Sirop'],
      vegetarian: true,
    ),
    _dish(
      'anatolia',
      'ayran',
      'Ayran',
      b,
      1500,
      'Yaourt battu, eau et une pincée de sel. 30 cl.',
      ['Yaourt', 'Eau', 'Sel'],
      vegetarian: true,
    ),
    // Sfax Street Food
    _dish(
      'sfax',
      'mechouia',
      'Salade méchouia',
      e,
      3000,
      'Poivrons rouges grillés au feu, ail, carvi et huile d’olive. Servie tiède.',
      ['Poivron rouge', 'Ail', 'Carvi', 'Huile d’olive', 'Piment'],
      vegetarian: true,
      spicy: true,
    ),
    _dish(
      'sfax',
      'lablabi',
      'Lablabi',
      p,
      3500,
      'Pois chiches mijotés au cumin et à l’ail, harissa et citron servis à part.',
      ['Pois chiches', 'Cumin', 'Ail', 'Harissa', 'Citron'],
      vegetarian: true,
      spicy: true,
    ),
    _dish(
      'sfax',
      'makroud',
      'Makroud aux dattes (3)',
      d,
      2000,
      'Losanges de semoule fourrés aux dattes, frits puis trempés dans le miel.',
      ['Semoule', 'Dattes', 'Miel', 'Fleur d’oranger'],
      vegetarian: true,
    ),
    // Pâtisserie Al Andalous
    _dish(
      'andalous',
      'sfenj',
      'Sfenj sucrés (3)',
      d,
      1500,
      'Beignets en anneau, croustillants dehors et moelleux dedans.',
      ['Farine', 'Levure', 'Sucre'],
      vegetarian: true,
    ),
    _dish(
      'andalous',
      'ghriba',
      'Ghriba aux amandes (4)',
      d,
      2500,
      'Biscuits craquelés à l’amande et au citron, fondants à cœur.',
      ['Amandes', 'Sucre glace', 'Œuf', 'Citron'],
      vegetarian: true,
    ),
    _dish(
      'andalous',
      'basbousa',
      'Basboussa (2 parts)',
      d,
      2500,
      'Gâteau de semoule à la noix de coco, imbibé de sirop à la fleur d’oranger.',
      ['Semoule', 'Noix de coco', 'Yaourt', 'Sirop'],
      vegetarian: true,
    ),
    _dish(
      'andalous',
      'the_theiere',
      'Thé à la menthe (théière)',
      b,
      3000,
      'Théière de 60 cl, menthe fraîche et thé vert gunpowder, à partager.',
      ['Thé vert', 'Menthe fraîche', 'Sucre'],
      vegetarian: true,
      image: 'the_menthe',
    ),
    // Kalimera
    _dish(
      'kalimera',
      'tzatziki',
      'Tzatziki',
      e,
      3500,
      'Yaourt grec, concombre râpé, ail et aneth, filet d’huile d’olive.',
      ['Yaourt grec', 'Concombre', 'Ail', 'Aneth', 'Huile d’olive'],
      vegetarian: true,
    ),
    _dish(
      'kalimera',
      'spanakopita',
      'Spanakopita',
      e,
      4500,
      'Feuilleté aux épinards et à la feta, aneth et oignon nouveau.',
      ['Pâte filo', 'Épinards', 'Feta', 'Aneth', 'Oignon nouveau'],
      vegetarian: true,
    ),
    _dish(
      'kalimera',
      'salade_grecque',
      'Salade grecque',
      e,
      5500,
      'Tomate, concombre, oignon rouge, olives de Kalamata et bloc de feta à l’origan.',
      ['Tomate', 'Concombre', 'Oignon rouge', 'Olives', 'Feta', 'Origan'],
      vegetarian: true,
    ),
    _dish(
      'kalimera',
      'souvlaki',
      'Souvlaki de poulet',
      p,
      8000,
      'Brochettes marinées au citron et à l’origan, pita, tzatziki et frites.',
      ['Poulet', 'Citron', 'Origan', 'Pain pita', 'Tzatziki'],
    ),
    _dish(
      'kalimera',
      'moussaka',
      'Moussaka',
      p,
      9000,
      'Aubergines, bœuf à la cannelle et béchamel gratinée, comme à Athènes.',
      ['Aubergine', 'Bœuf', 'Tomate', 'Cannelle', 'Béchamel'],
    ),
    _dish(
      'kalimera',
      'loukoumades',
      'Loukoumades',
      d,
      3500,
      'Beignets au miel de thym, cannelle et noix concassées.',
      ['Farine', 'Miel de thym', 'Cannelle', 'Noix'],
      vegetarian: true,
    ),
    // Jardin d'Atlas
    _dish(
      'atlas',
      'soupe_lentilles',
      'Soupe de lentilles au cumin',
      e,
      3000,
      'Lentilles vertes, carotte et céleri, cumin et citron. Servie avec du pain.',
      ['Lentilles', 'Carotte', 'Céleri', 'Cumin', 'Citron'],
      vegetarian: true,
    ),
    _dish(
      'atlas',
      'salade_pois_chiches',
      'Salade de pois chiches',
      e,
      4000,
      'Pois chiches, concombre, oignon rouge, persil, citron et sumac.',
      ['Pois chiches', 'Concombre', 'Oignon rouge', 'Persil', 'Sumac'],
      vegetarian: true,
    ),
    _dish(
      'atlas',
      'shakshuka',
      'Chakchouka',
      p,
      5500,
      'Œufs pochés dans une sauce tomate et poivrons au cumin, pain grillé.',
      ['Œufs', 'Tomate', 'Poivron', 'Cumin', 'Pain'],
      vegetarian: true,
      spicy: true,
    ),
    _dish(
      'atlas',
      'bowl_mediterraneen',
      'Bowl méditerranéen',
      p,
      7500,
      'Boulgour, houmous, falafels, légumes rôtis, chou rouge et sauce tahini.',
      ['Boulgour', 'Houmous', 'Falafels', 'Courgette', 'Chou rouge', 'Tahini'],
      vegetarian: true,
    ),
    _dish(
      'atlas',
      'limonade_menthe',
      'Limonade menthe-gingembre',
      b,
      2500,
      'Citron pressé, menthe fraîche et gingembre, peu sucrée. 33 cl.',
      ['Citron', 'Menthe', 'Gingembre'],
      vegetarian: true,
    ),
  ];
}

/// Avis générés pour les cartes voisines : notes variées, commentaires courts.
List<Review> seedMarketplaceReviews(List<Dish> dishes) {
  const names = [
    'Kenza', 'Omar', 'Nadia', 'Reda', 'Leïla', 'Sofiane', 'Ghita', //
    'Hamza', 'Amel', 'Ilyas', 'Zineb', 'Yanis', 'Imane', 'Anas', 'Mehdi',
    'Kawtar', 'Adam', 'Sara',
  ];
  const byCategory = {
    DishCategory.entree: [
      (5, 'Frais et plein de goût.'),
      (4, 'Parfait pour commencer, bien assaisonné.'),
      (5, 'On sent que tout est fait maison.'),
      (3, 'Bon, mais la portion est un peu petite.'),
    ],
    DishCategory.plat: [
      (5, 'Copieux et arrivé encore bien chaud.'),
      (4, 'Les épices sont bien dosées, je recommande.'),
      (5, 'Généreux, on a fini l’assiette à deux.'),
      (4, 'Très bon, un peu trop salé pour moi.'),
    ],
    DishCategory.dessert: [
      (5, 'Pas trop sucré, juste ce qu’il faut.'),
      (4, 'Parfait avec un thé.'),
      (5, 'Fondant, on en reprendra.'),
      (3, 'Un peu trop de sirop à mon goût.'),
    ],
    DishCategory.boisson: [
      (5, 'Bien frais à l’arrivée.'),
      (4, 'Rafraîchissant.'),
    ],
  };
  final now = DateTime.now();
  final out = <Review>[];
  var n = 0;
  for (final dish in dishes) {
    final pool = byCategory[dish.category]!;
    // Empreinte stable du plat : chaque carte a des notes un peu différentes.
    final h = dish.id.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0xffff);
    final count = 2 + h % 4; // 2 à 5 avis par plat
    for (var i = 0; i < count; i++) {
      final (rating, comment) = pool[(h + i * 5) % pool.length];
      final who = names[(h + i * 7) % names.length];
      out.add(
        Review(
          id: 'seed-m-${n++}',
          dishId: dish.id,
          userId: 'seed-$who',
          userName: who,
          rating: rating,
          comment: comment,
          date: now.subtract(Duration(days: 1 + (h + i * 3) % 24)),
        ),
      );
    }
  }
  return out;
}

/// La flotte : le livreur de démo (compte livreur@demo.fr) et six livreurs
/// simulés, répartis dans les quartiers.
List<Courier> seedCouriers() => [
  Courier(
    id: 'u-livreur',
    name: 'Youssef Haddad',
    vehicle: Vehicle.scooter,
    rating: 4.9,
    userId: 'u-livreur',
    area: 0,
    phase: CourierPhase.horsLigne,
    deliveries: 2,
    earningsCents: 3200, // 2 courses Riad → Majorelle à 16 DH
  ),
  _bot('c-nadia', 'Nadia Kettani', Vehicle.scooter, 4.8, 1, 9),
  _bot('c-malik', 'Malik Ouazzani', Vehicle.moto, 4.7, 2, 12),
  _bot('c-salma', 'Salma Idrissi', Vehicle.velo, 4.9, 3, 7),
  _bot('c-samir', 'Samir Benali', Vehicle.moto, 4.6, 4, 14),
  _bot('c-hajar', 'Hajar Chraibi', Vehicle.scooter, 4.8, 5, 5),
  _bot('c-rayan', 'Rayan Bouzid', Vehicle.scooter, 4.7, 0, 10),
];

/// Livreur simulé, avec les courses déjà faites cette semaine.
Courier _bot(
  String id,
  String name,
  Vehicle vehicle,
  double rating,
  int area,
  int deliveries,
) => Courier(
  id: id,
  name: name,
  vehicle: vehicle,
  rating: rating,
  area: area,
  deliveries: deliveries,
  earningsCents: deliveries * 1600,
);

/// Adresses types de chaque quartier livré (même ordre que `kAreas`).
const List<List<String>> kAreaAddresses = [
  [
    '18 avenue Yacoub El Mansour, Majorelle',
    'Résidence Al Yasmine, Majorelle',
    '6 rue Yves Saint Laurent, Majorelle',
  ],
  [
    'Riad Dar Lalla, derb Dabachi, Médina',
    '41 rue Riad Zitoun El Jedid, Médina',
    '12 derb Sidi Bouloukat, Médina',
  ],
  [
    '27 rue de Yougoslavie, Guéliz',
    '9 rue Ibn Aicha, Guéliz',
    'Résidence Les Palmiers, rue de la Liberté, Guéliz',
  ],
  [
    '3 rue El Araich, Hivernage',
    'Résidence Menara, boulevard Mohammed VI, Hivernage',
    '20 avenue Echouhada, Hivernage',
  ],
  [
    'Résidence Al Massira, Daoudiate',
    '54 lotissement Al Manar, Daoudiate',
    'Cité universitaire, Daoudiate',
  ],
  [
    '7 derb Oualidine, Kasbah',
    'Riad Dar Rahala, derb Rahala, Kasbah',
    '15 rue de la Kasbah, Kasbah',
  ],
];

/// Mots qui situent une adresse saisie dans un quartier (ordre de `kAreas`).
const List<List<String>> kAreaKeywords = [
  ['majorelle', 'yacoub', 'yves saint laurent'],
  ['medina', 'médina', 'dabachi', 'zitoun', 'mouassine', 'doukkala', 'jemaa'],
  ['gueliz', 'guéliz', 'yougoslavie', 'liberté', 'liberte', 'ibn aicha'],
  ['hivernage', 'araich', 'mohammed vi', 'echouhada', 'menara', 'ménara'],
  ['daoudiate', 'semlalia', 'manar', 'massira'],
  ['kasbah', 'oualidine', 'rahala', 'mellah', 'agnaou'],
];

/// Clients des commandes simulées (trafic de fond).
const List<String> kBackgroundCustomers = [
  'Hamza Benjelloun',
  'Leïla Amrani',
  'Ghita Lahlou',
  'Mehdi Ziani',
  'Zineb Bennis',
  'Anas Tahiri',
  'Yasmine Cherkaoui',
  'Othmane El Alami',
  'Imane Sqalli',
  'Adam Benhamou',
  'Julie Roux',
  'Ilyas Naciri',
];
