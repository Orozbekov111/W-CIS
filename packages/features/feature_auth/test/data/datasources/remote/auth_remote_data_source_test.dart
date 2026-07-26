// тест remote datasource на fake-адаптере Dio: маппинг ответов и ошибок в AppException
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AuthRemoteDataSource: сценарии среза гос-SSO',
    () {},
    skip: 'Срез гос-SSO: наполняется после подписания BACKEND_CONTRACT '
        '(узел 03 атласа). Каркас теста — часть анатомии фичи (§16).',
  );
}
