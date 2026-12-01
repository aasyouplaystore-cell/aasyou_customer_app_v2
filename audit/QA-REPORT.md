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
