import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../providers/mess_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_text_input.dart';
import '../widgets/modal_bottom_sheet.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _formKey = GlobalKey<FormState>(); // Global key for form validation
  String _name = '';
  String _contact = '';
  Member? _editingMember; // Stores the member being edited

  // Function to show the member form as a modal bottom sheet
  void _showMemberForm({Member? member}) {
    setState(() {
      _editingMember = member; // Set the member to be edited
      _name = member?.name ?? ''; // Pre-fill name if editing
      _contact = member?.contact ?? ''; // Pre-fill contact if editing
    });

    CustomModalBottomSheet.show(
      context,
      title: member == null ? 'Add New Member' : 'Edit Member',
      form: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min, // Make column take minimum space
          children: [
            CustomTextInput(
              label: 'Name',
              initialValue: _name,
              onChanged: (value) => _name = value,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextInput(
              label: 'Contact',
              initialValue: _contact,
              onChanged: (value) => _contact = value,
              keyboardType: TextInputType.phone, // Suggest phone keyboard
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: member == null ? 'Add Member' : 'Update Member',
              onPressed: () => _saveMember(context), // Call save method
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }

  // Saves or updates a member in the database
  void _saveMember(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) { // Validate the form
      _formKey.currentState?.save(); // Save form fields

      final messProvider = Provider.of<MessProvider>(context, listen: false);

      if (_editingMember == null) {
        // Add new member
        await messProvider.addMember(Member(name: _name, contact: _contact));
      } else {
        // Update existing member
        await messProvider.updateMember(
            Member(id: _editingMember!.id, name: _name, contact: _contact));
      }

      Navigator.of(context).pop(); // Close the modal sheet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editingMember == null ? 'Member added!' : 'Member updated!')),
      );
      _resetForm(); // Reset form state
    }
  }

  // Resets the form fields and editing state
  void _resetForm() {
    setState(() {
      _name = '';
      _contact = '';
      _editingMember = null;
    });
  }

  // Deletes a member
  void _deleteMember(BuildContext context, int id) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this member?'),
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
      await messProvider.deleteMember(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member deleted!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Members'),
        centerTitle: true,
      ),
      body: Consumer<MessProvider>( // Consumer listens to changes in MessProvider
        builder: (context, messProvider, child) {
          if (messProvider.isLoading) {
            return const Center(child: CircularProgressIndicator()); // Show loading spinner
          }

          if (messProvider.members.isEmpty) {
            return const Center(
              child: Text(
                'No members added yet. Click the + button to add one!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: messProvider.members.length,
            itemBuilder: (context, index) {
              final member = messProvider.members[index];
              return CustomCard(
                child: ListTile(
                  title: Text(
                    member.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade800,
                    ),
                  ),
                  subtitle: Text(
                    member.contact,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min, // Row takes minimum width
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showMemberForm(member: member),
                        tooltip: 'Edit Member',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteMember(context, member.id!),
                        tooltip: 'Delete Member',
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
        onPressed: () => _showMemberForm(), // Show form to add new member
        child: const Icon(Icons.add),
        tooltip: 'Add New Member',
      ),
    );
  }
}
