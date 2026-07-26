import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';

/// Логгер — единственное место PHI/PII-маскирования (§15, MASVS-STORAGE).
/// Эти тесты защищают инвариант «ни одна строка с PHI не попадает в лог» и
/// поведение рубильника окружения (dev пишет и маскирует — prod молчит).
void main() {
  String dump(TalkerAppLogger logger) =>
      logger.talker.history.map((e) => e.generateTextMessage()).join('\n');

  group('PHI/PII-маскирование до записи (§15)', () {
    test('ИНН, телефон +996 и email маскируются в dev', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..info('пациент ИНН 20101199400511 тел +996700123456 mail a.b@mail.kg');

      final text = dump(logger);
      expect(text, contains('⟨ИНН⟩'));
      expect(text, contains('⟨телефон⟩'));
      expect(text, contains('⟨email⟩'));
      // Оригиналы не должны просочиться ни в каком виде.
      expect(text, isNot(contains('20101199400511')));
      expect(text, isNot(contains('+996700123456')));
      expect(text, isNot(contains('a.b@mail.kg')));
    });

    test('телефон с разделителями и локальный формат тоже маскируются', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..info('тел +996 700 123 456 или 0700123456');

      final text = dump(logger);
      expect(text, isNot(contains('700 123 456')));
      expect(text, isNot(contains('0700123456')));
    });

    test('handle: текст произвольного исключения маскируется, тип сохраняется', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..handle(const FormatException('ответ сервера: a.b@mail.kg'));

      final text = dump(logger);
      expect(text, contains('FormatException'));
      expect(text, contains('⟨email⟩'));
      expect(text, isNot(contains('a.b@mail.kg')));
    });

    test('error: объект ошибки в аргументе error тоже маскируется', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..error('сбой', Exception('ИНН 20101199400511'));

      final text = dump(logger);
      expect(text, isNot(contains('20101199400511')));
    });
  });

  group('Рубильник окружения', () {
    test('prod: Talker выключен, история не копится в RAM', () {
      final logger = TalkerAppLogger(env: Env.prod)
        ..info('шум')
        ..warning('аномалия')
        ..error('сбой');

      expect(logger.isVerbose, isFalse);
      expect(logger.talker.history, isEmpty);
    });

    test('dev: debug/info попадают в историю', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..debug('шаг')
        ..info('событие');

      expect(logger.isVerbose, isTrue);
      expect(logger.talker.history, isNotEmpty);
    });
  });

  group('Семантический слой AppLoggerEvents', () {
    test('startup: категория [Startup] + payload key=value', () {
      final logger = TalkerAppLogger(env: Env.dev)..startup('DI готов', {'env': 'dev'});

      final text = dump(logger);
      expect(text, contains('[Startup] DI готов'));
      expect(text, contains('env=dev'));
    });

    test('securityPinAttempt(false): warning с остатком попыток, без самого PIN', () {
      final logger = TalkerAppLogger(env: Env.dev)
        ..securityPinAttempt(isSuccess: false, attemptsRemaining: 2);

      final text = dump(logger);
      expect(text, contains('[Security] pin failed'));
      expect(text, contains('attemptsRemaining=2'));
    });

    test('_fmt отбрасывает null-значения payload', () {
      final logger = TalkerAppLogger(env: Env.dev)..authLogout(userId: 'u-1');

      final text = dump(logger);
      expect(text, contains('[Auth] logout'));
      expect(text, contains('userId=u-1'));
      expect(text, isNot(contains('reason=')));
    });
  });
}
