import 'package:flutter/material.dart';

import 'createCircle_form.dart';

class CreateCircleScreen extends StatelessWidget {
  const CreateCircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6D9FC),
      appBar: AppBar(
        title: const Text('Create Circle'),
        centerTitle: true,
        backgroundColor: const Color(0xFFE6D9FC),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: const SafeArea(child: CreateCircleForm()),
    );
  }
}
