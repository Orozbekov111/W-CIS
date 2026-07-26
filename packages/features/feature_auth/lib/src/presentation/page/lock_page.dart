import 'package:auto_route/auto_route.dart';
import 'package:feature_auth/src/presentation/bloc/app_lock_bloc.dart';
import 'package:feature_auth/src/presentation/view/lock_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

/// Единственное место wiring экрана разблокировки (эталон §12.7):
/// bloc из DI (factory — жизнь блока = жизнь страницы), вёрстки нет.
@RoutePage()
class LockPage extends StatelessWidget {
  const LockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<AppLockBloc>()..add(const AppLockViewOpened()),
      child: const LockView(),
    );
  }
}
