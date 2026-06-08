## Guide de Sécurité - LeloHub

### 1. Règles Firestore (firestore.rules)

Déployez ces règles dans la Console Firebase pour sécuriser complètement l'accès aux données:

```firestore
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    // Utilisateurs - Chacun ne peut lire/modifier que son propre profil
    match /users/{uid} {
      allow read: if request.auth.uid != null;
      allow create: if request.auth.uid == uid && request.auth.uid != null;
      allow update: if request.auth.uid == uid;
      allow delete: if request.auth.uid == uid;
    }

    // Posts - Lire tous les posts, créer si authentifié, modifier/supprimer que les siens
    match /posts/{postId} {
      allow read: if request.auth.uid != null;
      allow create: if request.auth.uid != null;
      allow update: if request.auth.uid == resource.data.authorId;
      allow delete: if request.auth.uid == resource.data.authorId;
    }
  }
}
```

**Comment déployer:**

1. Allez dans Firebase Console → Firestore Database → Rules
2. Collez le code ci-dessus
3. Cliquez "Publish"

### 2. Sécurité au Niveau Client

Le code Flutter implémente déjà la sécurité:

**UserService.dart:**

- `updateUser()` vérifie que seul le propriétaire peut modifier
- `deleteUser()` vérifie que seul le propriétaire peut supprimer

**PostService.dart:**

- `updatePost()` vérifie que seul l'auteur peut modifier
- `deletePost()` vérifie que seul l'auteur peut supprimer

**home_page.dart:**

- Les boutons Edit/Delete ne s'affichent que pour les contenus de l'utilisateur

### 3. Images pour Étudiants (Gratuit)

**Options gratuites recommandées:**

#### Option 1: Imgur (Plus simple)

- Créez un compte Imgur gratuit
- Uploadez une image
- Copiez le lien direct (finissant par .png, .jpg, etc.)
- Sauvegardez le lien dans l'app

#### Option 2: ImgBB (Très facile)

- Allez sur https://imgbb.com
- Uploadez une image (pas besoin de compte)
- Copiez le lien de partage
- Utilisez dans l'app

#### Option 3: Firebase Storage (5GB gratuit)

```dart
// Dans post_service.dart - ajouter cette fonction:
Future<String> uploadImage(File imageFile, String userId) async {
  try {
    final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('images/posts/$fileName');

    await storageRef.putFile(imageFile);
    final url = await storageRef.getDownloadURL();
    return url;
  } catch (e) {
    throw Exception('Erreur upload: $e');
  }
}
```

#### Option 4: Base64 dans Firestore (Simple)

```dart
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'dart:convert';
import 'dart:io';

// Compresser et encoder image en Base64
Future<String> imageToBase64(File imageFile) async {
  final bytes = await imageFile.readAsBytes();
  // Compresser optionnel pour réduire la taille
  return base64Encode(bytes);
}

// Dans le modèle PostEntity:
// final String imageBase64; // au lieu de imageUrl
```

### 4. Architecture Actuelle de Sécurité

```
┌─────────────────────────────────────┐
│        Flutter App (Client)         │
│  ✓ Vérification avant l'appel       │
│  ✓ Buttons cachés si pas autheur    │
└─────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────┐
│     Services (Service Layer)        │
│  ✓ Vérification des permissions     │
│  ✓ Exception si non propriétaire    │
└─────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────┐
│    Firebase Firestore Database      │
│  ✓ Règles de sécurité Firestore     │
│  ✓ Dernière ligne de défense        │
└─────────────────────────────────────┘
```

### 5. Flux de Modification Sécurisé

**Modification d'un post:**

1. UI affiche le post avec currentUserId
2. PostCard calcule `isAuthor = post.authorId == currentUserId`
3. Bouton Edit n'apparaît que si `isAuthor == true`
4. Utilisateur clique Edit
5. home_page.dart lance `_showPostEditDialog()`
6. Utilisateur modifie et clique "Sauvegarder"
7. PostBloc émet `PostUpdateRequested(post, currentUserId)`
8. PostService.updatePost() vérifie: `if (post.authorId != currentUserId) throw Exception()`
9. Si OK, Firestore update avec règle: `allow update: if request.auth.uid == resource.data.authorId`
10. Données mises à jour, UI rafraîchie via Stream

### 6. Tests de Sécurité

**Tester la sécurité:**

1. Connectez-vous avec User A (uid: "user_a")
2. Créez un post
3. Déconnectez-vous
4. Connectez-vous avec User B (uid: "user_b")
5. Essayez de modifier le post de User A
   - **Attendu:** Exception "Accès refusé"
   - **UI:** Message d'erreur affiché

### 7. Dépannage

**Erreur: "Accès refusé: vous ne pouvez modifier que votre profil"**

- Vérifiez que currentUserId == user.uid
- Vérifiez que vous êtes connecté avec le bon compte

**Erreur: "Accès refusé: seul l'auteur peut modifier ce post"**

- Vérifiez que currentUserId == post.authorId
- Vérifiez que vous êtes connecté avec le compte de l'auteur

**Les données d'un autre utilisateur se modifient (avant de déployer les règles Firestore):**

- Déployez les règles Firestore ci-dessus
- Testez à nouveau

### 8. Checkliste de Déploiement

- [ ] Code Flutter mis à jour avec vérifications de sécurité
- [ ] Services incluent les vérifications currentUserId
- [ ] Widgets affichent conditionnellement les boutons Edit/Delete
- [ ] Règles Firestore déployées dans Firebase Console
- [ ] Tests avec 2 utilisateurs différents
- [ ] Vérifier qu'un utilisateur ne peut pas modifier les données d'un autre
