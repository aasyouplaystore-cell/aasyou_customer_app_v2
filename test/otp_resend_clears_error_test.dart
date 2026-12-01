import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_state.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/l10n/app_localizations_en.dart';
import 'package:aasyou/screens/auth/bloc/auth/auth_bloc.dart';
import 'package:aasyou/screens/auth/bloc/auth/auth_event.dart';
import 'package:aasyou/screens/auth/bloc/auth/auth_state.dart';
import 'package:aasyou/screens/auth/view/otp_verification_page.dart';

/// Stands in for [AuthBloc]: records events and lets the test push states.
class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  final events = <AuthEvent>[];

  _FakeAuthBloc() : super(AuthInitial()) {
    on<AuthEvent>((event, _) => events.add(event));
  }

  void push(AuthState state) => emit(state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// CustomScaffold reads the cart; an empty one is enough here.
class _FakeCartBloc extends Bloc<CartEvent, CartState> implements CartBloc {
  _FakeCartBloc() : super(CartInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// customer-app-17 follow-up (audit/CROSS-REVIEW.md #3): a resend starts a new
/// verification, so the old inline error and the old code must go away.
void main() {
  final l10n = AppLocalizationsEn();

  setUp(() {
    // sms_autofill talks to a platform channel; answer it with nothing.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('sms_autofill'), (_) async => null);
    // Report the device as offline so ConnectivityService never probes the network.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/connectivity'),
            (_) async => <String>['none']);
  });

  Future<_FakeAuthBloc> pumpPage(WidgetTester tester) async {
    // Wide enough that the test font (Ahem) does not overflow the resend row.
    tester.view.physicalSize = const Size(1600, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final bloc = _FakeAuthBloc();
    // Closed outside the fake-async zone; awaiting close() inside it never completes.
    addTearDown(bloc.close);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: bloc),
            BlocProvider<CartBloc>(create: (_) => _FakeCartBloc()),
          ],
          child: const OTPVerificationPage(
            phoneNumber: '+91 0000000000',
            registrationData: {},
            verificationId: 'vid-1',
            number: '0000000000',
            countryCode: '+91',
            isoCode: 'IN',
            isLogin: true,
            userName: '',
            referralCode: '',
          ),
        ),
      ),
    ]);
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
      ),
    ));
    await tester.pump();
    return bloc;
  }

  Future<void> waitForResend(WidgetTester tester) async {
    for (var i = 0; i < 61; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10)); // let toasts expire
  }

  String otpText(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  testWidgets('resend clears the old error and the old code', (tester) async {
    final bloc = await pumpPage(tester);
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pump();
    bloc.push(OTPFailed(error: 'Wrong code'));
    await tester.pump();
    expect(find.text('Wrong code'), findsWidgets);
    expect(otpText(tester), '123456');

    await waitForResend(tester);
    final resend = find.ancestor(
        of: find.text(l10n.resendOtp), matching: find.byType(TextButton));
    tester.widget<TextButton>(resend).onPressed!();
    await tester.pump();

    expect(bloc.events.whereType<SendOtpToPhoneEvent>(), hasLength(1));
    expect(find.text('Wrong code'), findsNothing);
    expect(otpText(tester), isEmpty);

    await finish(tester);
  });

  testWidgets('a newly sent code clears an error shown meanwhile',
      (tester) async {
    final bloc = await pumpPage(tester);

    bloc.push(OTPFailed(error: 'Wrong code'));
    await tester.pump();
    expect(find.text('Wrong code'), findsWidgets);

    bloc.push(LoginPhoneCodeSentState(verificationId: 'vid-2', isLogin: true));
    await tester.pump();
    // The toast is gone after 5 s; the inline text must already be gone.
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Wrong code'), findsNothing);

    await finish(tester);
  });
}
