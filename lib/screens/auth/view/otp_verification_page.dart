import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sms_autofill/sms_autofill.dart';
import '../../../l10n/app_localizations.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../widgets/auth_widgets.dart';

class OTPVerificationPage extends StatefulWidget {
  final String phoneNumber;
  final Map<String, dynamic> registrationData;
  final String verificationId;
  final String number;
  final String countryCode;
  final String isoCode;
  final bool isLogin;
  final String userName;
  final String referralCode;
  final bool isUpdate;
  final bool popOnSuccess;

  const OTPVerificationPage({
    super.key,
    required this.phoneNumber,
    required this.registrationData,
    required this.verificationId,
    required this.number,
    required this.countryCode,
    required this.isoCode,
    this.isLogin = false,
    required this.userName,
    required this.referralCode,
    this.isUpdate = false,
    this.popOnSuccess = false,
  });

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage>
    with CodeAutoFill {
  static const int _resendSecondsTotal = 60;

  final _otpController = TextEditingController();
  String? _verificationId;

  // Resend countdown
  int _resendSeconds = _resendSecondsTotal;
  bool _canResend = false;
  Timer? _resendTicker;

  bool _submitted = false;
  bool _isActive = true;

  /// customer-app-17: last OTP error, shown as text under the boxes until the
  /// user edits the code (the toast still appears as before).
  String? _otpError;

  void _setOtpError(String? message) {
    if (!mounted || _otpError == message) return;
    setState(() => _otpError = message);
  }

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isActive || !mounted) return;
      _startResendTimer();
      listenForCode();
    });
  }

  @override
  void dispose() {
    // Order matters: mark inactive and stop the sms_autofill listener BEFORE
    // disposing the controller — `mounted` is still true while dispose() runs,
    // so codeUpdated() must be gated by _isActive, not mounted.
    _isActive = false;
    cancel();
    _resendTicker?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  // ─── SMS autofill callback ────────────────────────────────────────────────
  @override
  void codeUpdated() {
    if (!_isActive || !mounted) return;
    final c = code;
    if (c == null || c.length != 6) return;
    HapticFeedback.lightImpact();
    _otpController.text = c;
    _submitOtp(c);
  }

  // ─── Resend countdown ─────────────────────────────────────────────────────
  void _startResendTimer() {
    _resendTicker?.cancel();
    setState(() {
      _resendSeconds = _resendSecondsTotal;
      _canResend = false;
    });
    _resendTicker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendSeconds > 0) _resendSeconds--;
        if (_resendSeconds == 0) {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  void _onResendPressed() {
    if (!_canResend) return;
    _submitted = false; // allow a fresh submit after resend
    // The old code and its error belong to the previous verification ID.
    _otpController.clear();
    _setOtpError(null);
    _startResendTimer();
    context.read<AuthBloc>().add(SendOtpToPhoneEvent(
          number: widget.number,
          countryCode: widget.countryCode,
          isoCode: widget.isoCode,
          isLogin: widget.isLogin,
          isUpdate: widget.isUpdate,
          userName: widget.userName,
          referralCode: widget.referralCode,
        ));
  }

  // ─── OTP submit (single source of truth) ─────────────────────────────────

  void _submitOtp(String otp) {
    if (_submitted) return;
    if (otp.length != 6) return;

    final l10n = AppLocalizations.of(context)!;
    final vid = _verificationId;
    if (vid == null || vid.isEmpty) {
      _setOtpError(l10n.verificationIdNotFound);
      ToastManager.show(
        context: context,
        message: l10n.verificationIdNotFound,
        type: ToastType.error,
      );
      return;
    }

    _submitted = true;
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<AuthBloc>().add(VerifySentOtp(
          verificationId: vid,
          otpCode: otp,
          isLogin: widget.isLogin,
          phoneNumber: widget.phoneNumber,
          data: widget.registrationData,
          isUpdate: widget.isUpdate,
          name: widget.userName,
          referralCode: widget.referralCode,
        ));
  }

  void _onVerifyPressed() {
    final otp = _otpController.text.trim();
    if (otp.length < 6) {
      _setOtpError(AppLocalizations.of(context)!.pleaseEnterCompleteOTP);
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)!.pleaseEnterCompleteOTP,
        type: ToastType.error,
      );
      return;
    }
    _submitOtp(otp);
  }

  // ─── AuthBloc state listener ──────────────────────────────────────────────
  void _handleAuthState(BuildContext context, AuthState state) {
    if (!_isActive || !mounted) return;
    final l10n = AppLocalizations.of(context)!;

    if (state is LoginPhoneCodeSentState) {
      setState(() {
        _verificationId = state.verificationId;
        _otpError = null;
      });
      ToastManager.show(
        context: context,
        message: l10n.otpSentTo(widget.phoneNumber),
        type: ToastType.success,
      );
    } else if (state is OTPVerified) {
      _completeRegistration();
    } else if (state is AuthSuccess) {
      context.read<AuthBloc>().add(ClearRegistrationDataEvent());
      ToastManager.show(
        context: context,
        message: state.message,
        type: ToastType.success,
      );
      if (widget.popOnSuccess) {
        final router = GoRouter.of(context);
        router.pop();
        router.pop();
      } else {
        GoRouter.of(context).pushReplacement(AppRoutes.splashScreen);
      }
    } else if (state is AuthFailed) {
      _submitted = false; // allow retry
      // If the user already navigated away (handler fires after a state hop),
      // do nothing. _isActive is set false in dispose.
      if (!_isActive || !mounted) return;
      if (state.errorCode == 'session-expired') {
        // Old code can't succeed anymore — clear it and open resend right away
        // instead of making the user wait out the countdown.
        _resendTicker?.cancel();
        setState(() {
          _otpController.clear();
          _canResend = true;
        });
      }
      // Don't show a toast for an empty / generic error — let the previous
      // success state win.
      final msg = state.error.trim();
      if (msg.isEmpty || msg.toLowerCase() == 'null') return;
      _setOtpError(msg);
      ToastManager.show(
        context: context,
        message: msg,
        type: ToastType.error,
      );
    } else if (state is OTPFailed) {
      _submitted = false; // allow retry
      if (!_isActive || !mounted) return;
      final msg = state.error.trim();
      if (msg.isEmpty || msg.toLowerCase() == 'null') return;
      _setOtpError(msg);
      ToastManager.show(
        context: context,
        message: msg,
        type: ToastType.error,
      );
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: _handleAuthState,
      builder: (context, state) {
        final isLoading = state is VerifyingOTP ||
            state is AuthLoading ||
            state is LoginCodeSentProgress;

        return Stack(
          children: [
            CustomScaffold(
              showViewCart: false,
              backgroundColor: ds.surface,
              appBar: AppBar(
                leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => GoRouter.of(context).pop(),
                  icon: const Icon(TablerIcons.chevron_left),
                ),
                title: Text(l10n.verifyOtp),
              ),
              body: SingleChildScrollView(
                padding: DsLayout.pageInsets(
                  context,
                  top: DsSpace.xxl,
                  bottom: DsSpace.xxl + DsSpace.sm,
                ).add(const EdgeInsets.symmetric(horizontal: DsSpace.sm)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AuthHeroIcon(icon: Icons.sms_outlined)),
                    const SizedBox(height: DsSpace.xxl),
                    _Title(text: l10n.verifyYourPhone),
                    const SizedBox(height: DsSpace.sm),
                    _Subtitle(text: l10n.weSentVerificationCodeTo),
                    const SizedBox(height: DsSpace.xs),
                    _PhoneNumberText(phone: widget.phoneNumber),
                    const SizedBox(height: DsSpace.xxl + DsSpace.sm),
                    // customer-app-17: accessible name for the 6-box OTP input.
                    Semantics(
                      container: true,
                      label: l10n.otpSentTo(widget.phoneNumber),
                      child: _OtpField(
                        controller: _otpController,
                        enabled: !isLoading,
                        hasError: _otpError != null,
                        onChanged: (c) {
                          if (_otpError != null) _setOtpError(null);
                          if (c.length == 6) _submitOtp(c);
                        },
                        onCompleted: _submitOtp,
                      ),
                    ),
                    // customer-app-17: persistent error text, only after a failure.
                    if (_otpError != null) ...[
                      const SizedBox(height: DsSpace.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Icon(Icons.error_outline_rounded, size: 16, color: ds.error),
                          ),
                          const SizedBox(width: DsSpace.xs + 2),
                          Flexible(
                            child: Text(
                              _otpError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 13.5,
                                height: 1.3,
                                color: ds.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: DsSpace.xxl + DsSpace.sm),
                    DsButton(
                      label: l10n.verifyOtp,
                      onPressed: isLoading ? null : _onVerifyPressed,
                    ),
                    const SizedBox(height: DsSpace.lg),
                    _ResendRow(
                      canResend: _canResend,
                      secondsLeft: _resendSeconds,
                      onResend: _onResendPressed,
                    ),
                  ],
                ),
              ),
            ),
            if (isLoading) const WholePageProgress(),
          ],
        );
      },
    );
  }

  void _completeRegistration() {
    final bloc = context.read<AuthBloc>();
    final pending = bloc.getPendingRegistrationData();

    if (pending == null) {
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)!.registrationDataNotFound,
        type: ToastType.error,
      );
      return;
    }

    bloc.add(RegisterRequest(
      name: widget.registrationData['name'].toString(),
      email: widget.registrationData['email'].toString(),
      mobile: widget.registrationData['mobile'].toString(),
      password: widget.registrationData['password'].toString(),
      country: widget.registrationData['country'].toString(),
      iso2: widget.registrationData['iso2'].toString(),
      countryCode: widget.registrationData['countryCode'].toString(),
      completePhoneNumber:
          widget.registrationData['completePhoneNumber'].toString(),
      confirmPassword: widget.registrationData['confirmPassword'].toString(),
      referralCode: widget.registrationData['referralCode'].toString(),
    ));

    bloc.add(ClearRegistrationDataEvent());
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Title extends StatelessWidget {
  final String text;
  const _Title({required this.text});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontFamily: AppTheme.fontFamily,
          fontSize: 24,
          height: 1.2,
          color: ds.textStrong,
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  final String text;
  const _Subtitle({required this.text});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Text(
      text,
      textAlign: TextAlign.center,
      style: DsText.body(ds).copyWith(color: ds.textMuted),
    );
  }
}

