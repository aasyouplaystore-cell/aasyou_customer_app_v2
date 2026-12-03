import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/screens/auth/bloc/auth/auth_state.dart';
import 'package:aasyou/screens/auth/bloc/user_verification/user_verification_state.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/shake_widget.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../../config/helper.dart';
import '../../../router/app_routes.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/user_verification/user_verification_bloc.dart';
import '../bloc/user_verification/user_verification_event.dart';
import '../widgets/auth_widgets.dart';

/// Pair of (ShakeWidget key, FocusNode) used to highlight the first invalid.
typedef _FieldHandle = ({
  GlobalKey<ShakeWidgetState> shakeKey,
  FocusNode focusNode,
});

/// Tracks which field is currently being verified so the single.
enum _VerifyingField { none, email, phone }

class RegisterPage extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  const RegisterPage({super.key, this.userName, this.userEmail});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ─── Form ────────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _referralCodeController = TextEditingController();

  // ─── Password visibility ─────────────────────────────────────────────────
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // ─── Phone field data ────────────────────────────────────────────────────
  String _completePhoneNumber = '';
  String _countryCode = '';
  String _phoneNumber = '';
  String _countryIso2 = '';
  String _countryName = '';

  // ─── Verification tracking ───────────────────────────────────────────────
  /// Which field fired the last verification request.
  _VerifyingField _activeVerifyField = _VerifyingField.none;

  /// Snapshot of the last phone-specific verification result so the phone.
  bool? _phoneVerified; // null = unknown, true = available, false = taken
  String? _phoneHelperText;
  Widget? _phoneStatusIcon;

  /// Manually-managed errorText for the phone field.
  String? _phoneErrorText;
  bool _phoneSubmitAttempted = false;

  // ─── Debounce timers ─────────────────────────────────────────────────────
  DateTime? _lastEmailChange;
  DateTime? _lastPhoneChange;

  // ─── Shake + focus handles ───────────────────────────────────────────────
  final GlobalKey<ShakeWidgetState> _nameShakeKey = GlobalKey<ShakeWidgetState>();
  final GlobalKey<ShakeWidgetState> _emailShakeKey = GlobalKey<ShakeWidgetState>();
  final GlobalKey<ShakeWidgetState> _phoneShakeKey = GlobalKey<ShakeWidgetState>();
  final GlobalKey<ShakeWidgetState> _passwordShakeKey = GlobalKey<ShakeWidgetState>();
  final GlobalKey<ShakeWidgetState> _confirmPasswordShakeKey = GlobalKey<ShakeWidgetState>();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  // ─────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _nameController.text = widget.userName ?? '';
    _emailController.text = widget.userEmail ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserVerificationBloc>().add(ResetVerification());
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _referralCodeController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  // ─── Email change handler ─────────────────────────────────────────────────
  void _onEmailChanged(String value) {
    if (value.isEmpty) {
      setState(() => _activeVerifyField = _VerifyingField.none);
      context.read<UserVerificationBloc>().add(ResetVerification());
      return;
    }

    final now = DateTime.now();
    _lastEmailChange = now;

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      if (_lastEmailChange != now) return; // superseded by newer keystroke
      if (_emailController.text != value) return;

      final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value)) return; // don't verify malformed emails

      setState(() => _activeVerifyField = _VerifyingField.email);
      context
          .read<UserVerificationBloc>()
          .add(VerifyUser(value: value, type: 'email'));
    });
  }

  // ─── Phone change handler ─────────────────────────────────────────────────
  void _onPhoneChanged(String number) {
    if (number.isEmpty) {
      setState(() {
        _activeVerifyField = _VerifyingField.none;
        _phoneVerified = null;
        _phoneHelperText = null;
        _phoneStatusIcon = null;
      });
      context.read<UserVerificationBloc>().add(ResetVerification());
      return;
    }

    final now = DateTime.now();
    _lastPhoneChange = now;

    // Reset phone helper while the user is still typing
    setState(() {
      _phoneVerified = null;
      _phoneHelperText = null;
      _phoneStatusIcon = null;
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      if (_lastPhoneChange != now) return;
      if (_phoneNumber != number) return;

      setState(() => _activeVerifyField = _VerifyingField.phone);
      String cleanPhone = _phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      context
          .read<UserVerificationBloc>()
          .add(VerifyUser(value: cleanPhone, type: 'mobile'));
    });
  }

  // ─── Consume verification bloc state for phone ───────────────────────────
  /// Called inside the BlocListener so phone helper state is snapshotted.
  void _applyPhoneVerificationState(
      UserVerificationState state, AppLocalizations l10n) {
    if (_activeVerifyField != _VerifyingField.phone) return;

    if (state is VerifyingUser) {
      final ds = context.ds;
      setState(() {
        _phoneVerified = null;
        _phoneHelperText = l10n.verifying;
        _phoneStatusIcon = SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: ds.warning),
        );
      });
    } else if (state is UserVerified) {
      // On REGISTER the phone must be NEW (not already registered)
      final alreadyTaken = state.isUserVerified == true;
      final ds = context.ds;
      setState(() {
        _phoneVerified = alreadyTaken ? false : true;
        _phoneHelperText = alreadyTaken
            ? l10n.phoneNumberAlreadyRegistered
            : l10n.phoneNumberAvailable;
        _phoneStatusIcon = Icon(
          alreadyTaken ? Icons.cancel : Icons.check_circle,
          color: alreadyTaken ? ds.error : ds.success,
          size: 16,
        );
      });
    } else if (state is UserVerificationFailed) {
      final ds = context.ds;
      setState(() {
        _phoneVerified = null;
        _phoneHelperText = l10n.unableToVerifyUser;
        _phoneStatusIcon = Icon(Icons.error, color: ds.error, size: 16);
      });
    }
  }

  // ─── Field-level validators (reused by form + submit) ────────────────────
  String? _validateName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.pleaseEnterYourFullName;
    }
    if (value.trim().length < 2) {
      return l10n.nameMustBeAtLeast2Characters;
    }
    return null;
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterYourEmail;
    }
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return l10n.pleaseEnterAValidEmail;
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

  String? _validatePassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterYourPassword;
    }
    if (value.length < 8) {
      return l10n.passwordMustBeAtLeast8Characters;
    }
    return null;
  }

  String? _validateConfirmPassword(String? value, AppLocalizations l10n) {
    if (value == null || value.isEmpty) {
      return l10n.pleaseConfirmYourPassword;
    }
    if (value != _passwordController.text) {
      return l10n.passwordsDoNotMatch;
    }
    return null;
  }

  /// Returns the first field (top-to-bottom) that fails its validator, or.
  _FieldHandle? _firstInvalidField(AppLocalizations l10n) {
    if (_validateName(_nameController.text, l10n) != null) {
      return (shakeKey: _nameShakeKey, focusNode: _nameFocus);
    }
    if (_validateEmail(_emailController.text, l10n) != null) {
      return (shakeKey: _emailShakeKey, focusNode: _emailFocus);
    }
    if (_validatePhoneString(_phoneNumber, l10n) != null) {
      return (shakeKey: _phoneShakeKey, focusNode: _phoneFocus);
    }
    if (_validatePassword(_passwordController.text, l10n) != null) {
      return (shakeKey: _passwordShakeKey, focusNode: _passwordFocus);
    }
    if (_validateConfirmPassword(_confirmPasswordController.text, l10n) !=
        null) {
      return (
        shakeKey: _confirmPasswordShakeKey,
        focusNode: _confirmPasswordFocus,
      );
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

  // ─── Submit ───────────────────────────────────────────────────────────────
  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;

    // Flag that a submit has been attempted — phone errorText will now track
    setState(() {
      _phoneSubmitAttempted = true;
      _phoneErrorText = _validatePhoneString(_phoneNumber, l10n);
    });

    // 1.
    final invalid = _firstInvalidField(l10n);
    if (invalid != null) {
      _formKey.currentState?.validate();
      _shakeFocusScroll(invalid);
      return;
    }

    // 2.
    if (_completePhoneNumber.isEmpty || _phoneNumber.isEmpty) {
      ToastManager.show(
          context: context,
          message: l10n.pleaseEnterValidPhoneNumber,
          type: ToastType.error);
      return;
    }

    // 3. Email verification gate
    final verState = context.read<UserVerificationBloc>().state;
    if (_activeVerifyField == _VerifyingField.email && verState is VerifyingUser) {
      // Still checking – the button should already be disabled, but guard anyway
      return;
    }
    if (verState is UserVerified && verState.isUserVerified == true &&
        _activeVerifyField == _VerifyingField.email) {
      ToastManager.show(
          context: context,
          message: l10n.emailAlreadyRegisteredUseDifferent,
          type: ToastType.error);
      return;
    }
    if (verState is UserVerificationFailed &&
        _activeVerifyField == _VerifyingField.email) {
      ToastManager.show(
          context: context,
          message: l10n.errorVerifyingEmail,
          type: ToastType.error);
      return;
    }

    // 4. Phone verification gate (phone must be available / not taken)
    if (_phoneVerified == false) {
      ToastManager.show(
          context: context,
          message: l10n.phoneNumberAlreadyRegistered,
          type: ToastType.error);
      return;
    }

    // 5. Country metadata
    if (_countryCode.isEmpty || _countryIso2.isEmpty || _countryName.isEmpty) {
      ToastManager.show(
          context: context,
          message: l10n.pleaseSelectAValidCountryCode,   // add to ARB
          type: ToastType.error);
      return;
    }

    // 6. All good – dispatch events
    final registrationData = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'mobile': _phoneNumber,
      'password': _passwordController.text,
      'country': _countryName,
      'iso2': _countryIso2,
      'countryCode': _countryCode,
      'completePhoneNumber': _completePhoneNumber,
      'confirmPassword': _confirmPasswordController.text,
      'referralCode': _referralCodeController.text
    };

    context.read<AuthBloc>().add(StoreRegistrationDataEvent(
      registrationData: registrationData,
      phoneNumber: _phoneNumber,
      countryCode: _countryCode,
      isoCode: _countryIso2,
    ));

    context.read<AuthBloc>().add(SendOtpToPhoneEvent(
      number: _phoneNumber,
      countryCode: _countryCode,
      isoCode: _countryIso2,
    ));
  }

  // ─── OTP navigation ───────────────────────────────────────────────────────
  void _handleRegister(String verificationId) {
    final l10n = AppLocalizations.of(context)!;
    final authBloc = context.read<AuthBloc>();
    final registrationData = authBloc.getPendingRegistrationData();

    if (registrationData == null) {
      ToastManager.show(
          context: context,
          message: l10n.registrationDataNotFound,
          type: ToastType.error);
      return;
    }
    if (!mounted) return;

    GoRouter.of(context).push(
      AppRoutes.otpVerification,
      extra: {
        'phoneNumber': registrationData['completePhoneNumber'],
        'registrationData': registrationData,
        'verificationId': verificationId,
        'userNumber': authBloc.getPendingPhoneNumber(),
        'countryCode': authBloc.getPendingCountryCode(),
        'isoCode': authBloc.getPendingIsoCode(),
        'isUpdate': false,
      },
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return CustomScaffold(
      title: l10n.register,
      showAppBar: true,
      showViewCart: false,
      backgroundColor: ds.bg,
      bottomNavigationBar: DsBottomBar(
        child: DsContent(
        maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Submit button ─────────────────────────────────────────
              _SubmitButton(onPressed: _submit),
              // ── Login link ────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.alreadyHaveAnAccount,
                    style: DsText.body(ds).copyWith(color: ds.textMuted),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: ds.brandText,
                      padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
                      minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
                    ),
                    child: Text(l10n.login, style: DsText.link(ds)),
                  ),
                ],
              ),
            ],
          ),
      ),
      ),
      body: MultiBlocListener(
        listeners: [
          // Auth events
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is LoginPhoneCodeSentState) {
                _handleRegister(state.verificationId ?? '');
              }
              if (state is AuthFailed) {
                ToastManager.show(
                    context: context,
                    message: state.error,
                    type: ToastType.error);
              }
            },
          ),
          // Verification events – snapshot phone results before they're lost
          BlocListener<UserVerificationBloc, UserVerificationState>(
            listener: (context, state) {
              _applyPhoneVerificationState(state, l10n);
            },
          ),
        ],
        child: SingleChildScrollView(
          padding: DsLayout.pageInsets(context, top: DsSpace.lg, bottom: DsSpace.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DsSpace.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.createAccount,
                          style: DsText.stat(ds).copyWith(fontSize: 24),
                        ),
                      ),
                      const SizedBox(height: DsSpace.xs + 2),
                      Text(
                        l10n.pleaseFillDetailsCreateYourAccount,
                        style: DsText.body(ds).copyWith(color: ds.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DsSpace.lg),

                DsFormCard(
                  children: [
                    // ── Full Name ────────────────────────────────────────
                    ShakeWidget(
                      key: _nameShakeKey,
                      shakeOffset: 8,
                      child: DsTextField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        label: l10n.fullName,
                        hint: l10n.enterYourFullName,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _validateName(value, l10n),
                      ),
                    ),

                    // ── Email ────────────────────────────────────────────
                    ShakeWidget(
                      key: _emailShakeKey,
                      shakeOffset: 8,
                      child: _EmailField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        onChanged: _onEmailChanged,
                        validator: (value) => _validateEmail(value, l10n),
                        // Only show email verification state when email is the active field
                        showVerificationState:
                            _activeVerifyField == _VerifyingField.email,
                      ),
                    ),

                    // ── Phone ────────────────────────────────────────────
                    ShakeWidget(
                      key: _phoneShakeKey,
                      shakeOffset: 8,
                      child: _buildPhoneField(l10n),
                    ),

                    // ── Password ─────────────────────────────────────────
                    ShakeWidget(
                      key: _passwordShakeKey,
                      shakeOffset: 8,
                      child: DsTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        label: l10n.password,
                        hint: l10n.enterYourPassword,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: _VisibilityToggle(
                          visible: _isPasswordVisible,
                          onTap: () => setState(
                              () => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        obscureText: !_isPasswordVisible,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _validatePassword(value, l10n),
                      ),
                    ),

                    // ── Confirm Password ─────────────────────────────────
                    ShakeWidget(
                      key: _confirmPasswordShakeKey,
                      shakeOffset: 8,
                      child: DsTextField(
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        label: l10n.confirmPassword,
                        hint: l10n.confirmYourPassword,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: _VisibilityToggle(
                          visible: _isConfirmPasswordVisible,
                          onTap: () => setState(() =>
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible),
                        ),
                        obscureText: !_isConfirmPasswordVisible,
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            _validateConfirmPassword(value, l10n),
                      ),
                    ),
                  ],
                ),

                if (SettingsData.instance.system!.referEarnStatus == true) ...[
                  const SizedBox(height: DsSpace.md),
                  DsFormCard(
                    children: [
                      DsTextField(
                        controller: _referralCodeController,
                        label: l10n.referralCode,
                        hint: l10n.referralCodeHintText,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Phone field widget ───────────────────────────────────────────────────
  Widget _buildPhoneField(AppLocalizations l10n) {
    final ds = context.ds;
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
              _countryName = phone.countryISOCode.toUpperCase();
              // Keep the manual errorText in sync once the user has tried
              if (_phoneSubmitAttempted) {
                _phoneErrorText = _validatePhoneString(phone.number, l10n);
              }
            });
            _onPhoneChanged(phone.number);
          },
          validator: (phone) => _validatePhoneString(phone?.number, l10n),
        ),

        // Manual errorText row — IntlPhoneField doesn't render it itself.
        if (_phoneErrorText != null)
          AuthStatusLine(text: _phoneErrorText!, color: ds.error),

        // Helper row – driven by snapshotted phone state
        if (_phoneHelperText != null)
          AuthStatusLine(
            text: _phoneHelperText!,
            icon: _phoneStatusIcon,
            color: _phoneVerified == true
                ? ds.success
                : _phoneVerified == false
                    ? ds.error
                    : ds.warning,
          ),
      ],
    );
  }
}

