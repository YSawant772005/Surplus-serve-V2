import 'package:flutter/foundation.dart';

enum DemoRole { donor, receiver }

enum DemoDonationStatus { available, accepted, delivered }

class DemoDonation {
  const DemoDonation({
    required this.id,
    required this.foodName,
    required this.donorName,
    required this.donorType,
    required this.quantity,
    required this.expiry,
    required this.locationName,
    required this.distanceKm,
    required this.status,
    required this.x,
    required this.y,
    required this.emoji,
  });

  final String id;
  final String foodName;
  final String donorName;
  final String donorType;
  final String quantity;
  final String expiry;
  final String locationName;
  final double distanceKm;
  final DemoDonationStatus status;
  final double x;
  final double y;
  final String emoji;

  String get statusLabel => status.name.toUpperCase();

  DemoDonation copyWith({
    String? id,
    String? foodName,
    String? donorName,
    String? donorType,
    String? quantity,
    String? expiry,
    String? locationName,
    double? distanceKm,
    DemoDonationStatus? status,
    double? x,
    double? y,
    String? emoji,
  }) {
    return DemoDonation(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      donorName: donorName ?? this.donorName,
      donorType: donorType ?? this.donorType,
      quantity: quantity ?? this.quantity,
      expiry: expiry ?? this.expiry,
      locationName: locationName ?? this.locationName,
      distanceKm: distanceKm ?? this.distanceKm,
      status: status ?? this.status,
      x: x ?? this.x,
      y: y ?? this.y,
      emoji: emoji ?? this.emoji,
    );
  }
}

class DemoState extends ChangeNotifier {
  DemoState()
      : donations = <DemoDonation>[
          const DemoDonation(
            id: 'd1',
            foodName: 'Wedding Surplus Veg Thali',
            donorName: 'Shree Banquet Hall',
            donorType: 'Caterer',
            quantity: '40 meals',
            expiry: 'Today, 9:30 PM',
            locationName: '100 Feet Rd, Indiranagar, Bengaluru',
            distanceKm: 1.2,
            status: DemoDonationStatus.available,
            x: 0.28,
            y: 0.35,
            emoji: '🍱',
          ),
          const DemoDonation(
            id: 'd2',
            foodName: 'Chicken Biryani Trays',
            donorName: 'Spice Garden Restaurant',
            donorType: 'Restaurant',
            quantity: '25 portions',
            expiry: 'Today, 10:00 PM',
            locationName: '12th Main, Indiranagar, Bengaluru',
            distanceKm: 2.4,
            status: DemoDonationStatus.accepted,
            x: 0.62,
            y: 0.22,
            emoji: '🍛',
          ),
          const DemoDonation(
            id: 'd3',
            foodName: 'Fresh Bakery Items',
            donorName: 'Daily Bread Bakery',
            donorType: 'Bakery',
            quantity: '18 packs',
            expiry: 'Tomorrow, 8:00 AM',
            locationName: 'CMH Road, Indiranagar, Bengaluru',
            distanceKm: 0.8,
            status: DemoDonationStatus.available,
            x: 0.45,
            y: 0.58,
            emoji: '🥐',
          ),
          const DemoDonation(
            id: 'd4',
            foodName: 'Idli & Sambar Breakfast',
            donorName: 'Annapoorna Mess',
            donorType: 'Mess',
            quantity: '30 servings',
            expiry: 'Today, 11:00 AM',
            locationName: 'HAL 2nd Stage, Indiranagar, Bengaluru',
            distanceKm: 3.1,
            status: DemoDonationStatus.delivered,
            x: 0.74,
            y: 0.66,
            emoji: '🥘',
          ),
          const DemoDonation(
            id: 'd5',
            foodName: 'Fruit & Juice Boxes',
            donorName: 'Green Leaf Events',
            donorType: 'Event',
            quantity: '20 boxes',
            expiry: 'Today, 6:00 PM',
            locationName: 'Double Road, Indiranagar, Bengaluru',
            distanceKm: 1.7,
            status: DemoDonationStatus.available,
            x: 0.18,
            y: 0.72,
            emoji: '🥗',
          ),
        ],
        notifications = <String>[
          'Welcome to SurplusServe demo mode. Explore donor and receiver flows safely.',
        ];

  DemoRole role = DemoRole.donor;
  final List<DemoDonation> donations;
  final List<String> notifications;
  int _nextId = 6;

  int get postedCount => donations.length;

  int get acceptedCount => donations
      .where((DemoDonation d) => d.status != DemoDonationStatus.available)
      .length;

  int get deliveredCount => donations
      .where((DemoDonation d) => d.status == DemoDonationStatus.delivered)
      .length;

  int get pendingCount => donations
      .where((DemoDonation d) => d.status == DemoDonationStatus.available)
      .length;

  bool get isBalanced =>
      acceptedCount <= postedCount && deliveredCount <= acceptedCount;

  void setRole(DemoRole r) {
    if (role == r) return;
    role = r;
    notifyListeners();
  }

  void addDonation({
    required String foodName,
    required String quantity,
    required String expiry,
    required String locationName,
  }) {
    final int seed = donations.length;
    final DemoDonation donation = DemoDonation(
      id: 'd${_nextId++}',
      foodName: foodName,
      donorName: 'You (Demo Donor)',
      donorType: 'Donor',
      quantity: quantity,
      expiry: expiry,
      locationName: locationName,
      distanceKm: 0.5 + ((seed % 5) * 0.6),
      status: DemoDonationStatus.available,
      x: _positionForSeed(seed, isX: true),
      y: _positionForSeed(seed, isX: false),
      emoji: _emojiForFood(foodName),
    );
    donations.insert(0, donation);
    notifications.insert(0, 'New surplus posted: ${donation.foodName}.');
    notifyListeners();
  }

  void acceptDonation(String id) {
    final int index =
        donations.indexWhere((DemoDonation donation) => donation.id == id);
    if (index == -1) return;
    final DemoDonation current = donations[index];
    if (current.status != DemoDonationStatus.available) return;
    donations[index] =
        current.copyWith(status: DemoDonationStatus.accepted);
    notifications.insert(0, 'NGO accepted: ${current.foodName}.');
    notifyListeners();
  }

  void deliverDonation(String id) {
    final int index =
        donations.indexWhere((DemoDonation donation) => donation.id == id);
    if (index == -1) return;
    final DemoDonation current = donations[index];
    if (current.status != DemoDonationStatus.accepted) return;
    donations[index] =
        current.copyWith(status: DemoDonationStatus.delivered);
    notifications.insert(0, 'Delivery completed: ${current.foodName}.');
    notifyListeners();
  }

  void clearNotifications() {
    if (notifications.isEmpty) return;
    notifications.clear();
    notifyListeners();
  }

  double _positionForSeed(int seed, {required bool isX}) {
    final double value = ((seed * (isX ? 3 : 7)) % 8) / 10;
    return 0.15 + value;
  }

  String _emojiForFood(String food) {
    final String lower = food.toLowerCase();
    if (lower.contains('biryani') || lower.contains('rice')) return '🍛';
    if (lower.contains('bread') || lower.contains('bakery')) return '🥐';
    if (lower.contains('fruit') || lower.contains('juice')) return '🥗';
    if (lower.contains('idli') || lower.contains('sambar')) return '🥘';
    return '🍱';
  }
}
