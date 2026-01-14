import 'package:equatable/equatable.dart';

class AISummaryModel with EquatableMixin {
  final String summary;
  final String important;

  const AISummaryModel({
    required this.summary,
    required this.important,
  });

  AISummaryModel copyWith({
    String? summary,
    String? important,
  }) {
    return AISummaryModel(
      summary: summary ?? this.summary,
      important: important ?? this.important,
    );
  }

  @override
  List<Object?> get props => [summary, important];
}
