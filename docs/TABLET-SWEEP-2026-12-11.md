# Customer app: tablet sweep (11 Dec 2026)

Branch `feature/tablet-all-customer` (worktree `D:/wt/tab2-customer`), cut from `main` @ f3258f4.
Goal: every route of the customer app looks right on every tablet type, portrait and landscape,
with tests that prove it. Phones must not change. Builds on the Dec 2026 tablet work
(`docs/CUSTOMER-TABLET-2026-12.md`): same helpers (`context.isTablet`, `DsLayout.columns`,
`DsContent`, `DsSize.maxFormWidth` / `maxPageWidth`, `TabletRows`, `showDsDialogSheet`).
Nothing new was added to the design system.

## Sizes

Logical sizes, defined in `test/support/tablet_matrix.dart`:

| Name | Size (dp) | Class |
|---|---|---|
| phone-360x800, phone-412x915 | 360x800, 412x915 | compact (phone, must not change) |
| 7in-600x1024 / 7in-1024x600 | 600x1024 / 1024x600 | medium / expanded (very short) |
| 10in-800x1280 / 10in-1280x800 (also 8") | 800x1280 / 1280x800 | medium / expanded |
| 11in-834x1194 / 11in-1194x834 | 834x1194 / 1194x834 | medium (6dp under 840) / expanded |
| 12in-1024x1366 / 12in-1366x1024 | 1024x1366 / 1366x1024 | expanded |
| fold-673x841 / fold-841x673 | 673x841 / 841x673 | medium (near square) / expanded by 1dp, short |
| fold-884x1104 / fold-1104x884 | 884x1104 / 1104x884 | expanded |

## Tests

| File | What it proves |
|---|---|
| `test/tablet_matrix_{a..g}_test.dart` (helper `test/support/tablet_matrix.dart`) | Each of the 74 screens of the shot harness (real app, real blocs, fake network) opens at all 14 sizes with no layout error or exception (RenderFlex overflow, unbounded constraints, ...). That is 1,036 screen-size cases in 74 tests, split into one file per screen group so `flutter test` runs them in parallel. Group a also checks that the groups list every harness screen exactly once, so a new screen cannot be left out. |
| `test/tablet_sweep_test.dart` | Targeted checks: similar-product column maths (pure) and the real product page; the Followed Shops grid; the Order delivered cap; order transactions alignment; 6 sheets and dialogs centred and on screen at the short and wide tablets (home location, cart address picker, sort, filter side panel, seller feedback, logout); 16 form and search screens with a tablet keyboard up (45% of a landscape screen, 30% of a portrait one); and the two pages you can only reach by a tap (item feedback, shopping list results) at all 14 sizes. |

Full `flutter test` result:
- Before the sweep: 606 passed, 238 skipped.
- After: 711 passed, 238 skipped, 0 failed, in about 14 minutes. The new tests are 75 matrix tests
  and 30 sweep tests.

`flutter analyze` on the changed files reports no issues.

To get pictures for a visual review (test only), add
`--dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_DIR=<absolute dir>`. That writes
`<screen>-<size>.png`: phones at 2x, tablets at 1x.

The phone check compared the 148 phone pictures (74 screens x 2 phones) from before and after the
fixes:
- 113 are pixel-identical.
- 35 differ, and each difference is in content that changes from run to run: wall-clock times
  ("Arriving by 1:47 AM", order dates), random confetti on Order placed and Order delivered, and the
  order of the thumbnails in the floating cart bar.
- User profile now shows the loaded profile instead of "Loading profile...". This is a harness fix
  (that screen now runs first in its group), not an app change.

For the changed screens, the phone pictures of order transactions and the product page are
identical. On Followed Shops only the cart-bar thumbnails differ. On Order delivered only the
confetti band at the top differs; the address card is identical.

## Screens covered (route -> harness screens)

| Route | Screens in the matrix |
|---|---|
| `/home` (+ tabs) | home, home-few-categories, home-one-category, home-empty-sections, stores-tab, categories, account |
| `/market-categories`, `/market-category-detail` | markets, market-detail, market-detail-stores |
| `/near-by-store`, `/near-by-store-details` | stores-tab, store, store-closed |
| `/categories`, `/sub-category-list-page`, `/brands-list-page` | categories, sub-categories, brands |
| `/followed-shops` | followed-shops (new) |
| `/product-detail`, `/review-rating`, `/faq` | product-details (+ full, add, other shop), reviews-list, faq-list |
| `/product-listing`, `/search` | category-products (+ sub), search-results, search |
| `/cart`, `/address-list`, `/payment-options`, `/promo-code`, `/order-success` | cart, checkout-address, payment, payment-shops, promo-codes, order-success |
| `/location-picker`, `/delivery-zones`, `/delivery-zone-detail` | location-picker, address-add, delivery-zones, delivery-zone-detail |
| `/my-orders`, `/order-detail`, `/order-delivered`, `/delivery-tracking`, `/parcel-track` | orders, order-details (+ delivered, cancelled, placed), order-delivered (new), delivery-tracking, parcel-track |
| `/rate-your-exp`, `/rate-your-exp-comments` | rate-experience; item feedback by tap (sweep test) |
| `/pos-bill` | pos-bill-missing (new; failed state only, see below) |
| `/account`, `/user-profile`, `/wallet`, `/add-money`, `/transactions`, `/order-transaction-page` | account, user-profile, wallet, add-money, transactions, order-transactions |
| `/refer-and-earn-page`, `/mera-khata`, `/mera-khata/passbook`, `/notifications`, `/support-page`, `/policy-page` | refer-and-earn, khata, khata-passbook, notifications, support, policy |
| `/wishlist`, `/wishlist-product`, `/shared-wishlist`, `/save-for-later` | wishlist, wishlist-products, shared-wishlist + shared-wishlist-missing (new), save-for-later |
| `/shopping-list`, `/shopping-list-result` | shopping-list; results by tap (sweep test) |
| `/login`, `/mobile-otp-login-page`, `/otp-verification`, `/register`, `/forgot-password` | login-password (new), login, otp, register, forgot-password |
| `/intro-slider`, `/choose-language`, `/referral-code-entry`, `/email-verification`, `/mobile-verification` | intro, language, referral-entry, email-verification, mobile-verification |
| `/no-internet`, `/maintenance-page` | no-internet, maintenance |

## Fixed

1. **Product page, similar products (foldables): real overflow.** In the narrow product pane beside
   the gallery (about 420dp), the 4-column minimum squeezed cards to about 100dp. The grid overflowed
   by 41px at 841x673 and 11px at 884x1104. Tablets now use 4 to 5 columns of about 140dp when they
   fit, and drop to 3 rather than go under 120dp (`SimilarProductWidget.tabletColumns`).
2. **Followed Shops.** Before, every tablet showed one 720dp column of huge store cards, mostly
   empty space on a 12.9" landscape. Now it uses the Stores-tab grid: 2 a row below 840dp, 3 from
   840dp, in the centred 1200dp column, with the last row clear of the cart bar.
3. **Order delivered.** The address card ran edge to edge. It now sits in a centred 720dp column on
   tablets, like Order placed.
4. **Order transactions.** On a 12.9" landscape the search pill was 1334dp wide and the status chips
   hugged the left edge, while the cards are a centred 600dp column. Both now line up with the cards.

Each fix runs only on tablets. Phones take the old code path.

## Checked and left as is

- **Store page cover, 7" landscape (1024x600).** The 2:1 cover (capped at 320dp) fills about half
  the height. The client asked to see the whole banner (#165), so it stays. The page scrolls.
- **Language page, 1024x600.** The last option (Hinglish) starts under the Continue bar. The list
  scrolls and nothing is cut off.
- **Market detail hero on short landscapes.** It keeps its aspect ratio and the page scrolls.
- **Floating cart bar over the product panes.** This is the app-wide pattern: lists reserve
  `DsCartBar.reservedHeight` at the end, so nothing stays hidden.
- A metrics probe (not committed) at 412, 600x1024, 841x673 and 1366x1024 found:
  - no clipped text;
  - no stretched images (`BoxFit.fill` is not used in `lib/`);
  - text lines wider than 900dp only in Expanded section titles and the market description, both
    inside capped columns.

## Not covered, and why

- `/` splash and the `/link` Firebase redirect only redirect, and show nothing but a spinner.
  `/order-again` and `/force-update-waiting-screen` are route names with no `GoRoute` behind them.
- `/pos-bill` with a real bill: the bill is a WebView, and widget tests cannot render platform
  views. Only the "could not open" state is covered.
- `/rate-your-exp-comments` and `/shopping-list-result` need objects from the page before (order
  items, the shopping list bloc). They are not matrix entries; `tablet_sweep_test.dart` opens them by
  tapping through at all 14 sizes.
- These tests run on logical sizes only. No real device or emulator run (no build in this sweep).
- The matrix runs the light theme. Dark mode uses the same layout code.

## Left for later (phones were frozen in this sweep)

- Followed Shops on phones: the list's bottom padding is `DsSpace.xl`, so the floating cart bar can
  cover the lower part of the last store card. The tablet grid already reserves the cart-bar height.
  The phone list could do the same in a phone-change round.
