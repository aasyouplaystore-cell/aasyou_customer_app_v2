# Customer app: tablet layouts (Dec 2026)

Branch `design/customer-tablet` (worktree `wt-customer-tablet`), cut from `design/customer-redesign` @ 3c3d3cc.
Companion to `docs/CUSTOMER-APP-REDESIGN-2026-12.md` (root repo) — same tokens, same kit, same harness.

## Shell helper API (built by the shell agent; every screen agent uses exactly these)

All exported from `package:aasyou/widgets/ds/ds.dart`. Phones (compact) must never take a tablet branch.

| Need | Use | Notes |
|---|---|---|
| Which window class? | `context.dsBreakpoint` → `DsBreakpoint.compact / medium / expanded`; `context.isTablet`; `context.isExpanded`; pure: `DsBreakpoint.of(size)` | compact = shortestSide < 600 (all phones, any orientation); medium = tablet & width < 840; expanded = tablet & width >= 840. `isTablet(context)` in `config/helper.dart` delegates here. |
| Widths | `DsSize.maxContentWidth` 600 · `maxFormWidth` 720 · `maxPageWidth` 1200 · `railWidth` 80 · `masterPaneWidth` 380 | |
| Cap + centre a page | `DsContent(maxWidth: DsSize.maxPageWidth, child: ...)` or `ListView(padding: DsLayout.pageInsets(context, maxWidth: DsSize.maxPageWidth))` | Pass-through when the screen is narrower than the cap. To keep a phone exactly as today use `DsLayout.capFor(context, tablet: DsSize.maxPageWidth)` (infinity on phones). |
| Grid columns | `DsLayout.columns(context, phone: 2, tablet: 3, wide: 4, width: constraints.maxWidth)` | Phones always get `phone`. On tablets `width` (default: screen width) >= 840 → `wide`, else `tablet`. Pass the pane width from a `LayoutBuilder` when the grid sits in a pane. |
| Tiles with a natural minimum size | `DsLayout.gridColumnsFor(width, minTile, spacing: DsSpace.md, min: 1, max: 6)` | Pure width maths; use inside `LayoutBuilder` on the tablet branch. |
| List + detail | `DsTwoPane(master: ..., detail: selected == null ? null : Detail(key: ValueKey(id)), placeholder: DsEmptyState(...))` | Two panes only when `DsTwoPane.isActive(context)` (= expanded); otherwise only `master`, so keep pushing the route when `!DsTwoPane.isActive(context)`. Master keeps its state across rotation. |
| Bottom sheets | `showDsSheet(context, builder: (_) => DsSheet(...))` | Tablet → centred dialog (max 560 wide, 85% high, radius 24, no drag handle) automatically. |
| A screen's own `showModalBottomSheet` | `if (dsSheetAsDialog(context)) return showDsDialogSheet<T>(context, builder: ..., useRootNavigator: ..., showClose: ..., placement: DsSheetPlacement.center/side);` then the untouched phone call | Content sees a MediaQuery the size of the frame (so `MediaQuery.size` maths stay sheet-sized) and a `DsSheetScope` (DsSheet hides its handle, `DsFloatingCloseButton` hides itself, nested sheets stay dialogs). `side` = full-height 420 panel at the end edge (filters). |
| ScreenUtil | nothing to do | On tablets the design size equals the real logical size, so `.w/.h/.sp/.r` are plain dp (scale 1.0). Phones keep 360x690. Prefer plain dp / `DsSpace` in new tablet code. |
| Shell | `DashboardNavScaffold` (dashboard.dart) | expanded → NavigationRail (80, ds.surface, brandSoft indicator) + 1dp divider + body; compact/medium → today's bottom nav. Tab pages get the width right of the rail (1280 - 81 = 1199). |
| Tests | pump at `Size(1280, 800)`, `Size(800, 1280)`, `Size(412, 915)` with `devicePixelRatio = 1`; wrap in `ScreenUtilInit(designSize: screenUtilDesignSize(context))` like `test/tablet_shell_test.dart`; assert `tester.takeException()` is null | |
| Shots | `shootLightAndDark(tester, name, build, size: kShotTabletLandscape / kShotTabletPortrait, dir: tabletShotsDir)`; loop `kShotTabletSizes` (`tablet-land` / `tablet-port` suffix) like `test/shots/tablet_shell_shots_test.dart` | Writes to `D:/Current_Developments/aasyou_2.0/reports/tablet-2026-12/customer/`. Run with `--dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=tablet`. |

