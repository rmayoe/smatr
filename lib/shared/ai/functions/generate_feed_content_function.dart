import 'package:firebase_ai/firebase_ai.dart';
import 'package:practae/shared/ai/base/base_function_call.dart';

/// Generates social feed content (like Twitter/Threads posts)
/// DATA function - returns generated content to AI service
class GenerateFeedContentFunction extends BaseFunctionCall {
  GenerateFeedContentFunction() : super('generate_feed_content', isClientSide: true);

  @override
  FunctionDeclaration toDeclaration() {
    return FunctionDeclaration(
      name,
      'Generate social feed content by answering provided questions',
      parameters: {
        'contents': Schema.array(
          description:
              'List of posts as List<List<String>>. Outer list = different posts. Inner list = thread content for that post (1 item = single post, multiple items = thread). Example: [["Single post"], ["Thread part 1", "Thread part 2", "Thread part 3"], ["Another single"]]',
          items: Schema.array(
            description:
                'Thread content for this post - single item for regular post, multiple items for thread',
            items: Schema.string(
              description:
                  'Post/thread content text (max 280 chars for single, 500 for thread items)',
            ),
          ),
        ),
        'questionIds': Schema.array(
          description:
              'The ID of the question being answered for each post. Must have same length as contents array. Return the exact question ID provided in the prompt.',
          items: Schema.string(description: 'The question ID this post answers'),
        ),
        'scores': Schema.array(
          description:
              'Quality/relevance scores for each post (0.0 to 1.0). Must have same length as contents array. Higher scores = more engaging/important content.',
          items: Schema.number(description: 'Score between 0.0 and 1.0 for this post'),
        ),
        'discoverMore': Schema.array(
          description:
              'List of discover more questions per post. Each inner list contains 0-5 short curiosity-sparking questions for that post. Must have same length as contents array.',
          items: Schema.array(
            description: '0-5 short questions to spark curiosity about this post topic',
            items: Schema.string(
              description:
                  'A short curiosity question (max 50 chars, e.g., "Why do startups fail?")',
            ),
          ),
        ),
        'imageNeeds': Schema.array(
          description:
              'Image necessity score per post (0-10). 10=definitely needs image, 5=maybe, 0=not needed. Must have same length as contents array.',
          items: Schema.integer(
            description: 'Score 0-10 for how much this post would benefit from an image',
          ),
        ),
        'imageAims': Schema.array(
          description:
              'Image aim/purpose per post. Empty string if imageNeed <= 5. Describes why and what the image should show. Must have same length as contents array.',
          items: Schema.string(
            description:
                'Purpose and description of what image should convey (e.g., "Show a graph of exponential growth vs linear"), or empty string if not needed',
          ),
        ),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> handleCall(Map<String, dynamic> args) async {
    // This function just passes through the generated content
    // The FeedContentService will parse this response
    return {'success': true, ...args};
  }
}
