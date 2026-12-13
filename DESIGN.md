---
name: Dar Zaafrane
description: One Moroccan house's delivery app, framed by a Majorelle-blue wall tiled in Fez zellige, where lemon marks what is yours right now.
colors:
  majorelle: "#3445A8"
  majorelle-deep: "#1E2766"
  majorelle-tint: "#E3E7FA"
  shell-muted: "#D3D8F5"
  wall-tile: "#3B4EB6"
  wall-joint: "#2B3A94"
  lemon: "#F4C430"
  lemon-tint: "#FDF1C7"
  lemon-tint-ink: "#4A3800"
  cactus: "#2F6B45"
  cactus-tint: "#D4EBDC"
  cactus-tint-ink: "#0E3A20"
  ink: "#16193A"
  mute: "#4D5275"
  ground: "#F4F6FB"
  card: "#FFFFFF"
  frieze-glaze: "#FBFBF8"
  hairline: "#DDE1EE"
  outline: "#7D82A3"
  status-recue: "#7D88D6"
  status-preparation: "#C0603A"
  status-pending: "#B9BFD9"
  error: "#B3261E"
  night-ground: "#0F1230"
  night-card: "#171B40"
  night-hairline: "#2E335E"
  night-text: "#E9EBF8"
  night-muted: "#B1B5D8"
  night-periwinkle: "#B8C1FF"
  night-majorelle-bright: "#8E9BFF"
  night-cactus: "#7FCB98"
  night-shell-muted: "#B9C0EC"
  night-wall-tile: "#24307A"
  night-wall-joint: "#18205A"
  backdrop-ground: "#E6E9F4"
  backdrop-tile: "#DCE0EF"
  backdrop-joint: "#CFD4E8"
typography:
  display:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "36px"
    fontWeight: 800
    lineHeight: 1.1
    letterSpacing: "-0.5px"
  numeral:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "45px"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "0px"
    fontFeature: "tnum"
  headline:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
    letterSpacing: "-0.3px"
  headline-small:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "24px"
    fontWeight: 700
    lineHeight: 1.33
    letterSpacing: "-0.2px"
  title-large:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: "28px"
    letterSpacing: "0px"
  title:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "0.15px"
  title-small:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.43
    letterSpacing: "0.1px"
  price:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "16px"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "0.15px"
    fontFeature: "tnum"
  body-large:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0.5px"
  body:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.45
    letterSpacing: "0.25px"
  body-small:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
    letterSpacing: "0.4px"
  label:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.43
    letterSpacing: "0.1px"
  label-medium:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.5px"
  label-small:
    fontFamily: "Alexandria, sans-serif"
    fontSize: "11px"
    fontWeight: 500
    lineHeight: 1.45
    letterSpacing: "0.5px"
rounded:
  xs: "4px"
  md: "12px"
  lg: "16px"
  tag: "20px"
  stepper: "24px"
  full: "9999px"
spacing:
  xxs: "4px"
  xs: "8px"
  sm: "12px"
  md: "16px"
  gutter: "20px"
  lg: "24px"
  xl: "32px"
