import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:feature_auth/src/l10n/generated/auth_localizations.dart';
import 'package:feature_auth/src/presentation/bloc/app_lock_bloc.dart';
import 'package:feature_auth/src/presentation/widgets/biometric_button.dart';
import 'package:feature_auth/src/presentation/widgets/pin_field.dart';
import 'package:feature_auth/src/presentation/widgets/pin_keypad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foundation/foundation.dart';

/// Экран разблокировки: только вёрстка и dispatch (эталон §12.7).
/// Буфер введённых цифр — эфемерное состояние view: в bloc уходит только
/// собранный ввод, секрет не попадает в состояния/логи (эталон §15).
/// Уход с экрана после разблокировки — забота guard-а приложения
/// (reevaluateListenable на стриме статуса), не этого view.
class LockView extends StatefulWidget {
  const LockView({super.key});

  @override
  State<LockView> createState() => _LockViewState();
}

class _LockViewState extends State<LockView> {
  String _buffer = '';

  // Обратный отсчёт локаута — забота view: bloc хранит факт (LockedOutFailure
  // с retryAfter), тикать состояниями каждую секунду — не его работа. Источник
  // истины — репозиторий: ранняя попытка вернёт свежий LockedOutFailure.
  Timer? _lockoutTimer;
  Duration _lockoutLeft = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Экран мог пересоздаться посреди локаута — state уже lockedOut и
    // listener не сработает: отсчёт стартует и от начального состояния.
    // retryAfter на пересоздании консервативен (полный срок); истину всё
    // равно держит репозиторий — ранняя попытка вернёт свежий срок.
    final failure = context.read<AppLockBloc>().state.failure;
    if (failure is LockedOutFailure) _startLockoutCountdown(failure.retryAfter);
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _startLockoutCountdown(Duration retryAfter) {
    _lockoutTimer?.cancel();
    _lockoutLeft = retryAfter;
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _lockoutLeft -= const Duration(seconds: 1);
        if (_lockoutLeft <= Duration.zero) {
          _lockoutLeft = Duration.zero;
          timer.cancel();
        }
      });
    });
  }

  void _onDigit(BuildContext context, int digit) {
    if (_buffer.length >= PinCode.length) return;
    setState(() => _buffer += '$digit');
    if (_buffer.length == PinCode.length) {
      context.read<AppLockBloc>().add(PinSubmitted(rawPin: _buffer));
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
        child: BlocConsumer<AppLockBloc, AppLockState>(
          // Ошибка проверки — ввод начинается заново: буфер чистится.
          listenWhen: (prev, next) =>
              prev.failure != next.failure && next.failure != null,
          listener: (context, state) {
            setState(() => _buffer = '');
            final failure = state.failure;
            if (failure is LockedOutFailure) {
              _startLockoutCountdown(failure.retryAfter);
            }
          },
          builder: (context, state) {
            final checking = state.phase == AppLockPhase.checking;
            // Локаут «отпускает» ввод по концу отсчёта — фаза в bloc не
            // меняется, финальную проверку всё равно делает репозиторий.
            final lockedOut = state.phase == AppLockPhase.lockedOut &&
                _lockoutLeft > Duration.zero;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  l10n.lockTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: MqSpacing.lg),
                PinField(
                  length: PinCode.length,
                  filled: _buffer.length,
                  error: state.failure != null,
                ),
                const SizedBox(height: MqSpacing.md),
                SizedBox(
                  height: MqSpacing.lg,
                  child: Text(
                    _failureText(l10n, state.failure),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: MqSpacing.lg),
                PinKeypad(
                  onDigitPressed: (digit) => _onDigit(context, digit),
                  onBackspacePressed: _onBackspace,
                  backspaceLabel: l10n.keypadBackspace,
                  enabled: !checking && !lockedOut,
                  leading: state.biometricVisible
                      ? BiometricButton(
                          kind: state.support?.primaryKind,
                          label: _biometricLabel(
                            l10n,
                            state.support?.primaryKind,
                          ),
                          onPressed: checking
                              ? null
                              : () => context.read<AppLockBloc>().add(
                                  BiometricPressed(
                                    localizedReason: l10n.lockBiometricReason,
                                  ),
                                ),
                        )
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Доменный отказ → текст ARB. Sealed LockFailure матчится исчерпывающе;
  /// технические Failure (Storage и т.п.) — общий текст.
  String _failureText(AuthLocalizations l10n, Failure? failure) =>
      switch (failure) {
        null => '',
        WrongPinFailure(:final attemptsLeft) => l10n.lockErrorWrongPin(
          attemptsLeft,
        ),
        // Живой отсчёт из таймера view; по нулю текст гаснет — ввод открыт.
        LockedOutFailure() => _lockoutLeft > Duration.zero
            ? l10n.lockErrorLockedOut(_lockoutLeft.inSeconds)
            : '',
        BiometricUnavailableFailure() => l10n.lockErrorBiometricUnavailable,
        BiometricDismissedFailure() => l10n.lockErrorBiometricDismissed,
        PinNotConfiguredFailure() || Failure() => l10n.lockErrorGeneric,
      };

  /// Вид биометрии влияет только на подпись и иконку (ADR-013).
  String _biometricLabel(AuthLocalizations l10n, BiometricKind? kind) =>
      switch (kind) {
        BiometricKind.face => l10n.lockBiometricFace,
        BiometricKind.fingerprint => l10n.lockBiometricFingerprint,
        BiometricKind.iris => l10n.lockBiometricIris,
        null => l10n.lockBiometricButton,
      };
}
