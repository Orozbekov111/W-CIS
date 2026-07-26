import 'package:design_system/design_system.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:feature_auth/src/l10n/generated/auth_localizations.dart';
import 'package:feature_auth/src/presentation/bloc/pin_setup_bloc.dart';
import 'package:feature_auth/src/presentation/widgets/pin_field.dart';
import 'package:feature_auth/src/presentation/widgets/pin_keypad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Мастер установки PIN: только вёрстка и dispatch (эталон §12.7).
/// Буфер цифр — эфемерное состояние view (секрет не живёт в Bloc-состояниях).
/// После шага done дальнейшую навигацию выполняет guard приложения.
class PinSetupView extends StatefulWidget {
  const PinSetupView({super.key});

  @override
  State<PinSetupView> createState() => _PinSetupViewState();
}

class _PinSetupViewState extends State<PinSetupView> {
  String _buffer = '';

  void _onDigit(BuildContext context, PinSetupState state, int digit) {
    if (_buffer.length >= PinCode.length) return;
    setState(() => _buffer += '$digit');
    if (_buffer.length < PinCode.length) return;
    final bloc = context.read<PinSetupBloc>();
    switch (state.step) {
      case PinSetupStep.enterPin:
        bloc.add(NewPinEntered(rawPin: _buffer));
      case PinSetupStep.confirmPin:
        bloc.add(ConfirmationEntered(rawPin: _buffer));
      case PinSetupStep.saving:
      case PinSetupStep.biometricOffer:
      case PinSetupStep.done:
        break; // клавиатура на этих шагах не показывается
    }
  }

  void _onBackspace() {
    if (_buffer.isEmpty) return;
    setState(() => _buffer = _buffer.substring(0, _buffer.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AuthLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<PinSetupBloc, PinSetupState>(
          // Любая смена шага или ошибка — ввод начинается заново.
          listenWhen: (prev, next) =>
              prev.step != next.step || prev.errorCode != next.errorCode,
          listener: (context, state) => setState(() => _buffer = ''),
          builder: (context, state) => switch (state.step) {
            PinSetupStep.enterPin ||
            PinSetupStep.confirmPin => _pinStep(context, l10n, state),
            PinSetupStep.saving => const Center(
              child: CircularProgressIndicator(),
            ),
            PinSetupStep.biometricOffer => _offerStep(context, l10n, state),
            PinSetupStep.done => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }

  Widget _pinStep(
    BuildContext context,
    AuthLocalizations l10n,
    PinSetupState state,
  ) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        state.step == PinSetupStep.enterPin
            ? l10n.setupTitleEnter
            : l10n.setupTitleConfirm,
        style: Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: MqSpacing.lg),
      PinField(
        length: PinCode.length,
        filled: _buffer.length,
        error: state.errorCode != null,
      ),
      const SizedBox(height: MqSpacing.md),
      SizedBox(
        height: MqSpacing.lg,
        child: Text(
          _errorText(l10n, state.errorCode),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: MqSpacing.lg),
      PinKeypad(
        onDigitPressed: (digit) => _onDigit(context, state, digit),
        onBackspacePressed: _onBackspace,
        backspaceLabel: l10n.keypadBackspace,
      ),
    ],
  );

  Widget _offerStep(
    BuildContext context,
    AuthLocalizations l10n,
    PinSetupState state,
  ) => Padding(
    padding: const EdgeInsets.all(MqSpacing.lg),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.fingerprint,
          size: MqSpacing.xl * 2,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: MqSpacing.lg),
        Text(
          l10n.offerTitle,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: MqSpacing.sm),
        Text(l10n.offerBody, textAlign: TextAlign.center),
        // Сбой включения биометрии не завершает мастер молча (bloc остаётся
        // на этом шаге) — пользователь видит причину и решает сам.
        SizedBox(
          height: MqSpacing.lg,
          child: Text(
            _errorText(l10n, state.errorCode),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: MqSpacing.md),
        MqButton(
          label: l10n.offerEnable,
          onPressed: () => context.read<PinSetupBloc>().add(
            const BiometricOfferAnswered(accepted: true),
          ),
        ),
        const SizedBox(height: MqSpacing.sm),
        TextButton(
          onPressed: () => context.read<PinSetupBloc>().add(
            const BiometricOfferAnswered(accepted: false),
          ),
          child: Text(l10n.offerSkip),
        ),
      ],
    ),
  );

  /// Машиночитаемый код ошибки блока → текст ARB (эталон §12.7: из блока
  /// не приходит ни одной готовой строки).
  String _errorText(AuthLocalizations l10n, String? code) => switch (code) {
    null => '',
    'pin_format' => l10n.setupErrorFormat(PinCode.length),
    'pin_trivial' => l10n.setupErrorTrivial,
    'pin_mismatch' => l10n.setupErrorMismatch,
    _ => l10n.setupErrorGeneric,
  };
}
