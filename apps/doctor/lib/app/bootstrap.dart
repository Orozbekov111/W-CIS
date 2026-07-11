// строгий порядок запуска: AppConfig → HydratedBloc.storage → configureDependencies(env) → Bloc.observer → notifications/deeplinks → runApp — всё в runZonedGuarded
