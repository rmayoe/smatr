import 'package:practae/app/app.dart';
import 'package:practae/di.dart';
import 'package:practae/firebase_options.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Datastore.initStorage();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  configureDependencies();

  runApp(const MyApp());
}
