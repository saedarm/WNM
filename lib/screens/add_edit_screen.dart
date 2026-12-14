import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../services/auth_service.dart';
import '../services/wing_repository.dart';
import '../services/places_service.dart';
import '../models/wing_experience.dart';
import '../theme.dart';
import '../widgets/components.dart';

// *** REPLACE WITH YOUR GOOGLE PLACES API KEY ***
const _placesApiKey = 'YOUR_PLACES_API_KEY_HERE';

class AddEditScreen extends StatefulWidget {
  const AddEditScreen({super.key});
  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _auth = AuthService();
  final _repo = WingRepository();
  final _places = PlacesService(_placesApiKey);
  final _uuid = const Uuid();
  final _formKey = GlobalKey<FormState>();

  bool _isEdit = false;
  String _localId = '';
  bool _saving = false;

  // Restaurant
  final _restaurantCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  double? _lat, _lng;
  List<PlacePrediction> _predictions = [];
  Timer? _debounce;

  // Wing details
  String _wingType = '';
  String _wingStyle = '';
  final _wingCountCtrl = TextEditingController(text: '0');
  String _wingSize = '';
  String _sauceStyle = '';
  String _sauceName = '';
  int _spiceLevel = 0;
  List<String> _flavorTags = [];

  // Ratings
  double _overallRating = 0;
  double _sauceRating = 0;
  double _crispinessRating = 0;
  double _meatQualityRating = 0;
  double _valueRating = 0;

  // Extras
  final _sidesCtrl = TextEditingController();
  String _dipSauce = '';
  final _drinkCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _dealCtrl = TextEditingController();

  // Notes & prefs
  final _notesCtrl = TextEditingController();
  bool? _wouldReturn;
  bool? _wouldRecommend;

  // Photos
  final List<String> _existingPhotoUrls = [];
  final List<File> _pendingPhotos = [];

  // Date
  DateTime _visitedAt = DateTime.now();

