import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';
import '../data/google_sign_in_service.dart';
import 'auth_state.dart';
import 'user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

final googleSignInServiceProvider = Provider<GoogleSignInService>(
  (ref) => GoogleSignInService(),
);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Détient la session courante (utilisateur connecté / rôle) et orchestre
/// les appels au repository. Les écrans gèrent leur propre `isLoading`
/// local le temps d'une soumission ; ce controller ne porte que l'état
/// de session global consommé par le router (redirections) et l'UI.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    DioClient.instance.onUnauthorized = () {
      state = const AuthState.unauthenticated();
    };
    return const AuthState.unknown();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// Appelé au démarrage (Splash) : restaure la session si un token valide
  /// est déjà stocké, sinon bascule sur l'écran de connexion.
  Future<void> bootstrap() async {
    try {
      final token = await _repository.readStoredToken();
      if (token == null) {
        state = const AuthState.unauthenticated();
        return;
      }

      final user = await _repository.fetchCurrentUser();
      state = AuthState.authenticated(user);
    } catch (_) {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> login({required String login, required String password}) async {
    final user = await _repository.login(login: login, password: password);
    state = AuthState.authenticated(user);
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required UserRole role,
  }) async {
    final user = await _repository.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      role: role,
    );
    state = AuthState.authenticated(user);
  }

  Future<void> loginWithGoogle(String idToken) async {
    final user = await _repository.loginWithGoogle(idToken);
    state = AuthState.authenticated(user);
  }

  Future<void> completeProfile({
    required UserRole role,
    required String phone,
  }) async {
    final user = await _repository.completeProfile(
      role: role.name,
      phone: phone,
    );
    state = AuthState.authenticated(user);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState.unauthenticated();
  }

  /// Remplace l'utilisateur en session par une version à jour (ex. après
  /// modification du profil), sans reproduire un login complet.
  void updateUser(User user) {
    state = AuthState.authenticated(user);
  }
}