/// Eye button at the end of a password field (48dp, announces what it does).
class _VisibilityToggle extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;
  const _VisibilityToggle({required this.visible, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: visible ? l10n.a11yHidePassword : l10n.a11yShowPassword,
      onPressed: onTap,
      icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
    );
  }
}

// ─── Email field (extracted widget) ──────────────────────────────────────────
class _EmailField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool showVerificationState;
  final FocusNode? focusNode;
  final FormFieldValidator<String>? validator;

  const _EmailField({
    required this.controller,
    required this.onChanged,
    required this.showVerificationState,
    this.focusNode,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return BlocBuilder<UserVerificationBloc, UserVerificationState>(
      builder: (context, state) {
        // Determine helper content
        bool? isVerified;
        String? helperText;
        Widget? statusIcon;

        if (showVerificationState && controller.text.isNotEmpty) {
          if (state is VerifyingUser) {
            // spinner shown inline in the field
          } else if (state is UserVerified) {
            isVerified = state.isUserVerified; // true = already registered
            // On REGISTER: already registered = BAD (red), not registered = GOOD (green)
            helperText = isVerified == true
                ? l10n.emailAlreadyRegistered
                : l10n.emailAvailable;
            statusIcon = Icon(
              isVerified == true ? Icons.cancel : Icons.check_circle,
              color: isVerified == true ? ds.error : ds.success,
              size: 16,
            );
          } else if (state is UserVerificationFailed) {
            helperText = l10n.errorVerifyingEmail;
            statusIcon = Icon(Icons.error, color: ds.error, size: 16);
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DsTextField(
              controller: controller,
              focusNode: focusNode,
              label: l10n.email,
              hint: l10n.enterYourEmail,
              prefixIcon: const Icon(Icons.email_outlined),
              // Inline spinner while verifying
              suffixIcon: showVerificationState && state is VerifyingUser
                  ? Padding(
                      padding: const EdgeInsets.all(DsSpace.md + 2),
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: ds.brandText,
                        ),
                      ),
                    )
                  : null,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: onChanged,
              validator: validator,
            ),
            if (helperText != null)
              AuthStatusLine(
                text: helperText,
                icon: statusIcon,
                color: isVerified == true ? ds.error : ds.success,
              ),
          ],
        );
      },
    );
  }
}

// ─── Submit button (extracted widget) ────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _SubmitButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final isAuthLoading =
            authState is AuthLoading || authState is LoginCodeSentProgress;

        return BlocBuilder<UserVerificationBloc, UserVerificationState>(
          builder: (context, verState) {
            final isVerifying = verState is VerifyingUser;
            final isDisabled = isAuthLoading || isVerifying;

            return DsButton(
              height: 52,
              label: isVerifying ? l10n.checkingEmail : l10n.createAccount,
              loading: isAuthLoading,
              onPressed: isDisabled ? null : onPressed,
            );
          },
        );
      },
    );
  }
}
