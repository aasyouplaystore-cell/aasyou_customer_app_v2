import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/auth/widgets/auth_widgets.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/auth/bloc/user_verification/user_verification_bloc.dart';
import 'package:aasyou/screens/auth/bloc/user_verification/user_verification_event.dart';
import 'package:aasyou/screens/auth/bloc/user_verification/user_verification_state.dart';
import 'package:aasyou/screens/user_profile/bloc/user_profile_bloc/user_profile_bloc.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';

import '../bloc/send_email_verification_bloc/send_email_verification_bloc.dart';
import '../bloc/send_email_verification_bloc/send_email_verification_event.dart';
import '../bloc/send_email_verification_bloc/send_email_verification_state.dart';


class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  bool _checkingStatus = false;

  /// User has tapped "Change" on the verified callout, so we should treat.
  bool _editing = false;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  /// Debounce guard for user-verification on the email field.
  DateTime? _lastEmailChange;

  static final RegExp _emailRegex =
      RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: (Global.userData?.email ?? '').trim(),
    );
    // Clear any stale verification state from a previous screen so the
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UserVerificationBloc>().add(ResetVerification());
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Debounced user-verification trigger — mirrors the register-page.
  void _onEmailChanged(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      context.read<UserVerificationBloc>().add(ResetVerification());
      return;
    }

    final now = DateTime.now();
    _lastEmailChange = now;

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      if (_lastEmailChange != now) return; // superseded
      final latest = _emailController.text.trim();
      if (latest != trimmed) return;
      if (!_emailRegex.hasMatch(trimmed)) return;

      context
          .read<UserVerificationBloc>()
          .add(VerifyUser(value: trimmed, type: 'email'));
    });
  }

  bool get _alreadyVerified =>
      (Global.userData?.emailVerified ?? '').trim().isNotEmpty;

  /// Effective "show as verified" — true only if the user has a verified.
  bool get _showAsVerified => _alreadyVerified && !_editing;

  void _onSendPressed() {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;

    if (_formKey.currentState?.validate() != true) return;

    final email = _emailController.text.trim();
    if (email.isEmpty || !_emailRegex.hasMatch(email)) {
      ToastManager.show(
        context: context,
        message: l10n.pleaseEnterAValidEmail,
        type: ToastType.error,
      );
      return;
    }

    // User-verification gate — don't let a taken email through.
    final verState = context.read<UserVerificationBloc>().state;
    if (verState is VerifyingUser) {
      return;
    }
    if (verState is UserVerified && verState.isUserVerified == true) {
      ToastManager.show(
        context: context,
        message: l10n.emailAlreadyRegistered,
        type: ToastType.error,
      );
      return;
    }
    if (verState is UserVerificationFailed) {
      ToastManager.show(
        context: context,
        message: l10n.unableToVerifyUser,
        type: ToastType.error,
      );
      return;
    }

    context
        .read<SendEmailVerificationBloc>()
        .add(RequestSendEmailVerification(email: email));
  }

  void _onCheckStatusPressed() {
    setState(() {
      _checkingStatus = true;
    });
    context.read<UserProfileBloc>().add(FetchUserProfile());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return MultiBlocListener(
      listeners: [
        // React to "Send Verification Email" API result.
        BlocListener<SendEmailVerificationBloc, SendEmailVerificationState>(
          listener: (context, state) {
            if (state is SendEmailVerificationSuccess) {
              ToastManager.show(
                context: context,
                message: l10n.verificationEmailSentSuccessfully,
                type: ToastType.success,
              );
            } else if (state is SendEmailVerificationError) {
              ToastManager.show(
                context: context,
                message: state.error,
                type: ToastType.error,
              );
            }
          },
        ),
        // React to "Check Verification Status" refresh result.
        BlocListener<UserProfileBloc, UserProfileState>(
          listener: (context, state) {
            if (!_checkingStatus) return;
            if (state is UserProfileLoaded) {
              _checkingStatus = false;
              final nowVerified =
                  (Global.userData?.emailVerified ?? '').trim().isNotEmpty;
              if (nowVerified) {
                ToastManager.show(
                  context: context,
                  message: l10n.emailIsNowVerified,
                  type: ToastType.success,
                );
                if (context.mounted) GoRouter.of(context).pop();
              } else {
                ToastManager.show(
                  context: context,
                  message: l10n.emailStillNotVerified,
                  type: ToastType.error,
                );
              }
            } else if (state is UserProfileFailed) {
              _checkingStatus = false;
              ToastManager.show(
                context: context,
                message: state.error,
                type: ToastType.error,
              );
            }
          },
        ),
      ],
      child: BlocBuilder<SendEmailVerificationBloc, SendEmailVerificationState>(
        builder: (context, sendState) {
          final isSending = sendState is SendEmailVerificationLoading;
          final hasSent = sendState is SendEmailVerificationSuccess;

          return BlocBuilder<UserProfileBloc, UserProfileState>(
            builder: (context, profileState) {
              final isCheckingStatus =
                  _checkingStatus && profileState is UserProfileLoading;
              final isBusy = isSending || isCheckingStatus;

              return CustomScaffold(
                title: l10n.emailVerification,
                showAppBar: true,
                showViewCart: false,
                backgroundColor: ds.bg,
                bottomNavigationBar: _showAsVerified
                    ? null
                    : DsBottomBar(
                        child: DsContent(
                      maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
                      child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              BlocBuilder<UserVerificationBloc,
                                  UserVerificationState>(
                                builder: (context, verState) {
                                  final isVerifying = verState is VerifyingUser;
                                  final isTaken = verState is UserVerified &&
                                      verState.isUserVerified == true;
                                  final disabled =
                                      isBusy || isVerifying || isTaken;
                                  return DsButton(
                                    height: 52,
                                    onPressed: disabled ? null : _onSendPressed,
                                    label: hasSent
                                        ? l10n.resendEmail
                                        : l10n.sendVerificationEmail,
                                  );
                                },
                              ),
                              if (hasSent) ...[
                                const SizedBox(height: DsSpace.sm),
                                DsButton(
                                  height: 52,
                                  variant: DsButtonVariant.outline,
                                  onPressed:
                                      isBusy ? null : _onCheckStatusPressed,
                                  label: l10n.checkVerificationStatus,
                                ),
                              ],
                            ],
                          ),
                    ),
                      ),
                body: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: DsLayout.pageInsets(context,
                          top: DsSpace.lg, bottom: DsSpace.xxl),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DsCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: DsSpace.lg,
                                  vertical: DsSpace.xxl),
                              child: Column(
                                children: [
                                  AuthHeroIcon(
                                    icon: _showAsVerified
                                        ? Icons.mark_email_read_outlined
                                        : Icons.mark_email_unread_outlined,
                                    size: 80,
                                  ),
                                  const SizedBox(height: DsSpace.lg),
                                  _Headline(
                                    l10n: l10n,
                                    alreadyVerified: _showAsVerified,
                                    hasSent: hasSent,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: DsSpace.md),
                            DsFormCard(
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Editable so users with no email on file can add one.
                                    DsTextField(
                                      controller: _emailController,
                                      label: l10n.email,
                                      hint: l10n.enterYourEmail,
                                      prefixIcon:
                                          const Icon(Icons.email_outlined),
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      enabled: !_showAsVerified && !isBusy,
                                      onChanged: _showAsVerified
                                          ? null
                                          : _onEmailChanged,
                                      validator: (value) {
                                        if (_showAsVerified) return null;
                                        final trimmed = (value ?? '').trim();
                                        if (trimmed.isEmpty) {
                                          return l10n.pleaseEnterYourEmail;
                                        }
                                        if (!_emailRegex.hasMatch(trimmed)) {
                                          return l10n.pleaseEnterAValidEmail;
                                        }
                                        return null;
                                      },
                                    ),
                                    // Inline helper row — verifying / available / taken
                                    if (!_showAsVerified)
                                      _EmailVerificationHelper(l10n: l10n),
                                  ],
                                ),
                                if (_showAsVerified)
                                  _AlreadyVerifiedCallout(
                                    l10n: l10n,
                                    onChangePressed: isBusy
                                        ? null
                                        : () {
                                            // Reset verification when entering edit mode
                                            context
                                                .read<UserVerificationBloc>()
                                                .add(ResetVerification());
                                            setState(() => _editing = true);
                                          },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isBusy) const WholePageProgress(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  final AppLocalizations l10n;
  final bool alreadyVerified;
  final bool hasSent;

  const _Headline({
    required this.l10n,
    required this.alreadyVerified,
    required this.hasSent,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final String title;
    if (alreadyVerified) {
      title = l10n.verified;
    } else if (hasSent) {
      title = l10n.verificationLinkSentMessage;
    } else {
      title = l10n.emailVerification;
    }
    final quiet = hasSent && !alreadyVerified;
    return Semantics(
      header: true,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: quiet
            ? DsText.body(ds).copyWith(color: ds.textMuted, height: 1.45)
            : DsText.sectionTitle(ds),
      ),
    );
  }
}

/// Helper row rendered directly below the email field.
class _EmailVerificationHelper extends StatelessWidget {
  final AppLocalizations l10n;

  const _EmailVerificationHelper({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return BlocBuilder<UserVerificationBloc, UserVerificationState>(
      builder: (context, state) {
        String? message;
        Widget? icon;
        Color? color;

        if (state is VerifyingUser) {
          message = l10n.verifying;
          icon = SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: ds.warning),
          );
          color = ds.warning;
        } else if (state is UserVerified) {
          // REGISTER semantic: email must be available (not already taken).
          final taken = state.isUserVerified == true;
          message = taken ? l10n.emailAlreadyRegistered : l10n.emailAvailable;
          icon = Icon(
            taken ? Icons.cancel : Icons.check_circle,
            size: 16,
            color: taken ? ds.error : ds.success,
          );
          color = taken ? ds.error : ds.success;
        } else if (state is UserVerificationFailed) {
          message = l10n.unableToVerifyUser;
          icon = Icon(Icons.error, size: 16, color: ds.error);
          color = ds.error;
        }

        if (message == null) return const SizedBox.shrink();
        return AuthStatusLine(text: message, icon: icon, color: color!);
      },
    );
  }
}

class _AlreadyVerifiedCallout extends StatelessWidget {
  final AppLocalizations l10n;

  /// When non-null, a "Change" button is rendered to the right of the message.
  final VoidCallback? onChangePressed;

  const _AlreadyVerifiedCallout({
    required this.l10n,
    this.onChangePressed,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.only(left: DsSpace.lg, top: DsSpace.xs, bottom: DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.successSoft,
        borderRadius: DsRadius.cardAll,
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: ds.success, size: 24),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Text(
              l10n.emailIsNowVerified,
              style: DsText.body(ds).copyWith(
                fontWeight: FontWeight.w600,
                color: ds.textStrong,
              ),
            ),
          ),
          if (onChangePressed != null)
            TextButton(
              onPressed: onChangePressed,
              style: TextButton.styleFrom(
                foregroundColor: ds.brandText,
                minimumSize: const Size(DsSize.tapTarget, DsSize.tapTarget),
              ),
              child: Text(l10n.change, style: DsText.link(ds)),
            )
          else
            const SizedBox(width: DsSpace.lg),
        ],
      ),
    );
  }
}
