# AasYou customer-app — Phase 1 security + accessibility audit

- Critical: 0
- High: 1
- Medium: 8
- Low: 8
- Info: 2

Scope: `customer-app/` (Flutter, Android + iOS). Read-only review of `lib/`, `android/app`, `ios/Runner`, `pubspec.yaml`. Secrets are referenced by file:line and type only. No builds, shell commands or network calls were run. Contrast ratios were calculated by hand from the hex values in the code using the WCAG relative-luminance formula, rounded to one decimal.

---

### customer-app-01  Paystack payment marked successful from a URL substring, then order placed with that reference
- Severity: Medium (rises to Critical if the backend does not verify the Paystack reference server-side; cross-check with the backend audit)
- Standard: OWASP A08 Software & Data Integrity Failures / A04 Insecure Design / Mobile M4 Insufficient Input/Output Validation
- Where: lib/screens/payment_options/widgets/webview_payment.dart:38, 56-60, 66-80; lib/screens/payment_options/repo/payment_repository.dart:378-406; lib/screens/cart_page/view/cart_page.dart:431-439, 1158-1170
- Evidence:
  ```dart
  // webview_payment.dart
  ..setJavaScriptMode(JavaScriptMode.unrestricted)
  onNavigationRequest: (r) { _checkForRedirection(r.url); return NavigationDecision.navigate; }
  if (url.contains('success') || ... || url.contains('trxref')) { ... _handleSuccess(ref); }
  // payment_repository.dart:395
  if (result['success'] == true) { // We assume success if we got the redirect signal.
  ```
  `PaymentSuccess` then triggers `_initiatePayment(paymentId: reference)` → `CreateOrderRequest(paymentType: 'paystack', paymentDetails: {'transaction_id': reference})`.
- Scenario: Paystack always appends `?trxref=…&reference=…` to the callback URL, whether the charge succeeded, failed or was abandoned. The check also matches any URL containing the substring `success` (for example a bank or 3-D Secure page path). When the card is declined, the app still shows "Payment successful" and submits the order with an unpaid reference. If the backend trusts `transaction_id`, the customer gets goods without paying. If it does verify, the customer sees a false success toast followed by a server error. The WebView also follows any navigation with JavaScript fully enabled, so a redirect chain can land on any page inside the payment screen.
- Fix: In `_checkForRedirection`, only react to the exact configured callback host and path, and return the `reference` as "pending" instead of "success". Make the backend's create-order path (or a `/paystack/verify` call made before `CreateOrderRequest`) call Paystack `GET /transaction/verify/:reference` and check `status == success` and the amount. In `onNavigationRequest`, return `NavigationDecision.prevent` for hosts outside `checkout.paystack.com` and the callback host.
- Design/functionality risk of the fix: Low. Successful payments look the same. Failed payments now show the existing failure toast.
- Confidence: High (client logic). The server side was not reviewed here.

### customer-app-02  Bearer token and customer PII stored in plain Hive files, and app backup is not disabled
- Severity: Medium
- Standard: OWASP A02 Cryptographic Failures / Mobile M9 Insecure Data Storage
- Where: lib/config/global.dart:31, 76-82; lib/model/user_data_model/user_data_model.dart:7-40 (`@HiveField(0) token`, email, mobile, fcm); lib/app/app_bootstrap.dart:67-78 (cart, address, location boxes); android/app/src/main/AndroidManifest.xml:30-34 (`<application>` has no `android:allowBackup` / `dataExtractionRules`)
- Evidence: `Box box = await Hive.openBox<UserDataModel>(_boxName); await box.put(_userKey, userData);` is called with no `encryptionCipher`. The project has no `flutter_secure_storage`, Keychain or Keystore usage (grep for `encryptionCipher|HiveAesCipher|flutter_secure_storage` returned nothing). `allowBackup` defaults to `true`.
- Scenario: The long-lived API token (`Global.token`, sent as `Authorization: Bearer` from security.dart:11), the user's phone, email, saved addresses and GPS location sit in clear text in `app_flutter/userdatabox.hive`. The token can be recovered from a Google cloud backup or device-to-device transfer, from a rooted or forensically imaged phone, or on iOS from an unencrypted iTunes/Finder backup. It gives full account access, including wallet and orders, until the server revokes it.
- Fix: Keep the token in `flutter_secure_storage` (Keystore/Keychain) and read it into `Global.tokenNotifier` at startup. Alternatively, open `UserDataBox` with `HiveAesCipher` using a key held in secure storage. Add `android:allowBackup="false"` (or `dataExtractionRules` / `fullBackupContent` that exclude `app_flutter/*.hive`) to `<application>`.
- Design/functionality risk of the fix: Medium. Existing installs need a one-time migration: read the old box, write to secure storage, delete the old box. Without it, every user is logged out once. No visual change.
- Confidence: High

