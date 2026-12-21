import 'package:daily_task_ai/domain/entities/app_user.dart';
import 'package:daily_task_ai/domain/usecases/sign_in_with_apple.dart';
import 'package:daily_task_ai/domain/usecases/sign_in_with_email.dart';
import 'package:daily_task_ai/domain/usecases/sign_in_with_google.dart';
import 'package:daily_task_ai/domain/usecases/sign_out.dart';
import 'package:daily_task_ai/domain/usecases/sign_up_with_email.dart';
import 'package:daily_task_ai/domain/usecases/watch_auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository();
  });

  test('SignInWithEmail returns the authenticated user', () async {
    final useCase = SignInWithEmail(repository);
    final user = await useCase(email: 'a@b.com', password: 'secret1');
    expect(
      user,
      const AppUser(id: 'user-1', email: 'a@b.com', displayName: 'Test'),
    );
    expect(repository.currentUser, user);
  });

  test('SignUpWithEmail delegates to the repository', () async {
    final useCase = SignUpWithEmail(repository);
    final user = await useCase(email: 'new@b.com', password: 'secret1');
    expect(user.email, 'new@b.com');
  });

  test('SignInWithGoogle returns a Google user', () async {
    final user = await SignInWithGoogle(repository)();
    expect(user.id, 'google-1');
  });

  test('SignInWithApple returns an Apple user', () async {
    final user = await SignInWithApple(repository)();
    expect(user.id, 'apple-1');
  });

  test('SignOut clears the session', () async {
    await SignInWithEmail(repository)(email: 'a@b.com', password: 'secret1');
    await SignOut(repository)();
    expect(repository.currentUser, isNull);
  });

  test('WatchAuthState emits the current user then updates', () async {
    final events = <AppUser?>[];
    final sub = WatchAuthState(repository)().listen(events.add);
    await Future<void>.delayed(Duration.zero);
    expect(events.single, isNull);

    await SignInWithEmail(repository)(email: 'a@b.com', password: 'secret1');
    await Future<void>.delayed(Duration.zero);
    expect(
      events.last,
      const AppUser(id: 'user-1', email: 'a@b.com', displayName: 'Test'),
    );
    await sub.cancel();
  });
}
