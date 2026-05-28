import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', credential.user?.uid ?? '');
      await prefs.setString(
        'user_name',
        credential.user?.displayName ?? credential.user?.email ?? '',
      );

      return true;
    } on FirebaseAuthException catch (e) {
      print('Login Firebase error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user?.updateDisplayName(name.trim());

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', credential.user?.uid ?? '');
      await prefs.setString('user_name', name.trim());

      return true;
    } on FirebaseAuthException catch (e) {
      print('Register Firebase error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _auth.signOut();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_name');
  }

  Future<String?> getToken() async {
    final user = _auth.currentUser;
    if (user != null) return user.uid;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}