components:
  zellige-wall:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.card}"
    size: "30px"
  zellige-wall-dark:
    backgroundColor: "{colors.majorelle-deep}"
    textColor: "{colors.card}"
    size: "30px"
  zellige-star:
    backgroundColor: "{colors.wall-tile}"
    size: "24px"
  zellige-star-dark:
    backgroundColor: "{colors.night-wall-tile}"
    size: "24px"
  frieze:
    backgroundColor: "{colors.frieze-glaze}"
    height: "16px"
  frieze-login:
    backgroundColor: "{colors.frieze-glaze}"
    height: "18px"
  frieze-dark:
    backgroundColor: "{colors.night-card}"
    height: "16px"
  web-backdrop:
    backgroundColor: "{colors.backdrop-ground}"
    size: "64px"
  app-bar:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.card}"
    typography: "{typography.title-large}"
    height: "56px"
  app-bar-dark:
    backgroundColor: "{colors.majorelle-deep}"
    textColor: "{colors.card}"
    typography: "{typography.title-large}"
    height: "56px"
  menu-header:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.card}"
    typography: "{typography.headline}"
    padding: "0 20px 20px"
    height: "182px"
  search-pill:
    backgroundColor: "{colors.card}"
    textColor: "{colors.mute}"
    typography: "{typography.body-large}"
    rounded: "{rounded.full}"
    height: "48px"
  chip:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.full}"
    padding: "6px"
  chip-selected:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.full}"
    padding: "6px"
  button-primary:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.card}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "52px"
  button-lemon:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "52px"
  button-success:
    backgroundColor: "{colors.cactus}"
    textColor: "{colors.card}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "52px"
  button-tonal:
    backgroundColor: "{colors.lemon-tint}"
    textColor: "{colors.lemon-tint-ink}"
    typography: "{typography.title-small}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "52px"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.majorelle}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: "0 24px"
    height: "48px"
  button-text:
    backgroundColor: "transparent"
    textColor: "{colors.majorelle}"
    typography: "{typography.label}"
    padding: "0 12px"
    height: "48px"
  button-add:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    rounded: "{rounded.full}"
    size: "40px"
  input:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.body-large}"
    rounded: "{rounded.md}"
    padding: "16px"
  nav-bar:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.shell-muted}"
    typography: "{typography.label-medium}"
    height: "72px"
  nav-bar-dark:
    backgroundColor: "{colors.majorelle-deep}"
    textColor: "{colors.night-shell-muted}"
    typography: "{typography.label-medium}"
    height: "72px"
  nav-indicator:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    rounded: "{rounded.full}"
    width: "64px"
    height: "32px"
  badge:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    rounded: "{rounded.full}"
  badge-on-selected:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.lemon}"
    rounded: "{rounded.full}"
  dish-row:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.title}"
    padding: "12px 12px 12px 20px"
  dish-plate:
    rounded: "{rounded.full}"
    size: "84px"
  card:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.lg}"
    padding: "12px 8px 12px 16px"
  etoiles-band:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.shell-muted}"
    typography: "{typography.label-small}"
    rounded: "{rounded.lg}"
    padding: "16px 4px 14px"
  etoile-done:
    backgroundColor: "{colors.lemon}"
    textColor: "{colors.ink}"
    size: "36px"
  etoile-current-on-wall:
    backgroundColor: "{colors.lemon}"
    size: "36px"
  etoile-current-on-ground:
    backgroundColor: "{colors.lemon}"
    size: "20px"
  etoile-pending:
    backgroundColor: "{colors.ground}"
    size: "20px"
  etoiles-lane:
    backgroundColor: "{colors.majorelle}"
    rounded: "{rounded.full}"
    padding: "6px 0"
  khatam-check:
    backgroundColor: "{colors.cactus}"
    textColor: "{colors.card}"
    size: "20px"
  khatam-rating:
    backgroundColor: "{colors.cactus}"
    size: "15px"
  section-bullet:
    backgroundColor: "{colors.majorelle}"
    size: "14px"
  khatam-medallion:
    backgroundColor: "{colors.majorelle-tint}"
    textColor: "{colors.majorelle-deep}"
    size: "88px"
  live-order-bar:
    backgroundColor: "{colors.majorelle}"
    textColor: "{colors.card}"
    typography: "{typography.label}"
    padding: "12px 8px 12px 16px"
  quantity-stepper:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    typography: "{typography.title}"
    rounded: "{rounded.stepper}"
    height: "48px"
  ingredient-tag:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.tag}"
    padding: "8px 12px"
  notice-success:
    backgroundColor: "{colors.cactus-tint}"
    textColor: "{colors.cactus-tint-ink}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: "14px"
  snackbar:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.night-text}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
---

# Design System: Dar Zaafrane

## Overview

**Creative North Star: "The Majorelle Garden Wall"**

Every screen is a courtyard seen through a blue wall, and the wall is tiled in Fez zellige. A Majorelle band runs across the top (the app bar, or the 182dp menu header that folds into it) and across the bottom (navigation bar, or the rail on wide screens). A narrow polychrome frieze closes every header where it meets the content, like the tiled dado of a riad. The food sits between them on a cool pale ground in dense white rows. Inside that frame one colour behaves like a glazed lemon pot set against the wall: whatever belongs to the user at this moment is lemon. That covers the tab they are on, the chip they chose, the count in their cart, the button that adds to it and the step their order has reached.

The zellige is a material, not a picture. The wall is tone-on-tone: eight-point khatam stars and corner diamonds sit one step lighter and darker than Majorelle, so text on it reads as if on flat blue. The only full-colour tilework is the 16dp frieze. The same khatam star is the house mark wherever a small sign is needed: order steps, delivered checks, ratings and review marks, section bullets, the kitchen's column marks and the empty-state medallion. The system stays flat and tonal. Depth comes from three planes (wall, ground, white row) and 1dp hairlines, never from shadows. Corners are circles for food, stars for status and rating, a stadium for anything you pick, and a modest 12dp for anything you press. The density is a working menu, not a magazine: full-bleed rows, 84dp round plates and prices in tabular figures, with one family (Alexandria) carrying hierarchy through weight. The signature is "les étoiles": the order status drawn as four khatam stars on a strip of tiled wall, filling with lemon as the kitchen and courier advance.

The world explicitly refuses the delivery-app default of a white screen with a single orange accent and large rounded hero cards. Food photography is the only imagery inside content. Outside the frame and the frieze, colour is reserved for meaning: lemon = yours, cactus = good news, error red = unavailable.

**Key Characteristics:**
- A tone-on-tone zellige wall in Majorelle at the top and bottom of every screen; content on ground between.
- A 16dp polychrome zellige frieze under every header (18dp under the login header).
- Lemon only for what is the user's right now, always with ink on it. Even the frieze keeps lemon out.
- The eight-point khatam star is the one small mark: order steps, delivered checks, ratings, section bullets, empty states.
- Dense full-bleed white rows on 1dp hairlines. Every dish photo in a list is a round plate with a 1dp ring.
- Order status is four khatam stars on a strip of wall, each finished step stamped with its time.
- Flat: elevation 0 everywhere in the app; the map pins carry the only shadow.
- Alexandria 400–800 alone; tabular figures for every price, ETA and clock time.

## Colors

A saturated garden blue laid as tone-on-tone tile for the frame, a single lemon for possession, cactus for confirmation, a glaze-white frieze where blue and cactus meet, and cool blue-tinted neutrals so the white rows read as paper against the wall.

