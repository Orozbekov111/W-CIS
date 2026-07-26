import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/l10n/generated/auth_localizations.dart';
import 'package:feature_auth/src/presentation/bloc/app_lock_bloc.dart';
import 'package:feature_auth/src/presentation/bloc/pin_setup_bloc.dart';
import 'package:feature_auth/src/presentation/view/lock_view.dart';
import 'package:feature_auth/src/presentation/view/pin_setup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLockBloc extends MockBloc<AppLockEvent, AppLockState>
    implements AppLockBloc {}

class _MockPinSetupBloc extends MockBloc<PinSetupEvent, PinSetupState>
    implements PinSetupBloc {}

/// Guideline-тесты доступности экранов замка (эталон §19): тап-цели ≥ 48dp,
/// label у интерактивных элементов, контраст текста. PinField исключён
/// из семантики осознанно — секрет не озвучивается (закон зоны).
void main() {
  Future<void> checkGuidelines(WidgetTester tester) async {
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  }

  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AuthLocalizations.localizationsDelegates,
    supportedLocales: AuthLocalizations.supportedLocales,
    locale: const Locale('ky'),
    home: child,
  );

  testWidgets('LockView проходит гайдлайны (с кнопкой биометрии)',
      (tester) async {
    final bloc = _MockAppLockBloc();
    when(() => bloc.state).thenReturn(
      const AppLockState(
        support: BiometricSupport(
          available: true,
          enabled: true,
          kinds: {BiometricKind.face},
        ),
      ),
    );

    await tester.pumpWidget(
      wrap(BlocProvider<AppLockBloc>.value(value: bloc, child: const LockView())),
    );

    await checkGuidelines(tester);
  });

  testWidgets('PinSetupView проходит гайдлайны (шаг ввода)', (tester) async {
    final bloc = _MockPinSetupBloc();
    when(() => bloc.state).thenReturn(const PinSetupState());

    await tester.pumpWidget(
      wrap(
        BlocProvider<PinSetupBloc>.value(
          value: bloc,
          child: const PinSetupView(),
        ),
      ),
    );

    await checkGuidelines(tester);
  });

  testWidgets('PinSetupView проходит гайдлайны (предложение биометрии)',
      (tester) async {
    final bloc = _MockPinSetupBloc();
    when(() => bloc.state)
        .thenReturn(const PinSetupState(step: PinSetupStep.biometricOffer));

    await tester.pumpWidget(
      wrap(
        BlocProvider<PinSetupBloc>.value(
          value: bloc,
          child: const PinSetupView(),
        ),
      ),
    );

    await checkGuidelines(tester);
  });
}
