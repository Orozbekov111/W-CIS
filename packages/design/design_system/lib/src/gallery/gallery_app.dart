import 'package:design_system/src/theme/app_theme.dart';
import 'package:design_system/src/tokens/spacing.dart';
import 'package:design_system/src/widgets/mq_button.dart';
import 'package:design_system/src/widgets/mq_text_field.dart';
import 'package:design_system/src/widgets/offline_banner.dart';
import 'package:design_system/src/widgets/state_views.dart';
import 'package:design_system/src/widgets/sync_status_chip.dart';
import 'package:flutter/material.dart';

/// Витрина дизайн-системы: каждый виджет виден глазами ДО встраивания в фичу
/// (закон пакета). Запуск: `flutter run -t lib/src/gallery/gallery_app.dart` из пакета.
void main() => runApp(const GalleryApp());

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedHealth DS Gallery',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const _GalleryPage(),
    );
  }
}

class _GalleryPage extends StatelessWidget {
  const _GalleryPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дизайн-система')),
      body: ListView(
        padding: const EdgeInsets.all(MqSpacing.md),
        children: [
          const _Section('MqButton'),
          MqButton(label: 'Записаться', onPressed: () {}),
          const SizedBox(height: MqSpacing.sm),
          MqButton(label: 'С иконкой', icon: Icons.add, onPressed: () {}),
          const SizedBox(height: MqSpacing.sm),
          const MqButton(label: 'Загрузка', loading: true, onPressed: null),
          const SizedBox(height: MqSpacing.sm),
          const MqButton(label: 'Выключена', onPressed: null),
          const _Section('MqTextField'),
          const MqTextField(label: 'ИНН'),
          const SizedBox(height: MqSpacing.sm),
          const MqTextField(label: 'ПИН-код', sensitive: true),
          const SizedBox(height: MqSpacing.sm),
          const MqTextField(label: 'Телефон', errorText: 'Неверный формат'),
          const _Section('MqSyncStatusChip'),
          const Wrap(
            spacing: MqSpacing.sm,
            runSpacing: MqSpacing.sm,
            children: [
              MqSyncStatusChip(
                label: 'Синхронизировано',
                variant: MqChipVariant.success,
              ),
              MqSyncStatusChip(
                label: 'Ожидает отправки',
                variant: MqChipVariant.pending,
              ),
              MqSyncStatusChip(
                label: 'Конфликт',
                variant: MqChipVariant.warning,
              ),
              MqSyncStatusChip(
                label: 'Не отправлено',
                variant: MqChipVariant.error,
              ),
            ],
          ),
          const _Section('MqOfflineBanner'),
          const MqOfflineBanner(
            message: 'Нет соединения — показаны сохранённые данные',
          ),
          const _Section('Состояния экрана'),
          const SizedBox(
            height: 120,
            child: MqLoadingView(semanticLabel: 'Загрузка'),
          ),
          SizedBox(
            height: 220,
            child: MqErrorView(
              message: 'Не удалось загрузить список',
              retryLabel: 'Повторить',
              onRetry: () {},
            ),
          ),
          const SizedBox(
            height: 180,
            child: MqEmptyView(message: 'Записей пока нет'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: MqSpacing.lg, bottom: MqSpacing.sm),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
