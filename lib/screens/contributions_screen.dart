import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/contribution.dart';
import '../models/member.dart';
import '../providers/mess_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_input.dart';
import '../widgets/modal_bottom_sheet.dart';

class ContributionsScreen extends StatefulWidget {
  const ContributionsScreen({super.key});

  @override
  State<ContributionsScreen> createState() => _ContributionsScreenState();
}

class _ContributionsScreenState extends State<ContributionsScreen> {
  final _formKey = GlobalKey<FormState>();
  String _date = DateFormat('yyyy-MM-dd').format(DateTime.now());
  int? _memberId; // ID of the contributing member
  double _amount = 0.0;
  Contribution? _editingContribution;

  // Function to show the contribution form as a modal bottom sheet
  void _showContributionForm({Contribution? contribution, required List<Member> members}) {
    // Ensure there are members before trying to assign a default
    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Please add at least one member before adding contributions.')),
      );
      return;
    }

    setState(() {
      _editingContribution = contribution;
      _date = contribution?.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
      _memberId = contribution?.memberId ?? members.first.id; // Default to first member
      _amount = contribution?.amount ?? 0.0;
    });

    CustomModalBottomSheet.show(
      context,
      title: contribution == null ? 'Add New Contribution' : 'Edit Contribution',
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
            DropdownButtonFormField<int>(
              value: _memberId,
              decoration: InputDecoration(
                labelText: 'Member',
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
                    _memberId = value;
                  });
                }
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a member';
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
            const SizedBox(height: 24),
            CustomButton(
              text: contribution == null ? 'Add Contribution' : 'Update Contribution',
              onPressed: () => _saveContribution(context),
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

  // Saves or updates a contribution
  void _saveContribution(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      if (_memberId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a contributing member.')),
        );
        return;
      }

      final messProvider = Provider.of<MessProvider>(context, listen: false);

      if (_editingContribution == null) {
        await messProvider.addContribution(Contribution(
          date: _date,
          memberId: _memberId!,
          amount: _amount,
        ));
      } else {
        await messProvider.updateContribution(Contribution(
          id: _editingContribution!.id,
          date: _date,
          memberId: _memberId!,
          amount: _amount,
        ));
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editingContribution == null ? 'Contribution added!' : 'Contribution updated!')),
      );
      _resetForm();
    }
  }

  // Resets the form fields
  void _resetForm() {
    setState(() {
      _date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _memberId = null;
      _amount = 0.0;
      _editingContribution = null;
    });
  }

  // Deletes a contribution
  void _deleteContribution(BuildContext context, int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this contribution?'),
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
      await messProvider.deleteContribution(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contribution deleted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Contributions'),
        centerTitle: true,
      ),
      body: Consumer<MessProvider>(
        builder: (context, messProvider, child) {
          if (messProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (messProvider.contributions.isEmpty) {
            return const Center(
              child: Text(
                'No contributions added yet. Click the + button to add one!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: messProvider.contributions.length,
            itemBuilder: (context, index) {
              final contribution = messProvider.contributions[index];
              final member = messProvider.getMemberById(contribution.memberId);
              return CustomCard(
                child: ListTile(
                  title: Text(
                    '${member?.name ?? 'Unknown Member'} - \$${contribution.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    'Date: ${contribution.date}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showContributionForm(contribution: contribution, members: messProvider.members),
                        tooltip: 'Edit Contribution',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteContribution(context, contribution.id!),
                        tooltip: 'Delete Contribution',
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
        onPressed: () => _showContributionForm(members: Provider.of<MessProvider>(context, listen: false).members),
        child: const Icon(Icons.add),
        tooltip: 'Add New Contribution',
      ),
    );
  }
}

