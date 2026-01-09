import 'package:practae/shared/authentication/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

final gi = GetIt.instance;

void configureDependencies() {
  // Register Firebase Auth
  gi.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  
  // Register Google Sign In
  gi.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());
  
  // Register Auth Service
  gi.registerLazySingleton<AuthService>(
    () => AuthService(
      auth: gi<FirebaseAuth>(),
      googleSignIn: gi<GoogleSignIn>(),
    ),
  );
}
