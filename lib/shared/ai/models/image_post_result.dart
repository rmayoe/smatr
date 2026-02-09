import 'dart:math';
import 'dart:typed_data';

import 'package:practae/shared/domain/models/post_content.dart';

/// Result model for AI-generated post with image
class ImagePostResult {
  final List<PostContent> contents;
  final Uint8List? imageData;
  final String? imageMimeType;
  final double score;

  const ImagePostResult({
    required this.contents,
    this.imageData,
    this.imageMimeType,
    required this.score,
  });

  /// Returns true if this result has an image
  bool get hasImage => imageData != null && imageData!.isNotEmpty;

  /// Returns true if this is a thread (multiple content pieces)
  bool get isThread => contents.length > 1;

  /// Generate a random score (consistent with FeedContentResult behavior)
  static double generateScore() => Random().nextDouble();
}
