# Practice 13 — Where Things Go

## Level 1
lib/ already followed the feature-first layout from Practice 12, so the remaining moves were UserTile and OfflineBanner into features/users/widgets and decoupling main.dart from package:http (ApiClient now takes an optional http.Client and a token reader).

## Level 2
Before the interface, UsersModel was handed a concrete UserRepository bound to ApiClient and the disk cache. To write "NoConnection sets error" I need a repository that fails on demand, and the first line I cannot write is the arrange step: there is no way to give the model a repository that fails without a real network. Now UsersModel takes the UserRepository interface, and the test passes FakeUserRepository(fail: true).

## Level 3
Eight tests run with no network, no disk and no clock: two for User.fromJson (real JSON of user 1; a string id throws TypeError), three for UsersModel (load, NoConnection, sorted unique cities) and three for HttpUserRepository through MockClient (404, 500, SocketException).

I broke UsersModel.load on purpose: I replaced `on ApiException catch (e) { ... }` with an empty `catch (e) {}`. One test went red:

- **Test:** `UsersModel load -> NoConnection sets error`
- **Expected:** `<Instance of 'UsersFailed'>` with `error`: `<Instance of 'NoConnectionException'>`
- **Actual:** `<Instance of 'UsersLoading'>`
- **Where:** the `expect(model.state, ...)` line in `users_model_test.dart`

Read top-down: the name says which rule broke, Expected is what the rule promises, Actual is what the model did (the error was swallowed, so the state stayed on loading forever), and the last line points to the expect. I restored the model with `git restore` and all eight tests went green again.

## Level 4
I extracted UsersErrorView, UsersEmptyState, UsersList and UsersAppBarActions from users_screen.dart into features/users/widgets/. UsersScreen.build is now about 25 lines.

A widget class can be const, has its own rebuild scope, shows up by name in DevTools and can be tested alone. A _buildHeader() method can do none of that: it rebuilds together with its parent and is invisible in the widget tree.

The widget test pumps UsersScreen with a model whose repository fails: it expects the "Offline" title and the "Retry" button, taps Retry and expects a CircularProgressIndicator. I broke it on purpose by renaming the label to "Try again": the test failed with `Expected: exactly one matching candidate, Actual: Found 0 widgets with text "Retry"`. The screen changed and something noticed.

## Level 5
Planted bug: a user whose `address.geo.lat` is a number (`-37.3159`) instead of a string (`"-37.3159"`). In the app (FakeUserRepository with the planted value) the screen spun forever: the TypeError is not an ApiException, so UsersModel.load never left the loading state. The Run console did not print the exception in my setup, so I took the trace from the failing repository test, which reproduces exactly the same call:

```
Expected: throws <Instance of 'BadResponseException'>
  Actual: <Instance of 'Future<({bool fromCache, List<User> items})>'>
   Which: threw _TypeError:<type 'double' is not a subtype of type 'String' in type cast>
          stack package:where_things_go/features/users/user.dart 7:32              new Geo.fromJson
                package:where_things_go/features/users/user.dart 33:14             new Address.fromJson
                package:where_things_go/features/users/user.dart 73:22             new User.fromJson
                package:where_things_go/features/users/user_repository.dart 48:42  HttpUserRepository._fetch
                ===== asynchronous gap ===========================
                package:flutter_test/src/widget_tester.dart 507:8                  expectLater
                test\features\users\user_repository_test.dart 60:13                main.<fn>.<fn>
```

- **The message:** `type 'double' is not a subtype of type 'String' in type cast`: `lat` arrived as a double, the code claimed String.
- **My first frame:** `#0 new Geo.fromJson (package:where_things_go/features/users/user.dart:7:32)`: line 7, column 32, the `as String` cast.
- **The path:** Geo.fromJson ← Address.fromJson (33:14) ← User.fromJson (73:22) ← HttpUserRepository._fetch (user_repository.dart:48:42), then the asynchronous gap. In the app the path continues through the repository's getAll to UsersModel.load, which is where the error escaped.
- **The data that went in:** field `address.geo.lat` of user 1, a number instead of a string.

Why #0 was the right place to throw and the wrong place to fix: the cast is exactly where the contract with the server is checked, so it must fail loudly there; but the parser must not guess how to repair server data. The repository is the layer that knows it talks to a server, so it maps the TypeError to `BadResponseException('users: a field has the wrong type')` and logs the details with `log()`; the screen then shows the generic "Unexpected answer" error instead of an endless spinner.

The repository test was red while the TypeError escaped (Expected BadResponseException, Actual the TypeError above) and green after the mapping. I also added a Geo.fromJson test that documents the throw. flutter test now runs 11 tests, all green.

## Quality checklist

```
$ flutter analyze
No issues found!

$ dart format .
Formatted NN files (0 changed)

$ flutter test
+11: All tests passed!

$ bash tool/check_layers.sh
(nothing)
```