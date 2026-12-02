import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../bloc/user_details_bloc/user_details_bloc.dart';
import '../../../bloc/user_details_bloc/user_details_event.dart';
import '../../../config/api_base_helper.dart';
import '../../../config/global.dart';
import '../../../config/helper.dart';
import '../../../config/notification_service.dart';
import '../../../config/settings_data_instance.dart';
import '../../../config/theme.dart';
import '../../../model/user_data_model/user_data_model.dart';
import '../../../router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/ds/ds.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../../../utils/widgets/shake_widget.dart';
import '../../../utils/widgets/whole_page_progress.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/truecaller_cubit.dart';
import '../bloc/user_verification/user_verification_bloc.dart';
import '../bloc/user_verification/user_verification_event.dart';
import '../bloc/user_verification/user_verification_state.dart';
import '../model/auth_model.dart';
import '../repo/auth_repo.dart';
import '../widgets/auth_widgets.dart';

/// Pair of (ShakeWidget key, FocusNode) used to highlight the first invalid.
typedef _FieldHandle = ({
  GlobalKey<ShakeWidgetState> shakeKey,
  FocusNode focusNode,
});

class MobileOtpLoginPage extends StatefulWidget {
  final bool? isDirectLogin;

  /// When true, this page is being used by an already-logged-in user to.
  final bool isUpdate;

  const MobileOtpLoginPage({
    super.key,
    required this.isDirectLogin,
    this.isUpdate = false,
  });

  @override
  State<MobileOtpLoginPage> createState() => _MobileOtpLoginPageState();
}

