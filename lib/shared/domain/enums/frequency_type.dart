/// Type of frequency for learning schedule
enum FrequencyType {
  daily, // Every day
  weekly, // Once a week
  specificDays, // Specific days (Mon, Tue, etc.)
  custom, // Full custom RRule
}

/// Days of the week with RRule codes
enum DayOfWeek {
  monday('MO', 'Mon', 1),
  tuesday('TU', 'Tue', 2),
  wednesday('WE', 'Wed', 3),
  thursday('TH', 'Thu', 4),
  friday('FR', 'Fri', 5),
  saturday('SA', 'Sat', 6),
  sunday('SU', 'Sun', 7);

  const DayOfWeek(this.rruleCode, this.shortName, this.weekday);

  /// RRule code (e.g., 'MO' for Monday)
  final String rruleCode;

  /// Short display name (e.g., 'Mon')
  final String shortName;

  /// Matches DateTime.weekday (1 = Monday, 7 = Sunday)
  final int weekday;

  /// Get DayOfWeek from DateTime
  static DayOfWeek fromDateTime(DateTime date) {
    return DayOfWeek.values.firstWhere((d) => d.weekday == date.weekday);
  }

  /// Get DayOfWeek from RRule code
  static DayOfWeek? fromRRuleCode(String code) {
    return DayOfWeek.values.cast<DayOfWeek?>().firstWhere(
      (d) => d?.rruleCode == code,
      orElse: () => null,
    );
  }

  /// Get DayOfWeek from name string (e.g., 'monday', 'Monday')
  static DayOfWeek? fromName(String name) {
    final lowerName = name.toLowerCase();
    return DayOfWeek.values.cast<DayOfWeek?>().firstWhere(
      (d) => d?.name.toLowerCase() == lowerName,
      orElse: () => null,
    );
  }
}
