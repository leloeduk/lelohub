// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:image_picker/image_picker.dart';

// class PostImageService {
//   final FirebaseStorage _storage = FirebaseStorage.instance;
//   final ImagePicker _picker = ImagePicker();

//   /// Permet à l'utilisateur de sélectionner une image depuis la galerie
//   Future<XFile?> pickImage() async {
//     return await _picker.pickImage(
//       source: ImageSource.gallery,
//       maxWidth: 1024,
//       maxHeight: 1024,
//       imageQuality: 80,
//     );
//   }

//   /// Upload l'image sélectionnée vers Firebase Storage et retourne l'URL
//   Future<String?> uploadImage(XFile image, {required String postId}) async {
//     try {
//       final ref = _storage.ref().child('post_images/$postId.jpg');
//       final uploadTask = await ref.putData(
//         await image.readAsBytes(),
//         SettableMetadata(contentType: 'image/jpeg'),
//       );
//       final url = await uploadTask.ref.getDownloadURL();
//       return url;
//     } catch (e) {
//       return null;
//     }
//   }

//   /// Supprime l'image associée à un post
//   Future<void> deleteImage(String postId) async {
//     try {
//       final ref = _storage.ref().child('post_images/$postId.jpg');
//       await ref.delete();
//     } catch (e) {
//       // Ignorer si l'image n'existe pas
//     }
//   }
// }
