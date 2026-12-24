import 'package:google_sign_in/google_sign_in.dart';

/// Thin wrapper around the native Google sign-in picker — returns the
/// Google ID token to exchange with the backend, or null if the user
/// cancels the picker.
class GoogleSignInService {
  GoogleSignInService._();

  static final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: const ['email']);

  static Future<String?> signIn() async {
    final account = await _googleSignIn.signIn();
    if (account == null) return null;
    final authentication = await account.authentication;
    return authentication.idToken;
  }

  static Future<void> signOut() => _googleSignIn.signOut();
}
