import 'package:flutter/material.dart';

import '../models/circle.dart';
import 'createCircle_form.dart';

/// Opens the circle form in a dialog to edit [circle].
/// Returns the updated circle, or null if the user cancels.
Future<Circle?> showEditCircleDialog(BuildContext context, Circle circle) {
  return showDialog<Circle>(
    context: context,
    builder: (dialogContext) => Dialog(
      child: SizedBox(
        width: 520,
        height: MediaQuery.sizeOf(dialogContext).height * 0.8,
        child: CreateCircleForm(circle: circle),
      ),
    ),
  );
}
