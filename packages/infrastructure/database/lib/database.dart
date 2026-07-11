/// Локальная зашифрованная БД: схема — сущности системы, DAO — примитивы запросов.
/// Drift-типы не поднимаются выше data-слоя фич (закон пакета).
library;

export 'src/app_database.dart';
export 'src/daos/appointments_dao.dart';
export 'src/daos/outbox_dao.dart';
export 'src/daos/patients_dao.dart';
export 'src/tables/outbox_table.dart' show OutboxOperation;
