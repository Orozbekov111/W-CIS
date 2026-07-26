import 'package:bloc/bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';

final class _PingBloc extends Bloc<Object?, int> {
  _PingBloc() : super(0);
}

final class _CounterCubit extends Cubit<String> {
  _CounterCubit() : super('пусто');
}

/// Observer — второй (после 4 методов интерфейса) канал записи в Talker.
/// Тесты защищают §4.7: toString событий/состояний Bloc может нести PHI —
/// маскирование обязано произойти ДО записи и ДО обрезки payload.
void main() {
  String dump(TalkerAppLogger logger) =>
      logger.talker.history.map((e) => e.generateTextMessage()).join('\n');

  late TalkerAppLogger logger;
  late AppBlocObserver observer;
  late _PingBloc bloc;

  setUp(() {
    logger = TalkerAppLogger(env: Env.dev);
    observer = AppBlocObserver(logger);
    bloc = _PingBloc();
  });

  tearDown(() => bloc.close());

  test('onEvent: ИНН и телефон из payload события не попадают в лог', () {
    observer.onEvent(bloc, 'ИНН 20101199400511 тел +996700123456');

    final text = dump(logger);
    expect(text, contains('⟨ИНН⟩'));
    expect(text, contains('⟨телефон⟩'));
    expect(text, isNot(contains('20101199400511')));
    expect(text, isNot(contains('+996700123456')));
  });

  test('onTransition: PHI маскируется в event/current/next', () {
    observer.onTransition(
      bloc,
      const Transition<Object?, int>(
        currentState: 0,
        event: 'email a.b@mail.kg',
        nextState: 1,
      ),
    );

    final text = dump(logger);
    expect(text, contains('⟨email⟩'));
    expect(text, isNot(contains('a.b@mail.kg')));
  });

  test('onChange: переходы Cubit логируются (у Cubit нет onTransition)', () async {
    final cubit = _CounterCubit();
    observer.onChange(
      cubit,
      const Change<String>(currentState: 'пусто', nextState: 'готово'),
    );
    await cubit.close();

    final text = dump(logger);
    expect(text, contains('_CounterCubit'));
    expect(text, contains('готово'));
  });

  test('onChange: для Bloc молчит — переход уже виден в onTransition', () {
    observer.onChange(bloc, const Change<int>(currentState: 0, nextState: 1));

    expect(logger.talker.history, isEmpty);
  });

  test('payload длиннее 80 символов обрезается', () {
    observer.onEvent(bloc, 'x' * 200);

    final text = dump(logger);
    expect(text, contains('…'));
    expect(text, isNot(contains('x' * 100)));
  });
}
