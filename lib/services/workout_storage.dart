class WorkoutStorage {
  static final List<String> completedWorkouts = [];

  static void save(String exerciseName) {
    completedWorkouts.add(exerciseName);
  }
}
