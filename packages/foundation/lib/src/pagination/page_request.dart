import 'package:equatable/equatable.dart';

/// Запрос страницы — единый контракт пагинации всех списков (эталон §6.9).
final class PageRequest extends Equatable {
  const PageRequest({this.page = firstPage, this.size = defaultSize})
    : assert(page >= firstPage, 'страницы нумеруются с $firstPage'),
      assert(size > 0 && size <= maxSize, 'size вне (0; $maxSize]');

  static const firstPage = 1;
  static const defaultSize = 20;
  static const maxSize = 100;

  final int page;
  final int size;

  PageRequest next() => PageRequest(page: page + 1, size: size);

  @override
  List<Object?> get props => [page, size];
}
