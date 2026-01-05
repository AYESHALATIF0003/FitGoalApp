import '../models/exercise.dart';

// This map acts as your local data backup
final Map<String, List<Exercise>> workoutData = {
  "Arms": [
    Exercise(
      name: "Bicep Curls",
      reps: "12", // Changed from int to String
      sets: 3,
      level: "Beginner",
      image: "assets/images/arms_curls.jpg",
      duration: 15, // Added duration
    ),
    Exercise(
      name: "Tricep Dips",
      reps: "10",
      sets: 3,
      level: "Intermediate",
      image: "assets/images/arms_dips.jpg",
      duration: 12,
    ),
    Exercise(
      name: "Pushups",
      reps: "15",
      sets: 3,
      level: "Intermediate",
      image: "assets/images/arms_pushups.jpg",
      duration: 10,
    ),
  ],
  "Legs": [
    Exercise(
      name: "Squats",
      reps: "15",
      sets: 4,
      level: "Beginner",
      image: "assets/images/legs_sqauts.jpg",
      duration: 20,
    ),
    Exercise(
      name: "Lunges",
      reps: "12",
      sets: 3,
      level: "Beginner",
      image: "assets/images/legs_lunges.jpg",
      duration: 15,
    ),
    Exercise(
      name: "Calf Raises",
      reps: "20",
      sets: 3,
      level: "Beginner",
      image: "assets/images/legs_calf.jpg",
      duration: 10,
    ),
  ],
  "Core": [
    Exercise(
      name: "Crunches",
      reps: "20",
      sets: 3,
      level: "Beginner",
      image: "assets/images/core_crunches.jpg",
      duration: 12,
    ),
    Exercise(
      name: "Leg Raises",
      reps: "12",
      sets: 3,
      level: "Intermediate",
      image: "assets/images/core_legraises.jpg",
      duration: 15,
    ),
    Exercise(
      name: "Plank",
      reps: "60s",
      sets: 3,
      level: "Intermediate",
      image: "assets/images/core_plank.jpg",
      duration: 5,
    ),
  ],
  "Back": [
    Exercise(
      name: "Pullups",
      reps: "8",
      sets: 3,
      level: "Advanced",
      image: "assets/images/back_pullups.jpg",
      duration: 15,
    ),
    Exercise(
      name: "Superman",
      reps: "12",
      sets: 3,
      level: "Beginner",
      image: "assets/images/back_superman.jpg",
      duration: 10,
    ),
  ],
};