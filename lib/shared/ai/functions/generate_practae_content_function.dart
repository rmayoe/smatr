import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

/// Generates learning content for a daily practae session.
/// This is a DATA function - returns generated content to AI service (isClientSide: false).
class GeneratePractaeContentFunction extends BaseFunctionCall {
  GeneratePractaeContentFunction() : super('generate_practae_content', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate learning content for a daily practae session based on the roadmap',
      parameters: {
        'roadmapId': Schema.string(description: 'The ID of the roadmap item this content covers'),
        'title': Schema.string(
          description: 'Title for this practae session (the specific topic being learned)',
        ),
        'toLearn': Schema.string(
          description: 'A concise one-line description of what the user will learn in this session',
        ),
        'durationMinutes': Schema.integer(
          description:
              'Recommended duration in minutes (5-60). Simple topics: 5-15min, Medium: 15-30min, Complex: 30-60min',
        ),
        'contentType': Schema.enumString(
          enumValues: ['article', 'section'],
          description:
              'Type of content to generate: "article" for a single comprehensive text, "section" for multiple focused sections',
        ),
        'articleTitle': Schema.string(
          nullable: true,
          description: 'Title for the article (required if contentType is "article")',
        ),
        'articleBody': Schema.string(
          nullable: true,
          description:
              'Full body text of the article with markdown formatting (required if contentType is "article")',
        ),
        'sections': Schema.array(
          nullable: true,
          description: 'Array of sections (required if contentType is "section")',
          items: Schema.object(
            properties: {
              'id': Schema.string(description: 'Unique identifier for this section'),
              'title': Schema.string(description: 'Section title'),
              'description': Schema.string(
                description: 'Brief description of what this section covers',
              ),
              'content': Schema.string(
                description: 'Full content of the section with markdown formatting',
              ),
            },
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // This function just passes through the generated content
    // The PractaeContentService will parse this response
    return {'success': true, ...args};
  }
}
