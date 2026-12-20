
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/circle.dart';
import 'createCircle_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Navigate to Create Circle Screen.
  // The form saves the circle itself and returns it, or null if cancelled.
  Future<void> _onNewCircle() async {
    final created = await Navigator.push<Circle>(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateCircleScreen(),
      ),
    );

    if (created == null || !mounted) return;

    // Refresh UI
    setState(() {});
  }

  // Display circle details
  void _openCircle(Circle circle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${circle.name} selected'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // Get all circles
    final circles = AppScope.of(context).circles.getAll();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SplitMate',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Welcome section
            const Text(
              'Welcome back!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Manage your shared expenses easily.',
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme.secondary,
              ),
            ),

            const SizedBox(height: 28),

            // Circle section header
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Circles',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              ],
            ),

            const SizedBox(height: 16),

            // Circle list or empty state
            Expanded(
              child: circles.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      itemCount: circles.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),

                      itemBuilder: (context, index) {
                        final circle = circles[index];

                        return _buildCircleCard(circle);
                      },
                    ),
            ),
          ],
        ),
      ),

      // Floating create button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onNewCircle,
        icon: const Icon(Icons.add),
        label: const Text('Create Circle'),
      ),
    );
  }

  // Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Icon(
            Icons.groups_outlined,
            size: 75,
            color: Theme.of(context).colorScheme.secondary,
          ),

          const SizedBox(height: 16),

          const Text(
            'No circles yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Create your first circle to start\n'
            'sharing expenses with friends.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 20),

       
        ],
      ),
    );
  }

  // Circle card
  Widget _buildCircleCard(Circle circle) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),

        leading: CircleAvatar(
          radius: 25,
          child: const Icon(Icons.groups),
        ),

        title: Text(
          circle.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(circle.description),

              const SizedBox(height: 5),

              Text(
                '${circle.members.length} members',
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme.secondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        trailing: const Icon(Icons.chevron_right),

        onTap: () => _openCircle(circle),
      ),
    );
  }
}
