import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

HttpUserRepository _repoWith(MockClientHandler handler) =>
    HttpUserRepository(ApiClient(client: MockClient(handler)), UsersCache());

Map<String, dynamic> _userJson({required Object lat}) => {
  'id': 1,
  'name': 'Leanne Graham',
  'username': 'Bret',
  'email': 'Sincere@april.biz',
  'phone': '1-770-736-0988',
  'website': 'hildegard.org',
  'address': {
    'street': 'Kulas Light',
    'suite': 'Apt. 556',
    'city': 'Gwenborough',
    'zipcode': '92998-3874',
    'geo': {'lat': lat, 'lng': '81.1496'},
  },
};

void main() {
  group('HttpUserRepository', () {
    test('404 -> NotFoundException', () async {
      final repo = _repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () async {
      final repo = _repoWith((_) async => http.Response('boom', 500));

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException -> NoConnectionException', () async {
      final repo = _repoWith((_) async => throw const SocketException('down'));

      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('lat as a number -> BadResponseException, not a crash', () async {
      final body = jsonEncode([_userJson(lat: -37.3159)]);
      final repo = _repoWith((_) async => http.Response(body, 200));

      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });
}
