/// Окружение сборки (эталон §6.7): единый источник для AppConfig приложений и dio_factory.
enum Env {
  dev,
  staging,
  prod;

  bool get isProd => this == prod;
}
