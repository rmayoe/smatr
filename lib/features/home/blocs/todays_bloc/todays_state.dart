part of 'todays_bloc.dart';

class TodaysState extends Equatable {
  final List<PractaeModel> currentPractae;
  final List<PractaeModel> upcomingPractae;
  final CubitStatus status;

  const TodaysState({
    this.currentPractae = const [],
    this.upcomingPractae = const [],
    this.status = CubitStatus.initial,
  });

  TodaysState copyWith({
    List<PractaeModel>? currentPractae,
    List<PractaeModel>? upcomingPractae,
    CubitStatus? status,
  }) {
    return TodaysState(
      currentPractae: currentPractae ?? this.currentPractae,
      upcomingPractae: upcomingPractae ?? this.upcomingPractae,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [currentPractae, upcomingPractae, status];
}
