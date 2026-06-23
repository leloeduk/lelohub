import '../../domain/entities/user_app.dart';

abstract class UserAppEvent {}

// Chargement d'un seul profil
class LoadUserAppEvent extends UserAppEvent {
  final String userId;
  LoadUserAppEvent(this.userId);
}

// Création
class CreateUserAppEvent extends UserAppEvent {
  final UserApp userApp;
  CreateUserAppEvent(this.userApp);
}

// Mise à jour
class UpdateUserAppEvent extends UserAppEvent {
  final UserApp userApp;
  UpdateUserAppEvent(this.userApp);
}

// Suppression
class DeleteUserAppEvent extends UserAppEvent {
  final String userId;
  DeleteUserAppEvent(this.userId);
}

// Stream en temps réel (démarrage/arrêt)
class WatchUserAppEvent extends UserAppEvent {
  final String userId;
  WatchUserAppEvent(this.userId);
}

class StopWatchingUserAppEvent extends UserAppEvent {}

// Liste de tous les utilisateurs (paginée)
class LoadAllUserAppsEvent extends UserAppEvent {
  final int limit;
  LoadAllUserAppsEvent({this.limit = 50});
}

// Recherche
class SearchUserAppsEvent extends UserAppEvent {
  final String query;
  final int limit;
  SearchUserAppsEvent(this.query, {this.limit = 20});
}

// Chargement par liste d'IDs
class LoadUserAppsByIdsEvent extends UserAppEvent {
  final List<String> userIds;
  LoadUserAppsByIdsEvent(this.userIds);
}