### Primary
- **Majorelle Blue** (#3445A8): the ground of the wall. Every Majorelle surface is tiled (see Zellige Wall and Frieze): app bar, menu header, navigation bar and rail, the live-order bar and the tracking status band. Inside content it is the primary filled button, every other star of the frieze, the 14dp section bullets, the remaining route on the map, the restaurant pin, focused-field borders and the cursor. White on it reaches 8.2:1.
- **Glazed Tile Blue** (#3B4EB6): the khatam stars of the wall, one step lighter than Majorelle (about 1.15:1 against it). Each tile's glaze varies a little, like hand-fired zellige: a fixed per-tile shift between 3% toward white and 6% toward Joint Blue. Even on the lightest tile, white text keeps 6.6:1 and wall-muted text 4.7:1.
- **Joint Blue** (#2B3A94): the 1dp joint drawn around each wall star, the small diamonds where four tiles meet, and in the frieze both the diamonds between the stars and the 1.75dp edge lines. White on it is 9.8:1.
- **Deep Majorelle** (#1E2766): the wall at night (dark-theme shell), and the light theme's on-container colour, including the icon in the empty-state medallion.
- **Majorelle Tint** (#E3E7FA): primary container. It fills the empty-state khatam medallion and the courier's initial avatar.
- **Wall Muted Text** (#D3D8F5): secondary text and unselected nav icons and labels on the wall, plus the pending outlines and undone track of étoiles on the wall (5.8:1 on Majorelle).

### Secondary
- **Lemon** (#F4C430): selection and possession only (see the Lemon Is Yours Rule). Always carries ink (#16193A, 10.4:1); white on lemon is 1.6:1 and never used.
- **Lemon Tint** (#FDF1C7) with **Lemon Tint Ink** (#4A3800): the Material secondary container. It fills tonal buttons (demo-account entry on login, call-the-courier) and the test-mode payment notice at checkout.

### Tertiary
- **Cactus Green** (#2F6B45): rating khatams and review marks, success, the delivered status and its khatam check (white tick, 6.3:1), discount amounts in totals, the destination (home) pin on the map, the "Marquer livrée" button, the current-step ring on stars drawn on the light ground, and every other star of the frieze.
- **Cactus Tint** (#D4EBDC) with **Cactus Tint Ink** (#0E3A20): success notices (promo applied, order sent).

### Neutral
- **Ink** (#16193A): all primary text on ground and white; text on lemon; snackbar background.
- **Mute** (#4D5275): secondary text, ingredients lines, counts, icons in rows (7.0:1 on ground).
- **Ground** (#F4F6FB): scaffold background between the walls; pinned chip bar; bottom sheets and dialogs.
- **Card White** (#FFFFFF): dish rows, cards, fields, the search pill, bottom action bars.
- **Glaze White** (#FBFBF8): the frieze's ground, between its Joint Blue edge lines.
- **Hairline** (#DDE1EE): every 1dp separator, card border, ingredient-tag border and unselected chip border.
- **Outline** (#7D82A3): text-field and outlined-button strokes (3.8:1 on white); the outline of unearned review marks and of unpicked stars in the rating picker.
- **Error** (#B3261E): "Épuisé ce soir", field errors.

### Order status code
Each order step has one colour, resolved through `statusColor` and used for the 14dp khatam mark at the head of each status column on the wide kitchen board: **Reçue** periwinkle (#7D88D6), **En préparation** terracotta (#C0603A, 3.9:1 on ground), **En livraison** Majorelle, **Livrée** cactus. Lemon is not a status colour, and text set on any status colour is white (`onStatusColor`). **Pending** steps are drawn as an outline in pale slate (#B9BFD9) on the light ground, or in wall-muted text colour on the wall.

### Dark theme
The wall deepens to Deep Majorelle, tiled with **Night Tile** (#24307A) and **Night Joint** (#18205A); white on a night tile is 11.8:1. The ground becomes **Night Ground** (#0F1230), and rows and cards become **Night Card** (#171B40) on **Night Hairline** (#2E335E). Text is **Night Text** (#E9EBF8) and **Night Muted** (#B1B5D8); wall text is **Night Wall Muted** (#B9C0EC, 6.6:1 on a night tile). Primary accents (status label, ETA numeral, filled button, section bullets) shift to **Night Periwinkle** (#B8C1FF) with #101749 on it, and cactus lifts to **Night Cactus** (#7FCB98). The frieze is laid on Night Card, with **Night Bright Majorelle** (#8E9BFF) and Night Cactus stars, Night Wall Muted diamonds and Night Wall Muted edge lines (the frieze edge uses the diamond colour in both schemes). Lemon does not change. Dark status codes lift to #9AA4EE (reçue), #E08A5F (en préparation), Night Bright Majorelle (en livraison) and #4A5084 (pending). The delivered khatam check draws its tick in onTertiary: white on Cactus Green by day, #00391B on Night Cactus by night (about 6.8:1). With a CARTO key the map uses CARTO's own Dark Matter tiles; on the OpenStreetMap fallback a single colour matrix darkens and desaturates the whole tile layer.

### Web backdrop
On a wide browser window the drawn phone sits on a pale tone-on-tone zellige wall: **Backdrop Ground** (#E6E9F4), **Backdrop Tile** (#DCE0EF) and **Backdrop Joint** (#CFD4E8). These colours belong to the web presentation only and never appear inside the app.

### Named Rules
**The Lemon Is Yours Rule.** Full lemon marks only what belongs to the user right now:
- the selected nav indicator, selected chip or segment, and cart and order count badges;
- add buttons ("+", "Ajouter · prix", "Ajouter un plat", "Nouveau code") and "Noter mes plats";
- finished and current étoiles, and the done track on the wall;
- the user's ETA on the live-order bar, and the courier's pin and trip progress;
- the user's own avatar, a selected photo ring, and text selection (45% alpha).

It is never decoration: no lemon headings, section fills, borders, icons or illustrations, and no lemon in the wall or the frieze, whose diamonds are Joint Blue.

**The Wall Rule.** Majorelle is the frame, not a fill, and the frame is always tiled. It drenches the top and bottom bars, the tracking status band and the live-order bar, each painted with the zellige wall. On the wall, les étoiles sit on a solid Majorelle lane so the steps never merge with the tiles' stars. Inside content it appears only as:
- the primary button, primary-coloured text and focus strokes;
- the 14dp section bullets and the frieze's blue stars;
- the map's route and restaurant pin.

No Majorelle cards, no Majorelle section backgrounds, and no flat untiled Majorelle surfaces.

**The Quiet Tile Rule.** The wall's pattern stays tone-on-tone: tile and joint sit within one step of the Majorelle ground (about 1.15:1 and 1.2:1 against it), and the per-tile glaze variation stays within 3% toward white. White text therefore keeps at least 6.6:1 and wall-muted text at least 4.7:1 anywhere on the pattern. Colour beyond blue lives only in the frieze.

**The Cactus Off the Wall Rule.** Cactus on Majorelle is about 1.3:1. Cactus never sits on the wall: where the current-step ring would be cactus on light ground, it turns white on the wall. In the frieze, cactus stars sit on glaze white, not on blue.

## Typography

**Display Font:** Alexandria (self-hosted TTF, weights 400, 500, 600, 700, 800; no fallback face shipped)
**Body Font:** Alexandria
**Label/Mono Font:** Alexandria with tabular figures for numerals

**Character:** A wide, round geometric sans with a North African signage warmth. Bold weights (700–800) carry the house name and section heads, while 400–500 stays calm and legible in dense rows. One family, with hierarchy through weight and size.

### Hierarchy
Material 3 roles at their M3 sizes, with weights and leading set in the theme (1px = 1dp/sp).
- **Display** (800, 36sp, 1.1, -0.5): the house name on the login header.
- **Numeral** (800, 45sp, 1.0, tabular): the ETA minutes on tracking. The live-order bar uses the headline size (28sp, 800) in lemon.
- **Headline** (700, 28sp, 1.29, -0.3): the menu header's house name (raised to 800 there), dish names on the detail screen.
- **Headline Small** (700, 24sp, 1.33, -0.2): menu section heads ("Entrées"), screen headings ("Connexion", "Votre commande", "En cours"), the price on the dish detail screen.
- **Title Large** (700, 22sp, 28 line): app-bar titles (set explicitly at 22/28 w700), empty-state titles, "Ingrédients" and "Avis".
- **Title** (600, 16sp, 1.25): dish names, kitchen column heads, amounts. **Price** is the same size at 700 with tabular figures.
- **Title Small** (600, 14sp): button labels (700 on filled buttons), courier name, reviewer names.
- **Body Large** (400, 16sp, 1.5): dish descriptions, search placeholder, login strapline.
- **Body** (400, 14sp, 1.45): messages, notices, snackbar text, order lines, the menu header's cuisine and ETA line.
- **Body Small** (400, 12sp): ingredients lines in rows, addresses, timestamps.
- **Label** (600, 14sp): chips, ingredient tags, text and outlined buttons, section counts ("4 plats").
- **Label Medium** (500, 12sp): ratings, nav labels (12sp, 700 selected / 500 unselected), "Épuisé ce soir".
- **Label Small** (500, 11sp): étoile labels and stamped times (700 for the current step), review dates.

### Named Rules
**The Tabular Figures Rule.** Every price, total, discount, quantity, rating value, ETA and clock time is set with tabular figures, so columns of money and times align on the kitchen board and in summaries.

**The One Family Rule.** Alexandria is the only face. Emphasis comes from weight (500 → 800) and size, never from a second family.

## Layout

The frame is fixed and the middle scrolls. On phones (below 840dp) a tiled 56dp app bar with its 16dp frieze (72dp in all) sits on top, and a tiled 72dp NavigationBar sits at the bottom. At 840dp and above, the NavigationRail replaces the bar on the left, laid over the same wall and led by a "DZ" monogram (Title Large, 800, white). Every screen after login, top-level or pushed, takes the same tiled app bar and frieze; the login screen has its own tiled header closed by an 18dp frieze. Tabs keep their state in an IndexedStack. Each tab owns its ScaffoldMessenger, so snackbars float above that tab's own action bar, never over it. When an order is live, the live-order bar sits directly above the navigation bar (or at the foot of the content column beside the rail).

The menu header expands to 182dp, including its 16dp frieze. It holds the house name, the cuisine and ETA line and the 48dp white search pill, with 20dp side and bottom padding, so the pill lands just above the frieze. Once scrolled past 88dp it pins as the 56dp toolbar plus frieze, fades the house name into the bar (180ms) and only then shows a search icon in the bar. The wall is painted behind the FlexibleSpaceBar, not as its background, so the collapsed bar stays tiled. Under the header, a 64dp category chip bar (16dp side, 12dp vertical padding) stays pinned on the ground and scroll-spies: it always names the section in view, and tapping a chip scrolls so the section head lands just under the pinned stack. The chip bar gains a bottom hairline only when content slides beneath it.

Content is full-bleed. Dish rows run edge to edge on white with a 1dp hairline below. Section heads sit on the ground with 20dp gutters (20/20/20/12 padding): a 14dp Majorelle khatam bullet, a 10dp gap, the heading, and a right-aligned count, all centred on one line. Client screens use a 20dp gutter, kitchen and courier lists use 16dp, and the login form uses 24dp (capped at 440dp wide beside the header). Bottom action bars are white with a hairline on top and 16/12 padding, holding one full-width action. Spacing runs on 4dp steps, mostly 8, 12, 16, 20, 24 and 32.

Breakpoints:
- **720dp:** the login splits into header and form side by side (the frieze stays at the foot of the header column), and the dish detail puts its photo beside the details.
- **840dp:** the rail replaces the bar, and tracking places the map beside a 420dp panel.
- **1000dp:** the kitchen board becomes four status columns.

**Web presentation.** In a browser window at least 600dp wide, the app renders inside a drawn Android phone centred on the pale zellige backdrop (64dp tiles):
- **Screen:** 412 × 892dp inside a 12dp bezel, with 54dp outer and 42dp screen corners.
- **Status bar:** a 36dp simulated bar with the clock in Alexandria 13/600 tabular, a punch-hole camera, and white signal, wifi and battery icons.
- **Gesture area:** 20dp, with a 108 × 5dp pill.

The phone keeps its real size and only scales down when the window is too short (24dp margin). The app inside sees a 412dp screen, so on the web the rail, split and board layouts appear only with `?cadre=non`. Narrower windows and real devices get the app full screen.

## Elevation & Depth

The system is flat. Everything in the flow runs at elevation 0 with surface tint disabled: app bars (including scrolled-under), cards, rows, sheets, dialogs and navigation. The navigation bar and rail are transparent over their wall. Depth is tonal: the Majorelle wall is the farthest plane, the ground (#F4F6FB) is the floor, and white rows and cards sit on it, separated by 1dp hairlines. The zellige is pattern, not relief: tiles carry no bevel, highlight or shadow, and the frieze is a flat band. The one designed shadow is on the map pins and restaurant medallions, which need to lift off busy map tiles and photos. Transient overlays (the floating snackbar, overflow popup menus, the restaurant's extended FABs) keep Material 3's default elevation. They are untuned defaults, not a vocabulary to extend.

### Shadow Vocabulary
- **Map pin** (`box-shadow: 0 2px 6px rgba(0, 0, 0, 0.2)`): restaurant medallions, home and courier pins on the maps, and the medallion where it overlaps a restaurant card's photo.
- **Device frame** (`box-shadow: 0 24px 60px rgba(22, 25, 58, 0.2)`): the drawn phone on the web backdrop. This is presentation chrome outside the app, not part of its vocabulary.

### Named Rules
**The Flat Wall Rule.** Nothing in the flow casts a shadow: no elevation on cards, rows, bars or inline buttons, and no relief on tiles. If something needs to separate, it changes plane (wall, ground, white) or takes a 1dp hairline. Map pins are the one designed exception.

## Shapes

Circles belong to food and to things on the map: dish plates (84dp in menu rows, 64dp in the cart and photo picker, 56dp in reviews and the admin list, 140dp in the dish editor's preview), map pins, avatars and the lemon add button. Eight-point khatam stars belong to status, rating and ornament: les étoiles, delivered checks, rating marks, review marks, the rating picker, section bullets, the kitchen's column marks, the empty-state medallion, and the tiles of the wall and frieze. Stadiums belong to things you pick or type into (chips, the search pill, the nav indicator) and to the solid lane that carries les étoiles on the wall. Things you press or fill in take gently rounded corners (12dp): filled and outlined buttons, text fields, inline notices, snackbars. Containers take 16dp: kitchen and courier cards, the courier-info card, and the tracking status band, whose wall is clipped to those corners. Ingredient tags are 20dp, the quantity stepper 24dp (a pill at 48dp tall), and the courier progress bar and map attribution 4dp. The only rectangles are full-bleed bands and photographs: the tiled bars and frieze (clipped to their bounds), the dish-detail hero (4:3, no radius) and the login header.

### Named Rules
**The Plate Rule.** A dish photo inside any list or picker is a circle, like a plate seen from above, with a 1dp hairline ring drawn over it so a pale photo never loses its edge. Rounded-rectangle thumbnails are not part of this system.

**The Khatam Rule.** Every star in the system has one geometry: an eight-point khatam, the outline of two overlapping squares (`StarBorder`, 8 points, inner radius 0.765 of the outer, a point straight up), always built through `khatam()`. It marks status, rating and ornament, never a button, container or photo. Five-point star glyphs are not part of this system.

## Components

### Buttons
Firm, full-width where they commit, with the wall's colour for "go" and lemon for "mine".
- **Shape:** gently rounded (12dp). Filled buttons are at least 52dp tall, outlined 48dp, text buttons 48 x 48 minimum.
- **Primary:** Majorelle fill, white Title Small at 700 ("Se connecter", "Valider la commande · 159 DH", "Lancer la préparation", "Publier").
- **Lemon:** lemon fill, ink label, for actions on the user's own things ("Ajouter · 110 DH", extended FABs "Ajouter un plat" / "Nouveau code"). "Noter mes plats" leads with an 18dp ink outline khatam.
- **Success:** cactus fill, white label with a check icon ("Marquer livrée").
- **Tonal:** lemon tint (#FDF1C7) with a #4A3800 label and an 18dp leading icon (demo-account buttons, call the courier).
- **Outlined / Text:** outline-grey 1dp stroke or no stroke; Majorelle Label text.
- **Add (row):** a 40dp lemon circle with an ink "+" inside a 48dp hit area. Once the dish is in the cart, the "+" becomes the quantity in ink at 800.
- **Hover / Focus / Press:** Material state layers over the fill, with the InkSparkle ripple.

### Chips
- **Style:** white fill, 1dp hairline border, stadium shape, ink Label text, 6dp padding, no checkmark on category chips.
- **Selected:** the chip floods lemon (fill and border) and its label turns ink at 700. Used for menu categories (scroll-spied), search filters and kitchen filters ("À traiter (2)").
- **Rating filters:** the search screen's "4,0 et plus" and "4,5 et plus" chips lead with a 16dp cactus khatam.
- **Ingredient tags:** non-interactive white tags with a hairline border, 20dp radius, 12 x 8 padding.

### Cards / Containers
- **Corner Style:** 16dp.
- **Background:** card white (night card in dark).
- **Shadow Strategy:** none (see Elevation & Depth).
- **Border:** 1dp hairline.
- **Internal Padding:** 16 left, 12 top and bottom, 8 right (room for the overflow menu); 12dp between stacked cards.
- **Kitchen order card:** order number (Title) with time and age (Body Small, tabular), customer and address in mute, and item lines ("2×" in tabular Title Small). Below them sit light-ground étoiles (20dp; with labels and stamped times in the list, bare in the four-column board), the total in Price with payment state, and one full-width primary action.

### Inputs / Fields
- **Style:** white fill, 1dp outline-grey stroke (#7D82A3), 12dp radius, 16dp padding, floating label.
- **Focus:** the stroke turns Majorelle at 2dp, with a Majorelle cursor and lemon selection at 45%.
- **Error / Disabled:** Material error red stroke and an inline message under the field.
- **Search pill:** a 48dp white stadium on the wall with a mute search icon and placeholder in Body Large; it opens the search screen.

### Navigation
- **App bar (`DzAppBar`):** used by every screen. The tiled wall fills a 56dp toolbar with a left-aligned white title at 22/28 w700, and the 16dp frieze sits below it as the bar's bottom (72dp in all). No elevation.
- **NavigationBar:** 72dp, transparent over the tiled wall (deep wall at night). The selected destination shows a lemon indicator pill behind an ink filled icon, with a white label at 700. Unselected destinations show a wall-muted outline icon and label at 500, 12sp.
- **Badges:** lemon with an ink count on an unselected tab; inverted (ink with a lemon count) on the selected tab, whose indicator is already lemon.
- **NavigationRail (≥840dp):** the same wall and colours, labels always shown, "DZ" monogram leading.

### Zellige Wall and Frieze (signature material)
The wall and the frieze are drawn in code (`ZelligeWall`, `ZelligeFrieze`), never as images.
- **Wall:** a square grid of tiles, 30dp by default. Each tile holds one khatam star at 80% of the tile (radius 0.40 × tile) in Glazed Tile Blue with a 1dp Joint Blue outline. Each star's glaze shifts by a fixed amount derived from its grid position (3% toward white to 6% toward Joint Blue), so the wall reads hand-laid without flicker or randomness between frames. A Joint Blue diamond (half-diagonal 0.13 × tile) sits at every tile corner, between four stars. The wall is painted on the Majorelle ground, clipped to its bounds, and sits behind its content in a Stack or `flexibleSpace`. Tile sizes are 30dp (bars, headers, live-order bar, rail), 26dp on the tracking status band and 64dp on the pale web backdrop.
- **Frieze:** a 16dp band (18dp under the login header) on glaze white. Khatam stars at 94% of the band height alternate Majorelle and cactus, spaced so their tips touch (every 0.94 × height). A Joint Blue diamond (half-diagonal 0.2 × height) covers each meeting point, and a 1.75dp line in the diamond colour (Joint Blue by day, Night Wall Muted by night) runs along the top and bottom edges. It sits directly under every header and is excluded from semantics.
- **Login header:** the restaurant photo (78% opacity) lies over the wall and fades out from the top to 55% of the header's height, so the house name and strapline rest on the tiled wall. The 18dp frieze closes the header above the form.

### Dish Row
Dense, edge to edge, and tappable as a whole. A white row with a hairline below and 20/12/12/12 padding holds:
- an 84dp round plate, then a 16dp gap;
- the name (Title, up to 2 lines) and ingredients (Body Small, mute, 1 line);
- a line with the price (Price) and a compact rating (15dp cactus khatam and the value);
- the lemon add button at the right.

**Sold out** stays in the list: the plate drops to 45% opacity, the name is struck through and muted, the price is muted, "Épuisé ce soir" replaces the rating in error red, and the add button is removed (its 48dp space is kept).

### Les Étoiles (signature)
Order status as four khatam stars on a line: reçue, préparation, livraison, livrée (`StatusPots` in code).
- **Done:** filled lemon with a lemon outline (2dp). The large variant adds an ink check at 50% of the star's size.
- **Current:** filled lemon with a ring (3dp on large stars, 2.2dp on compact ones). The ring is cactus on the light ground and white on the wall, because cactus on Majorelle is about 1.3:1.
- **Pending:** an outline only (2dp) over the ground colour beneath it, drawn at 82% scale. The outline is pale slate on light ground and wall-muted (#D3D8F5, about 5:1) on the wall.
- **Track:** a round-capped line from the first star to the last. The done part is Majorelle on light ground and lemon on the wall; the undone part is pale slate on light ground and wall-muted on the wall. It advances continuously with the courier's progress during delivery.
- **Lane (on the wall):** the row of stars sits on a solid Majorelle stadium with 6dp above and below, so the steps stand clear of the tiles' stars. On light ground there is no lane.
- **Sizes:** large 36dp stars with a 4dp track, on the tracking status band (tiled wall at 26dp, 16dp radius, 16/4/14 padding). Compact 20dp stars with a 3dp track, in the kitchen card, the order history and the live-order bar.
- **Labels and times:** Label Small under each star, with the current step in a strong colour at 700. With times shown, every reached step is stamped with its clock time (tabular) and unreached steps show "—". Nothing disappears.
- **Motion:** the track fills over 600ms easeOutCubic. A star that becomes reached scales from 0.82 to 1 over 420ms easeOutBack while its fill changes over 300ms. All durations drop to zero when the platform asks to disable animations. The whole widget reads as one semantic label ("Statut de la commande : …").

### Live Order Bar
A strip of tiled wall directly above the navigation bar whenever an order is active. It shows "Beyrouth Mezze · En livraison" (restaurant and status) in white Label, with compact on-wall étoiles on their lane beneath. On the right sit the ETA in lemon (28sp, 800, tabular), "min" in wall-muted text and a chevron. A 14%-white hairline separates it from the navigation bar. Tapping opens tracking.

### Tracking Map
- **Tiles:** CARTO Voyager by day and Dark Matter by night, as native @2x tiles on high-density screens, when the app is built with a CARTO key (`--dart-define=CARTO_KEY`). Without a key it falls back to OpenStreetMap standard tiles; in the dark theme a single colour matrix darkens and desaturates the whole OSM layer.
- **Route:** the full restaurant → client path in Majorelle at 28% (6dp). While the courier rides to the restaurant, the remaining approach is a 4dp terracotta dashed line (10/8). Once the order is picked up, the remaining delivery path is solid Majorelle (6dp), so the line shortens behind the courier.
- **Pins:** the restaurant is its khatam medallion (below); home is a 40dp cactus round pin with a white 2.5dp ring; the courier is a 50dp lemon round pin carrying the vehicle icon (bike, moped, e-bike), with a 3dp Majorelle ring.
- **Attribution:** bottom-right on an 85% white plate (4dp radius, 11sp ink): "© contributeurs OpenStreetMap", plus "· © CARTO" when the CARTO layer is in use.

### Restaurant Medallion
A restaurant's mark is a khatam star in Majorelle with its initials (one or two letters, 800 weight, white), edged in 2dp white and carrying the map-pin shadow. The same medallion is the map pin (42dp, 36dp on the fleet map), overlaps the bottom-left of the restaurant card's photo (48dp), leads search results (44dp), the cart header (44dp) and the courier's offer (36dp). It is the only per-restaurant identity: restaurants do not get their own colours.

### Restaurant Card
On the home list: a 16dp-radius white card with a hairline border. A 2.2:1 cover photo fills the top; the medallion straddles its lower edge. Below, the name (Title Medium, 700), one mute line "Cuisine · Prix moyens · tagline", then the meta line: a cactus khatam and the rating with its count, the delivery window ("25–35 min") and the fee. "Livraison offerte" is a cactus stadium badge on the photo and cactus 700 text in the meta line. A closed restaurant's photo goes grey and carries an inverse-surface "Fermé pour le moment" badge. On the restaurant page the cover sits behind the wall header, faded into it from the top, like the login header, and the meta line is set in white on the wall.

### Cuisine Row
The home's cuisine filter is a row of 62dp round photos (the round-plate rule) with the cuisine name under each. "Tout" is a Majorelle khatam on Majorelle Tint. The selected item takes a 2.5dp Majorelle ring and an 800-weight Majorelle label. It is a filter, so it is not lemon; the sort chips beneath are ordinary choice chips and take the lemon selection.

### Courier Colours (fleet map)
A courier's pin and line take the colour of what they are doing, resolved through `courierColor`: **Disponible** cactus, **Vers le restaurant / au restaurant** terracotta (the preparation colour) with a dashed line, **En livraison / chez le client** Majorelle with a solid line, **Hors ligne** pending slate. On the courier's own map they are drawn in lemon instead (they are "yours"). The operations map adds a small legend plate (card at 94%, hairline, 10dp radius) in the top-left corner and a white-centred cactus ring at each active delivery address.

### Smaller patterns
- **Delivered check:** a filled cactus khatam with a white rounded check at 55% of its size. It is 48dp in place of the ETA once tracking shows the order delivered, 20dp beside "Livrée à HH:MM" in the order history, and 26dp leading each row of the courier's history.
- **Rating label:** a 15dp cactus khatam and the value (plus count unless compact) in mute Label Medium, tabular; "Nouveau" when unrated.
- **Review marks:** five 16dp khatams 3dp apart, filled cactus for each earned point and outlined in outline grey for the rest.
- **Rating picker:** five 30dp khatams in 48dp icon buttons, outlined in outline grey until picked, filled cactus once picked, followed by a mute word ("Très bon").
- **Section bullet:** a 14dp Majorelle khatam before each menu section head; the kitchen board's column heads use the same mark in the status colour.
- **Empty state:** an 88dp khatam medallion (Majorelle Tint fill, 1.5dp Majorelle outline at 35%, the icon at 40% in Deep Majorelle), then Title Large, a mute Body message capped at 320dp, and an optional action.
- **Quantity stepper:** a 24dp-radius hairline pill with two 48dp icon buttons around a tabular count. At quantity 1 with removal allowed, the minus becomes a delete icon.
- **Amount row:** label left, tabular amount right. Discounts are cactus and prefixed "−"; the total row is Title at 700.
- **Inline notices:** 12dp-radius tinted blocks with a leading icon and 14dp padding: cactus tint for success, lemon tint for test mode.
- **Snackbar:** floating, ink background, pale text, lemon action, 12dp radius.

## Do's and Don'ts

### Do:
- **Do** frame every screen with the tiled Majorelle app bar and its 16dp frieze (`DzAppBar`, or the 182dp menu header) and the tiled navigation bar or rail, with content on the ground (#F4F6FB) between them.
- **Do** paint every Majorelle surface with `ZelligeWall` (tile #3B4EB6, joint #2B3A94; at night #24307A and #18205A), and lay the 16dp `ZelligeFrieze` under every header.
- **Do** reserve full lemon (#F4C430) for what the user owns right now: the selected tab, the selected chip, counts in their cart, add buttons, and their order's current and finished steps. Put ink (#16193A) on it.
- **Do** draw order status with les étoiles, with every reached step stamped with its time. On the wall, use the on-wall variant (solid lane, white current ring, lemon track, wall-muted pending).
- **Do** use the khatam (`khatam()`, 8 points, inner ratio 0.765) for every small mark: ratings, review marks, delivered checks, section bullets, column marks, empty-state medallions.
- **Do** keep sold-out dishes in the list: 45% plate, struck-through muted name, "Épuisé ce soir" in error red, no add button.
- **Do** set prices, totals, quantities, ratings, ETAs and clock times in tabular figures.
- **Do** show dish photos in lists as circles with the 1dp hairline ring (84dp in menu rows).
- **Do** separate with a plane change or a 1dp hairline (#DDE1EE), and keep every surface at elevation 0.
- **Do** keep touch targets at 48dp minimum (the 40dp add button sits in a 48dp hit area; the 30dp rating stars sit in 48dp buttons; filled buttons are 52dp tall).
- **Do** gate every animation on the platform's reduce-motion flag and drop it to zero: étoiles 600ms and 420ms, category jump 420ms easeOutCubic, role switch 280ms cross-fade.

### Don't:
- **Don't** use lemon as decoration: no lemon headings, section backgrounds, borders, icons or illustrations on things that aren't selected or the user's, and no lemon in the wall, the frieze or the status code.
- **Don't** set white text on lemon (1.6:1); lemon always carries ink.
- **Don't** put cactus green on the Majorelle wall (about 1.3:1); switch to white there.
- **Don't** raise the wall's tile contrast or add colour to it. The wall stays tone-on-tone, so white text keeps at least 6.6:1; colour beyond blue belongs to the frieze alone.
- **Don't** leave a Majorelle surface flat and untiled, or fill cards or content sections with Majorelle. The wall is the frame; the tracking status band and the live-order bar are its only strips inside the flow.
- **Don't** use the frieze as a divider inside content. It closes headers only.
- **Don't** draw five-point stars, circles or generic check icons for ratings, order steps or delivered marks; the khatam is the only star. (The "Marquer livrée" button keeps its Material check icon, as a button icon.)
- **Don't** add shadows, bevels or elevation to cards, rows, bars, tiles or inline buttons; map pins are the only designed shadow.
- **Don't** fall back to the category default: a white screen with one orange accent and big rounded hero cards.
- **Don't** introduce a second typeface; hierarchy comes from Alexandria's weights and the M3 sizes.
- **Don't** crop list photos into rounded rectangles or squares.
