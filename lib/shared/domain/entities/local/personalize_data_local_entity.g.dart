// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personalize_data_local_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PersonalizeDataLocalEntityAdapter
    extends TypeAdapter<PersonalizeDataLocalEntity> {
  @override
  final int typeId = 28;

  @override
  PersonalizeDataLocalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PersonalizeDataLocalEntity(
      question: fields[0] as String,
      options: (fields[1] as List).cast<String>(),
      selectedAnswers: (fields[2] as List).cast<String>(),
      isMultiSelect: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PersonalizeDataLocalEntity obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.question)
      ..writeByte(1)
      ..write(obj.options)
      ..writeByte(2)
      ..write(obj.selectedAnswers)
      ..writeByte(3)
      ..write(obj.isMultiSelect);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalizeDataLocalEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
