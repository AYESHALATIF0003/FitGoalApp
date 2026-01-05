class WorkoutLog {
  final DateTime date;
  final int calories;
  final int duration; // minutes

  WorkoutLog({
    required this.date,
    required this.calories,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'calories': calories,
    'duration': duration,
  };

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    return WorkoutLog(
      date: DateTime.parse(json['date']),
      calories: json['calories'],
      duration: json['duration'],
    );
  }
}
