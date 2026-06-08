import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';

abstract class UserEvent {}

class UserLoadRequested extends UserEvent {}

class UserListUpdated extends UserEvent {
  final List<UserEntity> users;

  UserListUpdated(this.users);
}

class UserUpdateRequested extends UserEvent {
  final UserEntity user;
  final String currentUserId;

  UserUpdateRequested(this.user, this.currentUserId);
}

class UserDeleteRequested extends UserEvent {
  final String uid;
  final String currentUserId;

  UserDeleteRequested(this.uid, this.currentUserId);
}

class UserImageUploadRequested extends UserEvent {
  final String uid;
  final String imagePath;
  final String currentUserId;

  UserImageUploadRequested(this.uid, this.imagePath, this.currentUserId);
}

abstract class UserState {}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final List<UserEntity> users;

  UserLoaded(this.users);
}

class UserActionSuccess extends UserState {}

class UserFailure extends UserState {
  final String message;

  UserFailure(this.message);
}

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository userRepository;
  StreamSubscription<List<UserEntity>>? _userSubscription;

  UserBloc(this.userRepository) : super(UserInitial()) {
    on<UserLoadRequested>(_onLoadRequested);
    on<UserListUpdated>(_onListUpdated);
    on<UserUpdateRequested>(_onUpdateRequested);
    on<UserDeleteRequested>(_onDeleteRequested);
    on<UserImageUploadRequested>(_onImageUploadRequested);
  }

  Future<void> _onLoadRequested(
    UserLoadRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    await _userSubscription?.cancel();
    _userSubscription = userRepository.getAllUsers().listen(
      (users) => add(UserListUpdated(users)),
      onError: (error) => emit(UserFailure(error.toString())),
    );
  }

  Future<void> _onListUpdated(
    UserListUpdated event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoaded(event.users));
  }

  Future<void> _onUpdateRequested(
    UserUpdateRequested event,
    Emitter<UserState> emit,
  ) async {
    try {
      await userRepository.updateUser(event.user, event.currentUserId);
      emit(UserActionSuccess());
    } catch (e) {
      emit(UserFailure(e.toString()));
    }
  }

  Future<void> _onDeleteRequested(
    UserDeleteRequested event,
    Emitter<UserState> emit,
  ) async {
    try {
      await userRepository.deleteUser(event.uid, event.currentUserId);
      emit(UserActionSuccess());
    } catch (e) {
      emit(UserFailure(e.toString()));
    }
  }

  Future<void> _onImageUploadRequested(
    UserImageUploadRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      await userRepository.uploadUserImage(event.uid, File(event.imagePath));
      emit(UserActionSuccess());
    } catch (e) {
      emit(UserFailure(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _userSubscription?.cancel();
    return super.close();
  }
}
