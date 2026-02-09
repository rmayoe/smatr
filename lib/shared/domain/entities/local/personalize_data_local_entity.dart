import 'package:hive/hive.dart';
import 'package:practae/shared/domain/models/personalize_data_model.dart';

part 'personalize_data_local_entity.g.dart';

@HiveType(typeId: 28)
class PersonalizeDataLocalEntity {
  @HiveField(0)
  final String question;

  @HiveField(1)
  final List<String> options;

  @HiveField(2)
  final List<String> selectedAnswers;

  @HiveField(3)
  final bool isMultiSelect;

  PersonalizeDataLocalEntity({
    required this.question,
    required this.options,
    required this.selectedAnswers,
    this.isMultiSelect = false,
  });

  factory PersonalizeDataLocalEntity.fromModel(PersonalizeDataModel model) {
    return PersonalizeDataLocalEntity(
      question: model.question,
      options: model.options,
      selectedAnswers: model.selectedAnswers,
      isMultiSelect: model.isMultiSelect,
    );
  }

  PersonalizeDataModel toModel() {
    return PersonalizeDataModel(
      question: question,
      options: options,
      selectedAnswers: selectedAnswers,
      isMultiSelect: isMultiSelect,
    );
  }
}
