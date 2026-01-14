enum PractaeProgress {
  notStarted,
  inProgress,
  completed;

  String get title {
    switch (this) {
      case PractaeProgress.notStarted:
        return 'Not Started';
      case PractaeProgress.inProgress:
        return 'In Progress';
      case PractaeProgress.completed:
        return 'Completed';
    }
  }
}
