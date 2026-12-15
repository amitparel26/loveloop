import 'dart:async';
import 'dart:math';

import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/chat_message_model.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/my_models/like_model.dart';
import 'package:love_loop/my_models/location_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/my_models/payment_result_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';

/// In-memory backend used when `FlavorsConfig.isMock` is true.
/// It follows exactly the same rules the real server must enforce, so the UI
/// behaves the same way once the API is connected.
class MockBackend {
  MockBackend._() {
    _seed();
  }

  static final MockBackend instance = MockBackend._();

  static const String meId = 'me';

  final Random _random = Random(7);

  final List<UserProfileModel> _people = [];

  /// person id -> (latitude, longitude), used to find people near the
  /// location Discover is switched to
  final Map<String, (double, double)> _coords = {};

  /// ids of people who liked me -> isSuperLike
  final Map<String, bool> _likedMe = {};

  /// ids I liked / passed (so they don't show again)
  final Set<String> _myLikes = {};
  final Set<String> _myPasses = {};
  final List<String> _swipeHistory = [];

  /// like ids I paid ₹50 to unlock
  final Set<String> _unlockedLikes = {};

  final Map<String, MatchModel> _matches = {};
  final Map<String, List<ChatMessageModel>> _messages = {};

  final StreamController<ChatMessageModel> _incoming =
      StreamController<ChatMessageModel>.broadcast();

  Stream<ChatMessageModel> get incomingMessages => _incoming.stream;

  // ---------------------------------------------------------------- seed --

  static const List<String> _names = [
    'Aanya Sharma', 'Riya Kapoor', 'Ishita Verma', 'Meera Nair',
    'Sara Khan', 'Kavya Iyer', 'Tara Malhotra', 'Neha Joshi',
    'Arjun Mehta', 'Kabir Singh', 'Rohan Das', 'Vihaan Rao',
    'Aditya Menon', 'Dev Patel', 'Ira Banerjee', 'Zoya Ali',
    'Anika Reddy', 'Nikhil Gupta', 'Myra Shah', 'Aarav Bose',
  ];

  static const List<String> _bios = [
    'Chai over coffee, always. Looking for someone to explore food streets with.',
    'Weekend trekker, weekday coder. Swipe right if you know a good momo place.',
    'Dog parent. Bollywood karaoke champion (self-declared).',
    'Bookworm with a soft spot for old Hindi songs and long drives.',
    'Trying every cafe in the city, one cappuccino at a time.',
    'Yoga in the morning, Netflix at night. Balance, right?',
    'Here for good conversations and better playlists.',
    'Foodie, traveller, terrible at cooking. Teach me?',
  ];

  static const List<String> _jobs = [
    'Product Designer', 'Software Engineer', 'Doctor', 'Architect',
    'Marketing Lead', 'Photographer', 'Chartered Accountant', 'Teacher',
  ];

  static const List<String> _companies = [
    'Zomato', 'Infosys', 'AIIMS', 'Studio Lotus', 'Nykaa', 'Freelance',
    'Deloitte', 'DPS',
  ];

  static const List<String> _womenFirstNames = [
    'Diya', 'Pooja', 'Sneha', 'Ananya', 'Priya', 'Aisha', 'Nina', 'Leela',
    'Fatima', 'Rhea', 'Simran', 'Tanvi', 'Maya', 'Sophie', 'Layla',
  ];

  static const List<String> _menFirstNames = [
    'Rahul', 'Karan', 'Ayaan', 'Vikram', 'Omar', 'Siddharth', 'Yash',
    'Ethan', 'Zain', 'Ishaan', 'Manav', 'Raghav', 'Leo',
  ];

  static const List<String> _lastNames = [
    'Kumar', 'Desai', 'Pillai', 'Chopra', 'Agarwal', 'Fernandes', 'Sinha',
    'Rahman', 'Thomas', 'Kulkarni', 'Saxena', 'Hussain', 'Mathur',
  ];

