import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/wing_repository.dart';
import '../models/wing_experience.dart';
import '../theme.dart';
import '../widgets/components.dart';

/// Shows the current user's locally stored wing experiences.
class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});
  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  final _auth = AuthService();
  final _repo = WingRepository();
  List<WingExperience> _experiences = [];
  bool _loading = true;
  String _filter = 'All'; // All, Published, Local Only

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final exps = await _repo.getUserExperiences(_auth.userId);
    setState(() {
      _experiences = exps;
      _loading = false;
    });
  }

  List<WingExperience> get _filtered {
    switch (_filter) {
      case 'Published':
        return _experiences.where((e) => e.isPublished).toList();
      case 'Local Only':
        return _experiences.where((e) => !e.isPublished).toList();
      default:
        return _experiences;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['All', 'Published', 'Local Only'].map((f) {
                final selected = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = f),
                    selectedColor: WingColors.wingOrange.withValues(alpha: 0.3),
                    checkmarkColor: WingColors.wingOrange,
                  ),
                );
              }).toList(),
            ),
          ),

          // Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${_filtered.length} experience${_filtered.length == 1 ? '' : 's'}',
                  style: TextStyle(color: WingColors.textSecondary, fontSize: 13),
                ),
                const Spacer(),
                Text(
                  '${_experiences.where((e) => e.isPublished).length} published',
                  style: TextStyle(color: WingColors.wingOrange, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // List
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: WingColors.wingOrange))
                : _filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.restaurant_menu,
                                color: WingColors.textSecondary, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              'No wings yet.\nTap + to log your first!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: WingColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: WingColors.wingOrange,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (context, i) {
                            final exp = _filtered[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: WingCard(
                                experience: exp,
                                showPublishBadge: true,
                                onTap: () async {
                                  await Navigator.pushNamed(context, '/view',
                                      arguments: {
                                        'id': exp.id,
                                        'isPublic': false,
                                      });
                                  _load(); // refresh on return
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add');
          _load();
        },
        backgroundColor: WingColors.wingOrange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
