import 'package:flutter/material.dart';
import 'package:mobile_project/screens/createCircle_screen.dart';

import '../models/circle.dart';

/// Opens the full-screen form to edit [circle].
/// Returns the updated circle, or null if the user cancels.
Future<Circle?> openEditCircleDialog(BuildContext context, Circle circle) {
  return Navigator.of(context).push<Circle>(
    MaterialPageRoute<Circle>(
      builder: (context) => CreateCircleScreen(circle: circle,)
    )
  );
}
