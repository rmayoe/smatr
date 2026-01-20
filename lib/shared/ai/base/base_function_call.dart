import 'package:firebase_ai/firebase_ai.dart';

abstract class BaseFunctionCall {
  const BaseFunctionCall(this.name, {this.isClientSide = false});

  final String name;
  final bool isClientSide;
  FunctionDeclaration toDeclaration();

  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args);
}
