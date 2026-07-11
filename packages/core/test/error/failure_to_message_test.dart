import 'dart:ui';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:localization_shared/localization_shared.dart';

/// Доменный отказ фичи, о котором ядро не знает, — обязан упасть в failureUnknown.
final class _FeatureFailure extends Failure {
  const _FeatureFailure();
}

void main() {
  late SharedLocalizations l10n;
  late FailureToMessage toMessage;

  setUpAll(() async {
    l10n = await SharedLocalizations.delegate.load(const Locale('ru'));
    toMessage = FailureToMessage(l10n);
  });

  test('каждая ветка ядра переводится своим ключом', () {
    expect(toMessage.map(const NetworkFailure()), l10n.failureNetwork);
    expect(toMessage.map(const AuthFailure()), l10n.failureAuth);
    expect(toMessage.map(const PermissionFailure()), l10n.failurePermission);
    expect(
      toMessage.map(const ValidationFailure(field: 'slot', code: 'taken')),
      l10n.failureValidation,
    );
    expect(toMessage.map(const ServerFailure()), l10n.failureServer);
    expect(toMessage.map(const StorageFailure()), l10n.failureStorage);
    expect(toMessage.map(const ConflictFailure()), l10n.failureConflict);
  });

  test('тексты веток не пустые и не повторяются', () {
    final messages = [
      const NetworkFailure(),
      const AuthFailure(),
      const PermissionFailure(),
      const ValidationFailure(field: 'f', code: 'c'),
      const ServerFailure(),
      const StorageFailure(),
      const ConflictFailure(),
    ].map(toMessage.map).toList();

    expect(messages.every((m) => m.trim().isNotEmpty), isTrue);
    expect(messages.toSet().length, messages.length);
  });

  test('неизвестный доменный Failure → failureUnknown', () {
    expect(toMessage.map(const _FeatureFailure()), l10n.failureUnknown);
  });
}
