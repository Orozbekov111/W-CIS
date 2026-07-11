/// Фундамент экосистемы: словарь, на котором говорят все пакеты (эталон §6).
/// Чистый Dart — ни одного импорта Flutter/Dio/Drift (инвариант §4 п.1).
library;

export 'src/exceptions/app_exception.dart';
export 'src/failures/failure.dart';
export 'src/logger/app_logger.dart';
export 'src/pagination/page_request.dart';
export 'src/pagination/paged_result.dart';
export 'src/result/either.dart';
export 'src/sync/sync_status.dart';
export 'src/typedefs/typedefs.dart';
export 'src/usecase/usecase.dart';
export 'src/utils/clock.dart';
export 'src/utils/env.dart';
export 'src/utils/extensions.dart';
export 'src/utils/validators.dart';
