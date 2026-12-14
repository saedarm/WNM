import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/auth_service.dart';
import '../services/wing_repository.dart';
import '../models/wing_experience.dart';
import '../theme.dart';

class ViewExperienceScreen extends StatefulWidget {
  const ViewExperienceScreen({super.key});
  @override
  State<ViewExperienceScreen> createState() => _ViewExperienceScreenState();
}

class _ViewExperienceScreenState extends State<ViewExperienceScreen> {
  final _auth = AuthService();
  final _repo = WingRepository();
  WingExperience? _exp;
  bool _publishing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) return;

    if (args.containsKey('experience')) {
      _exp = args['experience'] as WingExperience;
    } else if (args.containsKey('id')) {
      _loadLocal(args['id'] as String);
    }
  }

  Future<void> _loadLocal(String id) async {
    final exp = await _repo.getExperience(id);
    if (mounted) setState(() => _exp = exp);
  }

  bool get _isOwner =>
      _auth.isLoggedIn && _exp != null && _exp!.userId == _auth.userId;

  Future<void> _togglePublish() async {
    if (_exp == null) return;
    setState(() => _publishing = true);
    try {
      if (_exp!.isPublished) {
        final updated = await _repo.unpublishExperience(_exp!);
        setState(() => _exp = updated);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from public feed')),
          );
        }
      } else {
        final updated = await _repo.publishExperience(_exp!);
        setState(() => _exp = updated);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Published to the community!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Experience'),
        content: Text(_exp!.isPublished
            ? 'This will also remove it from the public feed.'
            : 'This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: WingColors.wingRed)),
          ),
        ],
      ),
    );
    if (confirm != true || _exp == null) return;
    await _repo.deleteExperience(_exp!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_exp == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator(color: WingColors.wingOrange)),
      );
    }
    final exp = _exp!;
    final photos = exp.allPhotos;

    return Scaffold(
      appBar: AppBar(
        title: Text(exp.restaurant.isNotEmpty ? exp.restaurant : 'Wing Experience'),
        actions: [
          if (_isOwner) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await Navigator.pushNamed(context, '/edit', arguments: {'id': exp.id});
                _loadLocal(exp.id);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photos
            if (photos.isNotEmpty) _buildPhotoGallery(photos),

            // User & publish status
            _buildInfoRow(exp),
            const SizedBox(height: 16),

            // Restaurant info
            _buildCard('Restaurant', [
              if (exp.restaurant.isNotEmpty) _infoLine(Icons.restaurant, exp.restaurant),
              if (exp.address.isNotEmpty) _infoLine(Icons.location_on, exp.address),
              if (exp.visitedAt != null)
                _infoLine(Icons.calendar_today,
                    '${exp.visitedAt!.month}/${exp.visitedAt!.day}/${exp.visitedAt!.year}'),
            ]),

            // Wing details
            _buildCard('Wing Details', [
              if (exp.wingType.isNotEmpty) _infoLine(Icons.category, 'Type: ${exp.wingType}'),
              if (exp.wingStyle.isNotEmpty) _infoLine(Icons.local_fire_department, 'Style: ${exp.wingStyle}'),
              if (exp.wingCount > 0) _infoLine(Icons.format_list_numbered, 'Count: ${exp.wingCount}'),
              if (exp.wingSize.isNotEmpty) _infoLine(Icons.straighten, 'Size: ${exp.wingSize}'),
            ]),

            // Sauce
            _buildCard('Sauce', [
              if (exp.sauceName.isNotEmpty) _infoLine(Icons.water_drop, exp.sauceName),
              if (exp.sauceStyle.isNotEmpty) _infoLine(Icons.style, exp.sauceStyle),
              _infoLine(Icons.whatshot, 'Spice: ${exp.spiceLevel}/10'),
              if (exp.flavorTags.isNotEmpty)
                Wrap(
                  spacing: 6,
                  children: exp.flavorTags
                      .map((t) => Chip(
                            label: Text(t, style: const TextStyle(fontSize: 12)),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
            ]),

            // Ratings
            _buildCard('Ratings', [
              _ratingRow('Overall', exp.overallRating),
              _ratingRow('Sauce', exp.sauceRating),
              _ratingRow('Crispiness', exp.crispinessRating),
              _ratingRow('Meat Quality', exp.meatQualityRating),
              _ratingRow('Value', exp.valueRating),
            ]),

            // Extras
            if (_hasExtras(exp))
              _buildCard('Extras', [
                if (exp.sides.isNotEmpty) _infoLine(Icons.dinner_dining, 'Sides: ${exp.sides}'),
                if (exp.dipSauce.isNotEmpty) _infoLine(Icons.local_dining, 'Dip: ${exp.dipSauce}'),
                if (exp.drinkPairing.isNotEmpty)
                  _infoLine(Icons.local_bar, 'Drink: ${exp.drinkPairing}'),
                if (exp.price != null) _infoLine(Icons.attach_money, '\$${exp.price!.toStringAsFixed(2)}'),
                if (exp.dealOrSpecial.isNotEmpty)
                  _infoLine(Icons.local_offer, exp.dealOrSpecial),
              ]),

            // Notes
            if (exp.notes.isNotEmpty)
              _buildCard('Notes', [
                Text(exp.notes, style: TextStyle(color: WingColors.textPrimary)),
              ]),

            // Would return / recommend
            _buildCard('Verdict', [
              _verdictRow('Would Return', exp.wouldReturn),
              _verdictRow('Would Recommend', exp.wouldRecommend),
            ]),

            const SizedBox(height: 24),

            // Publish button (owner only)
            if (_isOwner)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _publishing ? null : _togglePublish,
                  icon: _publishing
                      ? const SizedBox(
                          height: 18, width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(exp.isPublished ? Icons.cloud_off : Icons.cloud_upload),
                  label: Text(exp.isPublished
                      ? 'Remove from Public Feed'
                      : 'Share with the World'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        exp.isPublished ? WingColors.wingBrown : WingColors.wingOrange,
                  ),
                ),
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGallery(List<String> photos) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        itemBuilder: (context, i) {
          final photo = photos[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: photo.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: photo,
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        width: 200,
                        color: WingColors.darkCard,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    )
                  : Image.file(File(photo),
                      width: 200, height: 200, fit: BoxFit.cover),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(WingExperience exp) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(Icons.person, color: WingColors.wingAmber, size: 18),
          const SizedBox(width: 6),
          Text(exp.userName,
              style: TextStyle(color: WingColors.wingAmber, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (exp.isPublished)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: WingColors.wingOrange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.public, color: WingColors.wingOrange, size: 14),
                  SizedBox(width: 4),
                  Text('Published',
                      style: TextStyle(color: WingColors.wingOrange, fontSize: 12)),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: WingColors.textSecondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_android, color: WingColors.textSecondary, size: 14),
                  const SizedBox(width: 4),
                  Text('Local Only',
                      style: TextStyle(color: WingColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    final filtered = children.where((w) => w is! SizedBox).toList();
    if (filtered.isEmpty) return const SizedBox.shrink();
    return Card(
      color: WingColors.darkCard,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                  color: WingColors.wingOrange,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                )),
            const SizedBox(height: 10),
            ...children.expand((w) => [w, const SizedBox(height: 6)]),
          ],
        ),
      ),
    );
  }

  Widget _infoLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: WingColors.textSecondary, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(color: WingColors.textPrimary))),
      ],
    );
  }

  Widget _ratingRow(String label, double rating) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: TextStyle(color: WingColors.textSecondary, fontSize: 13)),
        ),
        ...List.generate(5, (i) => Icon(
              i < rating ? Icons.star : Icons.star_border,
              color: WingColors.wingAmber,
              size: 18,
            )),
        const SizedBox(width: 6),
        Text(rating.toStringAsFixed(1),
            style: TextStyle(color: WingColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _verdictRow(String label, bool? value) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: TextStyle(color: WingColors.textSecondary)),
        ),
        Icon(
          value == null
              ? Icons.remove
              : value
                  ? Icons.thumb_up
                  : Icons.thumb_down,
          color: value == null
              ? WingColors.textSecondary
              : value
                  ? Colors.green
                  : WingColors.wingRed,
          size: 20,
        ),
      ],
    );
  }

  bool _hasExtras(WingExperience exp) {
    return exp.sides.isNotEmpty ||
        exp.dipSauce.isNotEmpty ||
        exp.drinkPairing.isNotEmpty ||
        exp.price != null ||
        exp.dealOrSpecial.isNotEmpty;
  }
}
