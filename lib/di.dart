import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:practae/features/plan/services/draft_plan_service.dart';
import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/data/repositories/learn_plan_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

final gi = GetIt.instance;

Future<void> configureDependencies() async {
  // Register Draft Plan Service
  gi.registerLazySingleton<DraftPlanService>(() => DraftPlanService());

  // Register Firebase Auth
  gi.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  // Register Google Sign In
  gi.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // Register Auth Service
  gi.registerLazySingleton<AuthService>(
    () => AuthService(auth: gi<FirebaseAuth>(), googleSignIn: gi<GoogleSignIn>()),
  );

  // Register Datastore
  gi.registerLazySingleton<Datastore>(() => Datastore());

  // Register Repositories
  gi.registerSingletonAsync<PractaeRepository>(() => PractaeRepository.init());
  gi.registerSingletonAsync<LearnPlanRepository>(() => LearnPlanRepository.init());

  // Register PractaeContentService (AI service for content generation)
  gi.registerSingletonAsync<PractaeContentService>(() async {
    final service = PractaeContentService();
    await service.init();
    return service;
  });

  // Wait for async singletons
  await gi.allReady();

  // Register Practae Generation Service (depends on repositories and content service being ready)
  gi.registerLazySingleton<PractaeGenerationService>(
    () => PractaeGenerationService(
      gi<PractaeRepository>(),
      gi<LearnPlanRepository>(),
      gi<PractaeContentService>(),
    ),
  );
}
