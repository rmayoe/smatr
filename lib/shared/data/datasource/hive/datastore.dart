import 'package:hive_flutter/hive_flutter.dart';

class Datastore {
  static Future<void> initStorage() async {
    await Hive.initFlutter();
    // Register adapters here when you create Hive models
    // Hive.registerAdapter(YourModelAdapter());
  }
}
