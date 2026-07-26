// тест маппера пользователя
import 'package:test/test.dart';

void main() {
  test(
    'UserMapper: сценарии среза гос-SSO',
    () {},
    skip: 'Срез гос-SSO: наполняется после подписания BACKEND_CONTRACT '
        '(узел 03 атласа). Каркас теста — часть анатомии фичи (§16).',
  );
}
