// import 'package:flutter/material.dart';

// import '../../domain/entities/user_app.dart';

// class UserTile extends StatelessWidget {
//   final UserEntity user;
//   final String currentUserId;
//   final Function(UserEntity) onEdit;
//   final Function(String) onDelete;

//   const UserTile({
//     super.key,
//     required this.user,
//     required this.currentUserId,
//     required this.onEdit,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final canEdit = user.uid == currentUserId;

//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//         child: Row(
//           children: [
//             CircleAvatar(
//               radius: 28,
//               backgroundImage: user.imageUrl.isNotEmpty
//                   ? NetworkImage(user.imageUrl)
//                   : null,
//               child: user.imageUrl.isEmpty ? const Icon(Icons.person) : null,
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     user.name,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     user.email,
//                     style: const TextStyle(fontSize: 12, color: Colors.grey),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   if (user.age.isNotEmpty) ...[
//                     const SizedBox(height: 2),
//                     Text(
//                       'Âge : ${user.age}',
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (canEdit)
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, size: 20),
//                     onPressed: () => onEdit(user),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.delete, size: 20),
//                     onPressed: () => onDelete(user.uid),
//                   ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
