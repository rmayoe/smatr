import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:practae/features/agent/services/draft_agent_service.dart';
import 'package:practae/shared/ai/services/comment_response_service.dart';
import 'package:practae/shared/ai/services/discover_article_service.dart';
import 'package:practae/shared/ai/services/feed_content_service.dart';
import 'package:practae/shared/ai/services/image_post_service.dart';
import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/ai/services/search_post_service.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/post_interaction_repository.dart';
import 'package:practae/shared/data/repositories/post_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/services/feed_generation_service.dart';
import 'package:practae/shared/services/practae_generation_service.dart';

final gi = GetIt.instance;

Future<void> configureDependencies() async {
  // Register Draft Agent Service
  gi.registerLazySingleton<DraftAgentService>(() => DraftAgentService());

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
  gi.registerSingletonAsync<IAgentRepository>(() => AgentRepository.init());
  gi.registerSingletonAsync<PostRepository>(() => PostRepository.init());

  // Register CommentResponseService (AI service for comment responses)
  gi.registerSingletonAsync<ICommentResponseService>(() async {
    final service = CommentResponseService();
    await service.init();
    return service;
  });

  gi.registerSingletonAsync<PostInteractionRepository>(
    () => PostInteractionRepository.init(),
    dependsOn: [PostRepository, IAgentRepository, ICommentResponseService],
  );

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
      gi<IAgentRepository>(),
      gi<PractaeContentService>(),
    ),
  );

  // Register FeedContentService (AI service for feed post generation)
  gi.registerSingletonAsync<IFeedContentService>(() async {
    final service = FeedContentService();
    await service.init();
    return service;
  });

  // Register ImagePostService (AI service for image post generation)
  gi.registerSingletonAsync<IImagePostService>(() async {
    final service = ImagePostService();
    await service.init();
    return service;
  });

  // Register SearchPostService (AI service for search-grounded post generation)
  gi.registerSingletonAsync<ISearchPostService>(() async {
    final service = SearchPostService();
    await service.init();
    return service;
  });

  // Register DiscoverArticleService (AI service for discover more articles)
  gi.registerSingletonAsync<DiscoverArticleService>(() async {
    final service = DiscoverArticleService();
    await service.init();
    return service;
  });

  // Wait for AI services
  await gi.allReady();

  // Register Feed Generation Service (depends on repositories and feed content service)
  gi.registerLazySingleton<FeedGenerationService>(
    () => FeedGenerationService(
      gi<PostRepository>(),
      gi<IAgentRepository>(),
      gi<IFeedContentService>(),
      gi<IImagePostService>(),
      gi<ISearchPostService>(),
    ),
  );
}
