# QA report: customer app, design batch

Branch `design/2026-12`, base `f3ebce0`. Code commit: **ad0d094**. This report is committed on top of it.
Toolchain: Flutter 3.35.4 / Dart 3.9.2.

## Commands and results

| Command | Base f3ebce0 | Final |
| --- | --- | --- |
| `flutter pub get` | OK | OK (no dependency changes) |
| `flutter analyze` | 14 infos | **14 infos**, 0 warnings, 0 errors (same 14 lines) |
| `flutter test` | — | **157 passed, 0 failed** (includes the new `test/design_contrast_test.dart`) |
| `flutter build apk --debug` | — | **Built** `build/app/outputs/flutter-apk/app-debug.apk` (see note) |

APK note: the first build failed at `:app:packageDebug` with `SigningConfig "release" is missing required property "storeFile"`. The debug build type signs with `signingConfigs.release` (finding customer-app-10, an owner item), and this clone has no `android/key.properties`, which is gitignored. The Dart code had already compiled at that point. I created a temporary `android/key.properties` pointing at the standard public `~/.android/debug.keystore`, built the APK, and deleted the file. Nothing under `android/` changed.

## Bugs found and fixed

1. **Search page, "Recently viewed" header moved (customer-app-07).** The design batch set the header row's vertical padding from 8.h to 0 and gave the trash `IconButton` `minWidth/minHeight: 48`. The before and after screenshots showed the header and the recently-viewed thumbnails moving up by about 14dp. With a probe in the harness I measured the trash button's laid-out size on the base commit: it was already **48×48**, because Material 3's `materialTapTargetSize.padded` pads it even with `constraints: BoxConstraints()`. The change therefore did not enlarge the tap target and only moved the layout. I reverted both lines to the base code. The button is still 48×48 (measured), and the header row is pixel-identical to the base apart from the shift caused by the taller search bar above it. FIXLOG-DESIGN.md is updated to match.
2. **FIXLOG-DESIGN.md ratio typos.** Recomputed values: info #17A2B8 old ratio 3.04 (logged 3.0), light label on #F7FAFC 4.73 (logged 4.66), dark border on #1A1A1A 3.27 (logged 3.22). All of them still pass, and the log is corrected.
3. **Generated plugin registrants.** `flutter pub get` rewrote the `linux/`, `macos/` and `windows/` registrant files. I restored them so they are not committed.

No debug prints or dead code were found in the diff. Every hunk carries a finding id comment.

## Visual check

A temporary widget test, not committed and now deleted, rendered each changed widget and screen with `AppTheme.lightTheme` / `darkTheme` at 390×844 logical size (780×1688 PNG at 2×), using the real LexendDeca fonts. It ran on a base worktree (`git worktree add ../d-customer-app-base f3ebce0`, since removed) and on this branch. The PNGs are in `visual/shots/app-customer/{before,after}` and the diff masks are in `.../diff`. Diff tool: `visual/diff.mjs` (pixelmatch, threshold 0.1).

