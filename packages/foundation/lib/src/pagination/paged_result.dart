import 'package:equatable/equatable.dart';

/// Страница данных — единый контракт ответа пагинации (эталон §6.9).
final class PagedResult<T> extends Equatable {
  const PagedResult({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<T> items;
  final int page;

  /// Есть ли следующая страница — UI решает, показывать ли «загрузить ещё».
  final bool hasMore;

  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, page, hasMore];
}
