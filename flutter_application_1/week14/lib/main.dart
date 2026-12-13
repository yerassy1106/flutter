import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/profile/profile_model.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final savedAvatar = await prefs.getString('avatarPath');
  final avatar = savedAvatar != null && File(savedAvatar).existsSync()
      ? savedAvatar
      : null;
  // The developer host exists only in debug builds.
  final devHost = kDebugMode ? await prefs.getString('devHost') : null;
  const store = SecureStore();
  final token = await store.readToken();
  final api = ApiClient(host: devHost ?? Env.host, readToken: store.readToken);

  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(api, UsersCache());

  runApp(
    MultiProvider(
      providers: [
        Provider<SecureStore>.value(value: store),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, city: city, devHost: devHost),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        ChangeNotifierProvider(
          create: (_) => ProfileModel(prefs, avatarPath: avatar),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}
