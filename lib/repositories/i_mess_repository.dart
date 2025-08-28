
// Abstract interface for Member operations
import '../models/contribution.dart';
import '../models/expense.dart';
import '../models/meal_plan.dart';
import '../models/member.dart';

abstract class IMemberRepository {
  Future<int> insertMember(Member member);
  Future<List<Member>> getMembers();
  Future<int> updateMember(Member member);
  Future<int> deleteMember(int id);
}

// Abstract interface for MealPlan operations
abstract class IMealPlanRepository {
  Future<int> insertMealPlan(MealPlan mealPlan);
  Future<List<MealPlan>> getMealPlans();
  Future<int> updateMealPlan(MealPlan mealPlan);
  Future<int> deleteMealPlan(int id);
}

// Abstract interface for Expense operations
abstract class IExpenseRepository {
  Future<int> insertExpense(Expense expense);
  Future<List<Expense>> getExpenses();
  Future<int> updateExpense(Expense expense);
  Future<int> deleteExpense(int id);
}

// Abstract interface for Contribution operations
abstract class IContributionRepository {
  Future<int> insertContribution(Contribution contribution);
  Future<List<Contribution>> getContributions();
  Future<int> updateContribution(Contribution contribution);
  Future<int> deleteContribution(int id);
}