class _PhoneNumberText extends StatelessWidget {
  final String phone;
  const _PhoneNumberText({required this.phone});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Text(
      phone,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontFamily: AppTheme.fontFamily,
        fontSize: 17,
        color: ds.textStrong,
        letterSpacing: 0.3,
      ),
    );
  }
}

/// Six big boxes (the brand outline follows the box being typed in). One hidden text field underneath.
class _OtpField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCompleted;

  const _OtpField({
    required this.controller,
    required this.enabled,
    required this.hasError,
    required this.onChanged,
    required this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final filled = hasError ? ds.errorSoft : ds.brandSoft;
    final outline = hasError ? ds.error : ds.brandText;
    return AbsorbPointer(
      absorbing: !enabled,
      child: PinCodeTextField(
        appContext: context,
        length: 6,
        controller: controller,
        // Page owns this controller and disposes it in State.dispose().
        // Default true would make the field dispose it first (child unmounts
        // before parent) => double dispose crash (TC-001 retest).
        autoDisposeControllers: false,
        obscureText: false,
        animationType: AnimationType.fade,
        animationDuration: const Duration(milliseconds: 300),
        keyboardType: TextInputType.number,
        enableActiveFill: true,
        cursorColor: ds.brandText,
        cursorHeight: 24,
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          color: ds.textStrong,
          fontWeight: FontWeight.w700,
          fontSize: 22,
        ),
        pinTheme: PinTheme(
          shape: PinCodeFieldShape.box,
          borderRadius: DsRadius.inputAll,
          fieldHeight: 58,
          fieldWidth: 48,
          borderWidth: 1,
          activeBorderWidth: 1.5,
          inactiveBorderWidth: 1,
          selectedBorderWidth: 2,
          activeFillColor: filled,
          inactiveFillColor: ds.surface,
          selectedFillColor: ds.surface,
          activeColor: hasError ? ds.error : ds.brand,
          inactiveColor: hasError ? ds.error : ds.fieldBorder,
          selectedColor: outline,
          errorBorderColor: ds.error,
        ),
        onChanged: onChanged,
        onCompleted: onCompleted,
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  final bool canResend;
  final int secondsLeft;
  final VoidCallback onResend;

  const _ResendRow({
    required this.canResend,
    required this.secondsLeft,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: DsSpace.xs,
      children: [
        Text(l10n.didntReceiveCode, style: DsText.body(ds).copyWith(color: ds.textMuted)),
        if (canResend)
          TextButton(
            onPressed: onResend,
            style: TextButton.styleFrom(
              foregroundColor: ds.brandText,
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
              minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
            ),
            child: Text(
              l10n.resendOtp,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
            child: Center(
              widthFactor: 1,
              child: Text(
                l10n.resendInSeconds(secondsLeft),
                style: DsText.body(ds).copyWith(fontWeight: FontWeight.w600, color: ds.textStrong),
              ),
            ),
          ),
      ],
    );
  }
}
