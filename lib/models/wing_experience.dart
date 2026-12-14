import 'package:cloud_firestore/cloud_firestore.dart';

class WingExperience {
  final String id; // local UUID
  final String? firestoreId; // set when published
  final String userId;
  final String userName;
  final bool isPublished;

  // Restaurant
  final String restaurant;
  final String address;
  final double? latitude;
  final double? longitude;

  // Wing details
  final String wingType;
  final String wingStyle;
  final int wingCount;
  final String wingSize;
  final String sauceStyle;
  final String sauceName;
  final int spiceLevel; // 0-10
  final List<String> flavorTags;

  // Ratings (1-5 stars)
  final double overallRating;
  final double sauceRating;
  final double crispinessRating;
  final double meatQualityRating;
  final double valueRating;

  // Extras
  final String sides;
  final String dipSauce;
  final String drinkPairing;
  final double? price;
  final String dealOrSpecial;

  // Notes
  final String notes;

  // Preferences
  final bool? wouldReturn;
  final bool? wouldRecommend;

  // Photos - local paths before publish, URLs after
  final List<String> photoLocalPaths;
  final List<String> photoUrls;

  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? visitedAt;
  final DateTime? publishedAt;

  WingExperience({
    required this.id,
    this.firestoreId,
    required this.userId,
    required this.userName,
    this.isPublished = false,
    this.restaurant = '',
    this.address = '',
    this.latitude,
    this.longitude,
    this.wingType = '',
    this.wingStyle = '',
    this.wingCount = 0,
    this.wingSize = '',
    this.sauceStyle = '',
    this.sauceName = '',
    this.spiceLevel = 0,
    this.flavorTags = const [],
    this.overallRating = 0,
    this.sauceRating = 0,
    this.crispinessRating = 0,
    this.meatQualityRating = 0,
    this.valueRating = 0,
    this.sides = '',
    this.dipSauce = '',
    this.drinkPairing = '',
    this.price,
    this.dealOrSpecial = '',
    this.notes = '',
    this.wouldReturn,
    this.wouldRecommend,
    this.photoLocalPaths = const [],
    this.photoUrls = const [],
    required this.createdAt,
    required this.updatedAt,
    this.visitedAt,
    this.publishedAt,
  });