class _MobileOtpLoginPageState extends State<MobileOtpLoginPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();
  String? _completePhoneNumber;
  String _phoneNumber = '';
  String? _countryCode;
  String? _countryIso2;

  // Verification feedback (same as login_page.dart)
  bool? isUserVerified;
  bool? _phoneOk;
  String? helperText;
  Widget? statusIcon;

  /// Manually-managed errorText for the phone field.
  String? _phoneErrorText;
  bool _phoneSubmitAttempted = false;
  // Debounce for verification
  Timer? _debounceTimer;
  static const Duration _debounceDuration = Duration(milliseconds: 800);

  // Animation controllers
  late AnimationController _slideController;

  // Shake + focus handles — on invalid submit, the first invalid field is
  final GlobalKey<ShakeWidgetState> _nameShakeKey =
      GlobalKey<ShakeWidgetState>();
  final GlobalKey<ShakeWidgetState> _phoneShakeKey =
      GlobalKey<ShakeWidgetState>();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  /// Stays in scope for the lifetime of this page. Provided to the widget
  /// tree via [BlocProvider.value] so [BlocListener]/[BlocBuilder] children
  /// can observe its state. We construct it ourselves (rather than via
  /// `BlocProvider(create: ...)`) so we can call `initialize()` from
  /// `initState` without needing a separate `Builder` to obtain a context
  /// below the provider.
  late final TruecallerCubit _truecallerCubit;

  /// Re-entrancy guard for the Truecaller CTA. The user can tap the
  /// "Continue with Truecaller" button at any time; this stops a double-
  /// tap (or a rapid retry after a failure) from spawning two overlapping
  /// `cubit.login()` calls + stream subscriptions. Cleared on failure so
  /// the user can retry without a full app restart.
  bool _truecallerAutoTriggered = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this);
    _truecallerCubit = TruecallerCubit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _slideController.forward();
      // Reset verification state when page opens
      context.read<UserVerificationBloc>().add(ResetVerification());
      // Probe Truecaller availability *after* first frame — the platform
      // channel call adds ~1s latency we don't want to block the first
      // paint with. Android-only check lives inside the cubit, so calling
      // unconditionally is safe on iOS.
      _truecallerCubit.initialize();
    });
  }

  void _handlePhoneNumberChange(String value) {
    _debounceTimer?.cancel();

    if (value.isEmpty) {
      context.read<UserVerificationBloc>().add(ResetVerification());
      return;
    }

    _debounceTimer = Timer(_debounceDuration, () {
      if (_phoneNumber == value) {
        // Clean phone: remove all non-digits except +
        String cleanPhone = value.replaceAll(RegExp(r'[^\d+]'), '');
        context
            .read<UserVerificationBloc>()
            .add(VerifyUser(value: cleanPhone, type: 'mobile'));
      }
    });
  }

  // ─── Field-level validators (reused by form + submit) ──────────────────
  String? _validateName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.pleaseEnterYourFullName;
    }
    if (value.trim().length < 2) {
      return l10n.nameMustBeAtLeast2Characters;
    }
    return null;
  }

  String? _validatePhoneString(String? number, AppLocalizations l10n) {
    if (number == null || number.isEmpty) {
      return l10n.pleaseEnterYourPhoneNumber;
    }
    final trimmed = number.trim();
    if (trimmed.length < 5) return l10n.phoneNumberTooShort;
    if (trimmed.length > 16) return l10n.phoneNumberTooLong;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return l10n.onlyNumbersAllowed;
    return null;
  }

  /// Returns the first field (top-to-bottom) that fails its validator, or.
  _FieldHandle? _firstInvalidField(AppLocalizations l10n) {
    if (_isRegisterMode &&
        _validateName(_userNameController.text, l10n) != null) {
      return (shakeKey: _nameShakeKey, focusNode: _nameFocus);
    }
    if (_validatePhoneString(_phoneNumber, l10n) != null) {
      return (shakeKey: _phoneShakeKey, focusNode: _phoneFocus);
    }
    return null;
  }

  /// Shake + haptic + scroll-into-view + focus for an invalid field.
  Future<void> _shakeFocusScroll(_FieldHandle field) async {
    field.shakeKey.currentState?.shake();
    HapticFeedback.heavyImpact();
    final ctx = field.shakeKey.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        alignment: 0.2,
      );
    }
    if (!mounted) return;
    field.focusNode.requestFocus();
  }

  void _sendOtp() {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;

    // Flag that a submit has been attempted — phone errorText will now
    setState(() {
      _phoneSubmitAttempted = true;
      _phoneErrorText = _validatePhoneString(_phoneNumber, l10n);
    });

    // 1. First-invalid → shake + focus + scroll, then render all errors.
    final invalid = _firstInvalidField(l10n);
    if (invalid != null) {
      _formKey.currentState?.validate();
      _shakeFocusScroll(invalid);
      return;
    }

    // 2. Phone-verification gate — only blocks REGISTER mode when phone
    //    is already taken. Login/signup via OTP is allowed for any number;
    //    backend auto-creates the account on /mobile-otp-auth.
    if (_isRegisterMode && _phoneOk == false) {
      ToastManager.show(
        context: context,
        message: l10n.phoneNumberAlreadyRegistered,
        type: ToastType.error,
      );
      return;
    }

    if (_completePhoneNumber == null || _phoneNumber.isEmpty) {
      return;
    }

    // Trigger AuthBloc to send OTP
    context.read<AuthBloc>().add(SendOtpToPhoneEvent(
          number: _phoneNumber,
          countryCode: _countryCode!,
          isoCode: _countryIso2!,
          isLogin: true,
          userName: _userNameController.text,
          referralCode: _referralCodeController.text,
          isUpdate: widget.isUpdate,
        ));
  }

  bool userIsRegistered() {
    final user = Global.userData;
    if (user == null) return false;

    // `user.mobile` holds the phone-number string; `user.mobileVerified` holds
    final mobile = user.mobile.trim();
    final mobileVerified = user.mobileVerified?.trim() ?? '';

    return mobile.isNotEmpty && mobileVerified.isNotEmpty;
  }

  /// Register mode means the user is signing up a NEW phone (post-social-auth).
  bool get _isRegisterMode =>
      widget.isDirectLogin == false && !userIsRegistered();

  @override
  Widget build(BuildContext context) {
    // Scope the Truecaller cubit to this page — it's only used here, and
    // tearing it down on pop frees its stream subscription. We use
    // `BlocProvider.value` because the cubit's lifecycle is owned by this
    // State (constructed in initState, closed in dispose).
    return BlocProvider<TruecallerCubit>.value(
      value: _truecallerCubit,
      child: BlocListener<TruecallerCubit, TruecallerState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, tcState) {
          // NOTE: We DELIBERATELY do NOT auto-trigger `cubit.login()` on
          // `TruecallerStatus.available`. The OLD 1.0 app did, and it was
          // the most-complained-about UX bug in the previous release:
          //   * Cold-start opens login screen → consent sheet slams open
          //     on EVERY launch, with no user action.
          //   * If Truecaller is signed in with a DIFFERENT number than
          //     the user wants to log in with, the consent sheet blocks
          //     access to the phone-OTP form (user has to dismiss
          //     repeatedly to reach the typed-OTP fallback).
          //   * The `_truecallerAutoTriggered` guard only stops re-firing
          //     within the SAME page lifetime — every fresh navigation
          //     back to login pops the sheet again.
          // Truecaller is now strictly an opt-in: the user taps the CTA
          // in `_buildTruecallerCta` to trigger the consent sheet.
          if (tcState.status == TruecallerStatus.success &&
              tcState.authorizationCode != null &&
              tcState.codeVerifier != null) {
            _handleTruecallerSuccess(
              authCode: tcState.authorizationCode!,
              codeVerifier: tcState.codeVerifier!,
            );
          } else if (tcState.status == TruecallerStatus.failure) {
            // Friendly fallback message — Truecaller is an opt-in
            // convenience, not a required login path. Raw SDK error
            // strings (network codes, OAuth jargon) just confuse users;
            // the OTP path is always available below.
            //
            // We still suppress on user-cancel (user dismissed the
            // sheet on purpose — no need to nag).
            final msg = (tcState.errorMessage ?? '').trim();
            final lower = msg.toLowerCase();
            final isUserCancel = lower.contains('cancel') ||
                lower.contains('dismiss') ||
                lower.contains('user') && lower.contains('back');
            if (!isUserCancel) {
              ToastManager.show(
                context: context,
                message: AppLocalizations.of(context)?.authTruecallerFailedUseOtp ??
                    'Truecaller login could not complete. Please use OTP instead.',
                type: ToastType.info,
              );
            }
            // Allow retry: clear the one-shot guard and reset the cubit
            // back to `available` so the CTA re-renders.
            _truecallerAutoTriggered = false;
            _truecallerCubit.reset();
          }
        },
        child: _buildScaffold(context),
      ),
    );
  }

  /// Fires when Truecaller hands back an `authorization_code` + PKCE
  /// verifier. Posts to the backend via [AuthRepository.truecallerLogin]
  /// using the user's referral code (if any) for the auto-register path.
  ///
  /// NB: We instantiate [AuthRepository] inline rather than reaching into a
  /// global Repo — the existing screen does the same for `mobileOtpLogin`.
  Future<void> _handleTruecallerSuccess({
    required String authCode,
    required String codeVerifier,
  }) async {
    try {
      final repo = AuthRepository();
      final response = await repo.truecallerLogin(
        authorizationCode: authCode,
        codeVerifier: codeVerifier,
        friendsCode: _referralCodeController.text.isEmpty
            ? null
            : _referralCodeController.text,
      );
      if (!mounted) return;

      // Persist session via the EXACT pattern AuthBloc._onCompleteMobileOtpLogin
      // uses: parse the response into an AuthModel, then dispatch SetUserData
      // to UserDataBloc. Without this, the access_token never lands in
      // persistent storage and the user appears logged-out on next launch
      // (or hits 401 on the very next authenticated request).
      final userData = AuthModel.fromJson(response);
      final user = userData.user;
      if (user == null) {
        throw ApiException('Truecaller login returned no user');
      }
      final fcmToken = await getFCMToken();
      if (!mounted) return;
      context.read<UserDataBloc>().add(SetUserData(UserDataModel(
            token: userData.accessToken ?? '',
            userId: user.id.toString(),
            name: user.name ?? '',
            email: user.email ?? '',
            mobile: user.mobile ?? '',
            country: user.country ?? '',
            iso2: user.iso2 ?? '',
            profileImage: user.profileImage ?? '',
            referralCode: user.referralCode ?? '',
            language: Global.currentLanguage,
            emailVerified: user.emailVerifiedAt ?? '',
            mobileVerified: user.mobileVerifiedAt ?? '',
            fcm: fcmToken ?? '',
          )));
      // Route through splash — SetUserData is processed asynchronously by
      // UserDataBloc (Hive write is awaited inside the handler, not by
      // the dispatcher). Pushing /home directly raced the persistence:
      // the home bootstrap could fire before the token landed and 401-
      // loop. /splash deliberately exists to gate on a hydrated session,
      // which is also why the mobileOtpLogin path (AuthBloc) routes
      // through it (mobile_otp_login.dart:407).
      GoRouter.of(context).pushReplacement(AppRoutes.splashScreen);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Suppress raw error noise (empty strings / literal "null") so
      // users don't see meaningless toasts when the backend returns
      // no detail.
      final msg = e.toString().trim();
      if (msg.isNotEmpty && msg != 'null') {
        ToastManager.show(
          context: context,
          message: msg,
          type: ToastType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().trim();
      if (msg.isNotEmpty && msg != 'null') {
        ToastManager.show(
          context: context,
          message: msg,
          type: ToastType.error,
        );
      }
    }
  }

  Widget _buildScaffold(BuildContext context) {
    final ds = context.ds;
    return Scaffold(
      backgroundColor: ds.surface,
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is LoginPhoneCodeSentState) {
            // Navigate to OTP verification page
            GoRouter.of(context).push(
              AppRoutes.otpVerification,
              extra: {
                'phoneNumber': _completePhoneNumber,
                'registrationData': <String, dynamic>{},
                'verificationId': state.verificationId,
                'userNumber': _phoneNumber,
                'countryCode': _countryCode,
                'isoCode': _countryIso2,
                'isLogin': true,
                'userName': _userNameController.text,
                'referralCode': _referralCodeController.text,
                'isUpdate': widget.isUpdate,
              },
            );
          } else if (state is AuthSuccess) {
            // Firebase Android instant-verification path: verifyPhoneNumber
            // fired verificationCompleted directly (no OTP entry), the
            // bloc auto-completed the backend exchange and emitted
            // AuthSuccess here. Route the user to splash so it can decide
            // home vs profile-completion, matching the OTP entry page.
            context.read<AuthBloc>().add(ClearRegistrationDataEvent());
            ToastManager.show(
                context: context,
                message: state.message,
                type: ToastType.success);
            GoRouter.of(context).pushReplacement(AppRoutes.splashScreen);
          } else if (state is OTPVerified) {
            // Register flow instant-verify (isLogin=false) — proceed to
            // the next step the way OTPVerification page does.
            ToastManager.show(
                context: context,
                message: state.message,
                type: ToastType.success);
          } else if (state is AuthFailed) {
            // Suppress raw error noise: avoid showing empty strings
            // or the literal "null" that bubbles up from upstream
            // exception toString()s with no message attached.
            final msg = state.error.trim();
            if (msg.isNotEmpty && msg != 'null') {
              ToastManager.show(
                  context: context,
                  message: msg,
                  type: ToastType.error);
            }
          }
        },
        builder: (context, authState) {
          return Stack(
            children: [
              _buildScrollableContent(),
              if (authState is AuthLoading ||
                  authState is LoginCodeSentProgress)
                const WholePageProgress(),
            ],
          );
        },
      ),
    );
  }

  void _continueAsGuest() {
    Global.setIsFirstTime(false);
    GoRouter.of(context).go(AppRoutes.home);
  }

  Widget _buildScrollableContent() {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.only(bottom: keyboard),
            child: DsContent(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (box.maxHeight - keyboard).clamp(0.0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Language choice right on the login screen ("select ka option dedo login time hi")
                        // and Skip, which opens the app as a guest.
                        Padding(
                          padding: const EdgeInsets.only(top: DsSpace.sm),
                          child: Row(
                            children: [
                              const AuthLanguageChip(),
                              const Spacer(),
                              TextButton(
                                onPressed: _continueAsGuest,
                                style: TextButton.styleFrom(
                                  foregroundColor: ds.textMuted,
                                  minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
                                ),
                                child: Text(l10n.skip, style: DsText.button),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: DsSpace.sm),
                        AuthHero(tagline: l10n.authTagline),
                        const SizedBox(height: DsSpace.xxl),
                        _buildFormContainer(),
                        const Spacer(),
                        const SizedBox(height: DsSpace.xl),
                        _buildSellerCard(l10n),
                        const SizedBox(height: DsSpace.md),
                        Text(
                          l10n.b6LoginTerms,
                          textAlign: TextAlign.center,
                          style: DsText.caption(ds),
                        ),
                        const SizedBox(height: DsSpace.lg),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// "Become a Seller": opens the seller app on Play Store (parity with old 1.0).
  Widget _buildSellerCard(AppLocalizations l10n) {
    return DsStatusCard(
      icon: Icons.storefront_outlined,
      title: l10n.authBecomeSeller,
      subtitle: l10n.b6LoginSellerHint,
      onTap: () async {
        final uri = Uri.parse(
          'https://play.google.com/store/apps/details?id=com.aasyou.vender',
        );
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }

  Widget _buildFormContainer() {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return BlocBuilder<UserVerificationBloc, UserVerificationState>(
      builder: (context, verificationState) {
        final isVerifying = verificationState is VerifyingUser;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.welcomeBack,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: ds.textStrong,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: DsSpace.xs + 2),
              Text(
                l10n.enterYourPhoneNumberToReceiveOtp,
                style: DsText.body(ds).copyWith(color: ds.textMuted, height: 1.45),
              ),
              const SizedBox(height: DsSpace.xl),
              if (_isRegisterMode) ...[
                ShakeWidget(
                  key: _nameShakeKey,
                  shakeOffset: 8,
                  child: DsTextField(
                    controller: _userNameController,
                    focusNode: _nameFocus,
                    label: l10n.fullName,
                    hint: l10n.enterYourFullName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: (value) => _validateName(value, l10n),
                  ),
                ),
                const SizedBox(height: DsSpace.lg),
              ],
              // ── Truecaller CTA ────────────────────────────────────
              // Sits ABOVE the phone field so users who have Truecaller
              // installed can skip typing entirely. When unavailable
              // (iOS / no app / SDK still probing) we render a
              // zero-height SizedBox so the rest of the form doesn't
              // shift down on cold start.
              _buildTruecallerCta(),
              ShakeWidget(
                key: _phoneShakeKey,
                shakeOffset: 8,
                child: _buildPhoneField(verificationState),
              ),
              const SizedBox(height: DsSpace.lg),
              if (SettingsData.instance.system!.referEarnStatus == true &&
                  _isRegisterMode) ...[
                DsTextField(
                  controller: _referralCodeController,
                  label: l10n.referralCode,
                  hint: l10n.referralCodeHintText,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: DsSpace.xl),
              ],
              DsButton(
                label: isVerifying ? l10n.verifying : l10n.sendOtp,
                // Enable once a valid phone format is entered. Server-side
                // verifyUser result is no longer required — backend will
                // auto-register the number if it's new.
                onPressed: isVerifying ||
                        _phoneNumber.isEmpty ||
                        (_isRegisterMode && _phoneOk == false)
                    ? null
                    : _sendOtp,
              ),
              const SizedBox(height: DsSpace.xs),

              // ── Continue as Guest ──────────────────────────────────
              // Ported from AasYou 1.0 login. Lets users browse without
              // signing in — wires straight to /home like the "Skip" button.
              Center(
                child: InkWell(
                  onTap: _continueAsGuest,
                  borderRadius: DsRadius.tileAll,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                      child: Center(
                        widthFactor: 1,
                        child: RichText(
                          text: TextSpan(
                            children: _guestSpans(
                              l10n,
                              TextStyle(
                                fontSize: 14,
                                color: ds.textMuted,
                                fontFamily: AppTheme.fontFamily,
                              ),
                              TextStyle(
                                fontSize: 14,
                                color: ds.brandText,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Truecaller call-to-action shown above the phone field.
  ///
  /// Three visible states:
  ///   * [TruecallerStatus.available]   → "Continue with Truecaller"
  ///     outlined pill. Tapping fires `cubit.login()` which surfaces the
  ///     consent sheet; success/failure are picked up by the top-level
  ///     BlocListener.
  ///   * [TruecallerStatus.authenticating] → spinner + "Opening Truecaller…".
  ///     Prevents double-taps.
  ///   * Otherwise → zero-height SizedBox so the form layout doesn't shift
  ///     when the SDK probe finally completes ~1s after first paint.
  ///
  /// IMPORTANT: This widget intentionally does NOT auto-fire `login()` on
  /// build. The OLD 1.0 app did, which caused the Truecaller consent sheet
  /// to slam open on every cold start — easily the most-complained-about
  /// UX bug in the previous release.
  Widget _buildTruecallerCta() {
    const truecallerBlue = Color(0xFF1B65F8);
    final ds = context.ds;
    return BlocBuilder<TruecallerCubit, TruecallerState>(
      buildWhen: (prev, curr) => prev.status != curr.status,
      builder: (context, tcState) {
        if (tcState.status == TruecallerStatus.authenticating) {
          return Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.lg),
            child: SizedBox(
              height: DsSize.tapTarget,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(truecallerBlue),
                    ),
                  ),
                  const SizedBox(width: DsSpace.sm),
                  Text(
                    AppLocalizations.of(context)?.authOpeningTruecaller ??
                        'Opening Truecaller…',
                    style: DsText.subtitle(ds),
                  ),
                ],
              ),
            ),
          );
        }
        // Opt-in CTA: only render when the SDK has confirmed Truecaller is
        // usable on this device. On non-Android / no Truecaller installed
        // we collapse to zero-height so the form layout doesn't shift
        // when the SDK probe completes ~1s after first paint.
        if (tcState.status == TruecallerStatus.available) {
          final l10n = AppLocalizations.of(context);
          return Padding(
            padding: const EdgeInsets.only(bottom: DsSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsButton(
                  variant: DsButtonVariant.outline,
                  icon: Icons.phone_android_rounded,
                  label: l10n?.authContinueWithTruecaller ??
                      'Continue with Truecaller',
                  onPressed: _truecallerAutoTriggered
                      ? null
                      : () {
                          _truecallerAutoTriggered = true;
                          _truecallerCubit.login();
                        },
                ),
                const SizedBox(height: DsSpace.md),
                Row(
                  children: [
                    Expanded(child: Divider(color: ds.divider, height: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
                      child: Text(l10n?.or ?? 'or', style: DsText.caption(ds)),
                    ),
                    Expanded(child: Divider(color: ds.divider, height: 1)),
                  ],
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }


  /// "Continue as Guest" with the word Guest highlighted. The sentence comes
  /// from one ARB key so Hindi can put "गेस्ट" first ("गेस्ट बनकर आगे बढ़ें").
  List<TextSpan> _guestSpans(
      AppLocalizations l10n, TextStyle plain, TextStyle highlight) {
    const marker = '\u0000';
    final parts = l10n.authContinueAsGuest(marker).split(marker);
    final spans = <TextSpan>[];
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) spans.add(TextSpan(text: parts[i], style: plain));
      if (i < parts.length - 1) {
        spans.add(TextSpan(text: l10n.authGuest, style: highlight));
      }
    }
    return spans;
  }

  Widget _buildPhoneField(UserVerificationState state) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final registerMode = _isRegisterMode;

    // Logic for verification feedback (matched from login_page.dart,
    if (_phoneNumber.isEmpty) {
      isUserVerified = null;
      _phoneOk = null;
      helperText = null;
      statusIcon = null;
    } else if (state is VerifyingUser) {
      isUserVerified = null;
      _phoneOk = null;
      helperText = l10n.verifying;
      statusIcon = SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: ds.warning),
      );
    } else if (state is UserVerified) {
      isUserVerified = state.isUserVerified;
      // OTP login allows BOTH existing + new users — backend auto-creates
      // the account on /mobile-otp-auth when the phone isn't registered yet.
      // We only block in register-mode if the phone is ALREADY taken (clash).
      _phoneOk = registerMode ? isUserVerified == false : true;
      if (registerMode && _phoneOk == false) {
        helperText = l10n.phoneNumberAlreadyRegistered;
        statusIcon = Icon(Icons.cancel, color: ds.error, size: 16);
      } else {
        helperText = isUserVerified == true
            ? l10n.phoneNumberVerifiedSuccessfully
            : null; // Neutral for new users — no scary "not registered" red text
        statusIcon = isUserVerified == true
            ? Icon(Icons.check_circle, color: ds.success, size: 16)
            : null;
      }
    } else if (state is UserVerificationFailed) {
      // Verification *failing* is not the same as "phone unregistered" —
      isUserVerified = null;
      _phoneOk = null;
      helperText = l10n.unableToVerifyUser;
      statusIcon = Icon(Icons.error, color: ds.error, size: 16);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsFieldLabel(l10n.phoneNumber),
        const SizedBox(height: DsSpace.sm - 2),
        IntlPhoneField(
          showDropdownIcon: false,
          showCountryFlag: false,
          disableLengthCheck: true,
          cursorColor: ds.brandText,
          style: DsText.input(ds),
          dropdownTextStyle: DsText.input(ds),
          decoration: authPhoneDecoration(
            context,
            hint: l10n.enterYourPhoneNumber,
            hasError: _phoneErrorText != null,
          ),
          initialCountryCode: phoneInputInitialIso2,
          countries: phoneInputAllowedCountries,
          textInputAction: TextInputAction.done,
          focusNode: _phoneFocus,
          onChanged: (phone) {
            setState(() {
              _completePhoneNumber = phone.completeNumber;
              _countryCode = phone.countryCode;
              _phoneNumber = phone.number;
              _countryIso2 = phone.countryISOCode;
              // Keep the manual errorText in sync once the user has tried
              if (_phoneSubmitAttempted) {
                _phoneErrorText = _validatePhoneString(phone.number, l10n);
              }
            });
            _handlePhoneNumberChange(phone.number);
          },
          validator: (phone) => _validatePhoneString(phone?.number, l10n),
        ),
        // Manual errorText row — IntlPhoneField doesn't render it itself.
        if (_phoneErrorText != null)
          AuthStatusLine(text: _phoneErrorText!, color: ds.error),
        if (helperText != null)
          AuthStatusLine(
            text: helperText!,
            icon: statusIcon,
            color: _phoneOk == true
                ? ds.success
                : _phoneOk == false
                    ? ds.error
                    : ds.warning,
          ),
      ],
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _slideController.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    // Cubit owns a StreamSubscription to TcSdk.streamCallbackData — closing
    // it cancels that sub so the Android side can't fire into a disposed
    // widget tree.
    _truecallerCubit.close();
    super.dispose();
  }
}
