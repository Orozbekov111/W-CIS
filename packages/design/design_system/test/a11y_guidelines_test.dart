import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Доступность проверяет CI, а не глаз (эталон §19): тап-цели ≥ 48dp,
/// подписанные интерактивные элементы, контраст текста — на каждый виджет пакета.
void main() {
  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  Future<void> expectGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('MqButton проходит все guideline', (tester) async {
    await tester.pumpWidget(
      host(MqButton(label: 'Записаться', onPressed: () {})),
    );
    await expectGuidelines(tester);
  });

  testWidgets('MqTextField проходит все guideline', (tester) async {
    await tester.pumpWidget(host(const MqTextField(label: 'ИНН')));
    await expectGuidelines(tester);
  });

  testWidgets('MqSyncStatusChip: контраст всех вариантов в light и dark', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Wrap(
              children: [
                MqSyncStatusChip(
                  label: 'Синхронизировано',
                  variant: MqChipVariant.success,
                ),
                MqSyncStatusChip(
                  label: 'Ожидает',
                  variant: MqChipVariant.pending,
                ),
                MqSyncStatusChip(
                  label: 'Конфликт',
                  variant: MqChipVariant.warning,
                ),
                MqSyncStatusChip(label: 'Ошибка', variant: MqChipVariant.error),
              ],
            ),
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
  });

  testWidgets('MqErrorView: кнопка повтора — полноценная тап-цель', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        MqErrorView(
          message: 'Ошибка загрузки',
          retryLabel: 'Повторить',
          onRetry: () {},
        ),
      ),
    );
    await expectGuidelines(tester);
  });

  testWidgets('MqOfflineBanner: контраст текста', (tester) async {
    await tester.pumpWidget(
      host(const MqOfflineBanner(message: 'Нет соединения')),
    );
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
