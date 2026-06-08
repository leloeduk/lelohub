## Intégration Images - Guide Pratique

### Pour Étudiants: Approche Recommandée (Libre & Gratuit)

#### Étape 1: Images depuis URL (Plus simple, aucun code supplémentaire)

Le code supporte déjà les images depuis URLs !

**Procédure:**

1. Créez un compte gratuit sur **imgbb.com**
2. Uploadez votre image (drag & drop)
3. Cliquez "Copy Direct Link"
4. Exemple de lien: `https://i.ibb.co/abc123/image.jpg`
5. Quand vous créez un post, collez ce lien dans un champ "Image URL"
6. L'image s'affichera automatiquement dans le PostCard

**Code existant dans post_card.dart:**

```dart
if (post.imageUrl.isNotEmpty)
  Padding(
    padding: const EdgeInsets.only(bottom: 12.0),
    child: Image.network(
      post.imageUrl,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
    ),
  ),
```

#### Étape 2: Ajouter champ Image URL dans le formulaire

Modifier `home_page.dart` dans la fonction `_showPostCreateDialog`:

```dart
// Avant:
final titleController = TextEditingController();
final contentController = TextEditingController();

// Après:
final titleController = TextEditingController();
final contentController = TextEditingController();
final imageUrlController = TextEditingController();  // NOUVEAU
```

Ajouter le TextField:

```dart
const SizedBox(height: 10),
TextField(
  controller: imageUrlController,
  decoration: const InputDecoration(
    labelText: 'URL de l\'image (optionnel)',
    hintText: 'https://i.ibb.co/...',
  ),
),
```

Modifier l'événement de création:

```dart
context.read<PostBloc>().add(
  PostCreateRequested(
    titleController.text,
    contentController.text,
    userId,
    authState.user.name,
    imageUrl: imageUrlController.text,  // NOUVEAU
  ),
);
```

#### Étape 3: Mettre à jour PostCreateRequested Event

Dans `lib/features/post/presentation/bloc/post_event.dart`:

```dart
class PostCreateRequested extends PostEvent {
  final String title;
  final String content;
  final String authorId;
  final String author;
  final String imageUrl;  // NOUVEAU

  PostCreateRequested(
    this.title,
    this.content,
    this.authorId,
    this.author,
    this.imageUrl = '',  // NOUVEAU
  );
}
```

#### Étape 4: Mettre à jour PostBloc Handler

Dans `lib/features/post/presentation/bloc/post_bloc.dart`:

```dart
Future<void> _onCreateRequested(
  PostCreateRequested event,
  Emitter<PostState> emit,
) async {
  emit(PostLoading());
  try {
    final post = PostEntity(
      id: '',
      title: event.title,
      content: event.content,
      authorId: event.authorId,
      author: event.author,
      createdAt: DateTime.now(),
      imageUrl: event.imageUrl,  // NOUVEAU
    );
    await postRepository.createPost(post);
    emit(PostActionSuccess());
  } catch (e) {
    emit(PostFailure(e.toString()));
  }
}
```

#### Étape 5: Images pour Profils Utilisateurs

Même procédure pour les utilisateurs:

Dans `_showUserEditDialog` de `home_page.dart`:

```dart
final nameController = TextEditingController(text: user.name);
final ageController = TextEditingController(text: user.age);
final imageUrlController = TextEditingController(text: user.imageUrl);  // NOUVEAU

// Dans les TextField:
const SizedBox(height: 10),
TextField(
  controller: imageUrlController,
  decoration: const InputDecoration(
    labelText: 'Avatar URL (optionnel)',
  ),
),

// Lors de la sauvegarde:
user.imageUrl = imageUrlController.text;  // NOUVEAU
```

---

### Alternative: Image Picker (Avec Upload)

Si vous voulez que les utilisateurs uploadent depuis leur téléphone:

#### Installation

```yaml
# pubspec.yaml
dependencies:
  image_picker: ^1.0.0
  http: ^1.1.0
```

#### Utilisation dans home_page.dart

```dart
import 'package:image_picker/image_picker.dart';

// Dans _showPostEditDialog:
final ImagePicker picker = ImagePicker();

ElevatedButton(
  onPressed: () async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // Ici: upload vers imgbb ou autre service
      // Pour l'instant: afficher le chemin local
      print('Image sélectionnée: ${image.path}');
    }
  },
  child: const Text('Ajouter une image'),
),
```

---

### Option: Firebase Storage (Payant après 5GB)

```dart
// pubspec.yaml
dependencies:
  firebase_storage: ^11.6.0

// Dans post_service.dart
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

Future<String> uploadPostImage(File imageFile, String postId) async {
  try {
    final ref = FirebaseStorage.instance
        .ref()
        .child('posts/$postId.jpg');

    await ref.putFile(imageFile);
    return await ref.getDownloadURL();
  } catch (e) {
    throw Exception('Erreur upload: $e');
  }
}
```

---

### Option: Imgur API (Gratuit, illimité)

```dart
// pubspec.yaml
dependencies:
  dio: ^5.3.0  # Pour les requêtes HTTP

// Dans post_service.dart
import 'package:dio/dio.dart';

Future<String> uploadToImgur(File imageFile) async {
  try {
    final dio = Dio();
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(imageFile.path),
    });

    final response = await dio.post(
      'https://api.imgur.com/3/image',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Client-ID YOUR_IMGUR_CLIENT_ID',
        },
      ),
    );

    return response.data['data']['link'];
  } catch (e) {
    throw Exception('Erreur Imgur: $e');
  }
}
```

---

### Résumé Recommandé pour Étudiants

**PLUS SIMPLE:** Utilisez imgbb.com + URL manuelle

- Aucune dépendance supplémentaire
- Fonctionne immédiatement
- Code déjà supporté

**Si vous voulez Image Picker:**

- Ajoutez `image_picker` package
- Uploadez sur imgbb API
- Sauvegardez le lien retourné

**Évitez pour l'instant:**

- Firebase Storage (vous apprendrez plus tard)
- Solutions complexes

---

### Test Rapide

1. Allez sur https://imgbb.com
2. Uploadez une image
3. Copiez le lien direct
4. Créez un post et collez le lien
5. Vérifiez que l'image s'affiche
6. ✓ Ça fonctionne !
