import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/wing_repository.dart';
import '../models/wing_experience.dart';
import '../theme.dart';
import '../widgets/components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  final _repo = WingRepository();
  final int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [WingColors.darkBg, WingColors.darkSurface],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // --- Banner ---
              SliverToBoxAdapter(
                child: _buildBanner(),
              ),

              // --- Quick actions ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: _buildQuickActions(),
                ),
              ),

              // --- Recent from the community ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Recent from the Community',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: WingColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ),

              // Public feed preview
              SliverToBoxAdapter(
                child: _buildPublicPreview(),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBanner() {
    final isLoggedIn = _auth.isLoggedIn;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [WingColors.wingOrange, WingColors.wingRed],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: Colors.white, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Wings Near Me',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        )),
                    Text(
                      'Rate. Share. Find the best wings.',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14),
                    ),
                  ],
                ),
              ),
              if (isLoggedIn)
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white70),
                  onPressed: () async {
                    await _auth.logout();
                    if (mounted) setState(() {});
                  },
                ),
            ],
          ),
          if (isLoggedIn) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Signed in as ${_auth.displayName}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: const Text('Sign In'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: WingColors.wingOrange,
                    ),
                    child: const Text('Create Account'),
                  ),
                ),
              ],
            ),
          ],
          // Created by line
          const SizedBox(height: 12),
          Text(
            'Created by Sam & Ian',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final isLoggedIn = _auth.isLoggedIn;
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.add_circle_outline,
            label: 'New\nExperience',
            color: WingColors.wingOrange,
            onTap: () {
              if (!isLoggedIn) {
                _showSignInPrompt();
                return;
              }
              Navigator.pushNamed(context, '/add');
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.list_alt,
            label: 'My\nWings',
            color: WingColors.wingAmber,
            onTap: () {
              if (!isLoggedIn) {
                _showSignInPrompt();
                return;
              }
              Navigator.pushNamed(context, '/my-wings');
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.explore,
            label: 'Public\nFeed',
            color: WingColors.wingRed,
            onTap: () => Navigator.pushNamed(context, '/feed'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.map,
            label: 'Wing\nMap',
            color: WingColors.wingBrown,
            onTap: () => Navigator.pushNamed(context, '/map'),
          ),
        ),
      ],
    );
  }

  Widget _buildPublicPreview() {
    return StreamBuilder<List<WingExperience>>(
      stream: _repo.getPublicFeed(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: WingColors.wingOrange),
            ),
          );
        }
        final experiences = snapshot.data ?? [];
        if (experiences.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.restaurant, color: WingColors.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No wings shared yet.\nBe the first!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: WingColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }
        // Show up to 5 recent
        final preview = experiences.take(5).toList();
        return Column(
          children: preview
              .map((exp) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: WingCard(
                      experience: exp,
                      onTap: () => Navigator.pushNamed(context, '/view',
                          arguments: {'experience': exp, 'isPublic': true}),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }

  void _showSignInPrompt() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Sign in to track your wings!'),
        action: SnackBarAction(
          label: 'SIGN IN',
          onPressed: () => Navigator.pushNamed(context, '/login'),
        ),
        backgroundColor: WingColors.darkCard,
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentTab,
      onTap: (i) {
        switch (i) {
          case 0: break; // already home
          case 1:
            if (!_auth.isLoggedIn) { _showSignInPrompt(); return; }
            Navigator.pushNamed(context, '/my-wings');
          case 2: Navigator.pushNamed(context, '/feed');
          case 3: Navigator.pushNamed(context, '/map');
        }
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: WingColors.darkCard,
      selectedItemColor: WingColors.wingOrange,
      unselectedItemColor: WingColors.textSecondary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'My Wings'),
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Feed'),
        BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: WingColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: WingColors.textPrimary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
