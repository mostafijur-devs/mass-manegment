
import '../models/meal_plan.dart';
import '../services/database_helper.dart';
import 'i_mess_repository.dart';

class MealPlanRepository implements IMealPlanRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  Future<int> insertMealPlan(MealPlan mealPlan) {
    return _dbHelper.insertMealPlan(mealPlan);
  }

  @override
  Future<List<MealPlan>> getMealPlans() {
    return _dbHelper.getMealPlans();
  }

  @override
  Future<int> updateMealPlan(MealPlan mealPlan) {
    return _dbHelper.updateMealPlan(mealPlan);
  }

  @override
  Future<int> deleteMealPlan(int id) {
    return _dbHelper.deleteMealPlan(id);
  }
}
