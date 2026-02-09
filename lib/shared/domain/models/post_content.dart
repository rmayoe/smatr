import 'package:equatable/equatable.dart';

/// Represents a single piece of content within a thread (like Twitter threads)
class PostContent with EquatableMixin {
  final String text;
  final int index; // Position in thread (0, 1, 2...)

  const PostContent({required this.text, required this.index});

  PostContent copyWith({String? text, int? index}) {
    return PostContent(text: text ?? this.text, index: index ?? this.index);
  }

  factory PostContent.fromJson(Map<String, dynamic> json) {
    return PostContent(text: json['text'] as String, index: json['index'] as int);
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'index': index};
  }

  @override
  List<Object?> get props => [text, index];
}
