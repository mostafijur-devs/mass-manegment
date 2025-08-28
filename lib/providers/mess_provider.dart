
import 'package:flutter/foundation.dart';

import '../models/contribution.dart';
import '../models/expense.dart';
import '../models/meal_plan.dart';
import '../models/member.dart';
import '../repositories/contribution_repository.dart';
import '../repositories/expense_repository.dart';
import '../repositories/i_mess_repository.dart';
import '../repositories/meal_plan_repository.dart';
import '../repositories/member_repository.dart';

class MessProvider with ChangeNotifier {
  // Use repository interfaces instead of DatabaseHelper directly
  final IMemberRepository _memberRepository = MemberRepository();
  final IMealPlanRepository _mealPlanRepository = MealPlanRepository();
  final IExpenseRepository _expenseRepository = ExpenseRepository();
  final IContributionRepository _contributionRepository = ContributionRepository();

  List<Member> _members = [];
  List<MealPlan> _mealPlans = [];
  List<Expense> _expenses = [];
  List<Contribution> _contributions = [];
  bool _isLoading = true;

  List<Member> get members => _members;
  List<MealPlan> get mealPlans => _mealPlans;
  List<Expense> get expenses => _expenses;
  List<Contribution> get contributions => _contributions;
  bool get isLoading => _isLoading;

  MessProvider() {
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _members = await _memberRepository.getMembers();
      _mealPlans = await _mealPlanRepository.getMealPlans();
      _expenses = await _expenseRepository.getExpenses();
      _contributions = await _contributionRepository.getContributions();
    } catch (e) {
      debugPrint('Error loading all data: $e');
      // Consider adding more robust error handling, e.g., showing a user-friendly message
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Member Operations ---
  Future<void> addMember(Member member) async {
    try {
      await _memberRepository.insertMember(member);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error adding member: $e');
    }
  }

  Future<void> updateMember(Member member) async {
    try {
      await _memberRepository.updateMember(member);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error updating member: $e');
    }
  }

  Future<void> deleteMember(int id) async {
    try {
      await _memberRepository.deleteMember(id);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error deleting member: $e');
    }
  }

  // --- Meal Plan Operations ---
  Future<void> addMealPlan(MealPlan mealPlan) async {
    try {
      await _mealPlanRepository.insertMealPlan(mealPlan);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error adding meal plan: $e');
    }
  }

  Future<void> updateMealPlan(MealPlan mealPlan) async {
    try {
      await _mealPlanRepository.updateMealPlan(mealPlan);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error updating meal plan: $e');
    }
  }

  Future<void> deleteMealPlan(int id) async {
    try {
      await _mealPlanRepository.deleteMealPlan(id);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error deleting meal plan: $e');
    }
  }

  // --- Expense Operations ---
  Future<void> addExpense(Expense expense) async {
    try {
      await _expenseRepository.insertExpense(expense);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error adding expense: $e');
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      await _expenseRepository.updateExpense(expense);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error updating expense: $e');
    }
  }

  Future<void> deleteExpense(int id) async {
    try {
      await _expenseRepository.deleteExpense(id);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error deleting expense: $e');
    }
  }

  // --- Contribution Operations ---
  Future<void> addContribution(Contribution contribution) async {
    try {
      await _contributionRepository.insertContribution(contribution);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error adding contribution: $e');
    }
  }

  Future<void> updateContribution(Contribution contribution) async {
    try {
      await _contributionRepository.updateContribution(contribution);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error updating contribution: $e');
    }
  }

  Future<void> deleteContribution(int id) async {
    try {
      await _contributionRepository.deleteContribution(id);
      await _loadAllData();
    } catch (e) {
      debugPrint('Error deleting contribution: $e');
    }
  }

  // Helper to get a member by ID (useful for displaying names in expenses/contributions)
  Member? getMemberById(int id) {
    try {
      return _members.firstWhere((member) => member.id == id);
    } catch (e) {
      return null;
    }
  }
}
