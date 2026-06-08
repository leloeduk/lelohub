import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lelohub/features/user/domain/entities/user_entity.dart';
import 'package:lelohub/features/user/domain/repositories/user_repository.dart';
import 'package:lelohub/features/user/presentation/bloc/user_bloc.dart';

class FakeUserRepository implements UserRepository {
  final StreamController<List<UserEntity>> _controller =
      StreamController<List<UserEntity>>.broadcast();
  bool updateThrows = false;
  bool uploadThrows = false;
  bool deleteThrows = false;
  bool updateCalled = false;
  bool uploadCalled = false;
  bool deleteCalled = false;

  @override
  Future<void> deleteUser(String uid, String currentUserId) async {
    deleteCalled = true;
    if (deleteThrows) {
      throw Exception('delete failed');
    }
  }

  @override
  Future<String> uploadUserImage(String uid, File imageFile) async {
    uploadCalled = true;
    if (uploadThrows) {
      throw Exception('upload failed');
    }
    return 'https://fake.storage/$uid/profile.jpg';
  }

  @override
  Stream<List<UserEntity>> getAllUsers() => _controller.stream;

  @override
  Future<void> updateUser(UserEntity user, String currentUserId) async {
    updateCalled = true;
    if (updateThrows) {
      throw Exception('update failed');
    }
  }

  void addUsers(List<UserEntity> users) {
    _controller.add(users);
  }

  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  group('UserBloc', () {
    test('loads users from repository stream', () async {
      final repository = FakeUserRepository();
      final bloc = UserBloc(repository);
      final expectedUsers = [
        UserEntity(
          uid: 'user1',
          name: 'User One',
          email: 'one@example.com',
          age: '30',
          imageUrl: '',
        ),
      ];

      final future = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<UserLoading>(),
          predicate<UserState>((state) {
            return state is UserLoaded && state.users == expectedUsers;
          }),
        ]),
      );

      bloc.add(UserLoadRequested());
      await Future<void>.delayed(Duration.zero);
      repository.addUsers(expectedUsers);
      await future;
      await bloc.close();
      await repository.close();
    });

    test('emits UserActionSuccess on successful update', () async {
      final repository = FakeUserRepository();
      final bloc = UserBloc(repository);
      final user = UserEntity(
        uid: 'user1',
        name: 'User One',
        email: 'one@example.com',
        age: '30',
        imageUrl: '',
      );

      final future = expectLater(
        bloc.stream,
        emitsInOrder([isA<UserActionSuccess>()]),
      );

      bloc.add(UserUpdateRequested(user, 'user1'));
      await future;
      expect(repository.updateCalled, isTrue);
      await bloc.close();
      await repository.close();
    });

    test('emits UserFailure on update failure', () async {
      final repository = FakeUserRepository();
      repository.updateThrows = true;
      final bloc = UserBloc(repository);
      final user = UserEntity(
        uid: 'user1',
        name: 'User One',
        email: 'one@example.com',
        age: '30',
        imageUrl: '',
      );

      final future = expectLater(
        bloc.stream,
        emitsInOrder([isA<UserFailure>()]),
      );

      bloc.add(UserUpdateRequested(user, 'user1'));
      await future;
      await bloc.close();
      await repository.close();
    });

    test('emits UserActionSuccess on image upload', () async {
      final repository = FakeUserRepository();
      final bloc = UserBloc(repository);

      final future = expectLater(
        bloc.stream,
        emitsInOrder([isA<UserLoading>(), isA<UserActionSuccess>()]),
      );

      bloc.add(UserImageUploadRequested('user1', 'fake_path', 'user1'));
      await future;
      expect(repository.uploadCalled, isTrue);
      await bloc.close();
      await repository.close();
    });

    test('emits UserFailure on image upload failure', () async {
      final repository = FakeUserRepository();
      repository.uploadThrows = true;
      final bloc = UserBloc(repository);

      final future = expectLater(
        bloc.stream,
        emitsInOrder([isA<UserLoading>(), isA<UserFailure>()]),
      );

      bloc.add(UserImageUploadRequested('user1', 'fake_path', 'user1'));
      await future;
      await bloc.close();
      await repository.close();
    });

    test('calls deleteUser on successful delete', () async {
      final repository = FakeUserRepository();
      final bloc = UserBloc(repository);

      bloc.add(UserDeleteRequested('user1', 'user1'));
      await Future<void>.delayed(Duration.zero);

      expect(repository.deleteCalled, isTrue);
      await bloc.close();
      await repository.close();
    });

    test('emits UserFailure when delete fails', () async {
      final repository = FakeUserRepository();
      repository.deleteThrows = true;
      final bloc = UserBloc(repository);

      final future = expectLater(
        bloc.stream,
        emitsInOrder([isA<UserFailure>()]),
      );

      bloc.add(UserDeleteRequested('user1', 'user1'));
      await future;
      await bloc.close();
      await repository.close();
    });
  });
}
