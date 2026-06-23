import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lelohub/features/auth/presentation/pages/login_with_google.dart';
import '../../features/auth/presentation/pages/home_page.dart';
import '../../features/auth/presentation/pages/no_internet_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/post/presentation/pages/post_create_page.dart';
import '../../features/user/domain/entities/user_app.dart';
import '../../features/user/presentation/pages/edit_page.dart';
import '../../features/user/presentation/pages/profile.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashPage()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginWithGoogle(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/noInternetPage',
      builder: (context, state) => const NoInternetPage(),
    ),
    GoRoute(
      path: '/create-post',
      builder: (context, state) => const CreatePostPage(),
    ),
    GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
    GoRoute(
      path: '/profile/:userId',
      builder: (context, state) =>
          ProfilePage(userId: state.pathParameters['userId']),
    ),
    // GoRoute(
    //   path: '/profile/edit',
    //   builder: (context, state) => const UpdateProfilePage(),
    // ), // à créer si besoin
    GoRoute(
      path: '/profile/edit',
      name: 'editProfile', //  AJOUTE ÇA
      builder: (context, state) {
        print("ROUTE EDIT APPELEE");
        print(state.extra);

        return EditProfilePage(user: state.extra as UserApp);
      },
    ),
  ],
);
