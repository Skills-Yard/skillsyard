import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../home/main_shell.dart';
import '../../my_learning/provider/my_courses_provider.dart';
import '../../wishlist/provider/wishlist_provider.dart';
import '../data/google_sign_in_service.dart';
import '../provider/auth_provider.dart';

/// Drives the "Continue with Google" flow for a screen: shows a loading
/// state on the button, exchanges the Google ID token for a SkillsYard
/// session token, stores it, and lands on the main app — or surfaces an
/// error/silently no-ops if the user cancels the picker.
mixin GoogleAuthMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool isGoogleLoading = false;

  Future<void> signInWithGoogle() async {
    setState(() => isGoogleLoading = true);
    try {
      final idToken = await GoogleSignInService.signIn();
      if (idToken == null) {
        if (mounted) setState(() => isGoogleLoading = false);
        return;
      }

      final sessionToken = await ref.read(authApiProvider).googleLogin(idToken);
      await SecureStorageService.saveAccessToken(sessionToken);
      ref.invalidate(myCoursesProvider);
      ref.invalidate(wishlistIdsProvider);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => isGoogleLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => isGoogleLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google sign-in failed. Please try again.')),
      );
    }
  }
}
