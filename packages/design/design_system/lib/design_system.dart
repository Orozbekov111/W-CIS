/// Дизайн-система экосистемы: токены → тема → виджеты → галерея (эталон §10.1).
/// Виджеты знают только параметры и колбэки — ни Bloc, ни домена, ни строк.
library;

// Галерея не экспортируется: это dev-витрина со своим main()
// (запуск: flutter run -t lib/src/gallery/gallery_app.dart).
export 'src/theme/app_theme.dart';
export 'src/tokens/colors.dart';
export 'src/tokens/radii.dart';
export 'src/tokens/spacing.dart';
export 'src/tokens/typography.dart';
export 'src/widgets/mq_button.dart';
export 'src/widgets/mq_text_field.dart';
export 'src/widgets/offline_banner.dart';
export 'src/widgets/state_views.dart';
export 'src/widgets/sync_status_chip.dart';
