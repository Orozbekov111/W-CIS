import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/l10n/generated/auth_localizations.dart';
import 'package:feature_auth/src/presentation/bloc/pin_setup_bloc.dart';
import 'package:feature_auth/src/presentation/view/pin_setup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPinSetupBloc extends MockBloc<PinSetupEvent, PinSetupState>
    implements PinSetupBloc {}

void main() {
  late _MockPinSetupBloc bloc;

  setUp(() => bloc = _MockPinSetupBloc());

  Widget wrap() => MaterialApp(
    localizationsDelegates: AuthLocalizations.localizationsDelegates,
    supportedLocales: AuthLocalizations.supportedLocales,
    locale: const Locale('ru'),
    home: BlocProvider<PinSetupBloc>.value(
      value: bloc,
      child: const PinSetupView(),
    ),
  );

  testWidgets('шаг enterPin: набор 4 цифр диспатчит NewPinEntered',
      (tester) async {
    when(() => bloc.state).thenReturn(const PinSetupState());

    await tester.pumpWidget(wrap());
    expect(find.text('Придумайте PIN-код'), findsOneWidget);

    for (final digit in ['2', '7', '4', '9']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }

    verify(() => bloc.add(const NewPinEntered(rawPin: '2749'))).called(1);
  });

  testWidgets('шаг confirmPin диспатчит ConfirmationEntered', (tester) async {
    when(() => bloc.state)
        .thenReturn(const PinSetupState(step: PinSetupStep.confirmPin));

    await tester.pumpWidget(wrap());
    expect(find.text('Повторите PIN-код'), findsOneWidget);

    for (final digit in ['2', '7', '4', '9']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }

    verify(() => bloc.add(const ConfirmationEntered(rawPin: '2749')))
        .called(1);
  });

  testWidgets('ошибка mismatch показывается текстом', (tester) async {
    when(() => bloc.state)
        .thenReturn(const PinSetupState(errorCode: 'pin_mismatch'));

    await tester.pumpWidget(wrap());

    expect(find.textContaining('не совпадают'), findsOneWidget);
  });

  testWidgets('шаг biometricOffer: кнопки диспатчат ответ', (tester) async {
    when(() => bloc.state)
        .thenReturn(const PinSetupState(step: PinSetupStep.biometricOffer));

    await tester.pumpWidget(wrap());
    expect(find.text('Входить по биометрии?'), findsOneWidget);

    await tester.tap(find.text('Включить'));
    verify(() => bloc.add(const BiometricOfferAnswered(accepted: true)))
        .called(1);

    await tester.tap(find.text('Позже'));
    verify(() => bloc.add(const BiometricOfferAnswered(accepted: false)))
        .called(1);
  });

  testWidgets('шаг saving показывает индикатор', (tester) async {
    when(() => bloc.state)
        .thenReturn(const PinSetupState(step: PinSetupStep.saving));

    await tester.pumpWidget(wrap());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
