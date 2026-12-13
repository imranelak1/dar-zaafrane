---
version: 1
slug: "lib-screens-client-menu-screen-dart"
primary_target: "lib/screens/client/menu_screen.dart"
related_targets: ["lib/main.dart"]
---

# Surface brief: Dar Zaafrane mobile app (client, restaurateur, livreur)

Scope: the whole Flutter app. Visitor mode: Operate. Audience: hungry customers ordering on a phone; the restaurant's staff at the pass; a courier; a school jury walking every user story with demo accounts. Constraints: Material 3 controls and navigation, French copy, synthetic demo content labelled as such.

Chosen direction: Majorelle, the garden blue (IMPECCABLE'S PICK, chosen over the re-rolled assignment Chaouen). Memorable moment: the Majorelle-blue wall framing every screen top and bottom, with the one thing that is yours (selected tab, chip, cart count, current order step) sitting in lemon yellow like a glazed pot against it.

## Direction contract

THESIS: The app is the Majorelle garden wall: a drenched Majorelle-blue shell frames each screen, the food sits on clean white in between, and lemon yellow marks whatever belongs to the user right now. It refuses the category default of a white screen with one orange accent and big rounded hero cards.

OWN-WORLD: Majorelle blue #3445A8 owns the top app bar and the bottom navigation bar (both drenched, white text). Lemon #F4C430 with ink #16193A is the selection colour: nav indicator pill, selected chips, add buttons, the current order step. Cactus green #2F6B45 carries ratings and success. Ground #F4F6FB, white rows on 1px #DDE1EE hairlines, ink #16193A, muted #4D5275. Alexandria throughout (400 to 800). Dish photos are round, like plates seen from above. Dark theme: deep Majorelle #1E2766 shell on #0F1230.

STORY: The customer sees the house, the delivery time and a search field, browses by category in dense rows, adds dishes in one tap, pays (test mode or cash), then watches the courier cross the 11e on a live map while four lemon pots fill in. The restaurateur advances orders on a dense board; the courier accepts and delivers.

FIRST VIEWPORT: Menu screen at 390x844. Majorelle top bar: house name 28sp bold, cuisine and ETA line, white 48dp pill search field. Below it, on the ground, a row of category chips with the active one flooded lemon. Then a "Plats" heading and white dish rows: 84dp round photo, name, ingredients line, price in tabular figures, cactus rating, 40dp lemon add button with a 48dp hit area. Majorelle bottom navigation with a lemon indicator pill; the live order bar sits directly above it when an order is active.

FORM: Grounded candidate 1 of my re-roll list (Majorelle garden), presented as IMPECCABLE'S PICK; seed:f8982c8e3cd86f0f. Signature move: "les pots" — order status drawn as four round pots along a blue wall strip; finished pots are filled lemon, the current pot carries a cactus ring, pending pots are outlines. Kept raises: sold-out dishes stay visible, struck through and greyed; every status stays stamped with its time; selection floods the chip; one 8dp grid; tabular figures on the kitchen board.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Open decisions

- Map sharpness at 2x (finish review, fix 4, scored partial): standard OpenStreetMap tiles are 256 px and render slightly soft on high-density screens. `retinaMode` was tried and reverted (≈4× tile requests, slower post-payment map, against the OSM tile usage policy). Not yet decided by the user: (a) switch to an OSM-based provider serving @2x tiles (e.g. CARTO Voyager with `{r}` and "© OpenStreetMap © CARTO" attribution), or (b) accept soft tiles. Current build ships (b) as the builder's default, pending the user's call.

## System change: zellige (2026-12-13)

Pinned by the user: "the design should be like moroccan zelij majorelle type theme". The Majorelle world is kept and gains Fez zellige as its material:
- Wall: every Majorelle surface (app bars, menu header, navigation bar/rail, live-order bar, tracking band, login header) is tiled tone-on-tone with 8-point khatam stars and corner diamonds (`ZelligeWall`, tile #3B4EB6 / joint #2B3A94 on #3445A8; dark #24307A / #18205A on #1E2766), low enough in contrast that white text stays AA.
- Frieze: a 16dp polychrome zellige band (Majorelle and cactus stars whose points meet, joint-blue diamonds, glaze-white ground, joint-blue fillets top and bottom) sits under every header, like a riad's tiled dado (`ZelligeFrieze`, `DzAppBar`). No lemon in any ornament.
- Signature move is now "les étoiles": the four order steps are khatam stars (done = lemon + check, current = ring, pending = outline). On the wall the step row sits on a plain Majorelle lane so the steps never dissolve into the tile stars. Kitchen "en préparation" is terracotta, never lemon. Ratings, review stars and the section bullets use the same khatam shape; empty states sit in a khatam medallion.
- Dish photos stay round plates. Lemon keeps its "yours right now" rule.
- Web presentation: the browser backdrop behind the phone is a pale tone-on-tone zellige wall.
