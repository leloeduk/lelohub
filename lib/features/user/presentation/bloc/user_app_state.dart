import '../../domain/entities/user_app.dart';

abstract class UserAppState {}

class UserAppInitialState extends UserAppState {}

// États pour un seul profil
class UserAppLoadingState extends UserAppState {}

class UserAppLoadedState extends UserAppState {
  final UserApp userApp;
  UserAppLoadedState(this.userApp);
}

class UserAppNotFoundState extends UserAppState {}

// États pour les listes
class UserAppListLoadingState extends UserAppState {}

class UserAppListLoadedState extends UserAppState {
  final List<UserApp> users;
  UserAppListLoadedState(this.users);
}

// État pour la recherche
class UserAppSearchLoadedState extends UserAppState {
  final List<UserApp> results;
  final String query;
  UserAppSearchLoadedState(this.results, this.query);
}

// États génériques
class UserAppOperationSuccessState extends UserAppState {
  final String message;
  UserAppOperationSuccessState(this.message);
}

class UserAppErrorState extends UserAppState {
  final String error;
  UserAppErrorState(this.error);
}
