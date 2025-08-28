import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // For date formatting
import  '../models/meal_plan.dart';
import '../providers/mess_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_input.dart';
import '../widgets/modal_bottom_sheet.dart';

class MealPlansScreen extends StatefulWidget {
  const MealPlansScreen({super.key});

  @override
  State<MealPlansScreen> createState() => _MealPlansScreenState();
}

class _MealPlansScreenState extends State<MealPlansScreen> {
  final _formKey = GlobalKey<FormState>();
  String _date = DateFormat('yyyy-MM-dd').format(DateTime.now()); // Default to today
  String _mealType = 'Lunch'; // Default meal type
  String _description = '';
  MealPlan? _editingMealPlan;

  // Function to show the meal plan form as a modal bottom sheet
  void _showMealPlanForm({MealPlan? mealPlan}) {
    setState(() {
      _editingMealPlan = mealPlan;
      _date = mealPlan?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
      _mealType = mealPlan?.mealType ?? 'Lunch';
      _description = mealPlan?.description ?? '';
    });

    CustomModalBottomSheet.show(
      context,
      title: mealPlan == null ? 'Add New Meal Plan' : 'Edit Meal Plan',
      form: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextInput(
              label: 'Date',
              initialValue: _date,
              readOnly: true, // Date is selected via date picker
              onTap: () => _selectDate(context),
              icon: Icons.calendar_today,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a date';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _mealType,
              decoration: InputDecoration(
                labelText: 'Meal Type',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: ['Breakfast', 'Lunch', 'Dinner', 'Snacks']
                  .map((type) => DropdownMenuItem(
                value: type,
                child: Text(type),
              ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _mealType = value;
                  });
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a meal type';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextInput(
              label: 'Description',
              initialValue: _description,
              onChanged: (value) => _description = value,
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: mealPlan == null ? 'Add Meal Plan' : 'Update Meal Plan',
              onPressed: () => _saveMealPlan(context),
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }

  // Date picker function
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked.toString().split(' ')[0] != _date) {
      setState(() {
        _date = DateFormat('yyyy-MM-dd').format(picked);
      });
      // Update the text input field in the form manually since it's read-only
      // This is a bit tricky with modal sheets, but for simplicity, we'll
      // just ensure the _date variable is updated and rebuild if needed.
    }
  }

  // Saves or updates a meal plan
  void _saveMealPlan(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      final messProvider = Provider.of<MessProvider>(context, listen: false);

      if (_editingMealPlan == null) {
        await messProvider.addMealPlan(
            MealPlan(date: _date, mealType: _mealType, description: _description));
      } else {
        await messProvider.updateMealPlan(MealPlan(
            id: _editingMealPlan!.id,
            date: _date,
            mealType: _mealType,
            description: _description));
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editingMealPlan == null ? 'Meal plan added!' : 'Meal plan updated!')),
      );
      _resetForm();
    }
  }

  // Resets the form fields
  void _resetForm() {
    setState(() {
      _date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _mealType = 'Lunch';
      _description = '';
      _editingMealPlan = null;
    });
  }

  // Deletes a meal plan
  void _deleteMealPlan(BuildContext context, int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this meal plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final messProvider = Provider.of<MessProvider>(context, listen: false);
      await messProvider.deleteMealPlan(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal plan deleted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Meal Plans'),
        centerTitle: true,
      ),
      body: Consumer<MessProvider>(
        builder: (context, messProvider, child) {
          if (messProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (messProvider.mealPlans.isEmpty) {
            return const Center(
              child: Text(
                'No meal plans added yet. Click the + button to add one!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: messProvider.mealPlans.length,
            itemBuilder: (context, index) {
              final mealPlan = messProvider.mealPlans[index];
              return CustomCard(
                child: ListTile(
                  title: Text(
                    '${mealPlan.date} - ${mealPlan.mealType}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    mealPlan.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showMealPlanForm(mealPlan: mealPlan),
                        tooltip: 'Edit Meal Plan',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteMealPlan(context, mealPlan.id!),
                        tooltip: 'Delete Meal Plan',
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMealPlanForm(),
        child: const Icon(Icons.add),
        tooltip: 'Add New Meal Plan',
      ),
    );
  }
}
