import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:practae/app/app.dart';
import 'package:practae/di.dart';
import 'package:practae/firebase_options.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/services/feed_generation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Datastore.initStorage();

  // // Delete corrupted practae box before opening (schema changed)
  await Hive.deleteBoxFromDisk(DatastoreDataString.posts.name);
  await Hive.deleteBoxFromDisk(DatastoreDataString.agent.name);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await configureDependencies();

  runApp(const MyApp());

  // Pre-generate practae for all plans on app startup (non-blocking)
  // Future.microtask(() {
  //   final generationService = gi<PractaeGenerationService>();
  //   generationService.ensureAllAgentsHaveUpcomingPractae();
  // });

  // Pre-generate feed posts if needed (non-blocking)
  Future.microtask(() {
    final feedGenService = gi<FeedGenerationService>();
    feedGenService.ensureFeedHasEnoughPosts();
  });
}