### customer-app-03  Places API web-service calls send the Maps key without platform restriction headers
- Severity: Medium
- Standard: Mobile M1 Improper Credential Usage / OWASP A05 Security Misconfiguration
- Where: lib/config/constant.dart:7 (Android Google API key, `<redacted>`), :8 (iOS Google API key, `<redacted>`); android/app/src/main/AndroidManifest.xml:118-119 (same Android key); ios/Runner/AppDelegate.swift:21 (same iOS key); lib/config/map_code.dart:393-411, 469-475; lib/screens/home_page/widgets/location_bottom_sheet.dart:180-197, 257-261
- Evidence:
  ```dart
  dio.post('https://places.googleapis.com/v1/places:autocomplete', options: Options(headers: {
    'X-Goog-Api-Key': Platform.isAndroid ? AppConstant.androidMapKey : AppConstant.iosMapKey,
    if (Platform.isIOS) 'X-IOS-Bundle-Identifier': AppConstant.packageName,
  }));
  ```
- Scenario: Maps SDK keys always ship inside the app. They are safe only when restricted to the app. A Dart `dio` request does not carry the `X-Android-Package` / `X-Android-Cert` headers that Google checks for Android-restricted keys, so the Places autocomplete call can only work if the Android key has no Android app restriction for Places API. Anyone who unzips the APK can then call Places Autocomplete and Details (billed per request) with this key from a script. The iOS header is a fixed string that any client can copy.
- Fix: Proxy Places autocomplete and details through the backend (`seller.aasyou.com/api/places/*`) using a server key with IP restriction. Restrict the two mobile keys to Maps SDK only, with Android package + SHA-1 and iOS bundle-ID restrictions. Set a Places quota cap in Google Cloud.
- Design/functionality risk of the fix: Low. The response shape can stay identical.
- Confidence: Medium. The Google Cloud key restrictions were not visible. The code path proves the Android key cannot be restricted to the app for Places calls.

