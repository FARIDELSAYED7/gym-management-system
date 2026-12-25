import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';
import '../../../shared/models/app_user.dart';

class AuthRepository {
  final SupabaseClient _client;
  AuthRepository(this._client);

  Session? get currentSession => _client.auth.currentSession;
  User? get currentAuthUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AppUser?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final data = await _client.from('users').select().eq('user_id', user.id).maybeSingle();
    if (data == null) return null;
    return AppUser.fromMap(Map<String, dynamic>.from(data));
  }

  Future<AppUser> signIn({required String email, required String password}) async {
    try {
      final res = await _client.auth.signInWithPassword(email: email.trim().toLowerCase(), password: password);
      if (res.user == null) throw const AuthExceptionApp('Sign in failed.');
      final profile = await getCurrentProfile();
      if (profile == null) throw const AuthExceptionApp('Account profile not found. Contact support.');
      if (!profile.isActive) {
        await _client.auth.signOut();
        throw const AuthExceptionApp('This account is inactive. Please contact the administrator.');
      }
      return profile;
    } on AuthException catch (e) {
      throw AuthExceptionApp(_friendlyAuth(e.message), code: e.code, cause: e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Unable to sign in. Check your connection and try again.', cause: e);
    }
  }

  Future<void> signUpMember({required String fullName, required String email, required String phone, required String password}) async {
    try {
      await _client.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'role': 'member', // ignored by server trigger; server enforces member
        },
      );
      // If email confirmation is disabled this may create a session; sign out to force explicit sign-in.
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthExceptionApp(_friendlyAuth(e.message), code: e.code, cause: e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Unable to create account. Please try again.', cause: e);
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  String _friendlyAuth(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('invalid login credentials')) return 'Incorrect email or password.';
    if (m.contains('already registered') || m.contains('already exists')) return 'An account with this email already exists.';
    if (m.contains('password')) return 'Password does not meet requirements.';
    if (m.contains('email')) return 'Please enter a valid email address.';
    return 'Authentication failed. Please try again.';
  }
}
