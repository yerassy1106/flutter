import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load -> items from the repository', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(
        model.state,
        isA<UsersLoaded>().having((s) => s.users, 'users', hasLength(2)),
      );
      expect(model.fromCache, isFalse);
    });

    test('load -> NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(
        model.state,
        isA<UsersFailed>().having(
          (s) => s.error,
          'error',
          isA<NoConnectionException>(),
        ),
      );
    });

    test('cities are unique and sorted', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();

      expect(model.cities, ['Gwenborough', 'Wisokyburgh']);
    });
  });
}
