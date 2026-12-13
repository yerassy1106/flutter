import 'package:flutter/material.dart';

import '../user.dart';
import 'offline_banner.dart';
import 'user_tile.dart';
import 'users_empty_state.dart';

class UsersList extends StatelessWidget {
  const UsersList({
    super.key,
    required this.users,
    required this.city,
    required this.fromCache,
    required this.onRetry,
  });

  final List<User> users;
  final String? city;
  final bool fromCache;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final u in users)
        if (city == null || u.address.city == city) u,
    ];

    return Column(
      children: [
        if (fromCache) OfflineBanner(onRetry: onRetry),
        Expanded(
          child: shown.isEmpty
              ? const UsersEmptyState()
              : ListView.separated(
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => UserTile(user: shown[i]),
                ),
        ),
      ],
    );
  }
}
