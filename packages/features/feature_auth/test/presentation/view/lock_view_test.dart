import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/l10n/generated/auth_localizations.dart';
import 'package:feature_auth/src/presentation/bloc/app_lock_bloc.dart';
import 'package:feature_auth/src/presentation/view/lock_view.dart';
import 'package:feature_auth/src/presentation/widgets/biometric_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLockBloc extends MockBloc<AppLockEvent, AppLockState>
    implements AppLockBloc {}

void main() {
  late _MockAppLockBloc bloc;

  setUp(() => bloc = _MockAppLockBloc());

  Widget wrap() => MaterialApp(
    localizationsDelegates: AuthLocalizations.localizationsDelegates,
    supportedLocales: AuthLocalizations.supportedLocales,
    locale: const Locale('ru'),
    home: BlocProvider<AppLockBloc>.value(
      value: bloc,
      child: const LockView(),
    ),
  );

  testWidgets('начальное состояние: заголовок и клавиатура', (tester) async {
    when(() => bloc.state).thenReturn(const AppLockState());

    await tester.pumpWidget(wrap());

    expect(find.text('Введите PIN-код'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.byType(BiometricButton), findsNothing);
  });

  testWidgets('набор 4 цифр диспатчит PinSubmitted', (tester) async {
    when(() => bloc.state).thenReturn(const AppLockState());

    await tester.pumpWidget(wrap());
    for (final digit in ['2', '7', '4', '9']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }

    verify(() => bloc.add(const PinSubmitted(rawPin: '2749'))).called(1);
  });

  testWidgets('WrongPinFailure показывает счётчик попыток', (tester) async {
    when(() => bloc.state).thenReturn(
      const AppLockState(
        phase: AppLockPhase.failure,
        failure: WrongPinFailure(attemptsLeft: 2),
      ),
    );

    await tester.pumpWidget(wrap());

    expect(find.textContaining('Осталось 2 попытки'), findsOneWidget);
  });

  testWidgets('локаут блокирует клавиатуру и показывает время', (tester) async {
    when(() => bloc.state).thenReturn(
      const AppLockState(
        phase: AppLockPhase.lockedOut,
        failure: LockedOutFailure(retryAfter: Duration(seconds: 30)),
      ),
    );

    await tester.pumpWidget(wrap());

    expect(find.textContaining('30'), findsOneWidget);
    final digitButton = tester.widget<OutlinedButton>(
      find.ancestor(of: find.text('5'), matching: find.byType(OutlinedButton)),
    );
    expect(digitButton.onPressed, isNull);
  });

  testWidgets('биометрия включена → кнопка видна и диспатчит событие',
      (tester) async {
    when(() => bloc.state).thenReturn(
      const AppLockState(
        support: BiometricSupport(
          available: true,
          enabled: true,
          kinds: {BiometricKind.face},
        ),
      ),
    );

    await tester.pumpWidget(wrap());

    expect(find.byType(BiometricButton), findsOneWidget);
    expect(find.byIcon(Icons.face), findsOneWidget);

    await tester.tap(find.byType(BiometricButton));
    verify(
      () => bloc.add(
        const BiometricPressed(
          localizedReason: 'Подтвердите личность, чтобы открыть приложение',
        ),
      ),
    ).called(1);
  });
}