Shared sheets already adaptive (shell): `showDsSheet` users (language, DsSelectField, ...), `CustomFilterBottomSheet.show`
(side panel), `CustomSortBottomSheet` show (dialog), `showCustomisationsBottomSheet`, `showVariantBottomSheetWithAddons`,
the product-card wishlist picker. Screen-owned sheets (cart, address, rate, store reviews, addon picker, home location,
wishlist actions, product app bar) are converted by their group with the pattern above.

## Rules

- **Tablet = `MediaQuery.sizeOf(context).shortestSide >= 600`.** Phones (shortest side < 600) must render
  pixel-identical to today. Every tablet branch is behind a breakpoint check; never change a phone value.
- Layout only. No change to blocs, repos, API calls, cart/payment/POS math, routes, analytics or copy.
- Existing design system only: `context.ds`, `DsText`, `DsSpace`, `DsRadius`, `DsSize`, `lib/widgets/ds`.
  No new colours or fonts.
- No new l10n strings (rail labels reuse the bottom-nav strings). If one is truly unavoidable, the **shell**
  agent adds it to every ARB (en, hi, hi_Latn) and runs `flutter gen-l10n`; group agents never touch ARBs.
- After any `flutter` command: `git checkout -- linux macos windows`.
- `flutter test --exclude-tags shots` must stay green (baseline below). Phone shots must not change.

## Breakpoints (one source of truth: `lib/widgets/ds/ds_breakpoints.dart`)

| Class | Test | Typical device | Shell nav |
|---|---|---|---|
| `compact` | shortestSide < 600 | every phone, any orientation | bottom nav (today) |
| `medium` | tablet and width < 840 | 800x1280 portrait tablet | bottom nav (reads better in portrait; hide-on-scroll kept) |
| `expanded` | tablet and width >= 840 | 1280x800 landscape tablet | `NavigationRail` on the left, no bottom nav |

Note: a phone in landscape (e.g. 915x412) is `compact` because its shortest side is < 600 — so phones never
get the rail or two-pane layouts.

## Widths (add to `DsSize`)

| Token | Value | Use |
|---|---|---|
| `maxContentWidth` (exists) | 600 | phone-proportioned columns: settings lists, auth, single cards |
| `maxFormWidth` (new) | 720 | forms on tablet (address, profile, register, checkout fields) |
| `maxPageWidth` (new) | 1200 | browse pages with grids (home, listing, store page, markets) |
| `railWidth` (new) | 80 | NavigationRail |
| `masterPaneWidth` (new) | 380 | left pane in two-pane screens |

Pages wider than their cap get centred with `DsContent`/`DsLayout.pageInsets(maxWidth: ...)` so lines never run
edge to edge. Phones are unaffected (`DsContent` is a pass-through when width <= cap).

## ScreenUtil (critical shell fix)

`ScreenUtilInit` uses the default 360x690 design size, so `.w/.h/.sp/.r` (34 files, ~420 uses) scale by
~3.5x on a 1280-wide tablet: giant icons, text, paddings. Shell fix: in `lib/main.dart` (and mirror in
`test/shots/shot_app.dart`) pass a design size equal to the real logical size when the device is a tablet
(scale 1.0 = tablet looks like "dp"), keep the default on phones. Phones unchanged.
Group agents may additionally replace `.w/.h` with plain dp inside tablet-only branches, never on the phone path.

## Shell (one agent, runs first — owns every shared file)

1. `ds_breakpoints.dart`: `DsBreakpoint { compact, medium, expanded }`, `context.dsBreakpoint`, `context.isTablet`,
   `context.isExpanded`; `isTablet()` in `lib/config/helper.dart` delegates to it (same rule, unchanged result).
2. `DsSize` tokens above; `DsLayout.columns(context, {phone, tablet, wide})` adaptive grid-column helper
   (based on available width, so it also works inside a pane) and `DsLayout.gridColumnsFor(width, minTile)`;
   fix `getMaxCrossAxisExtent` to stop using `.w` on tablets.
3. `DsTwoPane` widget: `master`, `detail`, `placeholder` (empty-state when nothing is selected), master width
   `DsSize.masterPaneWidth`, divider `ds.divider`; renders only `master` when not `expanded`.
4. Adaptive shell in `lib/screens/dashboard/view/dashboard.dart`: `expanded` → `Row(NavigationRail, VerticalDivider, body)`
   with the same 4 destinations / labels / icons / selected-index logic (`dashboardNavIndex` unchanged),
   rail colours from `ds` (surface bg, brandSoft indicator, brand selected, textMuted unselected), no
   hide-on-scroll; `compact`/`medium` → today's bottom nav exactly.
5. Sheets: `showDsSheet` (and `DsDialog` if needed) become a centred dialog (max 560 wide, 85% high, `DsRadius`
   corners) on tablets; phone path untouched. Shared sheets in `lib/utils/widgets/*_bottom_sheet.dart` that call
   `showModalBottomSheet` directly get the same treatment (or switch to `showDsSheet`).
