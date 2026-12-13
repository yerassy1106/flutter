import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'users_model.dart';
import 'widgets/users_app_bar_actions.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.select<SettingsModel, String?>((s) => s.city);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: const [UsersAppBarActions()],
      ),
      body: switch (model.state) {
        UsersLoading() => const Center(child: CircularProgressIndicator()),
        UsersFailed(:final error) => UsersErrorView(
          error: error,
          onRetry: model.load,
        ),
        UsersLoaded(:final users) => UsersList(
          users: users,
          city: city,
          fromCache: model.fromCache,
          onRetry: model.load,
        ),
      },
    );
  }
}
