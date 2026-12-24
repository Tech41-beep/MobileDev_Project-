import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/circle.dart';
import '../service/service_exception.dart';

/// Asks the user to confirm, then deletes [circle] with all its
/// expenses and settlements.
/// Returns true if the circle was deleted.
Future<bool> deleteCircleWithConfirm(
  BuildContext context,
  Circle circle,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete circle?'),
      content: Text(
        'Delete "${circle.name}" and all its expenses and settlements?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return false;

  try {
    AppScope.of(context).circles.delete(circle.id);
    return true;
  } on ServiceException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
    return false;
  }
}