6. `CustomScaffold` (+ cart button, default app bar): floating "view cart" bar width-capped and centred on
   tablet; app bar title/actions not stretched.
7. Shared cards in `lib/utils/widgets/` (`custom_product_card`, `popular_shop_card`, `custom_market_category_card`,
   `custom_sub_category_card`, `custom_brands_card`, `store_card_in_map`, `quantity_stepper_inner`, `custom_button`,
   `custom_textfield`, `custom_delivery_time_widget`, `product_indicator`, `custom_toast`, `empty_states_page`,
   `no_internet_connection`, ...) and all `lib/widgets/ds/*`: make them width-driven (no `.w` growth) so they
   look right at 3-4 columns.
8. Shot harness: `kShotTabletLandscape = Size(1280, 800)`, `kShotTabletPortrait = Size(800, 1280)` in
   `test/support/shot_harness.dart`; tablet shots default dir `reports/tablet-2026-12/customer/` (via
   `AASYOU_SHOTS_DIR` or a `tabletShotsDir` getter); a `test/shots/tablet_shell_shots_test.dart` that shoots the
   tab screens (home, markets, stores-tab, account, orders) at both sizes.
9. Widget tests `test/tablet_shell_test.dart`: rail present at 1280x800, bottom nav at 800x1280 and 412x915,
   rail index mapping in single/multi-vendor, `DsLayout.columns` values, `DsTwoPane` shows one/two panes,
   `showDsSheet` → dialog on tablet / sheet on phone, no RenderFlex overflow.

Group agents start after the shell is committed (rebase on it) and only *use* these helpers.

## Per-screen spec

Column counts: phone (today) → medium (800 portrait) → expanded (1280 landscape). "Cap" = max width, centred.

### Group A — browse and discovery

| Screen | Files | Tablet spec |
|---|---|---|
| Home | `screens/home_page/**` | Cap 1200. Banner slider: aspect kept, height cap ~280, peek of next slide on expanded. Market categories grid 4 → 6 → 8. Popular shops 2 → 3 → 4. Featured products rail: more cards visible (fixed card width, not `.w`). Featured products grid 2 → 3 → 4. Mango-mania section 1 → 2 → 3. Sub-category feature grid 3/4 → 5 → 6. Top address bar + search: search field capped at 600 next to address on expanded. Location bottom sheet → dialog (via shell). |
| Markets tab | `screens/market_category_list_page/**` | Cap 1200; market grid 2 → 3 → 4; address row capped. |
| Market detail | `screens/market_category_detail_page/**` | Cap 1200; sub-category grid 3 → 5 → 6 (spacing from `DsSpace`, not `width*0.03`); store list → 2-column grid of store cards on tablet. |
| Stores tab | `screens/near_by_stores/view/nearyby_stores_page.dart` | List → grid of store cards 1 → 2 → 3, cap 1200. |
| Store page | `screens/near_by_stores/view/nearby_store_details.dart`, `screens/near_by_stores/widgets/**`, `utils/store_page_info.dart` | Cap 1200. Cover height already tablet-aware; header info beside logo. Category tabs: on expanded, vertical category list on the left (pane 240) + product grid right; else horizontal tabs as today. Product grid 2 → 3 → 4 (3 when the category pane shows). Reviews sheet → dialog (shell). |
| Product listing | `screens/product_listing_page/**` | Columns 2 → 3 → 4 (existing `_cellExtent` row logic kept); cap 1200; filter/sort row capped. Filter/sort sheets → side dialog (shell). |
| Search | `screens/search_page/**` | Search bar + suggestions/history capped 720; results grid 2 → 3 → 4 inside cap 1200. |
| Categories / sub-categories / brands | `screens/category_list_page/**`, `screens/sub_category_page/**`, `screens/brand_list_page/**` | Grids 3/4 → 5 → 6, cap 1200. |
| Wishlist + shared wishlist + wishlist products | `screens/wishlist_page/**` | Expanded: two-pane (wishlist list left, `wishlist_product_listing` content right); medium: list → 2-column grid. Product grid 2 → 3 → 4. Dialogs already dialogs. |
| Save for later | `screens/save_for_later_page/**` | Grid 2 → 3 → 4, cap 1200. |
| Shopping list | `screens/shopping_list_page/**` | Input capped 720; results grid 2 → 3 → 4. |
| Delivery zones | `screens/delivery_zone_list/**` | Expanded: two-pane (zone list left, map/detail right); else list capped 720. |
| Ad tracking | `screens/ad_campaign/**` | No layout; owned by A only so nothing is orphaned. |

### Group B — buy, orders, account

