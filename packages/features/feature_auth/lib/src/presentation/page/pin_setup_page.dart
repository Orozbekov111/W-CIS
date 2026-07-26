import 'package:auto_route/auto_route.dart';
import 'package:feature_auth/src/presentation/bloc/pin_setup_bloc.dart';
import 'package:feature_auth/src/presentation/view/pin_setup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

/// Единственное место wiring мастера установки PIN (эталон §12.7).
@RoutePage()
class PinSetupPage extends StatelessWidget {
  const PinSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<PinSetupBloc>()..add(const PinSetupStarted()),
      child: const PinSetupView(),
    );
  }
}
