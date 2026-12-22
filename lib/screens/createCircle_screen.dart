import 'package:flutter/material.dart';

import 'createCircle_form.dart';

class CreateCircleScreen extends StatelessWidget {
  const CreateCircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF151129),
      appBar: AppBar(
        title: const Text('Create Circle'),
        centerTitle: true,
        backgroundColor: const Color(0xFF151129),
        foregroundColor: const Color(0xFFF0ECFA),
        elevation: 0,
      ),
      body: const SafeArea(child: CreateCircleForm()),
    );
  }
}
