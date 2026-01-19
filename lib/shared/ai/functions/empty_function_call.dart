import 'package:firebase_ai/src/tool.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

class EmptyFunctionCall extends BaseFunctionCall {
  EmptyFunctionCall() : super('');

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) {
    return Future.value({'success': false, 'error': 'no function call found'});
  }

  @override
  FunctionDeclaration toDeclaration() {
    // TODO: implement toDeclaration
    throw UnimplementedError();
  }
}
