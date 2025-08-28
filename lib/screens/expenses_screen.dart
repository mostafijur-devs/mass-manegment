import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/member.dart';
import '../providers/mess_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_input.dart';
import '../widgets/modal_bottom_sheet.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _formKey = GlobalKey<FormState>();
  String _date = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String _description = '';
  double _amount = 0.0;
  String _category = 'Groceries'; // Default category
  int? _paidByMemberId; // ID of the member who paid
  Expense? _editingExpense;

  // List of common expense categories
  final List<String> _expenseCategories = [
    'Groceries',
    'Utilities',
    'Rent',
    'Dining Out',
    'Supplies',
    'Maintenance',
    'Other'
  ];

  // Function to show the expense form as a modal bottom sheet
  void _showExpenseForm({Expense? expense, required List<Member> members}) {
    // Ensure there are members before trying to assign a default
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please add at least one member before adding expenses.')),
      );
      return;
    }

    setState(() {
      _editingExpense = expense;
      _date = expense?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
      _description = expense?.description ?? '';
      _amount = expense?.amount ?? 0.0;
      _category = expense?.category ?? 'Groceries';
      _paidByMemberId = expense?.paidByMemberId ?? members.first.id; // Default to first member
    });

    CustomModalBottomSheet.show(
      context,
      title: expense == null ? 'Add New Expense' : 'Edit Expense',
      form: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextInput(
              label: 'Date',
              initialValue: _date,
              readOnly: true,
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
            CustomTextInput(
              label: 'Description',
              initialValue: _description,
              onChanged: (value) => _description = value,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextInput(
              label: 'Amount',
              initialValue: _amount == 0.0 ? '' : _amount.toString(),
              onChanged: (value) => _amount = double.tryParse(value) ?? 0.0,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty || double.tryParse(value) == null) {
                  return 'Please enter a valid amount';
                }
                if (double.parse(value) <= 0) {
                  return 'Amount must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: _expenseCategories
                  .map((category) => DropdownMenuItem(
                value: category,
                child: Text(category),
              ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _category = value;
                  });
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a category';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _paidByMemberId,
              decoration: InputDecoration(
                labelText: 'Paid By',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: members
                  .map((member) => DropdownMenuItem(
                value: member.id,
                child: Text(member.name),
              ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _paidByMemberId = value;
                  });
                }
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a member who paid';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: expense == null ? 'Add Expense' : 'Update Expense',
              onPressed: () => _saveExpense(context),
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
    }
  }

  // Saves or updates an expense
  void _saveExpense(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      if (_paidByMemberId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a member who paid.')),
        );
        return;
      }

      final messProvider = Provider.of<MessProvider>(context, listen: false);

      if (_editingExpense == null) {
        await messProvider.addExpense(Expense(
          date: _date,
          description: _description,
          amount: _amount,
          category: _category,
          paidByMemberId: _paidByMemberId!,
        ));
      } else {
        await messProvider.updateExpense(Expense(
          id: _editingExpense!.id,
          date: _date,
          description: _description,
          amount: _amount,
          category: _category,
          paidByMemberId: _paidByMemberId!,
        ));
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editingExpense == null ? 'Expense added!' : 'Expense updated!')),
      );
      _resetForm();
    }
  }

  // Resets the form fields
  void _resetForm() {
    setState(() {
      _date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _description = '';
      _amount = 0.0;
      _category = 'Groceries';
      _paidByMemberId = null;
      _editingExpense = null;
    });
  }

  // Deletes an expense
  void _deleteExpense(BuildContext context, int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this expense?'),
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
      await messProvider.deleteExpense(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense deleted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Expenses'),
        centerTitle: true,
      ),
      body: Consumer<MessProvider>(
        builder: (context, messProvider, child) {
          if (messProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (messProvider.expenses.isEmpty) {
            return const Center(
              child: Text(
                'No expenses added yet. Click the + button to add one!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: messProvider.expenses.length,
            itemBuilder: (context, index) {
              final expense = messProvider.expenses[index];
              final paidByMember = messProvider.getMemberById(expense.paidByMemberId);
              return CustomCard(
                child: ListTile(
                  title: Text(
                    '${expense.description} - \$${expense.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    'Date: ${expense.date}, Category: ${expense.category}\nPaid by: ${paidByMember?.name ?? 'Unknown Member'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showExpenseForm(expense: expense, members: messProvider.members),
                        tooltip: 'Edit Expense',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteExpense(context, expense.id!),
                        tooltip: 'Delete Expense',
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
        onPressed: () => _showExpenseForm(members: Provider.of<MessProvider>(context, listen: false).members),
        child: const Icon(Icons.add),
        tooltip: 'Add New Expense',
      ),
    );
  }
}
