class FitnessMetricsCalculator {
  final int dailyStepGoal;
  final int dailyCalorieGoal;
  final double dailyDurationGoalMinutes;

  FitnessMetricsCalculator({
    this.dailyStepGoal = 4000,
    this.dailyCalorieGoal = 400,
    this.dailyDurationGoalMinutes = 30,
  });

  // Calculate step percentage (capped at 100%)
  double calculateStepPercentage(int currentSteps) {
    double percentage = (currentSteps / dailyStepGoal) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  // Calculate calorie percentage (capped at 100%)
  double calculateCaloriePercentage(int currentCalories) {
    double percentage = (currentCalories / dailyCalorieGoal) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  // Calculate duration percentage (capped at 100%)
  double calculateDurationPercentage(double currentDurationMinutes) {
    double percentage = (currentDurationMinutes / dailyDurationGoalMinutes) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  // Get all metrics at once as a Map
  Map<String, double> getAllMetrics({
    required int steps,
    required int calories,
    required double durationMinutes,
  }) {
    return {
      'steps': calculateStepPercentage(steps),
      'calories': calculateCaloriePercentage(calories),
      'duration': calculateDurationPercentage(durationMinutes),
    };
  }
}