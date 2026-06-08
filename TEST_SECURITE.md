## Test de Sécurité - LeloHub

### Procédure de Test Complète

#### Test 1: Impossible de modifier les données d'un autre utilisateur

**Scénario:**

- User A (uid: `user_a_123`) crée un post
- User B (uid: `user_b_456`) essaie de modifier ce post

**Étapes:**

1. **Lancez l'app**

   ```bash
   flutter run
   ```

2. **Connectez-vous avec User A (ou créez un compte)**
   - Email: `user_a@example.com`
   - Password: `password123`

3. **Créez un post**
   - Titre: "Mon Post"
   - Contenu: "Ceci est mon post"
   - Cliquez "Créer"

4. **Notez l'UID de User A**
   - Allez dans Firebase Console → Firestore → Collection "posts"
   - Repérez le document du post créé
   - Noter le champ `authorId`

5. **Déconnectez-vous**
   - Cliquez le bouton Logout

6. **Connectez-vous avec User B**
   - Email: `user_b@example.com` (ou nouveau compte)
   - Password: `password123`

7. **Essayez de modifier le post de User A**
   - Allez dans l'onglet "Posts"
   - Cherchez le post "Mon Post"
   - **Attendu:** Pas de bouton Edit/Delete
   - **Raison:** PostCard cache les boutons si `currentUserId != authorId`

8. **Tenter une modification en base (test avancé)**
   - Ouvrir Firebase Console
   - Manuellement modifier le document du post
   - **Attendu:** Erreur dans la console (les règles Firestore le bloquent)

---

#### Test 2: Impossible de modifier son profil depuis un autre compte

**Scénario:**

- User A a un profil
- User B essaie de modifier le profil de User A

**Étapes:**

1. **Connecté en User A**
   - Allez dans l'onglet "Utilisateurs"
   - Trouvez votre profil (User A)
   - Bouton Edit est visible ✓

2. **Déconnectez-vous et connectez-vous avec User B**

3. **Dans l'onglet Utilisateurs**
   - Trouvez le profil de User A
   - **Attendu:** Pas de bouton Edit/Delete
   - **Raison:** UserTile cache les boutons si `uid != currentUserId`

4. **Test manuel (base de données)**
   - Firebase Console → Firestore → Collection "users"
   - Essayez de modifier le document de User A
   - **Attendu:** Permission denied error

---

#### Test 3: Like System (Pas de doublon)

**Scénario:**

- User A like un post
- User A tente de like le même post à nouveau

**Étapes:**

1. **Créez un post avec User A**

2. **Cliquez "J'aime"**
   - Le bouton devient "Aimé"
   - Le compteur de likes augmente ✓

3. **Essayez de cliquer à nouveau**
   - **Attendu:** Le bouton reste désactivé (onPressed: null)
   - **Raison:** PostCard vérifie `hasLiked = post.likedBy.contains(currentUserId)`

4. **Changez d'utilisateur et likez le même post**
   - Déconnectez-vous (User A)
   - Connectez-vous avec User B
   - Cliquez "J'aime" sur le même post
   - **Attendu:** Compteur monte à 2, User B peut only like une fois

---

#### Test 4: Messages d'Erreur de Sécurité

**Scénario:** Vérifier que les messages d'erreur s'affichent correctement

**Logs attendus lors de violations:**

```
// Si User B essaie de modifier le post de User A:
Accès refusé : seul l'auteur peut modifier ce post

// Si User B essaie de supprimer le post de User A:
Accès refusé : seul l'auteur peut supprimer ce post

// Si User B essaie de modifier le profil de User A:
Accès refusé : vous ne pouvez modifier que votre profil
```

**Comment voir les logs:**

```bash
flutter logs  # En terminal
# Ou utiliser: tail -f $(flutter logs 2>&1)
```

---

### Matrice de Test Complète

| Action                  | User A | User B | Résultat          |
| ----------------------- | ------ | ------ | ----------------- |
| Edit son propre post    | ✓      | ✗      | OK                |
| Delete son propre post  | ✓      | ✗      | OK                |
| Edit profil de User A   | ✓      | ✗      | Permission Denied |
| Delete profil de User A | ✓      | ✗      | Permission Denied |
| Like post               | ✓      | ✓      | Chacun une fois   |
| Read tous posts         | ✓      | ✓      | OK                |
| Read tous profils       | ✓      | ✓      | OK                |

---

### Vérification Firestore Rules

**Après déploiement des règles Firestore, vérifiez:**

1. **Firebase Console → Firestore → Rules**
2. **Cliquez "Rules playground"** (coin haut-droit)
3. **Authentifiez-vous avec User A**
4. **Testez:**

   ```firestore
   // Lecture POST du User A - DEVRAIT RÉUSSIR
   match /posts/{postId}

   // Modification POST du User B - DEVRAIT ÉCHOUER
   match /posts/{postId}
   ```

---

### Erreurs Courantes et Solutions

**Erreur: "Missing permission"**

- Les règles Firestore ne sont pas déployées
- Solution: Déployez les règles depuis Firebase Console

**Erreur: "Database is locked"**

- Vous avez oublié d'attendre que Firestore finisse
- Solution: Attendez quelques secondes et réessayez

**Les données se modifient quand même**

- Les règles Firestore ne sont pas à jour
- Solution: Vérifiez que vous avez bien déployé les règles

---

### Checklist de Validation

✅ **Sécurité Client:**

- [ ] PostCard n'affiche Edit/Delete que si isAuthor
- [ ] UserTile n'affiche Edit/Delete que si currentUserId == uid
- [ ] Bouton Like désactivé si déjà liké

✅ **Sécurité Service:**

- [ ] UserService.updateUser() lance exception si uid != currentUserId
- [ ] UserService.deleteUser() lance exception si uid != currentUserId
- [ ] PostService.updatePost() lance exception si authorId != currentUserId
- [ ] PostService.deletePost() lance exception si authorId != currentUserId

✅ **Sécurité Firestore:**

- [ ] Règles déployées dans Firebase Console
- [ ] Utilisateur ne peut lire que ses propres données (users)
- [ ] Utilisateur ne peut modifier que ses propres données (users & posts)

---

### Commandes de Test Utiles

```bash
# Afficher les logs Firebase
firebase functions:log

# Vérifier les règles (Firebase CLI)
firebase rules:log

# Lancer l'app en mode debug
flutter run --debug

# Voir les erreurs Firestore
# Dans home_page.dart, ajouter:
BlocListener<UserBloc, UserState>(
  listener: (context, state) {
    if (state is UserFailure) {
      print('USER ERROR: ${state.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${state.message}')),
      );
    }
  },
),
```

---

### Résumé de la Sécurité Implémentée

1. ✅ **Vérification au niveau client:** PostCard et UserTile cachent les boutons
2. ✅ **Vérification au niveau service:** UserService et PostService lancent des exceptions
3. ✅ **Vérification au niveau BLoC:** Les événements incluent currentUserId
4. ✅ **Vérification au niveau Firestore:** Les règles bloquent les modifications non autorisées
5. ✅ **Like system:** Impossible de like deux fois le même post

**Niveau de sécurité: FORT** 🔒

- 4 couches de vérification
- Aucun moyen de contourner (même avec le DevTools de Firebase)
