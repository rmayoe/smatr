import 'package:firebase_ai/firebase_ai.dart';

abstract class BaseFunctionCall {
  const BaseFunctionCall(this.name);

  final String name;
  FunctionDeclaration toDeclaration();

  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args);
}