  static const List<String> allInterests = [
    'Travel', 'Music', 'Foodie', 'Fitness', 'Movies', 'Reading', 'Gaming',
    'Cricket', 'Yoga', 'Photography', 'Dancing', 'Art', 'Cooking', 'Coffee',
    'Hiking', 'Pets', 'Startups', 'Fashion', 'Netflix', 'Road trips',
  ];

  void _seed() {
    for (int i = 0; i < _names.length; i++) {
      final isMan = (i >= 8 && i <= 13) || i == 17 || i == 19;
      final age = 21 + _random.nextInt(12);
      final interests = [...allInterests]..shuffle(_random);
      _people.add(UserProfileModel(
        id: 'u$i',
        name: _names[i],
        dateOfBirth: DateTime(DateTime.now().year - age, 1 + i % 12, 1 + i),
        gender: isMan ? Gender.man : Gender.woman,
        photos: List.generate(
            3, (p) => 'https://picsum.photos/seed/loveloop$i$p/600/900'),
        bio: _bios[i % _bios.length],
        interests: interests.take(4).toList(),
        jobTitle: _jobs[i % _jobs.length],
        company: _companies[i % _companies.length],
        school: i.isEven ? 'Delhi University' : 'IIT Bombay',
        city: PopularLocations.home.name,
        distanceKm: (2 + _random.nextInt(60)).toDouble(),
        isVerified: i % 3 == 0,
        isOnline: i % 4 == 0,
      ));
    }

    // 9 people already liked me (2 of them with a super like)
    for (final i in [1, 3, 5, 8, 10, 12, 15, 16, 18]) {
      _likedMe['u$i'] = i == 3 || i == 10;
    }

    // one existing match with a conversation, one fresh match
    _createMatch('u0', viaPayment: false);
    _messages['m_u0'] = [
      ChatMessageModel(
          id: 'c1',
          matchId: 'm_u0',
          senderId: 'u0',
          text: 'Hey! Loved your travel pics 😄',
          sentAt: DateTime.now().subtract(const Duration(hours: 3))),
    ];
    _matches['m_u0']!.lastMessage = _messages['m_u0']!.last;
    _matches['m_u0']!.unreadCount = 1;
    _createMatch('u6', viaPayment: false);

    // the people above live around "my current location"
    for (final p in _people) {
      _coords[p.id!] = _pointNear(PopularLocations.home, p.distanceKm ?? 10);
    }
    _seedOtherCities();
  }

  /// A few people in every other city, so switching location shows new faces
  void _seedOtherCities() {
    const perCity = 6;
    var n = 0;
    for (final city in PopularLocations.all) {
      if (city == PopularLocations.home) continue;
      for (int j = 0; j < perCity; j++, n++) {
        final isMan = j.isOdd;
        final first = isMan
            ? _menFirstNames[n % _menFirstNames.length]
            : _womenFirstNames[n % _womenFirstNames.length];
        final age = 21 + _random.nextInt(14);
        final interests = [...allInterests]..shuffle(_random);
        final id = 'c_${city.id}_$j';
        _people.add(UserProfileModel(
          id: id,
          name: '$first ${_lastNames[(n * 7) % _lastNames.length]}',
          dateOfBirth:
              DateTime(DateTime.now().year - age, 1 + n % 12, 1 + n % 28),
          gender: isMan ? Gender.man : Gender.woman,
          photos: List.generate(
              3, (p) => 'https://picsum.photos/seed/loveloop$id$p/600/900'),
          bio: _bios[n % _bios.length],
          interests: interests.take(4).toList(),
          jobTitle: _jobs[n % _jobs.length],
          company: _companies[(n + 3) % _companies.length],
          school: n.isEven ? 'Delhi University' : 'IIT Bombay',
          city: city.name,
          isVerified: n % 3 == 0,
          isOnline: n % 4 == 0,
        ));
        _coords[id] = _pointNear(city, 2 + _random.nextInt(35).toDouble());
      }
    }
  }

