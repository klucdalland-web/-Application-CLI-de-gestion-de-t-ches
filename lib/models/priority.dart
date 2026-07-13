enum Priority {
  low,
  medium,
  high;

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (p) => p.name == value.toLowerCase(),
      orElse: () => throw ArgumentError('Priorité invalide : $value'),
    );
  }

  int get sortOrder => switch (this) {
        Priority.high => 0,
        Priority.medium => 1,
        Priority.low => 2,
      };

  String get label => switch (this) {
        Priority.low => 'Basse',
        Priority.medium => 'Moyenne',
        Priority.high => 'Haute',
      };
}
