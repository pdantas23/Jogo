import 'package:google_sign_in/google_sign_in.dart';
import 'package:quoridor/core/errors/exceptions.dart';
import 'package:quoridor/features/auth/data/models/user_model.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Contrato do datasource remoto de autenticação.
///
/// Lança `SupabaseException` em erros — o `AuthRepositoryImpl` converte
/// para `Failure`. Nunca retorna Either.
abstract interface class AuthRemoteDataSource {
  Future<UserModel> signInAnonymous();
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithApple();
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  });
  Future<UserModel> upgradeWithEmail({
    required String email,
    required String password,
    required String username,
  });
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Stream<UserModel?> watchAuthState();
}

/// Implementação do datasource usando Supabase Auth.
final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<UserModel> signInAnonymous() async {
    try {
      final response = await _supabase.auth.signInAnonymously();
      final userId = response.user?.id;
      if (userId == null) {
        throw const SupabaseException('signInAnonymous: user null');
      }
      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw const SupabaseException(
          'Login com Google cancelado pelo usuário',
        );
      }
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw const SupabaseException('Google idToken ausente');
      }
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: googleAuth.accessToken,
      );
      final userId = response.user?.id;
      if (userId == null) {
        throw const SupabaseException('signInWithGoogle: user null');
      }
      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<UserModel> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final idToken = credential.identityToken;
      if (idToken == null) {
        throw const SupabaseException('Apple identityToken ausente');
      }
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
      );
      final userId = response.user?.id;
      if (userId == null) {
        throw const SupabaseException('signInWithApple: user null');
      }
      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    } on SignInWithAppleAuthorizationException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final userId = response.user?.id;
      if (userId == null) {
        throw const SupabaseException(
          'signInWithEmailPassword: user null',
        );
      }
      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<UserModel> upgradeWithEmail({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw const SupabaseException('Sem sessão ativa');

      await _supabase.auth.updateUser(
        UserAttributes(email: email, password: password),
      );

      await _supabase.from('profiles').update({
        'email': email,
        'username': username,
        'is_anonymous': false,
      }).eq('id', userId);

      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      return _fetchProfile(userId);
    } on AuthException catch (e) {
      throw SupabaseException(e.message);
    }
  }

  @override
  Stream<UserModel?> watchAuthState() {
    return _supabase.auth.onAuthStateChange.asyncMap((data) async {
      final userId = data.session?.user.id;
      if (userId == null) return null;
      try {
        return _fetchProfile(userId);
      } on Exception {
        return null;
      }
    });
  }

  Future<UserModel> _fetchProfile(String userId) async {
    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return UserModel.fromJson(data);
  }
}
