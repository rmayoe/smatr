import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

class GenerateDiscoverArticleFunction extends BaseFunctionCall {
  GenerateDiscoverArticleFunction() : super('generate_discover_article', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      'generate_discover_article',
      'Generate a short markdown article answering a curiosity question',
      parameters: {
        'title': Schema.string(
          description: 'A concise, engaging title for the article (max 60 chars)',
        ),
        'body': Schema.string(
          description:
              'Markdown body of the article (300-600 words). Use headers (##, ###), bullet points, **bold**, and *italics* for readability.',
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // Client-side function - pass through to UI
    return args;
  }
}
