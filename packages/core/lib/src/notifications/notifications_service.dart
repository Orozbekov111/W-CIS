/// Контракт push-уведомлений. Вендорная реализация (FCM) подключается отдельным
/// циклом вместе с Firebase (версии — с pub.dev на момент интеграции);
/// до тех пор bootstrap использует [NoopNotificationsService].
abstract interface class NotificationsService {
  /// Инициализация каналов и обработчиков; вызывается ПОСЛЕ DI (порядок §11.2).
  Future<void> init();

  /// Поток location из тапов по уведомлениям (после валидации DeeplinkParser).
  Stream<String> get openedLocations;
}

final class NoopNotificationsService implements NotificationsService {
  const NoopNotificationsService();

  @override
  Future<void> init() async {}

  @override
  Stream<String> get openedLocations => const Stream.empty();
}
