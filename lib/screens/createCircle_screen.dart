import 'package:flutter/material.dart';

import 'createCircle_form.dart';
import '../models/circle.dart';

class CreateCircleScreen extends StatelessWidget {
  const CreateCircleScreen({super.key, this.circle});

  final Circle? circle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6D9FC),
      appBar: AppBar(
        title: Text(circle == null ? 'Create Circle' : 'Edit Circle'),
        centerTitle: true,
        backgroundColor: const Color(0xFFE6D9FC),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(child: CreateCircleForm(circle: circle,)),
    );
  }
}
