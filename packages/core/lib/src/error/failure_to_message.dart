import 'package:foundation/foundation.dart';
import 'package:localization_shared/localization_shared.dart';

/// Перевод Failure ядра в текст пользователю (ключи — localization_shared).
/// Доменные Failure фич сюда не попадают: фича переводит их сама, своими ARB,
/// ДО показа (у ядра нет и не может быть их словаря).
final class FailureToMessage {
  const FailureToMessage(this._l10n);

  final SharedLocalizations _l10n;

  String map(Failure failure) => switch (failure) {
    NetworkFailure() => _l10n.failureNetwork,
    AuthFailure() => _l10n.failureAuth,
    PermissionFailure() => _l10n.failurePermission,
    ValidationFailure() => _l10n.failureValidation,
    ServerFailure() => _l10n.failureServer,
    StorageFailure() => _l10n.failureStorage,
    ConflictFailure() => _l10n.failureConflict,
    _ => _l10n.failureUnknown,
  };
}
