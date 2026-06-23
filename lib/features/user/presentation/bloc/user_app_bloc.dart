import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_app.dart';
import '../../domain/repositories/user_app_repository.dart';
import 'user_app_event.dart';
import 'user_app_state.dart';

class UserAppBloc extends Bloc<UserAppEvent, UserAppState> {
  final UserRepository userRepository;
  StreamSubscription<UserApp?>? _userStreamSubscription;

  UserAppBloc(this.userRepository) : super(UserAppInitialState()) {
    // Chargement unique
    on<LoadUserAppEvent>(_onLoadUserApp);
    on<CreateUserAppEvent>(_onCreateUserApp);
    on<UpdateUserAppEvent>(_onUpdateUserApp);
    on<DeleteUserAppEvent>(_onDeleteUserApp);
    // Stream temps réel
    on<WatchUserAppEvent>(_onWatchUserApp);
    on<StopWatchingUserAppEvent>(_onStopWatchingUserApp);
    // Listes et recherche
    on<LoadAllUserAppsEvent>(_onLoadAllUserApps);
    on<SearchUserAppsEvent>(_onSearchUserApps);
    on<LoadUserAppsByIdsEvent>(_onLoadUserAppsByIds);
  }

  // Chargement unique d'un profil
  Future<void> _onLoadUserApp(
    LoadUserAppEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppLoadingState());
    try {
      final userApp = await userRepository.getUserApp(event.userId);
      if (userApp != null) {
        emit(UserAppLoadedState(userApp));
      } else {
        emit(UserAppNotFoundState());
      }
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Création d'un profil
  Future<void> _onCreateUserApp(
    CreateUserAppEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppLoadingState());
    try {
      await userRepository.createUserApp(event.userApp);
      emit(UserAppOperationSuccessState('Profil créé avec succès'));
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Mise à jour
  Future<void> _onUpdateUserApp(
    UpdateUserAppEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppLoadingState());

    try {
      await userRepository.updateUserApp(event.userApp);

      final updatedUser = await userRepository.getUserApp(event.userApp.userId);

      if (updatedUser != null) {
        emit(UserAppLoadedState(updatedUser));
      } else {
        emit(UserAppNotFoundState());
      }
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Suppression
  Future<void> _onDeleteUserApp(
    DeleteUserAppEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppLoadingState());
    try {
      await userRepository.deleteUserApp(event.userId);
      emit(UserAppOperationSuccessState('Profil supprimé'));
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Démarrage du stream temps réel
  Future<void> _onWatchUserApp(
    WatchUserAppEvent event,
    Emitter<UserAppState> emit,
  ) async {
    // Annule l'ancien stream s'il existe
    await _userStreamSubscription?.cancel();
    emit(UserAppLoadingState());
    _userStreamSubscription = userRepository.watchUserApp(event.userId).listen((
      userApp,
    ) {
      if (userApp != null) {
        add(
          LoadUserAppEvent(event.userId),
        ); // ou émet directement un état personnalisé
      } else {
        add(StopWatchingUserAppEvent());
      }
    }, onError: (error) => add(LoadUserAppEvent(error.toString())));
    // Optionnel : attendre la première valeur
    final initial = await userRepository.getUserApp(event.userId);
    if (initial != null) {
      emit(UserAppLoadedState(initial));
    }
  }

  void _onStopWatchingUserApp(
    StopWatchingUserAppEvent event,
    Emitter<UserAppState> emit,
  ) {
    _userStreamSubscription?.cancel();
    _userStreamSubscription = null;
    emit(UserAppInitialState());
  }

  // Liste paginée de tous les utilisateurs
  Future<void> _onLoadAllUserApps(
    LoadAllUserAppsEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppListLoadingState());
    try {
      final users = await userRepository.getAllUserApps(limit: event.limit);
      emit(UserAppListLoadedState(users));
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Recherche
  Future<void> _onSearchUserApps(
    SearchUserAppsEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppListLoadingState());
    try {
      final results = await userRepository.searchUserApps(
        event.query,
        limit: event.limit,
      );
      emit(UserAppSearchLoadedState(results, event.query));
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  // Chargement par plusieurs IDs
  Future<void> _onLoadUserAppsByIds(
    LoadUserAppsByIdsEvent event,
    Emitter<UserAppState> emit,
  ) async {
    emit(UserAppListLoadingState());
    try {
      final users = await userRepository.getUserAppsByIds(event.userIds);
      emit(UserAppListLoadedState(users));
    } catch (e) {
      emit(UserAppErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _userStreamSubscription?.cancel();
    return super.close();
  }
}
