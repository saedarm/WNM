import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/wing_experience.dart';
import '../theme.dart';

// --- Section Header ---
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: WingColors.wingOrange,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// --- Star Rating Bar ---
class StarRatingBar extends StatelessWidget {
  final String label;
  final double rating;
  final ValueChanged<double> onChanged;

  const StarRatingBar({
    super.key,
    required this.label,
    required this.rating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: WingColors.textSecondary)),
          ),
          ...List.generate(5, (i) {
            return GestureDetector(
              onTap: () => onChanged((i + 1).toDouble()),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(
                  i < rating ? Icons.star : Icons.star_border,
                  color: WingColors.wingAmber,
                  size: 28,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// --- Spice Level Slider ---
class SpiceLevelSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const SpiceLevelSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  String get _label {
    if (value == 0) return 'No Spice';
    if (value <= 2) return 'Mild';
    if (value <= 4) return 'Medium';
    if (value <= 6) return 'Hot';
    if (value <= 8) return 'Very Hot';
    return 'Extreme';
  }

  Color get _color {
    if (value <= 2) return Colors.green;
    if (value <= 4) return WingColors.wingAmber;
    if (value <= 6) return WingColors.wingOrange;
    if (value <= 8) return WingColors.wingRed;
    return Colors.purple;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Spice Level', style: TextStyle(color: WingColors.textSecondary)),
            const Spacer(),
            Text('$value/10 - $_label',
                style: TextStyle(color: _color, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: 10,
          divisions: 10,
          activeColor: _color,
          inactiveColor: _color.withValues(alpha: 0.2),
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}

// --- Chip Selector (single or multi) ---
class ChipSelector extends StatelessWidget {
  final String label;
  final List<String> options;
  final String? selected;
  final List<String>? selectedMulti;
  final ValueChanged<String>? onSelected;
  final ValueChanged<List<String>>? onMultiSelected;
  final bool multiSelect;
  final bool wrap;

  const ChipSelector({
    super.key,
    required this.label,
    required this.options,
    this.selected,
    this.selectedMulti,
    this.onSelected,
    this.onMultiSelected,
    this.multiSelect = false,
    this.wrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final chips = options.map((opt) {
      final isSelected = multiSelect
          ? (selectedMulti?.contains(opt) ?? false)
          : opt == selected;

      if (multiSelect) {
        return FilterChip(
          label: Text(opt, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          onSelected: (_) {
            final current = List<String>.from(selectedMulti ?? []);
            if (current.contains(opt)) {
              current.remove(opt);
            } else {
              current.add(opt);
            }
            onMultiSelected?.call(current);
          },
          selectedColor: WingColors.wingOrange.withValues(alpha: 0.3),
          checkmarkColor: WingColors.wingOrange,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        );
      } else {
        return ChoiceChip(
          label: Text(opt, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          onSelected: (_) => onSelected?.call(opt),
          selectedColor: WingColors.wingOrange.withValues(alpha: 0.3),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        );
      }
    }).toList();

    if (wrap) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: WingColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 4, children: chips),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: WingColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: chips
                .expand((c) => [c, const SizedBox(width: 6)])
                .toList(),
          ),
        ),
      ],
    );
  }
}

// --- Wing Card (list item) ---
class WingCard extends StatelessWidget {
  final WingExperience experience;
  final VoidCallback? onTap;
  final bool showUser;
  final bool showPublishBadge;

  const WingCard({
    super.key,
    required this.experience,
    this.onTap,
    this.showUser = false,
    this.showPublishBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final exp = experience;
    final photo = exp.allPhotos.isNotEmpty ? exp.allPhotos.first : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: WingColors.darkCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Photo or placeholder
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: SizedBox(
                width: 80,
                height: 80,
                child: photo != null
                    ? (photo.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: photo, fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: WingColors.darkSurface),
                          )
                        : Image.file(File(photo), fit: BoxFit.cover))
                    : Container(
                        color: WingColors.darkSurface,
                        child: const Icon(Icons.restaurant,
                            color: WingColors.textSecondary, size: 32),
                      ),
              ),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exp.restaurant.isNotEmpty ? exp.restaurant : 'Untitled',
                      style: const TextStyle(
                        color: WingColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Rating
                        ...List.generate(
                          5,
                          (i) => Icon(
                            i < exp.overallRating ? Icons.star : Icons.star_border,
                            color: WingColors.wingAmber,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          exp.overallRating.toStringAsFixed(1),
                          style: const TextStyle(
                              color: WingColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (showUser || showPublishBadge) ...[
                          Text(
                            exp.userName,
                            style: const TextStyle(
                                color: WingColors.wingAmber, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (showPublishBadge && exp.isPublished)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: WingColors.wingOrange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Published',
                                style: TextStyle(
                                    color: WingColors.wingOrange, fontSize: 10)),
                          ),
                        if (exp.sauceName.isNotEmpty) ...[
                          if (showUser || showPublishBadge) const Spacer(),
                          Flexible(
                            child: Text(
                              exp.sauceName,
                              style: const TextStyle(
                                  color: WingColors.textSecondary, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Arrow
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: WingColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