  // Existing experience data for edit mode
  WingExperience? _existing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('id') && !_isEdit) {
      _isEdit = true;
      _loadExperience(args['id'] as String);
    } else if (!_isEdit && _localId.isEmpty) {
      _localId = _uuid.v4();
      // Pre-fill from map selection (restaurant, address, lat, lng)
      if (args != null && args.containsKey('restaurant')) {
        _restaurantCtrl.text = args['restaurant'] as String? ?? '';
        _addressCtrl.text = args['address'] as String? ?? '';
        _lat = args['lat'] as double?;
        _lng = args['lng'] as double?;
      }
    }
  }

  Future<void> _loadExperience(String id) async {
    final exp = await _repo.getExperience(id);
    if (exp == null || !mounted) return;
    _existing = exp;
    setState(() {
      _localId = exp.id;
      _restaurantCtrl.text = exp.restaurant;
      _addressCtrl.text = exp.address;
      _lat = exp.latitude;
      _lng = exp.longitude;
      _wingType = exp.wingType;
      _wingStyle = exp.wingStyle;
      _wingCountCtrl.text = exp.wingCount.toString();
      _wingSize = exp.wingSize;
      _sauceStyle = exp.sauceStyle;
      _sauceName = exp.sauceName;
      _spiceLevel = exp.spiceLevel;
      _flavorTags = List.from(exp.flavorTags);
      _overallRating = exp.overallRating;
      _sauceRating = exp.sauceRating;
      _crispinessRating = exp.crispinessRating;
      _meatQualityRating = exp.meatQualityRating;
      _valueRating = exp.valueRating;
      _sidesCtrl.text = exp.sides;
      _dipSauce = exp.dipSauce;
      _drinkCtrl.text = exp.drinkPairing;
      _priceCtrl.text = exp.price?.toString() ?? '';
      _dealCtrl.text = exp.dealOrSpecial;
      _notesCtrl.text = exp.notes;
      _wouldReturn = exp.wouldReturn;
      _wouldRecommend = exp.wouldRecommend;
      _existingPhotoUrls.addAll(exp.photoUrls);
      _visitedAt = exp.visitedAt ?? DateTime.now();
    });
  }

  void _onRestaurantChanged(String query) {
    _debounce?.cancel();
    if (query.length < 2) {
      setState(() => _predictions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final results = await _places.autocomplete(query);
      if (mounted) setState(() => _predictions = results);
    });
  }

  Future<void> _selectPrediction(PlacePrediction p) async {
    final details = await _places.getDetails(p.placeId);
    if (details != null && mounted) {
      setState(() {
        _restaurantCtrl.text = details.name;
        _addressCtrl.text = details.address;
        _lat = details.lat;
        _lng = details.lng;
        _predictions = [];
      });
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _pendingPhotos.add(File(picked.path)));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final now = DateTime.now();
      final photoLocalPaths = _pendingPhotos.map((f) => f.path).toList();

      final exp = WingExperience(
        id: _localId,
        firestoreId: _existing?.firestoreId,
        userId: _auth.userId,
        userName: _auth.displayName,
        isPublished: _existing?.isPublished ?? false,
        restaurant: _restaurantCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        latitude: _lat,
        longitude: _lng,
        wingType: _wingType,
        wingStyle: _wingStyle,
        wingCount: int.tryParse(_wingCountCtrl.text) ?? 0,
        wingSize: _wingSize,
        sauceStyle: _sauceStyle,
        sauceName: _sauceName,
        spiceLevel: _spiceLevel,
        flavorTags: _flavorTags,
        overallRating: _overallRating,
        sauceRating: _sauceRating,
        crispinessRating: _crispinessRating,
        meatQualityRating: _meatQualityRating,
        valueRating: _valueRating,
        sides: _sidesCtrl.text.trim(),
        dipSauce: _dipSauce,
        drinkPairing: _drinkCtrl.text.trim(),
        price: double.tryParse(_priceCtrl.text),
        dealOrSpecial: _dealCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        wouldReturn: _wouldReturn,
        wouldRecommend: _wouldRecommend,
        photoLocalPaths: [
          ...(_existing?.photoLocalPaths ?? []),
          ...photoLocalPaths,
        ],
        photoUrls: _existingPhotoUrls,
        createdAt: _existing?.createdAt ?? now,
        updatedAt: now,
        visitedAt: _visitedAt,
        publishedAt: _existing?.publishedAt,
      );

      if (_isEdit) {
        await _repo.updateExperience(exp);
      } else {
        await _repo.saveExperience(exp);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Experience' : 'New Experience'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Restaurant ---
            const SectionHeader(title: 'Restaurant'),
            TextFormField(
              controller: _restaurantCtrl,
              decoration: const InputDecoration(
                labelText: 'Restaurant Name',
                prefixIcon: Icon(Icons.restaurant),
              ),
              onChanged: _onRestaurantChanged,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a restaurant' : null,
            ),
            if (_predictions.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: WingColors.darkCard,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: _predictions
                      .map((p) => ListTile(
                            dense: true,
                            title: Text(p.description,
                                style: TextStyle(color: WingColors.textPrimary, fontSize: 13)),
                            onTap: () => _selectPrediction(p),
                          ))
                      .toList(),
                ),
              ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.location_on),
              ),
            ),
            const SizedBox(height: 8),

            // Date picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today, color: WingColors.wingAmber),
              title: Text(
                'Visited: ${_visitedAt.month}/${_visitedAt.day}/${_visitedAt.year}',
                style: TextStyle(color: WingColors.textPrimary),
              ),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _visitedAt,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _visitedAt = d);
              },
            ),

            const SizedBox(height: 16),

            // --- Wing Details ---
            const SectionHeader(title: 'Wing Details'),
            ChipSelector(
              label: 'Type',
              options: WingExperience.wingTypes,
              selected: _wingType,
              onSelected: (v) => setState(() => _wingType = v),
            ),
            const SizedBox(height: 8),
            ChipSelector(
              label: 'Style',
              options: WingExperience.wingStyles,
              selected: _wingStyle,
              onSelected: (v) => setState(() => _wingStyle = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _wingCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Count'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ChipSelector(
                    label: 'Size',
                    options: WingExperience.wingSizes,
                    selected: _wingSize,
                    onSelected: (v) => setState(() => _wingSize = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- Sauce ---
            const SectionHeader(title: 'Sauce'),
            ChipSelector(
              label: 'Sauce',
              options: WingExperience.popularSauces,
              selected: _sauceName,
              onSelected: (v) => setState(() => _sauceName = v),
              wrap: true,
            ),
            const SizedBox(height: 8),
            ChipSelector(
              label: 'Application',
              options: WingExperience.sauceStyles,
              selected: _sauceStyle,
              onSelected: (v) => setState(() => _sauceStyle = v),
            ),
            const SizedBox(height: 12),
            SpiceLevelSlider(
              value: _spiceLevel,
              onChanged: (v) => setState(() => _spiceLevel = v),
            ),
            const SizedBox(height: 8),
            ChipSelector(
              label: 'Flavors',
              options: WingExperience.flavorTagOptions,
              selectedMulti: _flavorTags,
              onMultiSelected: (tags) => setState(() => _flavorTags = tags),
              multiSelect: true,
              wrap: true,
            ),

            const SizedBox(height: 16),

            // --- Ratings ---
            const SectionHeader(title: 'Ratings'),
            StarRatingBar(label: 'Overall', rating: _overallRating,
                onChanged: (v) => setState(() => _overallRating = v)),
            StarRatingBar(label: 'Sauce', rating: _sauceRating,
                onChanged: (v) => setState(() => _sauceRating = v)),
            StarRatingBar(label: 'Crispiness', rating: _crispinessRating,
                onChanged: (v) => setState(() => _crispinessRating = v)),
            StarRatingBar(label: 'Meat Quality', rating: _meatQualityRating,
                onChanged: (v) => setState(() => _meatQualityRating = v)),
            StarRatingBar(label: 'Value', rating: _valueRating,
                onChanged: (v) => setState(() => _valueRating = v)),

            const SizedBox(height: 16),

            // --- Extras ---
            const SectionHeader(title: 'Extras'),
            TextFormField(
              controller: _sidesCtrl,
              decoration: const InputDecoration(labelText: 'Sides'),
            ),
            const SizedBox(height: 8),
            ChipSelector(
              label: 'Dip Sauce',
              options: WingExperience.dipSauces,
              selected: _dipSauce,
              onSelected: (v) => setState(() => _dipSauce = v),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _drinkCtrl,
              decoration: const InputDecoration(labelText: 'Drink Pairing'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Price', prefixText: '\$ '),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _dealCtrl,
                    decoration: const InputDecoration(labelText: 'Deal / Special'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- Notes ---
            const SectionHeader(title: 'Notes'),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your thoughts...',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 16),

            // --- Would return / recommend ---
            const SectionHeader(title: 'Verdict'),
            _triToggle('Would Return', _wouldReturn,
                (v) => setState(() => _wouldReturn = v)),
            const SizedBox(height: 8),
            _triToggle('Would Recommend', _wouldRecommend,
                (v) => setState(() => _wouldRecommend = v)),

            const SizedBox(height: 16),

            // --- Photos ---
            const SectionHeader(title: 'Photos'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Existing URLs
                ..._existingPhotoUrls.map((url) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(url,
                              width: 80, height: 80, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _existingPhotoUrls.remove(url)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: WingColors.wingRed,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    )),
                // Pending files
                ..._pendingPhotos.asMap().entries.map((entry) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(entry.value,
                              width: 80, height: 80, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _pendingPhotos.removeAt(entry.key)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: WingColors.wingRed,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    )),
                // Add buttons
                _photoButton(Icons.camera_alt, () => _pickPhoto(ImageSource.camera)),
                _photoButton(Icons.photo_library, () => _pickPhoto(ImageSource.gallery)),
              ],
            ),

            const SizedBox(height: 32),

            // --- Save button ---
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_isEdit ? 'Update Experience' : 'Save to My Wings'),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Saved locally on your device. Publish later to share.',
                style: TextStyle(color: WingColors.textSecondary, fontSize: 12),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _triToggle(String label, bool? value, ValueChanged<bool?> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: TextStyle(color: WingColors.textPrimary)),
        ),
        ChoiceChip(
          label: const Icon(Icons.thumb_up, size: 16),
          selected: value == true,
          onSelected: (_) => onChanged(value == true ? null : true),
          selectedColor: Colors.green.withValues(alpha: 0.3),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: const Icon(Icons.thumb_down, size: 16),
          selected: value == false,
          onSelected: (_) => onChanged(value == false ? null : false),
          selectedColor: WingColors.wingRed.withValues(alpha: 0.3),
        ),
      ],
    );
  }

  Widget _photoButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: WingColors.darkCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: WingColors.wingOrange.withValues(alpha: 0.5)),
        ),
        child: Icon(icon, color: WingColors.wingOrange),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _restaurantCtrl.dispose();
    _addressCtrl.dispose();
    _wingCountCtrl.dispose();
    _sidesCtrl.dispose();
    _drinkCtrl.dispose();
    _priceCtrl.dispose();
    _dealCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }
}
