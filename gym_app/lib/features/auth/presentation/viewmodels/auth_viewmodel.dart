import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/models/app_user.dart';
import '../../data/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated, loading }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repo;
  AuthStatus status = AuthStatus.unknown;
  AppUser? currentUser;
  String? error;
  StreamSubscription? _sub;

  AuthViewModel(this._repo) {
    _sub = _repo.onAuthStateChange.listen((_) => refresh());
  }

  bool get isSignedIn => status == AuthStatus.authenticated && currentUser != null;

  Future<void> refresh() async {
    try {
      final profile = await _repo.getCurrentProfile();
      if (profile == null) {
        currentUser = null;
        status = AuthStatus.unauthenticated;
      } else if (!profile.isActive) {
        await _repo.signOut();
        currentUser = null;
        status = AuthStatus.unauthenticated;
        error = 'This account is inactive.';
      } else {
        currentUser = profile;
        status = AuthStatus.authenticated;
      }
    } catch (_) {
      currentUser = null;
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    status = AuthStatus.loading; error = null; notifyListeners();
    try {
      currentUser = await _repo.signIn(email: email, password: password);
      status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      error = e.message; status = AuthStatus.unauthenticated; notifyListeners(); return false;
    } catch (e) {
      error = 'Unable to sign in.'; status = AuthStatus.unauthenticated; notifyListeners(); return false;
    }
  }

  Future<String?> register({required String fullName, required String email, required String phone, required String password}) async {
    status = AuthStatus.loading; error = null; notifyListeners();
    try {
      await _repo.signUpMember(fullName: fullName, email: email, phone: phone, password: password);
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return null;
    } on AppException catch (e) {
      error = e.message; status = AuthStatus.unauthenticated; notifyListeners(); return e.message;
    } catch (e) {
      error = 'Unable to create account.'; status = AuthStatus.unauthenticated; notifyListeners(); return error;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    currentUser = null; status = AuthStatus.unauthenticated; notifyListeners();
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }
}