  // --- SQLite ---

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestore_id': firestoreId,
      'user_id': userId,
      'user_name': userName,
      'is_published': isPublished ? 1 : 0,
      'restaurant': restaurant,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'wing_type': wingType,
      'wing_style': wingStyle,
      'wing_count': wingCount,
      'wing_size': wingSize,
      'sauce_style': sauceStyle,
      'sauce_name': sauceName,
      'spice_level': spiceLevel,
      'flavor_tags': flavorTags.join('|'),
      'overall_rating': overallRating,
      'sauce_rating': sauceRating,
      'crispiness_rating': crispinessRating,
      'meat_quality_rating': meatQualityRating,
      'value_rating': valueRating,
      'sides': sides,
      'dip_sauce': dipSauce,
      'drink_pairing': drinkPairing,
      'price': price,
      'deal_or_special': dealOrSpecial,
      'notes': notes,
      'would_return': wouldReturn == null ? null : (wouldReturn! ? 1 : 0),
      'would_recommend': wouldRecommend == null ? null : (wouldRecommend! ? 1 : 0),
      'photo_local_paths': photoLocalPaths.join('|'),
      'photo_urls': photoUrls.join('|'),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'visited_at': visitedAt?.toIso8601String(),
      'published_at': publishedAt?.toIso8601String(),
    };
  }

  factory WingExperience.fromMap(Map<String, dynamic> map) {
    return WingExperience(
      id: map['id'] as String,
      firestoreId: map['firestore_id'] as String?,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      isPublished: (map['is_published'] as int?) == 1,
      restaurant: map['restaurant'] as String? ?? '',
      address: map['address'] as String? ?? '',
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      wingType: map['wing_type'] as String? ?? '',
      wingStyle: map['wing_style'] as String? ?? '',
      wingCount: map['wing_count'] as int? ?? 0,
      wingSize: map['wing_size'] as String? ?? '',
      sauceStyle: map['sauce_style'] as String? ?? '',
      sauceName: map['sauce_name'] as String? ?? '',
      spiceLevel: map['spice_level'] as int? ?? 0,
      flavorTags: _splitPipe(map['flavor_tags'] as String?),
      overallRating: (map['overall_rating'] as num?)?.toDouble() ?? 0,
      sauceRating: (map['sauce_rating'] as num?)?.toDouble() ?? 0,
      crispinessRating: (map['crispiness_rating'] as num?)?.toDouble() ?? 0,
      meatQualityRating: (map['meat_quality_rating'] as num?)?.toDouble() ?? 0,
      valueRating: (map['value_rating'] as num?)?.toDouble() ?? 0,
      sides: map['sides'] as String? ?? '',
      dipSauce: map['dip_sauce'] as String? ?? '',
      drinkPairing: map['drink_pairing'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble(),
      dealOrSpecial: map['deal_or_special'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      wouldReturn: map['would_return'] == null ? null : (map['would_return'] as int) == 1,
      wouldRecommend: map['would_recommend'] == null ? null : (map['would_recommend'] as int) == 1,
      photoLocalPaths: _splitPipe(map['photo_local_paths'] as String?),
      photoUrls: _splitPipe(map['photo_urls'] as String?),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      visitedAt: map['visited_at'] != null ? DateTime.parse(map['visited_at'] as String) : null,
      publishedAt: map['published_at'] != null ? DateTime.parse(map['published_at'] as String) : null,
    );
  }

  // --- Firestore (public) ---

  Map<String, dynamic> toFirestoreMap() {
    return {
      'user_id': userId,
      'user_name': userName,
      'restaurant': restaurant,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'wing_type': wingType,
      'wing_style': wingStyle,
      'wing_count': wingCount,
      'wing_size': wingSize,
      'sauce_style': sauceStyle,
      'sauce_name': sauceName,
      'spice_level': spiceLevel,
      'flavor_tags': flavorTags,
      'overall_rating': overallRating,
      'sauce_rating': sauceRating,
      'crispiness_rating': crispinessRating,
      'meat_quality_rating': meatQualityRating,
      'value_rating': valueRating,
      'sides': sides,
      'dip_sauce': dipSauce,
      'drink_pairing': drinkPairing,
      'price': price,
      'deal_or_special': dealOrSpecial,
      'notes': notes,
      'would_return': wouldReturn,
      'would_recommend': wouldRecommend,
      'photo_urls': photoUrls,
      'visited_at': visitedAt != null ? Timestamp.fromDate(visitedAt!) : null,
      'created_at': Timestamp.fromDate(createdAt),
      'published_at': FieldValue.serverTimestamp(),
    };
  }

  factory WingExperience.fromFirestoreDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final now = DateTime.now();
    return WingExperience(
      id: doc.id, // use Firestore ID as local ID when viewing public
      firestoreId: doc.id,
      userId: d['user_id'] as String? ?? '',
      userName: d['user_name'] as String? ?? '',
      isPublished: true,
      restaurant: d['restaurant'] as String? ?? '',
      address: d['address'] as String? ?? '',
      latitude: (d['latitude'] as num?)?.toDouble(),
      longitude: (d['longitude'] as num?)?.toDouble(),
      wingType: d['wing_type'] as String? ?? '',
      wingStyle: d['wing_style'] as String? ?? '',
      wingCount: d['wing_count'] as int? ?? 0,
      wingSize: d['wing_size'] as String? ?? '',
      sauceStyle: d['sauce_style'] as String? ?? '',
      sauceName: d['sauce_name'] as String? ?? '',
      spiceLevel: d['spice_level'] as int? ?? 0,
      flavorTags: List<String>.from(d['flavor_tags'] ?? []),
      overallRating: (d['overall_rating'] as num?)?.toDouble() ?? 0,
      sauceRating: (d['sauce_rating'] as num?)?.toDouble() ?? 0,
      crispinessRating: (d['crispiness_rating'] as num?)?.toDouble() ?? 0,
      meatQualityRating: (d['meat_quality_rating'] as num?)?.toDouble() ?? 0,
      valueRating: (d['value_rating'] as num?)?.toDouble() ?? 0,
      sides: d['sides'] as String? ?? '',
      dipSauce: d['dip_sauce'] as String? ?? '',
      drinkPairing: d['drink_pairing'] as String? ?? '',
      price: (d['price'] as num?)?.toDouble(),
      dealOrSpecial: d['deal_or_special'] as String? ?? '',
      notes: d['notes'] as String? ?? '',
      wouldReturn: d['would_return'] as bool?,
      wouldRecommend: d['would_recommend'] as bool?,
      photoLocalPaths: const [],
      photoUrls: List<String>.from(d['photo_urls'] ?? []),
      createdAt: (d['created_at'] as Timestamp?)?.toDate() ?? now,
      updatedAt: now,
      visitedAt: (d['visited_at'] as Timestamp?)?.toDate(),
      publishedAt: (d['published_at'] as Timestamp?)?.toDate(),
    );
  }

  // --- copyWith ---

  WingExperience copyWith({
    String? id,
    String? firestoreId,
    String? userId,
    String? userName,
    bool? isPublished,
    String? restaurant,
    String? address,
    double? latitude,
    double? longitude,
    String? wingType,
    String? wingStyle,
    int? wingCount,
    String? wingSize,
    String? sauceStyle,
    String? sauceName,
    int? spiceLevel,
    List<String>? flavorTags,
    double? overallRating,
    double? sauceRating,
    double? crispinessRating,
    double? meatQualityRating,
    double? valueRating,
    String? sides,
    String? dipSauce,
    String? drinkPairing,
    double? price,
    String? dealOrSpecial,
    String? notes,
    bool? wouldReturn,
    bool? wouldRecommend,
    List<String>? photoLocalPaths,
    List<String>? photoUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? visitedAt,
    DateTime? publishedAt,
  }) {
    return WingExperience(
      id: id ?? this.id,
      firestoreId: firestoreId ?? this.firestoreId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      isPublished: isPublished ?? this.isPublished,
      restaurant: restaurant ?? this.restaurant,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      wingType: wingType ?? this.wingType,
      wingStyle: wingStyle ?? this.wingStyle,
      wingCount: wingCount ?? this.wingCount,
      wingSize: wingSize ?? this.wingSize,
      sauceStyle: sauceStyle ?? this.sauceStyle,
      sauceName: sauceName ?? this.sauceName,
      spiceLevel: spiceLevel ?? this.spiceLevel,
      flavorTags: flavorTags ?? this.flavorTags,
      overallRating: overallRating ?? this.overallRating,
      sauceRating: sauceRating ?? this.sauceRating,
      crispinessRating: crispinessRating ?? this.crispinessRating,
      meatQualityRating: meatQualityRating ?? this.meatQualityRating,
      valueRating: valueRating ?? this.valueRating,
      sides: sides ?? this.sides,
      dipSauce: dipSauce ?? this.dipSauce,
      drinkPairing: drinkPairing ?? this.drinkPairing,
      price: price ?? this.price,
      dealOrSpecial: dealOrSpecial ?? this.dealOrSpecial,
      notes: notes ?? this.notes,
      wouldReturn: wouldReturn ?? this.wouldReturn,
      wouldRecommend: wouldRecommend ?? this.wouldRecommend,
      photoLocalPaths: photoLocalPaths ?? this.photoLocalPaths,
      photoUrls: photoUrls ?? this.photoUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      visitedAt: visitedAt ?? this.visitedAt,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }

  // --- Helpers ---

  static List<String> _splitPipe(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split('|');
  }

  /// All available photo paths/URLs for display
  List<String> get allPhotos {
    if (photoUrls.isNotEmpty) return photoUrls;
    return photoLocalPaths;
  }

  // --- Preset lists (same as original) ---

  static const wingTypes = [
    'Traditional', 'Boneless', 'Flat', 'Drumette',
    'Whole Wing', 'Wing Ding', 'Party Wing',
  ];

  static const wingStyles = [
    'Fried', 'Baked', 'Grilled', 'Smoked',
    'Air Fried', 'Roasted', 'Broiled',
  ];

  static const wingSizes = ['Small', 'Medium', 'Large', 'Jumbo'];

  static const sauceStyles = [
    'Tossed', 'On the Side', 'Dry Rub', 'Glazed', 'Naked',
  ];

  static const flavorTagOptions = [
    'Tangy', 'Sweet', 'Smoky', 'Garlicky', 'Buttery',
    'Vinegary', 'Citrusy', 'Herby', 'Umami', 'Honey',
    'Teriyaki', 'Jerk', 'Cajun', 'BBQ', 'Asian',
  ];

  static const popularSauces = [
    'Buffalo', 'Hot', 'Mild', 'Medium', 'BBQ',
    'Honey BBQ', 'Garlic Parmesan', 'Lemon Pepper',
    'Teriyaki', 'Sweet Chili', 'Mango Habanero',
    'Carolina Reaper', 'Nashville Hot', 'Ranch',
    'Honey Mustard', 'Jerk', 'Old Bay', 'Cajun',
    'Korean BBQ', 'Thai Chili', 'Sriracha',
  ];

  static const dipSauces = [
    'Ranch', 'Blue Cheese', 'Honey Mustard',
    'BBQ', 'Sriracha Mayo', 'Garlic Aioli',
    'Buffalo', 'Sweet Chili', 'None',
  ];
}
