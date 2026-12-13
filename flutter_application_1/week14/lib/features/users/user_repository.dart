import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);
  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      try {
        await _cache.save(fresh);
      } catch (_) {}
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async =>
      _parseUser(await _api.getJson('/users/$id'));

  @override
  Future<User> create(User draft) async =>
      _parseUser(await _api.postJson('/users', draft.toJson()));

  Future<List<User>> _fetch() async {
    final json = await _api.getJson('/users');
    if (json is! List) throw const BadResponseException();
    try {
      return [for (final e in json) User.fromJson(e as Map<String, dynamic>)];
    } on TypeError catch (e) {
      throw _bad(e);
    } on FormatException catch (e) {
      throw _bad(e);
    }
  }

  User _parseUser(Object? json) {
    try {
      return User.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw _bad(e);
    } on FormatException catch (e) {
      throw _bad(e);
    }
  }

  BadResponseException _bad(Object e) {
    log('Bad users payload: $e', name: 'HttpUserRepository');
    return const BadResponseException('users: a field has the wrong type');
  }
}
