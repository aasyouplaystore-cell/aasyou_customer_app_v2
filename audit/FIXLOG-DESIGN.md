# AasYou customer-app — Phase 4 FIXLOG ("design batch")

Brief: `audit/DESIGN-BRIEF.md`. Source: `audit/REPORT-customer-app.md`, `audit/FIXLOG.md`.
Scope given for this run: customer-app-04, -05 (toast colours), -07 leftovers (48dp targets, wishlist
toggle tooltip), -08 (marker shape, only if trivial), -09, -15, -17 (inline OTP error).
Payment / Stripe / Paystack owner items (-01, -14) were not touched.

Nothing was built or run. One shell call (a no-op `echo`) was attempted by mistake and was blocked
by the harness, so no command ran. Contrast ratios below were calculated by hand with the WCAG
relative-luminance formula, and `test/design_contrast_test.dart` recomputes each of them with
Flutter's `Color.computeLuminance()`. That test has not been run yet.

## Colour changes (old → new, measured ratio)

| Finding | Token / place | Old | New | Ratio old → new | Against |
| --- | --- | --- | --- | --- | --- |
| 04 | `AppTheme.primaryColorAA` (new token, same hue ≈20°) used for CTA fill (`CustomButton`), auth-guard toast, in-cart stepper pill | #FF6A1F | #C65218 | 2.86 → 4.54 | white label/icons |
| 04 | `AppTheme.primaryTextColor(context)`: "Resend OTP" link, payable amount on Payment Options (light mode only) | #FF6A1F | #C65218 | 2.86 → 4.54 | white page |
| 04 | same helper, dark mode | #FF6A1F | unchanged | 6.8 (already passes) | #0D0D0D |
| 05 | `ToastManager.successBackground` | #28A745 | #218838 | 3.13 → 4.52 | white text |
| 05 | `ToastManager.infoBackground` | #17A2B8 | #128293 | 3.04 → 4.53 | white text |
| 09 | `CustomTextFormField` label + hint, light mode | 50% black (≈#808080) | 55% black (≈#737373) | 3.95 → 4.74 (4.73 on #F7FAFC) | white / #F7FAFC fill |
| 09 | `CustomTextFormField` label + hint, dark mode | 50% white | unchanged | ≈5.3 (already passes) | #0D0D0D |
| 09 | `AppTheme.lightInputBorder`: `CustomTextFormField` enabled border, light | #EEEEEE (`lightOutline`) | #919191 | 1.16 → 3.15 (3.01 on #F7FAFC) | white / #F7FAFC |
| 09 | `AppTheme.darkInputBorder`: `CustomTextFormField` enabled border + dark `inputDecorationTheme` border/enabledBorder | 0x1FFFFFFF (renders #2A2A2A) | 0x5AFFFFFF (renders ≈#626262 / #6B6B6B) | 1.35 → 3.19 / 3.27 | #0D0D0D / #1A1A1A |
| 09 | `AppTheme.darkInputHint`: dark `inputDecorationTheme.hintStyle` | #6B6B6B | #828282 | 3.27 → 4.53 | #1A1A1A fill |
| 15 | `AppTheme.darkNavUnselected`: dark `bottomNavigationBarTheme` + dashboard.dart | #6B6B6B | #7C7C7C | 3.54 → 4.52 | #111111 nav bar |

`AppTheme.primaryColor` (#FF6A1F) itself is not changed. Logos, large backgrounds, selected-tab orange,
focus borders, icons, the "Add" outline pill and decorative accents keep the brand orange. The general
`lightOutline` / `darkOutline` tokens (cards, dividers) are also unchanged; only text-field borders use the
new input-border tokens.

## Table

| Finding | Status | Files | What a user will SEE change |
| --- | --- | --- | --- |
| customer-app-04 | DONE | lib/config/theme.dart, lib/utils/widgets/custom_button.dart, lib/utils/widgets/custom_toast.dart, lib/utils/widgets/custom_product_card.dart, lib/screens/auth/view/otp_verification_page.dart, lib/screens/payment_options/view/payment_options_page.dart | Every `CustomButton` CTA ("Verify OTP", "Place order", "Add money", "Sign In" in the auth toast…) fill #FF6A1F → #C65218, a deeper version of the same orange, with the white label unchanged. The auth-guard toast background gets the same change. On product cards the in-cart −/qty/+ pill fill and border change #FF6A1F → #C65218; the empty "+" pill keeps the bright orange outline. Review round (audit/CROSS-REVIEW.md #2): the same #FF6A1F → #C65218 fill now also applies to the three other in-cart steppers with white controls: the store-grid card stepper (`custom_product_card.dart`, store details page), the product-detail bottom-bar stepper and its container (`product_bottom_cart_bar.dart`), and the cart "edit add-ons" sheet footer stepper (`addon_edit_bottom_sheet.dart`, fill and border). In light mode, the "Resend OTP" link and the payable amount ("To pay ₹…") on Payment Options change #FF6A1F → #C65218 on white. Dark mode text stays #FF6A1F. Review round 2 (audit/CROSS-REVIEW-2.md #1): the "Save Changes" label and price in the cart "edit add-ons" sheet footer and the "Confirm" label in the customisations sheet no longer set `colorScheme.onPrimary`, so they inherit the button's white: light mode #F5F5F5 → #FFFFFF (4.17 → 4.54, barely visible), dark mode #1A1A1A → #FFFFFF (3.83 → 4.54, dark label becomes white). The disabled button (50% alpha of #FF6A1F) is unchanged. The payment page change is the text colour only; no payment logic was touched. |
| customer-app-05 | DONE | lib/utils/widgets/custom_toast.dart | Success toast background #28A745 → #218838 (slightly deeper green). Info toast background #17A2B8 → #128293 (slightly deeper teal). Error #DC3545 (4.53, passes) and warning #FFC107 with black text are unchanged. |
| customer-app-07 | DONE | lib/screens/search_page/view/search_page.dart, lib/screens/wishlist_page/widgets/wishlist_bottom_sheet.dart, lib/l10n/app_en.arb, app_hi.arb, app_hi_Latn.arb, app_localizations.dart, app_localizations_en.dart, app_localizations_hi.dart | **Search bar mic:** the 30.h circle and 18dp icon look the same, but the tappable area is now 48×48. The two 5.w spacers next to it were folded into that area, so the search field is about 8dp narrower. The bar is up to ~13dp taller wherever 35.h < 48dp, and the press ripple is the 48dp size. **"Recently viewed" trash button:** unchanged (QA, see audit/QA-REPORT.md). Material 3 already pads it to a 48×48 tap target, so the planned change only moved the header and was reverted. **Wishlist sheet heart toggle:** long-press shows a tooltip "Add to {list name}" / "Remove from {list name}". Screen readers read the same text. New keys `a11yAddToWishlist`, `a11yRemoveFromWishlist` (placeholder `wishlistName`) are in all three ARB files and all generated files (`AppLocalizations`, `AppLocalizationsEn`, `AppLocalizationsHi`, `AppLocalizationsHiLatn`). Not changed: the 28dp store follow-heart (`store_follow_heart.dart`, `popular_shop_card.dart`), because enlarging it resizes store cards. It was not in the report's target-size list. |
| customer-app-08 (shape) | DONE | lib/utils/widgets/product_indicator.dart, lib/screens/product_detail_page/widgets/app_bar_widget.dart | Inside the veg/non-veg square, the non-veg mark changes from a red dot to a red filled triangle pointing up (FSSAI shape). Veg stays a green dot. Colours, square, border and size are unchanged. This applies to product cards and the product-detail image badge. |
| customer-app-08 (value normalisation) | NEEDS-OWNER | none | Not changed. The detail page shows the badge only for `'non-veg'` and cards treat any non-`veg` value as non-veg. Making them consistent would make badges appear where none show today. The owner should confirm which value the API sends. |
| customer-app-09 | DONE | lib/config/theme.dart, lib/utils/widgets/custom_textfield.dart | Light mode: floating labels and hints in every `CustomTextFormField` are a little darker (50% → 55% black). The field outline goes from almost invisible #EEEEEE to a visible mid-grey #919191, which includes the search bar field. Dark mode: field outlines go from 12% to 35% white, so a thin grey outline is now visible. Hints in theme-styled dark fields go #6B6B6B → #828282. Review round 2 (audit/CROSS-REVIEW-2.md #2): the light-mode focused outline goes #FF6A1F → #C65218 (2.86 → 4.54 on white, 3.92 on #EEEEEE); dark mode keeps #FF6A1F and the text cursor stays #FF6A1F. Callers that pass their own `borderColor` / `labelStyle` / `hintStyle` are not affected. Residual: a field drawn with a white fill on a grey `#EEEEEE` page gives the border 2.7:1 there. No such case was confirmed. |
| customer-app-15 | DONE | lib/config/theme.dart, lib/screens/dashboard/view/dashboard.dart | Dark mode only: inactive bottom-tab icons and labels ("Markets", "Stores", "Account") go #6B6B6B → #7C7C7C, slightly brighter grey. The selected tab and light mode are unchanged. |
| customer-app-17 | DONE | lib/screens/auth/view/otp_verification_page.dart | After a wrong or expired OTP, or a tap on Verify with fewer than 6 digits, the same message as the toast now also appears as red text (`colorScheme.error`, 13sp) centred under the OTP boxes. It disappears as soon as the user edits the code. The page looks the same until an error occurs. The toast is unchanged. |
| customer-app-16 | SKIPPED | none | Not in this run's scope. Unlocking orientation is a behaviour/layout change that needs landscape QA and a default-OFF setting. |
| customer-app-06 (product-card stepper height) | SKIPPED | none | Not in this run's scope. A 48dp-tall in-card stepper would change the card layout. |
| customer-app-01 | NEEDS-OWNER | none | Paystack server-side verification. Payment item, not touched. |
| customer-app-14 | NEEDS-OWNER | none | Stripe Google Pay `testEnv` / merchant country. Payment item, not touched. |

## How to check before/after screenshots

- **04**: Login → Verify OTP screen: the button is deeper orange. When the countdown ends, "Resend OTP" is deeper orange in light mode and the same in dark mode. Add an item on a product card: the −/qty/+ pill is deeper orange. Open Payment Options in light mode: the payable amount is deeper orange.
- **05**: Trigger a success toast (for example "OTP sent to …"): the green is slightly darker.
- **07**: Search page: tap just outside the mic circle (within 9dp) and voice search starts. In the wishlist sheet, long-press the heart to see "Add to …" / "Remove from …".
- **08**: Open a non-veg product card or product detail: the triangle is inside the red square.
- **09**: Register / address / add-money forms: outlines are visible in both themes and labels are slightly darker.
- **15**: Dark mode, home screen: inactive tabs are slightly brighter.
- **17**: Enter a wrong OTP: red text appears under the boxes, and typing removes it.

## Tests

- `test/design_contrast_test.dart` (new) recomputes every ratio in the colour table with `computeLuminance()`, including alpha-blended label and border colours. It checks that CTA, toast and dashboard use the tokens, checks the veg/non-veg shape widget types, and checks the new wishlist strings in en / hi / hi_Latn.
- `test/l10n_coverage_test.dart` should still pass. The new keys exist in all three ARB files with the same `{wishlistName}` placeholder, the Hindi values are in Devanagari, and the English values contain no Roman Hindi.

## Counts

done 7, needs-owner 3, skipped 2.
