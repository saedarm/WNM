import 'package:flutter/material.dart';
import '../services/wing_repository.dart';
import '../models/wing_experience.dart';
import '../theme.dart';
import '../widgets/components.dart';

/// Browse all publicly shared wing experiences from the community.
class PublicFeedScreen extends StatelessWidget {
  const PublicFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = WingRepository();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.pushNamed(context, '/map'),
          ),
        ],
      ),
      body: StreamBuilder<List<WingExperience>>(
        stream: repo.getPublicFeed(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: WingColors.wingOrange),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off, color: WingColors.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Could not load feed.\nCheck your connection.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: WingColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          final experiences = snapshot.data ?? [];
          if (experiences.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.restaurant, color: WingColors.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No wings shared yet.\nBe the first to publish!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: WingColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: experiences.length,
            itemBuilder: (context, i) {
              final exp = experiences[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: WingCard(
                  experience: exp,
                  showUser: true,
                  onTap: () => Navigator.pushNamed(context, '/view',
                      arguments: {'experience': exp, 'isPublic': true}),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
