class Exercise {
  final String name;
  final int sets;
  final String reps;
  final String level;
  final String image;
  final int duration; // 🔹 Added this field

  Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.level,
    required this.image,
    required this.duration, // 🔹 Added to constructor
  });

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      name: map['name'] ?? '',
      sets: map['sets'] ?? 0,
      reps: map['reps']?.toString() ?? '',
      level: map['level'] ?? '',
      image: map['image_url'] ?? '',
      duration: map['duration'] ?? 0, // 🔹 Map it from Supabase
    );
  }
}