### customer-app-04  Primary brand orange fails contrast on all primary buttons and price/link text
- Severity: Medium
- Standard: WCAG 1.4.3 Contrast (Minimum) (AA), 1.4.11 Non-text Contrast (AA)
- Where: lib/config/theme.dart:8 (`primaryColor = #FF6A1F`); lib/utils/widgets/custom_button.dart:36-37 (white label on primaryColor, used for every CTA); lib/screens/payment_options/view/payment_options_page.dart:104-108 (amount to pay, 16sp w600 orange on white); lib/screens/auth/view/otp_verification_page.dart:549-553 ("Resend OTP", orange on white); lib/utils/widgets/custom_toast.dart:96-97 (auth-guard toast, white on orange); lib/utils/widgets/custom_product_card.dart:1604-1622 (white stepper icons on the pill)
- Evidence: `#FF6A1F` against `#FFFFFF` ≈ 2.9:1. Normal text needs 4.5:1, and 16sp/600 is not "large" text, which starts at 18.66px bold. UI glyphs need 3:1.
- Scenario: Low-vision users and anyone outdoors in sunlight (a common use case for a delivery app) struggle to read "Place order", "Verify OTP", "Add money", the payable amount and the Resend OTP link.
- Fix: Use the existing darker brand token `brandPrimaryHover #A8350A` (≈6.5:1 with white) or `#C2410C` (≈5.2:1, the brand primary listed in the README) for button backgrounds and for orange text on light surfaces. Keep `#FF6A1F` for decorative accents and large display text only. Change `CustomButton.backgroundColor` and the few `color: AppTheme.primaryColor` text styles listed above.
- Design/functionality risk of the fix: Medium. The visible brand orange on CTAs becomes deeper. This needs design sign-off. An alternative with no colour change is dark text (#1A1A1A, ≈7:1) on the existing orange.
- Confidence: High

### customer-app-05  Toast messages (errors, success, auth prompt) are not announced and the sign-in action times out
- Severity: Medium
- Standard: WCAG 4.1.3 Status Messages (AA), 2.2.1 Timing Adjustable (A), 1.4.3 Contrast (AA)
- Where: lib/utils/widgets/custom_toast.dart:34-80 (`showToastWidget` overlay, no `Semantics(liveRegion: true)` and no `SemanticsService.announce`), :55-63 (Sign In button inside the toast), :77 (3 s / 5 s auto-dismiss), :88 and :94 (colours)
- Evidence: `ToastManager.show` is the only error channel for login, OTP, payment, cart and address failures (for example otp_verification_page.dart:148-229, cart_page.dart:445-450). The overlay toast is a plain `Material/Container/Text` with no live-region semantics. Success `#28A745` with white text ≈ 3.1:1 and info `#17A2B8` with white text ≈ 3.0:1, against the 4.5:1 required for 16sp text.
- Scenario: A TalkBack or VoiceOver user enters a wrong OTP or the payment fails. Nothing is spoken, so they don't know what happened. A logged-out user taps "Add to cart" and the auth-guard toast offers a "Sign In" button that disappears after 3 s, before a screen-reader user can reach it.
- Fix: In `ToastManager.show`, wrap the toast content in `Semantics(liveRegion: true, container: true, …)` and also call `SemanticsService.announce(message, Directionality.of(context))`. When `fromAuthGuard` is true, use a longer duration or no auto-dismiss while `MediaQuery.accessibleNavigation` is true. Darken the success and info colours (for example `#15803D` and `#0369A1`, already in theme.dart:46-49).
- Design/functionality risk of the fix: Low. There is no visual change apart from slightly darker green and teal.
- Confidence: High

### customer-app-06  Quantity +/- steppers have no accessible name, no button role and tiny hit areas
- Severity: High (blocks the core add-to-cart and change-quantity task for screen-reader users)
- Standard: WCAG 4.1.2 Name, Role, Value (A), 2.5.8 Target Size Minimum (AA, WCAG 2.2), 1.1.1 Non-text Content (A)
- Where: lib/utils/widgets/quantity_stepper_inner.dart:40-78; lib/utils/widgets/custom_product_card.dart:1600-1625
- Evidence:
  ```dart
  GestureDetector(onTap: onDecrement, child: Icon(TablerIcons.minus, size: 16.r, color: Colors.white)),
  Text(quantity.toString(), ...),
  GestureDetector(onTap: () {...onIncrement();}, child: Icon(TablerIcons.plus, size: 16.r, ...)),
  ```
  In quantity_stepper_inner the tap area is the 16dp icon only, below the 24dp minimum. In the product card the area is 26.h high. Neither control has a label, tooltip or `Semantics(button: true)`.
- Scenario: TalkBack focuses two unlabeled "double-tap to activate" nodes either side of a bare number. A blind user cannot tell decrease from increase and may remove an item while trying to add one. Users with tremor miss the 16dp targets.
- Fix: Replace each `GestureDetector` with `IconButton(tooltip: l10n.decreaseQuantity / l10n.increaseQuantity, constraints: BoxConstraints(minWidth: 48, minHeight: 48), padding: EdgeInsets.zero, …)`, or wrap it in `Semantics(button: true, label: …)` plus a `SizedBox(48×48)` hit area with `HitTestBehavior.opaque`. Wrap the quantity `Text` in `Semantics(liveRegion: true, label: l10n.quantityN(q))`.
- Design/functionality risk of the fix: Low. A larger invisible hit area with the same icon size and layout. Check for overlap with neighbouring card elements.
- Confidence: High

### customer-app-07  Icon-only buttons and the password-visibility toggle have no accessible name
- Severity: Medium
- Standard: WCAG 4.1.2 Name, Role, Value (A), 1.1.1 Non-text Content (A), 2.5.8 Target Size Minimum (AA, 2.2)
- Where: 32 `IconButton(` uses in lib/screens, of which only 8 set `tooltip:`. Examples: lib/screens/payment_options/view/payment_options_page.dart:38-44 (back); lib/screens/auth/view/otp_verification_page.dart:265-268 (back); lib/screens/search_page/view/search_page.dart:424-438 (voice search, 30.h container, `padding: EdgeInsets.zero`) and :488-497 (clear recently viewed, `constraints: const BoxConstraints()`, about 18dp); lib/screens/my_orders/widgets/delivery_partner_section.dart:74-78 (call rider); lib/screens/home_page/view/home_page.dart:581-595 (notifications bell with unread badge); lib/screens/near_by_stores/widgets/store_reviews_sheet.dart:108 (close); lib/utils/widgets/custom_textfield.dart:134-138 (suffix icon `GestureDetector`, used as the show/hide password toggle at register_page.dart:549-553 and :571-575)
- Evidence: `IconButton(icon: Icon(Icons.phone_in_talk, ...), onPressed: ...)` has no `tooltip`. `suffixIcon: GestureDetector(onTap: onSuffixIconTap, child: Icon(suffixIcon, ...))` has no semantics and is not keyboard/switch focusable.
- Scenario: A screen-reader user hears "button" with no name for back, voice search, call delivery partner, notifications ("9+" unread is not read with context) and clear history. A user who cannot see the screen cannot find or operate "show password". The clear-history target (≈18dp) is easy to hit by mistake and deletes data without confirmation.
- Fix: Add `tooltip:` with existing l10n strings (`back`, `voiceSearch`, `callDeliveryPartner`, `notifications`, `clear`) to each `IconButton`. In `CustomTextFormField`, render the suffix as `IconButton(tooltip: obscureText ? l10n.showPassword : l10n.hidePassword, onPressed: onSuffixIconTap, icon: Icon(...))`. Remove `constraints: BoxConstraints()` / `padding: EdgeInsets.zero` where the target falls below 48dp, or keep the visual size and expand only the hit area.
- Design/functionality risk of the fix: Low. A tooltip appears on long-press. The hit area grows but the visuals stay the same.
- Confidence: High

### customer-app-08  Veg / non-veg marker conveyed by colour only, with no text alternative
- Severity: Medium
- Standard: WCAG 1.4.1 Use of Color (A), 1.1.1 Non-text Content (A)
- Where: lib/utils/widgets/product_indicator.dart:4-23; used at lib/utils/widgets/custom_product_card.dart:282-291 and lib/screens/product_detail_page/widgets/app_bar_widget.dart:448-480
- Evidence: `color: indicator == 'veg' ? Colors.green : Colors.red` on an identical square-with-dot shape, with no `Semantics` label. The product card tests for `'non_veg'` while the detail page tests for `'non-veg'`, so one of the two never shows the marker.
- Scenario: For many Indian customers this is a dietary or religious requirement. Users with red-green colour-vision deficiency (about 8% of men) see the same symbol for veg and non-veg. Screen readers announce nothing. A non-veg product can be bought by mistake.
- Fix: In `productIndicator`, use the FSSAI shapes (green circle for veg, brown/red triangle for non-veg) and wrap it in `Semantics(label: indicator == 'veg' ? l10n.veg : l10n.nonVeg)`. Normalise the value once (`'non_veg'` / `'non-veg'`).
- Design/functionality risk of the fix: Low. The non-veg dot changes from a circle to a triangle, which matches the packaging standard users already know.
- Confidence: High

### customer-app-09  Text-field labels and borders below contrast minimums
- Severity: Medium
- Standard: WCAG 1.4.3 Contrast (Minimum) (AA), 1.4.11 Non-text Contrast (AA)
- Where: lib/utils/widgets/custom_textfield.dart:116-127 (label and hint colour `onSurface.withValues(alpha: 0.5)`), :140-145 (enabled border `colorScheme.outline`), :130 (fill = `surface`); lib/config/theme.dart:30 (`lightOutline = Colors.grey.shade200`), :159-168 (dark input borders `0x1FFFFFFF` 0.5 px)
- Evidence: In light mode the label is 50% black on white ≈ 4.0:1 (needs 4.5:1). The field border `#EEEEEE` on a white page with a white fill ≈ 1.2:1 (needs 3:1). In dark mode the 12%-white border on `#1A1A1A` ≈ 1.4:1.
- Scenario: On login, register, address and add-money forms, low-vision users cannot see where the input boxes are or read the floating labels ("Email", "Password", "Enter amount").
- Fix: Use `onSurface.withValues(alpha: 0.7)` or `colorScheme.onSecondaryContainer` (grey[700], ≈6.2:1) for label and hint. Set the enabled border to `Colors.grey.shade500` (light) and `Color(0x66FFFFFF)` (dark), or give the fill a tint distinct from the page.
- Design/functionality risk of the fix: Low. Borders become slightly more visible.
- Confidence: High

### customer-app-10  Debug builds are signed with the release/upload keystore
- Severity: Low
- Standard: Mobile M7 Insufficient Binary Protections / OWASP A05 Security Misconfiguration
- Where: android/app/build.gradle:77-87
- Evidence: `debug { signingConfig signingConfigs.release }`, with a comment saying this matches the SHA-1 registered in Firebase and Truecaller.
- Scenario: Every developer machine that runs a debug build needs `aasyou-key.jks` and its passwords, which widens exposure of the signing secret. Debuggable APKs (`run-as` / JDWP enabled) carry the production upload-key signature and pass Firebase Phone Auth and Truecaller checks, so a leaked QA APK behaves like a trusted client. AndroidManifest.xml:71-73 indicates Play App Signing is in use, so Play-installed apps cannot be overwritten by these builds.
- Fix: Create a separate debug keystore, register its SHA-1/SHA-256 in Firebase and in a separate Truecaller test app, and remove `signingConfig signingConfigs.release` from the `debug` block.
- Design/functionality risk of the fix: Low. This is a developer-workflow change only, with no production impact.
- Confidence: High

### customer-app-11  Tokens and PII written to the developer log
- Severity: Low
- Standard: OWASP A09 Security Logging & Monitoring Failures / Mobile M6 Inadequate Privacy Controls
- Where: lib/config/api_base_helper.dart:101 and :148 (full response body of every POST/PUT, including the login/OTP responses that carry the API token); lib/screens/auth/bloc/auth/auth_bloc.dart:377 (Firebase ID token and phone number); lib/screens/auth/repo/auth_repo.dart:456-462 (Apple email, identity token, auth code); lib/config/notification_service.dart:125, :360 (FCM token); lib/screens/dashboard/view/dashboard.dart:84-87 (full stored address); lib/screens/mobile_verification/view/mobile_verification_page.dart:113-114 (phone)
- Evidence: `log('response api****$url***...${response.data}')` and `log('Phone Auth Success | Token: $token | Number: ${event.number}')`.
- Scenario: `dart:developer log()` goes to the VM service. It is silent in release builds but visible in debug and profile builds, in DevTools, and in any IDE session. The debug build is signed with the release key (customer-app-10), so QA testers and anyone given a debug/profile APK can read real customers' tokens and addresses against production, the only backend per constant.dart:2-4. main.dart:31-33 silences `debugPrint` in release, but `log()` is not covered.
- Fix: Add a helper `logSafe()` that is a no-op unless `kDebugMode`, and remove token, ID-token, auth-code and response-body interpolation entirely (log status code and URL path only).
- Design/functionality risk of the fix: None
- Confidence: High

### customer-app-12  iOS feeds every `aasyou://` link straight into go_router (Android explicitly disables this)
- Severity: Low
- Standard: Mobile M8 Security Misconfiguration / OWASP A01 (route reachability) / A04
- Where: ios/Runner/Info.plist:25-26 (`FlutterDeepLinkingEnabled` = true) compared with android/app/src/main/AndroidManifest.xml:106-108 (`flutter_deeplinking_enabled` = false); lib/router/app_routes.dart:163-176 (no top-level `redirect`); :502, :515, :774, :791, :805 (`state.extra as Map<…>` force casts)
- Evidence: Android's comment says deep links are handled only by `deep_link.dart`. On iOS the engine also pushes the URL path to go_router, so `aasyou://x/review-rating` or `aasyou://x/rate-your-exp` hits `final extra = state.extra as Map<String, String>;` with `extra == null`.
- Scenario: Any web page or app can open `aasyou://x/<route>` on iPhone. Routes that force-cast `extra` throw (red error screen or crash report). Other routes such as `/add-money`, `/wallet` and `/payment-options` open directly with default arguments, skipping the in-app flow and the `AuthGuard` checks that only run on taps. Server auth still protects the data, so impact is limited to crashes, confusing states and possible UI-redress or phishing.
- Fix: Set `FlutterDeepLinkingEnabled` to `false` in Info.plist to match Android, because `AppLinksDeepLink` already handles links. Optionally, replace the force casts with `as Map<String, dynamic>? ?? {}` and pop back home when required keys are missing.
- Design/functionality risk of the fix: Low. Check that the Firebase phone-auth reCAPTCHA return still works. AppDelegate.swift:33-35 handles it before Flutter, so it should.
- Confidence: Medium. The exact ordering between the engine route push and the `app_links` handler's `router.go(home)` was not run.

### customer-app-13  iOS associated domain points at a third-party template domain
- Severity: Low
- Standard: Mobile M8 Security Misconfiguration / OWASP A05
- Where: ios/Runner/Runner.entitlements:8-10
- Evidence: `<string>applinks:hypermart.eshopweb.store</string>`. No `applinks:aasyou.com`, even though Android verifies against `aasyou.com` (AndroidManifest.xml:76-86).
- Scenario: Shared `https://aasyou.com/products/…`, `/bill/…`, `/parcel/…` links never open the iOS app, which is a functional gap. The app also declares trust in a domain AasYou does not control. Whoever runs that domain can publish an AASA file for this app ID and send their own links into the app's deep-link parser.
- Fix: Replace the entry with `applinks:aasyou.com` and publish `/.well-known/apple-app-site-association` on aasyou.com with the same path prefixes as Android.
- Design/functionality risk of the fix: Low. iOS gains the link behaviour Android already has.
- Confidence: High

### customer-app-14  Stripe Google Pay configured for the test environment and US merchant country in production
- Severity: Low
- Standard: OWASP A05 Security Misconfiguration
- Where: lib/screens/payment_options/repo/payment_repository.dart:272-277
- Evidence: `googlePay: stripe.PaymentSheetGooglePay(merchantCountryCode: 'US', testEnv: true, currencyCode: currency)`
- Scenario: When Stripe is enabled, the Google Pay button in the payment sheet runs against Google's TEST environment with a US merchant country. Real customers either cannot pay with Google Pay or see test-card behaviour, and charges fail or get disputed.
- Fix: Set `testEnv: kDebugMode` (or a value from settings) and take the merchant country from `SettingsData` (`'IN'`).
- Design/functionality risk of the fix: Low. This only affects the Google Pay path inside the Stripe sheet.
- Confidence: High

### customer-app-15  Dark-mode bottom navigation unselected labels below 4.5:1
- Severity: Low
- Standard: WCAG 1.4.3 Contrast (Minimum) (AA)
- Where: lib/screens/dashboard/view/dashboard.dart:222-227; lib/config/theme.dart:136-142
- Evidence: Unselected item colour `#6B6B6B` on the nav background `#111111` ≈ 3.5:1, with 12px w600 labels ("Markets", "Stores", "Account").
- Scenario: In dark mode, low-vision users cannot read the inactive tab names.
- Fix: Use `#9E9E9E` (already used as `onSecondaryContainer` in dark mode, theme.dart:153, ≈6.9:1 on #111111) for `unselectedItemColor`.
- Design/functionality risk of the fix: Low. Inactive tabs become slightly brighter.
- Confidence: High

### customer-app-16  Orientation locked to portrait
- Severity: Low
- Standard: WCAG 1.3.4 Orientation (AA)
- Where: lib/app/app_bootstrap.dart:29-31
- Evidence: `SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])`, while ios/Runner/Info.plist:79-91 declares landscape support.
- Scenario: Users with a phone or tablet mounted in landscape (wheelchair mounts, for example) cannot use the app in that orientation. Shopping does not need a fixed orientation.
- Fix: Allow landscape at least on tablets (`isTablet(context)`), or remove the lock once the main screens have been checked in landscape.
- Design/functionality risk of the fix: Medium. Landscape layouts need QA before removing the lock. Keeping the lock on phones and removing it on tablets is the low-risk first step.
- Confidence: High

### customer-app-17  OTP input has no accessible label, and errors are shown only in the toast
- Severity: Low
- Standard: WCAG 1.3.1 Info and Relationships (A), 3.3.1 Error Identification (A), 4.1.2 (A)
- Where: lib/screens/auth/view/otp_verification_page.dart:474-505 (`PinCodeTextField` with no label or semantics), :148-229 (errors only through `ToastManager.show`)
- Evidence: Six boxes render with no `Semantics(label: l10n.enterOtp)` and no `errorTextSpace` or error text. Invalid-code feedback is only the toast described in customer-app-05.
- Scenario: A screen-reader user lands on an unnamed "edit box" and, after a wrong code, gets no spoken or persistent error. They cannot complete login.
- Fix: Wrap `_OtpField` in `Semantics(label: l10n.enterOtpSentTo(phone), textField: true)`. Show the verification error as text below the field (`errorAnimationController` / a `Text` in a live region) in addition to the toast.
- Design/functionality risk of the fix: Low. An inline error line appears only on failure.
- Confidence: High

### customer-app-18  Public client identifiers committed in config
- Severity: Info
- Standard: Mobile M1 Improper Credential Usage
- Where: lib/config/constant.dart:9 (Google OAuth web client ID); ios/Runner/Info.plist:39-52 (reversed iOS client ID and Firebase app URL scheme), :55-56 (`GIDClientID`); android/app/src/main/AndroidManifest.xml:146-148 (Truecaller SDK ClientId); android/app/google-services.json and ios/Runner/GoogleService-Info.plist (Firebase config)
- Evidence: Values are `<redacted>`. These are public client identifiers, not secrets, and must ship in the app.
- Scenario: None by themselves. They are listed so nobody mistakes them for leaked secrets or tries to "rotate" them unnecessarily. Protection depends on Firebase App Check, the SHA-1 registration and server-side token verification.
- Fix: None needed. Optionally enable Firebase App Check for Auth and the backend.
- Design/functionality risk of the fix: None
- Confidence: High

### customer-app-19  Dart code not obfuscated in documented release builds
- Severity: Info
- Standard: Mobile M7 Insufficient Binary Protections
- Where: README.md build commands (`flutter build appbundle --release`, `flutter build ipa --release`); android/app/build.gradle:74-76 (R8 `minifyEnabled` covers Java/Kotlin only)
- Evidence: No `--obfuscate --split-debug-info` in the build commands. `.gitignore` already ignores `app.*.symbols` and `app.*.map.json`, so the team expected to use it.
- Scenario: Class and method names such as `PaymentRepository._checkForRedirection`, API routes and payment logic are easy to read from `libapp.so`, which lowers the cost of reverse engineering and tampering.
- Fix: Build with `--obfuscate --split-debug-info=build/symbols` and upload the symbols to Crashlytics.
- Design/functionality risk of the fix: None at runtime. Crash stack traces need the uploaded symbols.
- Confidence: High

---

## Checked and OK

- **TLS / transport:** No `badCertificateCallback`, `HttpOverrides` or `http://` API URLs. `baseUrl` is `https://seller.aasyou.com/api/`. No `usesCleartextTraffic` in the main manifest, and targetSdk 36 defaults to cleartext off. The only `http://` match is a prefix check in `custom_image_container.dart:42`.
- **AndroidManifest:** No `android:debuggable`. Only `MainActivity` is exported (required for LAUNCHER and VIEW intent filters). No exported services, receivers or providers declared. App Links use `autoVerify` and narrow `pathPrefix` values on the apex host only. Restricted SMS and storage permissions are removed.
- **Deep-link parser (`lib/deep_link.dart`):** Only maps links to fixed routes (product, store, bill UUID regex-validated, wishlist and parcel tokens). It never opens arbitrary URLs or WebViews from a link. Firebase auth callbacks are ignored. Referral code capture only stores a string.
- **POS bill WebView (`bill_page.dart:113-117`):** JavaScript disabled, loads server HTML via `loadHtmlString`, and the auto-print `onload` is stripped. No JavaScript channels anywhere in the app (`addJavaScriptChannel` absent).
- **Product description `flutter_html`:** Renders seller HTML without script execution and without an `onLinkTap` handler, so links are inert.
- **Razorpay flow:** `order_id`, `signature` and `payment_id` from the SDK are forwarded to the server in `CreateOrderRequest` (cart_page.dart:1163-1167) for verification. The client does not mark the order paid itself.
- **Wallet top-up:** After any gateway "success" the client only pops and refetches the wallet (add_money_page.dart:60-76). Crediting is server-side.
- **Stripe:** Uses a server-created PaymentIntent client secret and the payment sheet. The publishable key comes from server settings and is not hard-coded.
- **Payment gateway secrets:** No Razorpay, Stripe or Paystack secret keys in the app. `payment_config.dart` holds only method metadata.
- **Auth:** Google, Apple and phone OTP all send a Firebase ID token to the backend for verification (auth_repo.dart). No client-side "logged in" flag is trusted for data access. A 401 on user GET calls clears local session data (api_base_helper.dart:197-202). Logout and delete clear Hive user, shopping-list and recent-items boxes.
- **Signing secrets:** `key.properties` and `*.jks` are gitignored and not present in the tree.
- **Notification tap navigation:** Payload types map to fixed internal routes only. No URL opening from push data.
- **Banner CTA:** Admin-controlled; external links open in the system browser (`LaunchMode.externalApplication`), not in an in-app WebView.
- **Text scaling:** No global `textScaler` clamp or `MediaQuery` override was found. System font size is respected, and `popular_shop_card.dart` measures with `MediaQuery.textScalerOf`.
- **Theme colours that pass:** `errorColor #B91C1C`, `successColor #15803D`, `warningColor #B45309` and `semanticInfo #0369A1` on white all exceed 4.5:1. Light `onSecondaryContainer grey[700]` ≈ 6.2:1. Dark primary text `#F0F0F0` on `#0D0D0D` is high contrast. Error toast `#DC3545` with white ≈ 4.5:1 (borderline pass).
- **Payment option list:** Each gateway logo is paired with a visible text name inside a `ListTile` with `onTap`, so it has a name and role.
- **Bottom navigation:** Uses `BottomNavigationBarItem.label`, so tabs have names (contrast issue only in dark mode, customer-app-15).
- **Some icon buttons already labelled:** cart (home and store), filters, wishlist create/share, store follow heart, profile change.
