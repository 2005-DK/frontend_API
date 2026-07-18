import 'package:go_router/go_router.dart';

import '../widgets/placeholder_screen.dart';

/// Router racine de l'application.
///
/// Phase 0 : une unique route de démarrage pour valider que le projet
/// tourne de bout en bout. Les routes /login, /owner/home, /tenant/home
/// et les guards d'authentification arrivent en Phase 1.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const PlaceholderScreen(
        title: 'Gestion Locative',
        message: 'Phase 0 — Setup terminé.\nAuthentification en Phase 1.',
      ),
    ),
  ],
);
