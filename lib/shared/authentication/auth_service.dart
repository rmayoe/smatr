import 'package:practae/di.dart';
import 'package:practae/shared/authentication/auth_errors.dart';
import 'package:practae/shared/authentication/auth_status.dart';
import 'package:practae/shared/authentication/auth_user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

@LazySingleton()
class AuthService {
  AuthService({required this.auth, required this.googleSignIn});

  final FirebaseAuth auth;
  final GoogleSignIn googleSignIn;

  Future<bool> get isAuthenticated => Future.value(auth.currentUser != null);

  String? get userId => auth.currentUser?.uid;

  Stream<AuthUser?> get onAuthUserChanges => auth.userChanges().map(
        (event) {
          if (event == null) return null;
          return AuthUser(
            id: event.uid,
            email: event.email,
            imageUrl: event.photoURL,
            isAnonymous: event.isAnonymous,
          );
        },
      );

  Stream<AuthStatus> get onAuthStatusChanges => auth.authStateChanges().map((e) {
        if (e != null) {
          return AuthStatus.authenticated;
        }

        return AuthStatus.unauthenticated;
      });

  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw e.toAuthError();
    } catch (e) {
      throw AuthError.unknown;
    }
  }

  Future<UserCredential> signUp(String email, String password) async {
    try {
      return await auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw e.toAuthError();
    } catch (e) {
      throw AuthError.unknown;
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw AuthError.aborted;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw e.toAuthError();
    } catch (e) {
      throw AuthError.unknown;
    }
  }

  Future<UserCredential> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      return await auth.signInWithCredential(oauthCredential);
    } on FirebaseAuthException catch (e) {
      throw e.toAuthError();
    } catch (e) {
      throw AuthError.unknown;
    }
  }

  Future<UserCredential> signInAnonymously() async {
    try {
      return await auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthError();
    } catch (e) {
      throw AuthError.unknown;
    }
  }

  Future<void> signOut() async {
    try {
      await auth.signOut();
      await googleSignIn.signOut();
    } catch (e) {
      throw AuthError.unknown;
    }
  }
}

@module
abstract class InjectableModule {
  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  @lazySingleton
  GoogleSignIn get googleSignIn => GoogleSignIn();
}

mixin AuthServiceMixin {
  String get userId => gi<AuthService>().userId!;
}
