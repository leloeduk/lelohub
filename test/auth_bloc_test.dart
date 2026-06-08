// import 'dart:async';

// import 'package:flutter_test/flutter_test.dart';
// import 'package:lelohub/features/auth/domain/entities/auth_user.dart';
// import 'package:lelohub/features/auth/domain/repositories/auth_repository.dart';
// import 'package:lelohub/features/auth/presentation/bloc/auth_bloc.dart';
// import 'package:lelohub/features/auth/presentation/bloc/auth_event.dart';
// import 'package:lelohub/features/auth/presentation/bloc/auth_state.dart';

// class FakeAuthRepository implements AuthRepository {
//   final StreamController<AuthUser?> _controller =
//       StreamController<AuthUser?>.broadcast();
//   bool loginThrows = false;
//   bool signupThrows = false;
//   bool logoutThrows = false;
//   bool googleThrows = false;
//   bool loginCalled = false;
//   bool signupCalled = false;
//   bool logoutCalled = false;
//   bool googleCalled = false;

//   @override
//   Future<void> login(String email, String password) async {
//     loginCalled = true;
//     if (loginThrows) {
//       throw Exception('login failed');
//     }
//   }

//   @override
//   Stream<AuthUser?> authStateChanges() => _controller.stream;

//   @override
//   Future<void> logout() async {
//     logoutCalled = true;
//     if (logoutThrows) {
//       throw Exception('logout failed');
//     }
//   }

//   @override
//   Future<void> signInWithGoogle() async {
//     googleCalled = true;
//     if (googleThrows) {
//       throw Exception('google failed');
//     }
//   }

//   @override
//   Future<void> signup(String name, String email, String password) async {
//     signupCalled = true;
//     if (signupThrows) {
//       throw Exception('signup failed');
//     }
//   }

//   void addAuthState(AuthUser? user) {
//     _controller.add(user);
//   }

//   Future<void> close() async {
//     await _controller.close();
//   }
  
//   @override
//   Future<AuthUser?> getCurrentUser() {
//     // TODO: implement getCurrentUser
//     throw UnimplementedError();
//   }
  
//   @override
//   Future<void> signIn(String email, String password) {
//     // TODO: implement signIn
//     throw UnimplementedError();
//   }
  
//   @override
//   Future<void> signOut() {
//     // TODO: implement signOut
//     throw UnimplementedError();
//   }
  
//   @override
//   Future<void> signUp(String email, String password, String name) {
//     // TODO: implement signUp
//     throw UnimplementedError();
//   }
// }

// void main() {
//   group('AuthBloc', () {
//     test('emits AuthUnauthenticated when auth state becomes null', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthUnauthenticated>()]),
//       );

//       repository.addAuthState(null);
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthAuthenticated when user state changes', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);
//       final user = AuthUser(
//         uid: 'user1',
//         name: 'User One',
//         email: 'one@example.com',
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthAuthenticated>()]),
//       );

//       repository.addAuthState(user);
//       await future;
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthFailure when login fails', () async {
//       final repository = FakeAuthRepository();
//       repository.loginThrows = true;
//       final bloc = AuthBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
//       );

//       bloc.add(AuthLoginRequested('email', 'password'));
//       await future;
//       expect(repository.loginCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthAuthenticated when login succeeds', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);
//       final user = AuthUser(
//         uid: 'user1',
//         name: 'User One',
//         email: 'one@example.com',
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
//       );

//       bloc.add(AuthLoginRequested('email', 'password'));
//       await Future<void>.delayed(Duration.zero);
//       repository.addAuthState(user);
//       await future;
//       expect(repository.loginCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthAuthenticated when signup succeeds', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);
//       final user = AuthUser(
//         uid: 'user1',
//         name: 'User One',
//         email: 'one@example.com',
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
//       );

//       bloc.add(AuthSignupRequested('User One', 'one@example.com', 'password'));
//       await Future<void>.delayed(Duration.zero);
//       repository.addAuthState(user);
//       await future;
//       expect(repository.signupCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthUnauthenticated when logout succeeds', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);
//       final user = AuthUser(
//         uid: 'user1',
//         name: 'User One',
//         email: 'one@example.com',
//       );

//       repository.addAuthState(user);
//       await Future<void>.delayed(Duration.zero);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthUnauthenticated>()]),
//       );

//       bloc.add(AuthLogoutRequested());
//       await Future<void>.delayed(Duration.zero);
//       repository.addAuthState(null);
//       await future;
//       expect(repository.logoutCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthAuthenticated when google sign in succeeds', () async {
//       final repository = FakeAuthRepository();
//       final bloc = AuthBloc(repository);
//       final user = AuthUser(
//         uid: 'user1',
//         name: 'User One',
//         email: 'one@example.com',
//       );

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
//       );

//       bloc.add(AuthGoogleSignInRequested());
//       await Future<void>.delayed(Duration.zero);
//       repository.addAuthState(user);
//       await future;
//       expect(repository.googleCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });

//     test('emits AuthFailure when signup fails', () async {
//       final repository = FakeAuthRepository();
//       repository.signupThrows = true;
//       final bloc = AuthBloc(repository);

//       final future = expectLater(
//         bloc.stream,
//         emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
//       );

//       bloc.add(AuthSignupRequested('User One', 'one@example.com', 'password'));
//       await future;
//       expect(repository.signupCalled, isTrue);
//       await bloc.close();
//       await repository.close();
//     });
//   });
// }
