import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/auth/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/whole_page_progress.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/auth/widgets/auth_widgets.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _emailController = TextEditingController();
  bool _isDisabled = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _validateEmail(String value) {
    if (value.isEmpty) {
      setState(() {
        _errorMessage = null;
        _isDisabled = true;
      });
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      setState(() {
        _errorMessage = AppLocalizations.of(context)?.pleaseEnterAValidEmail ??
            'Please enter a valid email';
        _isDisabled = true;
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isDisabled = false;
    });
  }

  void _handleSendResetLink(BuildContext context) {
    if (_emailController.text.isNotEmpty && !_isDisabled) {
      context
          .read<ForgotPasswordBloc>()
          .add(UserForgotPassword(email: _emailController.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
      listener: (context, state) {
        log('Forgot Password State $state');
        if (state is ForgotPasswordSuccess) {
          ToastManager.show(
            context: context,
            message: state.message.isNotEmpty
                ? state.message
                : AppLocalizations.of(context)?.authResetLinkSent ??
                    'Password reset link sent to your email',
            type: ToastType.success,
          );
          Future.delayed(const Duration(seconds: 2), () {
            if (context.mounted) {
              GoRouter.of(context).pushReplacement(AppRoutes.login);
            }
          });
        }
        else if (state is ForgotPasswordFailed) {
          setState(() {
            _errorMessage = state.message.isNotEmpty
                ? state.message
                : AppLocalizations.of(context)?.authUserNotFoundEmail ??
                    "We can't find a user with that email address.";
          });
          ToastManager.show(
            context: context,
            message: state.message.isNotEmpty
                ? state.message
                : AppLocalizations.of(context)?.authResetLinkFailed ??
                    'Failed to send reset link',
            type: ToastType.error,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is ForgotPasswordLoading;
        return Stack(
          children: [
            CustomScaffold(
              showViewCart: false,
              backgroundColor: context.ds.surface,
              appBar: AppBar(
                leading: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  onPressed: () => GoRouter.of(context).pop(),
                ),
                title: const Text(''),
                elevation: 0,
              ),
              body: _buildBody(isLoading),
            ),
            if(isLoading)
              const WholePageProgress()
          ],
        );
      },
    );
  }

  Widget _buildBody(bool isLoading) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: DsLayout.pageInsets(context, top: DsSpace.xl, bottom: DsSpace.xxl)
          .add(const EdgeInsets.symmetric(horizontal: DsSpace.sm)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: AuthHeroIcon(icon: Icons.lock_reset_rounded)),
          const SizedBox(height: DsSpace.xxl),

          // Title
          Semantics(
            header: true,
            child: Text(
              l10n?.forgotPassword ?? 'Forgot Password?',
              textAlign: TextAlign.center,
              style: DsText.stat(ds).copyWith(fontSize: 24),
            ),
          ),

          const SizedBox(height: DsSpace.sm),

          // Description
          Text(
            l10n?.authForgotPasswordDescription ??
                "Don't worry! Enter your email and we'll send you instructions to reset your password.",
            textAlign: TextAlign.center,
            style: DsText.body(ds).copyWith(color: ds.textMuted, height: 1.5),
          ),

          const SizedBox(height: DsSpace.xxl + DsSpace.sm),

          // Email input
          DsTextField(
            controller: _emailController,
            label: l10n?.emailAddress,
            prefixIcon: const Icon(Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            enabled: !isLoading,
            onChanged: _validateEmail,
          ),

          // Error message
          if (_errorMessage != null) ...[
            const SizedBox(height: DsSpace.md),
            DsStatusCard(
              icon: Icons.error_outline_rounded,
              title: _errorMessage!,
              tone: DsTone.error,
            ),
          ],

          const SizedBox(height: DsSpace.xxl),

          // Send button
          DsButton(
            height: 52,
            label: isLoading
                ? (l10n?.authSending ?? 'Sending...')
                : (l10n?.authSendResetLink ?? 'Send Reset Link'),
            onPressed: _isDisabled || isLoading
                ? null
                : () => _handleSendResetLink(context),
          ),
        ],
      ),
    );
  }
}
