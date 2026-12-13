import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/repositories/savings_repository.dart';
import '../features/auth/forgot_password_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/login_success_page.dart';
import '../features/auth/register_page.dart';
import '../features/auth/splash_page.dart';
import '../features/home/article_detail_page.dart';
import '../features/home/home_page.dart';
import '../features/home/notifications_page.dart';
import '../features/impact/breakdown_page.dart';
import '../features/impact/impact_page.dart';
import '../features/pantry/item_detail_page.dart';
import '../features/pantry/item_form_page.dart';
import '../features/pantry/pantry_list_page.dart';
import '../features/profile/profile_page.dart';
import '../features/recipes/cook_success_page.dart';
import '../features/recipes/recipe_detail_page.dart';
import '../features/recipes/recipes_page.dart';
import '../features/settings/change_password_page.dart';
import '../features/settings/privacy_page.dart';
import '../features/settings/settings_page.dart';
import '../shared/widgets/app_page.dart';
import '../shared/widgets/empty_state.dart';
import '../shared/widgets/main_shell.dart';

/// Rute global aplikasi (PRD 10.1).
final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginPage(
        identifierAwal: state.extra is String ? state.extra as String : null,
      ),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/login-success',
      builder: (context, state) => const LoginSuccessPage(),
    ),
    GoRoute(
      path: '/forgot',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsPage(),
    ),
    GoRoute(
      path: '/article/:id',
      builder: (context, state) => ArticleDetailPage(
        id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/pantry',
      builder: (context, state) => const PantryListPage(),
    ),
    GoRoute(
      path: '/add',
      builder: (context, state) => const ItemFormPage(),
    ),
    GoRoute(
      path: '/edit/:id',
      builder: (context, state) => ItemFormPage(
        id: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/item/:id',
      builder: (context, state) => ItemDetailPage(
        id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/recipe/:id',
      builder: (context, state) => RecipeDetailPage(
        id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
      ),
    ),
    GoRoute(
      path: '/cook-success',
      builder: (context, state) => CookSuccessPage(
        data: state.extra is CookSuccessData
            ? state.extra as CookSuccessData
            : null,
      ),
    ),
    GoRoute(
      path: '/breakdown',
      builder: (context, state) => BreakdownPage(
        period: state.uri.queryParameters['period'] == 'all'
            ? SavingsPeriod.all
            : SavingsPeriod.month,
      ),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ChangePasswordPage(),
    ),
    GoRoute(
      path: '/privacy',
      builder: (context, state) => const PrivacyPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(
        location: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/recipes',
          builder: (context, state) => const RecipesPage(),
        ),
        GoRoute(
          path: '/impact',
          builder: (context, state) => const ImpactPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsPage(),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => AppPage(
    title: 'Halaman tidak ditemukan',
    body: EmptyState(
      icon: Icons.explore_off_outlined,
      title: 'Halaman tidak ditemukan',
      message: state.uri.path,
      action: FilledButton(
        onPressed: () => context.go('/'),
        child: const Text('Kembali ke Beranda'),
      ),
    ),
  ),
);
