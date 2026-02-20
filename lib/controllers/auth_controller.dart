import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final isLoading = false.obs;
  final isLoggedIn = false.obs;

  /// Signs up a user with [email] and [password], then inserts profile data
  /// into the `profiles` table with columns: user_id (uuid), name (text), email (text).
  /// Returns true on success, false on failure. Shows snackbar messages for errors.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final res = await _supabase.auth.signUp(email: email, password: password);

      final user = _supabase.auth.currentUser ?? res.user;
      if (user == null) {
        Get.snackbar('Signup failed', 'Failed to create user');
        return false;
      }
      try {
        await _supabase.from('profiles').insert({
          'user_id': user.id,
          'name': name,
          'email': email,
        });
      } catch (e) {
        Get.snackbar('Profile insert failed', e.toString());
        return false;
      }

      Get.snackbar('Signup successful', 'Welcome, $name');
      isLoggedIn.value = true;
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in using email + password.
  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      final res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = res.user ?? _supabase.auth.currentUser;
      if (user == null) {
        Get.snackbar('Login failed', 'Invalid credentials');
        return false;
      }
      isLoggedIn.value = true;
      Get.snackbar('Login successful', 'Welcome back');
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
