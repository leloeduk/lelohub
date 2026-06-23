import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lelohub/core/router/app_router.dart';
import 'package:lelohub/features/auth/data/services/firebase_auth_service.dart';
import 'package:lelohub/features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/post/data/repositories/post_repository_impl.dart';
import 'features/post/data/services/post_firebase_service.dart';
import 'features/post/presentation/bloc/post_bloc.dart';
import 'features/user/data/repositories/user_app_repository_impl.dart';
import 'features/user/data/services/user_app_firebase_service.dart';
import 'features/user/presentation/bloc/user_app_bloc.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final authRepositoryImpl = AuthRepositoryImpl(FirebaseAuthService());
    final userAppRepositoryImpl = UserRepositoryImpl(UserFirestoreService());
    final postRepositoryImpl = PostRepositoryImpl(PostFirebaseService());
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepositoryImpl)),
        BlocProvider(create: (_) => PostBloc(postRepositoryImpl)),
        BlocProvider(create: (_) => UserAppBloc(userAppRepositoryImpl)),
      ],
      child: MaterialApp.router(
        title: "lelohub",
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
