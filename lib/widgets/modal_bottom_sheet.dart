import 'package:flutter/material.dart';

class CustomModalBottomSheet {
  static void show(
      BuildContext context, {
        required String title,
        required Widget form,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows sheet to take full height if needed
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)), // Rounded top corners
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            // Adjust padding to avoid keyboard covering inputs
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView( // Allows content to scroll if it overflows
            child: Column(
              mainAxisSize: MainAxisSize.min, // Takes minimum space vertically
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey.shade800,
                  ),
                ),
                const Divider(height: 30, thickness: 1), // Separator
                form, // The form widget provided by the calling screen
              ],
            ),
          ),
        );
      },
    );
  }
}