| Shot | Light | Dark | What changed | Matches FIXLOG-DESIGN |
| --- | --- | --- | --- | --- |
| 01_components | 5.71 % | 5.77 % | CTA fill #FF6A1F → #C65218. Text-field outlines visible (#919191 light, 35 % white dark). Label/hint slightly darker in light mode. Dark theme-styled field: border and hint lighter. Non-veg mark is now a triangle. Dark nav: unselected tabs lighter. Disabled button unchanged. | yes (04, 09, 08, 15) |
| 02_product_cards | 0.73 % | 0.73 % | In-cart pill fill and border → #C65218. Empty "+" pill keeps the #FF6A1F outline. Non-veg triangle. | yes (04, 08) |
| 03_toast_success | 0.00 % | 0.00 % | Background #28A745 → #218838 (confirmed from the pixel histogram: 38 645 px). This is below pixelmatch's 0.1 threshold, so it reads 0.00 %. | yes (05) |
| 04_toast_info | 2.91 % | 2.91 % | Background #17A2B8 → #128293 | yes (05) |
| 05_toast_error | 0.00 % | 0.00 % | No change (#DC3545 kept, pixel-identical) | yes |
| 06_toast_authGuard | 6.41 % | 6.41 % | Toast and "Sign In" button #FF6A1F → #C65218 | yes (04) |
| 07_otp_initial | 4.83 % | 4.83 % | Verify OTP button → #C65218. The header icon stays brand orange. | yes (04) |
| 08_otp_resend | 4.91 % | 4.83 % | Button. In light mode, "Resend OTP" → #C65218. In dark mode the link stays #FF6A1F. | yes (04) |
| 09_otp_error | 8.25 % | 8.44 % | Button, plus new red inline error "Please enter complete OTP" under the boxes. The toast is unchanged. | yes (17) |
| 10_payment_options | 0.09 % | 0.00 % | Light mode only: "To pay" amount → #C65218 | yes (04) |
| 11_search | 2.40 % | 2.43 % | The mic now sits in a 48×48 box with the circle and icon the same size. The bar is about 13dp taller, so the content below shifts down by that much, and the field outline is now visible. (Before my fix: header moved up about 14dp, which was not intended.) | yes (07, 09) |

Not rendered: product-detail image badge (the same `productIndicatorMark` as the cards), the wishlist sheet tooltip (long-press only, invisible at rest), and the real Dashboard (the nav token was checked with a `BottomNavigationBar` under the theme, and the dashboard literal is covered by `design_contrast_test`).

## Contrast ratios (WCAG 2 luminance, computed numerically)

| Change | Old → new | Background | Ratio old → new | Needs |
| --- | --- | --- | --- | --- |
| CTA / auth toast / in-cart pill fill (white text) | #FF6A1F → #C65218 | text #FFFFFF | 2.86 → **4.54** | 4.5 |
| Orange text, light ("Resend OTP", To-pay amount) | #FF6A1F → #C65218 | #FFFFFF | 2.86 → **4.54** | 4.5 |
| Orange text, dark (kept) | #FF6A1F | #0D0D0D | 6.79 | 4.5 |
| Success toast | #28A745 → #218838 | text #FFFFFF | 3.13 → **4.52** | 4.5 |
| Info toast | #17A2B8 → #128293 | text #FFFFFF | 3.04 → **4.53** | 4.5 |
| Error toast (kept) | #DC3545 | text #FFFFFF | 4.53 | 4.5 |
| Field label/hint, light | 50 % black (#808080) → 55 % (#737373) | #FFFFFF | 3.95 → **4.74** | 4.5 |
| same, on tint | → #6F7071 | #F7FAFC | **4.73** | 4.5 |
| Field label/hint, dark (kept) | 50 % white (#868686) | #0D0D0D | 5.34 | 4.5 |
| Field border, light | #EEEEEE → #919191 | #FFFFFF | 1.16 → **3.15** | 3.0 |
| same | #919191 | #F7FAFC | **3.01** | 3.0 |
| Field border, dark | 12 % white (#2A2A2A) → 35 % (#626262) | #0D0D0D | 1.35 → **3.19** | 3.0 |
| same | → #6B6B6B | #1A1A1A | **3.27** | 3.0 |
| Dark theme input hint | #6B6B6B → #828282 | #1A1A1A | 3.27 → **4.53** | 4.5 |
| Dark nav unselected | #6B6B6B → #7C7C7C | #111111 | 3.54 → **4.52** | 4.5 |
| New OTP inline error (light, M3 default error) | #B00020 | #FFFFFF | **7.33** | 4.5 |
| New OTP inline error (dark, `Colors.red`) | #F44336 | #0D0D0D | **5.28** | 4.5 |

Each change is the minimum needed, a darker or lighter shade of the same hue. `test/design_contrast_test.dart` asserts the same thresholds.

## Could not fix / open

- Residual (already logged): a light #919191 field border on a #EEEEEE page gives 2.72:1. No screen with that combination was confirmed.
- Debug APK signing needs `android/key.properties` (customer-app-10, owner).
- Owner items are untouched: 01, 14, and 08 value normalisation.

## Review round

Input: `audit/CROSS-REVIEW.md` (verdict FIX FIRST, 4 findings). I checked every finding in the code. All four are real, and all four are fixed. One part of finding 1 is overstated; see below. Base for this round: `ad0d094` (round-1 code).

### Findings

1. **Sensitive data in logs: FIXED (severity overstated).** Every cited line existed. One correction: these calls use `dart:developer` `log()`, not `print`/`debugPrint`. In a release build, `log()` writes only to the VM service, which release builds do not have, so nothing reaches logcat or the device log. The values were still visible in DevTools on debug and profile builds, and they defeated the goal of customer-app-11, so I removed them all:
   - `auth_bloc.dart`: removed the customer name from the custom-SMS log, and the verification ID from the "code sent", "emitting state" and "auto-retrieval timeout" logs. The last of these was not in the review.
   - `webview_payment.dart`: removed the log of the full Paystack redirect URL, and the `dart:developer` import that was then unused.
   - `notification_service.dart` and `dashboard.dart`: the payload is no longer logged. The parse-error log now prints only `e.runtimeType`, because the `FormatException` message from `jsonDecode` quotes the payload. The review missed this second leak.
   - `mobile_verification_page.dart`: removed both debug logs from `build()`, and the unused import. One of them also force-unwrapped `Global.userData!` on every rebuild, which could crash when the user data was null.
   - Test: a new case in `test/security_hardening_test.dart` checks the source for each of these patterns.
2. **Contrast gaps in other in-cart steppers: FIXED.** Both steppers the review cited used #FF6A1F behind white controls (2.86:1). The product-detail bar's outer `AnimatedContainer` (`product_bottom_cart_bar.dart:249`) had the same fill, and I found a third stepper the review missed: the footer of the cart "edit add-ons" sheet (`addon_edit_bottom_sheet.dart:672`). All of them now use `AppTheme.primaryColorAA` (#C65218, 4.54:1). `design_contrast_test.dart` gained a test that scans all three stepper files for a bright-orange `BoxDecoration` fill and checks that the AA token is present. FIXLOG-DESIGN.md (customer-app-04) now lists these steppers.
3. **The OTP error survived a resend: FIXED.** `_onResendPressed` now clears `_otpController` and `_otpError`. The `LoginPhoneCodeSentState` handler clears `_otpError` again. Test: the new `test/otp_resend_clears_error_test.dart` renders the real page with fake Auth and Cart blocs. It has two cases: the error and the old code are gone after a resend, and the error is gone after a new code is sent. Both cases fail on `ad0d094` and pass now.
4. **Unnamed suffix buttons: FIXED.** `CustomTextFormField` now asserts that a tappable `suffixIcon` comes with a non-empty `suffixIconSemanticLabel`. The two clear buttons, in the delivery-zone list and the nearby-stores page, now pass `a11yClearText`. The store-detail search bar gets a label for what a tap does: "Clear text" after a search is submitted, otherwise "Search" (the existing `l10n.search`). Test: the new `test/custom_textfield_suffix_semantics_test.dart` checks the button role and label in both states, the assert, and that every caller in `lib/` that passes `onSuffixIconTap` also passes a label.

Left as it was (not in the review; changing it alters behaviour or design): in store details, the icon shows ✕ whenever the field has text, but before a submit a tap runs the search. The label follows the action, not the icon.

### Commands and results (this round)

| Command | Round 1 (`ad0d094`) | Now |
| --- | --- | --- |
| `flutter analyze` | 14 infos | **14 infos**, 0 warnings, 0 errors (same 14 lines) |
| `flutter test` | 157 passed | **164 passed, 0 failed** (+2 OTP, +3 semantics, +1 stepper, +1 logging) |
| `flutter build apk --debug` | Built | **Built** `build/app/outputs/flutter-apk/app-debug.apk`, with the same temporary `android/key.properties` (public debug keystore) as round 1. The file was deleted afterwards. |

Generated plugin registrants (linux/macos/windows) rewritten by a `pub get` were restored again and are not committed.

### Visual check (this round)

The round-1 harness was deleted, so I wrote a new temporary one (`test/_qa_visual_round2_test.dart`, not committed and now deleted). It renders with the real LexendDeca, Material and Tabler icon fonts at 390 dp wide and 2× pixel ratio, light and dark. The connectivity channel was mocked as offline, so no network was used, and the offline banner appears in both runs. It ran once with the `lib/` changes stashed (= `ad0d094`) and once with them. Output is in `visual/shots/app-customer/r2-{before,after,diff}`. Tool: `visual/diff.mjs`.

| Shot | Light | Dark | What changed | Expected |
| --- | --- | --- | --- | --- |
| r01_store_grid | 2.63 % | 2.63 % | Only the in-cart −/2/+ pill: #FF6A1F → #C65218. The "Add" outline pill is unchanged. | yes (#2) |
| r02_product_cards | 0.00 % | 0.00 % | none | yes |
| r03_detail_cart_bar | 11.28 % | 11.28 % | Only the in-cart −/3/+ stepper block: → #C65218. The price row and the "Add" CTA are unchanged. | yes (#2) |
| r04_text_fields | 0.00 % | 0.00 % | none (the label is semantics-only) | yes (#4) |
| r05_otp_error | 0.00 % | 0.00 % | none (the error state is unchanged) | yes |
| r05_otp_after_resend | 6.61 % | 6.76 % | Before: the old code "123456" and "Invalid OTP…" are still shown after a resend. After: empty boxes and no error. | yes (#3) |
| r05_otp_code_resent | 6.61 % | 6.76 % | Same as above, after the new code arrives. | yes (#3) |

Not rendered: the add-ons edit sheet footer. It loads its catalogue over the network, so it cannot be rendered offline. The change is the same token swap as r03 and is covered by the stepper test.

### Still open

- Other bright-orange fills with white content remain outside the in-cart steppers. A scan found 14 files, for example `custom_scaffold_cart_button.dart`, `bill_summary_widget.dart` and `introduction_page.dart`. They were not in this batch's scope or in the review, and changing them is a design change. They are left for the owner or a later design batch.
- The orange text and icons on white in the variant-sheet stepper (`bottom_variant_selector_with_addons.dart`) are 2.86:1, also out of scope.
- Everything listed under "Could not fix / open" above still applies.

## Review round 2

Input: `audit/CROSS-REVIEW-2.md` (verdict FIX FIRST, 2 findings; it confirms the 4 round-1 fixes). I checked both findings in the code. Both are real and both are fixed. None rejected. Base for this round: `5de1f57`. Code commit: **f8ac0bf**.

### Fixed

1. **Explicit `onPrimary` labels on the `#C65218` CustomButton fill: FIXED.** Confirmed at `addon_edit_bottom_sheet.dart:717,734` ("Save Changes" label and price) and `customisations_bottom_sheet.dart:665` ("Confirm"). `onPrimary` is `#F5F5F5` (light, `Colors.grey.shade100`) and `#1A1A1A` (dark). Recomputed ratios on `#C65218`: 4.17:1 and 3.83:1, both below 4.5. The dark label was 6.08:1 on the old `#FF6A1F`, so round 1 did introduce a dark-mode regression, as the review says. Fix: the three `color: theme.colorScheme.onPrimary` lines are removed, so the labels inherit the button's white foreground (4.54:1). This matches the variant-sheet "Add" footer, which already had no explicit colour. I scanned every `CustomButton(...)` call in `lib/` for explicit label colours: these three were the only non-white ones.
2. **Light-mode focused border `#FF6A1F` (2.86:1 on white): FIXED.** `CustomTextFormField` now uses `focusedBorderColor ?? (isDark ? primaryColor : primaryColorAA)`. Light: 4.54 on white, 4.34 on `#F7FAFC`, 3.92 on `#EEEEEE`. Dark keeps `#FF6A1F` (6.79 on `#0D0D0D`, 6.08 on `#1A1A1A`). Callers that pass `focusedBorderColor` are unchanged. The theme-level `inputDecorationTheme` focused border with `primaryColor` exists only in `darkTheme`, so it needs no change.

Test: new `test/cross_review_2_contrast_test.dart` (7 cases). It renders a `CustomButton` under the real light and dark themes and checks that the effective `RenderParagraph` colour of an uncoloured label is white. It shows that `onPrimary` fails on the AA fill in both themes, and it scans every `CustomButton(...)` call in `lib/` for `colorScheme.onPrimary`. It also focuses a real `CustomTextFormField` and reads the focused border in light mode (AA, at least 3:1 on the three light fills) and dark mode (brand orange, at least 3:1 on the dark fills), and checks that an explicit `focusedBorderColor` still wins. With the `lib/` changes stashed (= `5de1f57`), 2 cases fail: the source scan and the light focused border. All 7 pass now. The real sheet footers cannot be rendered in a test: both load data through blocs/network. So the label check runs on `CustomButton` with the same label style, plus the source scan.

FIXLOG-DESIGN.md is updated (customer-app-04 and -09) with both changes.

### Commands and results (this round)

| Command | Round 1 (`5de1f57`) | Now |
| --- | --- | --- |
| `flutter analyze` | 14 infos | **14 infos**, 0 warnings, 0 errors (same 14 lines; 4 `prefer_const` infos in the new test were fixed) |
| `flutter test` | 164 passed | **171 passed, 0 failed** (+7 in `cross_review_2_contrast_test.dart`) |
| `flutter build apk --debug` | Built | **Built** `build/app/outputs/flutter-apk/app-debug.apk`, with the same temporary `android/key.properties` (public debug keystore) as before. The file was deleted afterwards. |

Generated plugin registrants (linux/macos/windows) rewritten by `pub get` were restored and are not committed.

### Visual check (this round)

Temporary harness `test/_qa_visual_round3_test.dart` (not committed, now deleted): real LexendDeca and Material icon fonts, 390 dp wide at 2x, light and dark. It renders an unfocused and a focused `CustomTextFormField`, a plain-text `CustomButton`, and a `CustomButton` with an uncoloured bold label. It ran with the `lib/` changes stashed (= `5de1f57`) and then with them. Output is in `visual/shots/app-customer/r3-{before,after,diff}`. Tool: `visual/diff.mjs`.

| Shot | Light | Dark | What changed | Expected |
| --- | --- | --- | --- | --- |
| r3_fields | 0.56 % | 0.00 % | Light: only the focused outline, `#FF6A1F` → `#C65218` (diff mask shows the border ring only). Unfocused field and both buttons are pixel-identical. Dark: nothing. | yes (#2) |

Not rendered: the two sheet footers (network/bloc data). Their change is computed: light label `#F5F5F5` → `#FFFFFF` (barely visible), dark label `#1A1A1A` → `#FFFFFF` (dark text becomes white, as in every other CTA).

### Still open

- The text cursor in `CustomTextFormField` is still `#FF6A1F` in light mode. It was not in the review, and WCAG 1.4.11 does not cover the caret in practice. It is left unchanged.
- Everything under the earlier "Could not fix / open" and "Still open" lists still applies.

Final commit: the commit that adds this section, on top of code commit `f8ac0bf` (see `git log -1`).