| Screen | Files | Tablet spec |
|---|---|---|
| Product detail | `screens/product_detail_page/**` (incl. FAQ + review list pages) | Expanded: two columns — gallery/video left (sticky, ~45%), title/price/variants/add-ons/description/reviews right, inside cap 1200. Medium: single column capped 720, gallery height capped. Bottom cart bar capped and centred. Similar products 3/4 → 4 → 5. Variant/add-on sheets → dialog (shell). |
| Cart / checkout | `screens/cart_page/**` | Expanded: two-pane — items, removed items, you-might-also-like, notes on the left (flex 3); delivery address, delivery type, fulfilment toggle, coupons, wallet, GST, bill summary + place-order button sticky on the right (flex 2, max 420). Medium: single column capped 720, bottom bar capped. Replace `.sp/.r` tablet branches with dp. Address selection / add-on edit sheets → dialog (shell). |
| Promo codes | `screens/cart_page/view/promo_code_page.dart` | Coupon cards 1 → 2 columns on expanded, cap 720. |
| Payment options | `screens/payment_options/**` | Cap 720 (webview full width). |
| Address list / add | `screens/address_list_page/**` (location picker + add address live in `config/map_code.dart`: **B owns it**) | Address cards 1 → 2 columns, cap 1200. Add-address: map left / form right on expanded; form cap 720 on medium. |
| My orders | `screens/my_orders/view/my_orders_page.dart`, `my_order_card.dart`, `order_filter_bottom_sheet.dart` | Expanded: `DsTwoPane` — orders list left, `OrderDetailPage(orderSlug)` content right for the selected order (first order preselected; tap selects instead of push). Medium/phone: push the route as today. |
| Order detail | `screens/my_orders/view/order_detail_page.dart` + its widgets | Cap 720 when standalone; must render correctly when embedded in the right pane (no nested back button, bottom action bar inside the pane). |
| Tracking / parcel / rate / success | `delivery_tracking_page.dart`, `tracking_map_widget.dart`, `screens/parcel_track/**`, `rate_your_exp_*`, `order_success_page.dart` | Tracking expanded: map left, status/partner/OTP cards right (400). Rate/success: cap 720. |
| Account tab | `screens/account_page/**` | Cap 720; menu groups 1 → 2 columns on expanded. |
| Profile / wallet / transactions / khata / refer / notifications / support / policies / order transactions | `screens/user_profile/**`, `screens/wallet_page/**`, `screens/khata_page/**`, `screens/refer_and_earn/**`, `screens/notification_page/**`, `screens/support_page/**`, `screens/policies/**`, `screens/order__transaction/**` | Already `DsPage`/`DsContent` capped at 600: verify; forms to 720; wallet expanded = balance card left, transactions right. |
| Auth + onboarding | `screens/auth/**`, `screens/introduction_pages/**`, `screens/language_select/**`, `screens/email_verification/**`, `screens/mobile_verification/**`, `screens/splash_screen/**` | Centred card max 480-560; intro: illustration left / text right on expanded. |
| Bill page, seller feedback | `screens/bill_page/**`, `screens/seller_page/**` | Cap 720; sheet → dialog via shell. |

## Ownership (disjoint)

- **Shell:** `lib/main.dart`, `lib/config/**` except `config/map_code.dart`, `lib/router/**`, `lib/widgets/**`,
  `lib/utils/**`, `lib/screens/dashboard/**`, `lib/l10n/**`, `test/support/**`, `test/shots/shot_app.dart`,
  `test/tablet_shell_test.dart`, `test/shots/tablet_shell_shots_test.dart`.
- **Group A:** the A rows above + `test/tablet_group_a_test.dart`, `test/shots/tablet_a_shots_test.dart`.
- **Group B:** the B rows above + `config/map_code.dart` + `test/tablet_group_b_test.dart`, `test/shots/tablet_b_shots_test.dart`.
- If a group needs a shared change, it does it locally in its own files (e.g. a private wrapper) and notes it
  for the lead, never edits a shell file.

## Tests and shots

- Each group: widget tests pumping key screens at `Size(1280, 800)`, `Size(800, 1280)` and the phone `Size(412, 915)`;
  assert column counts / two-pane presence / caps, and `tester.takeException()` is null (no overflow).
- Shots at both tablet sizes, light + dark, into `D:/Current_Developments/aasyou_2.0/reports/tablet-2026-12/customer/`
  (`--dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=tablet`). Look at every PNG; fix overflow,
  clipping, empty bands. Re-shoot a few phone screens to confirm no phone change.

## Baseline

`flutter test --exclude-tags shots` on 3c3d3cc (3 Dec 2026): **440 passed, 128 skipped, 0 failed**. Every agent must end at >= 440 passed, 0 failed.