  /// A point roughly [km] away from [center] in a random direction
  (double, double) _pointNear(LocationModel center, double km) {
    final bearing = _random.nextDouble() * 2 * pi;
    final dLat = km * cos(bearing) / 111.0;
    final dLng =
        km * sin(bearing) / (111.0 * cos(center.latitude * pi / 180));
    return (center.latitude + dLat, center.longitude + dLng);
  }

  MatchModel _createMatch(String userId, {required bool viaPayment}) {
    final matchId = 'm_$userId';
    final match = MatchModel(
      id: matchId,
      user: _byId(userId),
      matchedAt: DateTime.now(),
      viaPayment: viaPayment,
    );
    _matches[matchId] = match;
    _messages.putIfAbsent(matchId, () => []);
    _likedMe.remove(userId);
    return match;
  }

  UserProfileModel? _byId(String id) {
    for (final p in _people) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool _isMatched(String userId) => _matches.containsKey('m_$userId');

  Future<void> _latency([int ms = 450]) =>
      Future.delayed(Duration(milliseconds: ms));

  // ------------------------------------------------------------ discover --

  Future<List<UserProfileModel>> discoverFeed(
      DiscoverySettingsModel settings) async {
    await _latency();
    final origin = settings.location ?? PopularLocations.home;
    // copies, so the distance from a switched location doesn't leak into
    // likes / matches that share these profiles
    final people = _people.map((p) {
      final c = _coords[p.id];
      return c == null
          ? p
          : (p.copy()..distanceKm = origin.distanceTo(c.$1, c.$2));
    });
    return people.where((p) {
      if (_myLikes.contains(p.id) ||
          _myPasses.contains(p.id) ||
          _isMatched(p.id!)) {
        return false;
      }
      if (!settings.showMe.accepts(p.gender ?? Gender.woman)) return false;
      if (p.age < settings.minAge || p.age > settings.maxAge) return false;
      if ((p.distanceKm ?? 0) > settings.maxDistanceKm) return false;
      if (settings.verifiedOnly && !p.isVerified) return false;
      return true;
    }).toList();
  }

  Future<SwipeResultModel> swipe(
      {required String userId, required SwipeAction action}) async {
    await _latency(150);
    _swipeHistory.add(userId);
    if (action == SwipeAction.nope) {
      _myPasses.add(userId);
      return SwipeResultModel(status: SwipeResultStatus.saved);
    }
    _myLikes.add(userId);

    // mutual like through swiping => free match (same as Tinder) for all plans
    if (_likedMe.containsKey(userId)) {
      final match = _createMatch(userId, viaPayment: false);
      return SwipeResultModel(
          status: SwipeResultStatus.matched, matchId: match.id);
    }

    // small chance the other person likes back later — simulate instantly
    if (action == SwipeAction.superLike && _random.nextInt(3) == 0) {
      final match = _createMatch(userId, viaPayment: false);
      return SwipeResultModel(
          status: SwipeResultStatus.matched, matchId: match.id);
    }
    return SwipeResultModel(status: SwipeResultStatus.saved);
  }

  Future<UserProfileModel?> rewind() async {
    await _latency(150);
    if (_swipeHistory.isEmpty) return null;
    final lastId = _swipeHistory.removeLast();
    if (_isMatched(lastId)) return null; // can't undo a match
    _myLikes.remove(lastId);
    _myPasses.remove(lastId);
    return _byId(lastId);
  }

  // ----------------------------------------------------------- likes you --

  Future<List<LikeModel>> likesYou(SubscriptionPlanType plan) async {
    await _latency();
    final likes = _likedMe.entries.map((e) {
      final likeId = 'l_${e.key}';
      final unlocked =
          plan.canSeeLikesForFree || _unlockedLikes.contains(likeId);
      return LikeModel(
        id: likeId,
        fromUser: _byId(e.key),
        isSuperLike: e.value,
        createdAt: DateTime.now()
            .subtract(Duration(hours: _random.nextInt(48) + 1)),
        isUnlocked: unlocked,
      );
    }).toList();
    likes.sort((a, b) => (b.isSuperLike ? 1 : 0) - (a.isSuperLike ? 1 : 0));
    return likes;
  }

  /// Pay-per-match: after a ₹50 payment the like is unlocked and the match is
  /// created immediately (the other person already liked us).
  Future<MatchModel?> unlockLike(
      {required String likeId, required String transactionId}) async {
    await _latency();
    if (transactionId.isEmpty) return null; // server would answer 402
    final userId = likeId.replaceFirst('l_', '');
    if (!_likedMe.containsKey(userId)) return null;
    _unlockedLikes.add(likeId);
    _myLikes.add(userId);
    return _createMatch(userId, viaPayment: true);
  }

  /// Premium users can match with anyone who liked them for free
  Future<MatchModel?> likeBack({required String likeId}) async {
    await _latency();
    final userId = likeId.replaceFirst('l_', '');
    if (!_likedMe.containsKey(userId)) return null;
    _myLikes.add(userId);
    return _createMatch(userId, viaPayment: false);
  }

  Future<void> passLike({required String likeId}) async {
    await _latency(150);
    final userId = likeId.replaceFirst('l_', '');
    _likedMe.remove(userId);
    _myPasses.add(userId);
  }

  // ------------------------------------------------------ matches + chat --

  Future<List<MatchModel>> matches() async {
    await _latency();
    final list = _matches.values.toList();
    list.sort((a, b) {
      final ad = a.lastMessage?.sentAt ?? a.matchedAt ?? DateTime(2000);
      final bd = b.lastMessage?.sentAt ?? b.matchedAt ?? DateTime(2000);
      return bd.compareTo(ad);
    });
    return list;
  }

  MatchModel? matchById(String id) => _matches[id];

  Future<void> unmatch(String matchId) async {
    await _latency();
    _matches.remove(matchId);
    _messages.remove(matchId);
  }

  Future<List<ChatMessageModel>> messages(String matchId) async {
    await _latency(250);
    _matches[matchId]?.unreadCount = 0;
    return List.of(_messages[matchId] ?? []);
  }

  Future<ChatMessageModel> sendMessage(
      {required String matchId, required String text}) async {
    await _latency(200);
    final msg = ChatMessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      matchId: matchId,
      senderId: meId,
      text: text,
      sentAt: DateTime.now(),
      status: MessageStatus.sent,
    );
    _messages.putIfAbsent(matchId, () => []).add(msg);
    _matches[matchId]?.lastMessage = msg;
    _scheduleAutoReply(matchId);
    return msg;
  }

  static const List<String> _replies = [
    'Haha that\'s so true 😂',
    'Sounds fun! When are you free this weekend?',
    'Okay you have great taste 😌',
    'Tell me more!',
    'Coffee or chai? This decides everything.',
  ];

  void _scheduleAutoReply(String matchId) {
    Timer(Duration(seconds: 2 + _random.nextInt(2)), () {
      final match = _matches[matchId];
      if (match == null) return;
      final reply = ChatMessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        matchId: matchId,
        senderId: match.user?.id,
        text: _replies[_random.nextInt(_replies.length)],
        sentAt: DateTime.now(),
      );
      _messages.putIfAbsent(matchId, () => []).add(reply);
      match.lastMessage = reply;
      match.unreadCount += 1;
      _incoming.add(reply);
    });
  }

  // ------------------------------------------------------------- payment --

  Future<PaymentResultModel> pay(
      {required int amount, required PaymentPurpose purpose}) async {
    await _latency(1200);
    return PaymentResultModel(
      status: PaymentStatus.success,
      transactionId: 'mock_txn_${DateTime.now().millisecondsSinceEpoch}',
      message: 'Paid ${SubscriptionRules.currencySymbol}$amount',
    );
  }
}
