import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parcel_mate/features/auth/data/models/user_model.dart';
import 'package:parcel_mate/features/trip/data/models/trip_model.dart';
import 'package:parcel_mate/features/booking/data/models/booking_model.dart';
import 'package:parcel_mate/features/chat/data/models/message_model.dart';
import 'package:parcel_mate/core/services/notification_service.dart';

class MockDatabase {
  static final MockDatabase _instance = MockDatabase._internal();
  factory MockDatabase() => _instance;
  MockDatabase._internal() {
    _initData();
  }

  // Active user session
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  
  final StreamController<UserModel?> _authStreamController = StreamController<UserModel?>.broadcast();
  
  Stream<UserModel?> get authStateStream {
    late StreamSubscription<UserModel?> subscription;
    late final StreamController<UserModel?> controller;
    controller = StreamController<UserModel?>.broadcast(
      onListen: () {
        controller.add(_currentUser);
        subscription = _authStreamController.stream.listen(
          (user) => controller.add(user),
          onError: (e) => controller.addError(e),
        );
      },
      onCancel: () {
        subscription.cancel();
      },
    );
    return controller.stream;
  }

  Future<void> initSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString('mock_user_id');
      if (id != null) {
        final name = prefs.getString('mock_user_name') ?? '';
        final phone = prefs.getString('mock_user_phone') ?? '';
        final city = prefs.getString('mock_user_city') ?? '';
        final role = prefs.getString('mock_user_role') ?? 'sender';
        final rating = prefs.getDouble('mock_user_rating') ?? 5.0;
        final totalTrips = prefs.getInt('mock_user_total_trips') ?? 0;
        final totalDeliveries = prefs.getInt('mock_user_total_deliveries') ?? 0;
        final createdAtStr = prefs.getString('mock_user_created_at');
        final createdAt = createdAtStr != null ? DateTime.parse(createdAtStr) : DateTime.now();
        final isVerified = prefs.getBool('mock_user_is_verified') ?? false;
        final email = prefs.getString('mock_user_email') ?? '';
        final pincode = prefs.getString('mock_user_pincode') ?? '';
        final panNumber = prefs.getString('mock_user_pan') ?? '';
        final fcmToken = prefs.getString('mock_user_fcm') ?? '';
        final utmSource = prefs.getString('mock_user_utm_source') ?? '';

        final user = UserModel(
          id: id,
          name: name,
          phone: phone,
          city: city,
          role: role,
          rating: rating,
          totalTrips: totalTrips,
          totalDeliveries: totalDeliveries,
          createdAt: createdAt,
          isVerified: isVerified,
          email: email,
          pincode: pincode,
          panNumber: panNumber,
          fcmToken: fcmToken,
          utmSource: utmSource,
        );

        final index = _users.indexWhere((u) => u.id == id);
        if (index != -1) {
          _users[index] = user;
        } else {
          _users.add(user);
        }

        _currentUser = user;
        _authStreamController.add(_currentUser);
      }
    } catch (e) {
      // ignore
    }
  }

  Future<void> _saveSession(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_user_id', user.id);
      await prefs.setString('mock_user_name', user.name);
      await prefs.setString('mock_user_phone', user.phone);
      await prefs.setString('mock_user_city', user.city);
      await prefs.setString('mock_user_role', user.role);
      await prefs.setDouble('mock_user_rating', user.rating);
      await prefs.setInt('mock_user_total_trips', user.totalTrips);
      await prefs.setInt('mock_user_total_deliveries', user.totalDeliveries);
      await prefs.setString('mock_user_created_at', user.createdAt.toIso8601String());
      await prefs.setBool('mock_user_is_verified', user.isVerified);
      await prefs.setString('mock_user_email', user.email);
      await prefs.setString('mock_user_pincode', user.pincode);
      await prefs.setString('mock_user_pan', user.panNumber);
      await prefs.setString('mock_user_fcm', user.fcmToken);
      await prefs.setString('mock_user_utm_source', user.utmSource);
    } catch (e) {
      // ignore
    }
  }

  Future<void> _clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('mock_user_id');
      await prefs.remove('mock_user_name');
      await prefs.remove('mock_user_phone');
      await prefs.remove('mock_user_city');
      await prefs.remove('mock_user_role');
      await prefs.remove('mock_user_rating');
      await prefs.remove('mock_user_total_trips');
      await prefs.remove('mock_user_total_deliveries');
      await prefs.remove('mock_user_created_at');
      await prefs.remove('mock_user_is_verified');
      await prefs.remove('mock_user_email');
      await prefs.remove('mock_user_pincode');
      await prefs.remove('mock_user_pan');
      await prefs.remove('mock_user_fcm');
      await prefs.remove('mock_user_utm_source');
    } catch (e) {
      // ignore
    }
  }

  // Users database
  final List<UserModel> _users = [];
  List<UserModel> get users => _users;

  // Trips database
  final List<TripModel> _trips = [];
  final StreamController<List<TripModel>> _tripsStreamController = StreamController<List<TripModel>>.broadcast();
  Stream<List<TripModel>> get tripsStream => _tripsStreamController.stream;

  // Bookings database
  final List<BookingModel> _bookings = [];
  final StreamController<List<BookingModel>> _bookingsStreamController = StreamController<List<BookingModel>>.broadcast();
  Stream<List<BookingModel>> get bookingsStream => _bookingsStreamController.stream;

  // Chats database (bookingId -> messages)
  final Map<String, List<MessageModel>> _chats = {};
  final Map<String, StreamController<List<MessageModel>>> _chatControllers = {};

  // Notifications database
  final List<Map<String, dynamic>> _notifications = [];
  final StreamController<List<Map<String, dynamic>>> _notificationsController = StreamController<List<Map<String, dynamic>>>.broadcast();
  Stream<List<Map<String, dynamic>>> get notificationsStream => _notificationsController.stream;

  void _initData() {
    // Add default users
    final user1 = UserModel(
      id: 'traveller_1',
      name: 'Karthik Raja',
      phone: '9876543210',
      city: 'தேன்காசி (Tenkasi)',
      role: 'both',
      rating: 4.8,
      totalTrips: 15,
      totalDeliveries: 42,
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      isVerified: true,
    );
    final user2 = UserModel(
      id: 'traveller_2',
      name: 'Priya Sharma',
      phone: '8765432109',
      city: 'பெங்களூரு (Bangalore)',
      role: 'traveller',
      rating: 4.9,
      totalTrips: 8,
      totalDeliveries: 19,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      isVerified: true,
    );
    _users.addAll([user1, user2]);

    // Add initial trips matching Tamil Nadu & Karnataka routes
    _trips.addAll([
      TripModel(
        id: 'trip_101',
        travellerId: user1.id,
        travellerName: user1.name,
        travellerPhone: user1.phone,
        travellerRating: user1.rating,
        fromCity: 'தேன்காசி (Tenkasi)',
        toCity: 'பெங்களூரு (Bangalore)',
        travelDate: DateTime.now().add(const Duration(days: 1)),
        departureTime: '20:30',
        departurePoint: 'Tenkasi New Bus Stand',
        travelMode: 'bus',
        slotsAvailable: 4,
        slotsBooked: 0,
        pricePerParcel: 200.0,
        status: 'active',
        createdAt: DateTime.now(),
      ),
      TripModel(
        id: 'trip_102',
        travellerId: user2.id,
        travellerName: user2.name,
        travellerPhone: user2.phone,
        travellerRating: user2.rating,
        fromCity: 'திருநெல்வேலி (Tirunelveli)',
        toCity: 'சென்னை (Chennai)',
        travelDate: DateTime.now().add(const Duration(days: 2)),
        departureTime: '21:00',
        departurePoint: 'Vannarpettai Bypass Stop',
        travelMode: 'train',
        slotsAvailable: 2,
        slotsBooked: 0,
        pricePerParcel: 150.0,
        status: 'active',
        createdAt: DateTime.now(),
      ),
      TripModel(
        id: 'trip_103',
        travellerId: user1.id,
        travellerName: user1.name,
        travellerPhone: user1.phone,
        travellerRating: user1.rating,
        fromCity: 'மதுரை (Madurai)',
        toCity: 'பெங்களூரு (Bangalore)',
        travelDate: DateTime.now(),
        departureTime: '22:15',
        departurePoint: 'Mattuthavani Omni Bus Stand',
        travelMode: 'car',
        slotsAvailable: 3,
        slotsBooked: 1,
        pricePerParcel: 180.0,
        status: 'active',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      )
    ]);
  }

  // --- Auth Operations ---
  Future<UserModel> mockLogin(String phone) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final normalizedPhone = phone.replaceAll('+91', '').trim();
    
    UserModel? user;
    final index = _users.indexWhere((u) => u.phone == normalizedPhone);
    
    if (index != -1) {
      user = _users[index];
    } else {
      // Create skeleton new user, which will redirect to setup profile
      user = UserModel(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: '',
        phone: normalizedPhone,
        city: '',
        role: 'sender',
        rating: 5.0,
        totalTrips: 0,
        totalDeliveries: 0,
        createdAt: DateTime.now(),
        isVerified: false,
      );
      _users.add(user);
    }
    _currentUser = user;
    await _saveSession(user);
    _authStreamController.add(_currentUser);
    return user;
  }

  Future<UserModel> mockSaveProfile(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _users.indexWhere((u) => u.id == user.id);
    final updatedUser = UserModel(
      id: user.id,
      name: user.name,
      phone: user.phone,
      city: user.city,
      role: user.role,
      rating: user.rating,
      totalTrips: user.totalTrips,
      totalDeliveries: user.totalDeliveries,
      createdAt: user.createdAt,
      isVerified: true,
      email: user.email,
      pincode: user.pincode,
      panNumber: user.panNumber,
    );

    if (index != -1) {
      _users[index] = updatedUser;
    } else {
      _users.add(updatedUser);
    }
    _currentUser = updatedUser;
    await _saveSession(updatedUser);
    _authStreamController.add(_currentUser);
    return updatedUser;
  }

  Future<void> mockSaveFcmAndUtm(String userId, String? token, String? utmSource) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final oldUser = _users[index];
      final updatedUser = UserModel(
        id: oldUser.id,
        name: oldUser.name,
        phone: oldUser.phone,
        city: oldUser.city,
        role: oldUser.role,
        rating: oldUser.rating,
        totalTrips: oldUser.totalTrips,
        totalDeliveries: oldUser.totalDeliveries,
        createdAt: oldUser.createdAt,
        isVerified: oldUser.isVerified,
        email: oldUser.email,
        pincode: oldUser.pincode,
        panNumber: oldUser.panNumber,
        fcmToken: token ?? oldUser.fcmToken,
        utmSource: utmSource ?? oldUser.utmSource,
      );
      _users[index] = updatedUser;
      if (_currentUser != null && _currentUser!.id == userId) {
        _currentUser = updatedUser;
        await _saveSession(updatedUser);
        _authStreamController.add(_currentUser);
      }
    }
  }

  Future<void> mockSignOut() async {
    _currentUser = null;
    await _clearSession();
    _authStreamController.add(null);
  }

  // --- Trips Operations ---
  Future<void> mockPostTrip(TripModel trip) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _trips.add(trip);
    _tripsStreamController.add(List.from(_trips));
    
    // Update traveller trip count
    if (_currentUser != null && _currentUser!.id == trip.travellerId) {
      final updatedUser = _currentUser!.copyWith(
        totalTrips: _currentUser!.totalTrips + 1,
      );
      await mockSaveProfile(UserModel.fromEntity(updatedUser));
    }
  }

  Stream<List<TripModel>> mockWatchTrips({String? fromCity, String? toCity, DateTime? date}) {
    // Return filtered real-time stream
    final controller = StreamController<List<TripModel>>();
    
    void emitFiltered() {
      List<TripModel> filtered = _trips.where((trip) => trip.status == 'active' && trip.slotsAvailable > 0).toList();
      if (fromCity != null && fromCity.isNotEmpty) {
        filtered = filtered.where((t) => t.fromCity.toLowerCase().contains(fromCity.toLowerCase())).toList();
      }
      if (toCity != null && toCity.isNotEmpty) {
        filtered = filtered.where((t) => t.toCity.toLowerCase().contains(toCity.toLowerCase())).toList();
      }
      if (date != null) {
        filtered = filtered.where((t) => 
            t.travelDate.year == date.year &&
            t.travelDate.month == date.month &&
            t.travelDate.day == date.day
        ).toList();
      }
      controller.add(filtered);
    }

    emitFiltered();
    
    final subscription = tripsStream.listen((_) => emitFiltered());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };

    return controller.stream;
  }

  Stream<List<TripModel>> mockWatchTravellerTrips(String travellerId) {
    final controller = StreamController<List<TripModel>>();
    
    void emitTrips() {
      controller.add(_trips.where((t) => t.travellerId == travellerId).toList());
    }

    emitTrips();
    final subscription = tripsStream.listen((_) => emitTrips());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Stream<TripModel?> mockWatchTripById(String id) {
    final controller = StreamController<TripModel?>();
    
    void emitTrip() {
      final index = _trips.indexWhere((t) => t.id == id);
      controller.add(index != -1 ? _trips[index] : null);
    }

    emitTrip();
    final subscription = tripsStream.listen((_) => emitTrip());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> mockUpdateTripStatus(String tripId, String status) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      _trips[index] = _trips[index].copyWith(status: status) as TripModel;
      _tripsStreamController.add(List.from(_trips));
    }
  }

  // --- Bookings Operations ---
  Future<void> mockCreateBooking(BookingModel booking) async {
    await Future.delayed(const Duration(milliseconds: 600));
    
    // Decrement slots Available in a transaction-like simulator
    final tripIndex = _trips.indexWhere((t) => t.id == booking.tripId);
    if (tripIndex != -1) {
      final trip = _trips[tripIndex];
      if (trip.slotsAvailable > 0) {
        _trips[tripIndex] = trip.copyWith(
          slotsAvailable: trip.slotsAvailable - 1,
          slotsBooked: trip.slotsBooked + 1,
        ) as TripModel;
        _tripsStreamController.add(List.from(_trips));
        
        _bookings.add(booking);
        _bookingsStreamController.add(List.from(_bookings));
        
        // Notify traveller of new booking
        await mockAddNotification(
          booking.travellerId,
          'New Parcel Booking! 📦',
          '${_currentUser?.name ?? "Someone"} booked slot for: ${booking.parcelDescription}',
        );
      } else {
        throw Exception("No slots available for booking this trip.");
      }
    } else {
      throw Exception("Trip not found.");
    }
  }

  Stream<List<BookingModel>> mockWatchBookingsForSender(String senderId) {
    final controller = StreamController<List<BookingModel>>();
    void emitBookings() {
      controller.add(_bookings.where((b) => b.senderId == senderId).toList());
    }
    emitBookings();
    final subscription = bookingsStream.listen((_) => emitBookings());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Stream<List<BookingModel>> mockWatchBookingsForTraveller(String travellerId) {
    final controller = StreamController<List<BookingModel>>();
    void emitBookings() {
      controller.add(_bookings.where((b) => b.travellerId == travellerId).toList());
    }
    emitBookings();
    final subscription = bookingsStream.listen((_) => emitBookings());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Stream<List<BookingModel>> mockWatchBookingsForTrip(String tripId) {
    final controller = StreamController<List<BookingModel>>();
    void emitBookings() {
      controller.add(_bookings.where((b) => b.tripId == tripId).toList());
    }
    emitBookings();
    final subscription = bookingsStream.listen((_) => emitBookings());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Stream<BookingModel?> mockWatchBookingById(String id) {
    final controller = StreamController<BookingModel?>();
    void emitBooking() {
      final index = _bookings.indexWhere((b) => b.id == id);
      controller.add(index != -1 ? _bookings[index] : null);
    }
    emitBooking();
    final subscription = bookingsStream.listen((_) => emitBooking());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> mockUpdateBookingStatus(String bookingId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final oldBooking = _bookings[index];
      _bookings[index] = oldBooking.copyWith(
        status: status,
        deliveredAt: status == 'delivered' ? DateTime.now() : oldBooking.deliveredAt,
      ) as BookingModel;
      _bookingsStreamController.add(List.from(_bookings));

      // Trigger status notifications
      String title = 'Booking Updated';
      String body = 'Your parcel status is now: ${status.replaceAll('_', ' ').toUpperCase()}';
      
      if (status == 'picked_up') {
        title = 'Parcel Picked Up! 🤝';
        body = 'Traveller has collected your parcel.';
      } else if (status == 'in_transit') {
        title = 'Parcel In Transit! 🚌';
        body = 'Your parcel is on its way to the destination.';
      } else if (status == 'delivered') {
        title = 'Parcel Delivered! 📦';
        body = 'Delivery confirmed successfully.';
      }

      await mockAddNotification(oldBooking.senderId, title, body);
    }
  }

  Future<bool> mockVerifyDeliveryOtp(String bookingId, String otp) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final booking = _bookings[index];
      if (otp.trim() == booking.otp.trim()) {
        _bookings[index] = booking.copyWith(
          status: 'delivered',
          deliveredAt: DateTime.now(),
        ) as BookingModel;
        _bookingsStreamController.add(List.from(_bookings));

        // Update traveller deliveries count
        final travellerIndex = _users.indexWhere((u) => u.id == booking.travellerId);
        if (travellerIndex != -1) {
          final traveller = _users[travellerIndex];
          final updatedTraveller = traveller.copyWith(
            totalDeliveries: traveller.totalDeliveries + 1,
          );
          _users[travellerIndex] = UserModel.fromEntity(updatedTraveller);
          if (_currentUser?.id == traveller.id) {
            _currentUser = _users[travellerIndex];
            _authStreamController.add(_currentUser);
          }
        }

        await mockAddNotification(
          booking.senderId,
          'Parcel Delivered! 🎉',
          'Your parcel has been successfully delivered and payment is released.',
        );

        return true;
      }
    }
    return false;
  }

  Future<bool> mockVerifyPickupOtp(String bookingId, String otp) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final booking = _bookings[index];
      if (otp.trim() == booking.pickupOtp.trim()) {
        _bookings[index] = booking.copyWith(
          status: 'picked_up',
        ) as BookingModel;
        _bookingsStreamController.add(List.from(_bookings));

        await mockAddNotification(
          booking.senderId,
          'Parcel Picked Up! 🤝',
          'Traveller has collected your parcel after verified OTP code.',
        );

        return true;
      }
    }
    return false;
  }

  // --- Chats Operations ---
  Stream<List<MessageModel>> mockWatchMessages(String bookingId) {
    if (!_chatControllers.containsKey(bookingId)) {
      _chatControllers[bookingId] = StreamController<List<MessageModel>>.broadcast();
    }
    
    final controller = StreamController<List<MessageModel>>();
    void emitMessages() {
      controller.add(_chats[bookingId] ?? []);
    }
    emitMessages();

    final subscription = _chatControllers[bookingId]!.stream.listen((_) => emitMessages());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };

    return controller.stream;
  }

  Future<void> mockSendMessage(String bookingId, MessageModel msg) async {
    if (!_chats.containsKey(bookingId)) {
      _chats[bookingId] = [];
    }
    _chats[bookingId]!.add(msg);
    
    if (!_chatControllers.containsKey(bookingId)) {
      _chatControllers[bookingId] = StreamController<List<MessageModel>>.broadcast();
    }
    _chatControllers[bookingId]!.add(List.from(_chats[bookingId]!));

    // Send notifications to the other party
    final bookingIndex = _bookings.indexWhere((b) => b.id == bookingId);
    if (bookingIndex != -1) {
      final booking = _bookings[bookingIndex];
      final recipientId = (msg.senderId == booking.senderId) 
          ? booking.travellerId 
          : booking.senderId;
      
      final senderName = (msg.senderId == _currentUser?.id)
          ? (_currentUser?.name ?? "Parcel Mate User")
          : "User";

      await mockAddNotification(recipientId, 'New Message from $senderName 💬', msg.text);
    }
  }

  // --- Notifications Operations ---
  Future<void> mockAddNotification(String userId, String title, String body) async {
    final notification = {
      'id': 'notif_${DateTime.now().millisecondsSinceEpoch}',
      'userId': userId,
      'title': title,
      'body': body,
      'timestamp': DateTime.now().toIso8601String(),
      'isRead': false,
    };
    _notifications.insert(0, notification);
    _notificationsController.add(List.from(_notifications));

    // For local system-level alert if it belongs to currently logged-in user
    if (_currentUser != null && _currentUser!.id == userId) {
      NotificationService().showLocalNotification(title, body);
    }
  }

  Stream<List<Map<String, dynamic>>> mockWatchNotifications(String userId) {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitNotifs() {
      controller.add(_notifications.where((n) => n['userId'] == userId).toList());
    }
    emitNotifs();
    final subscription = notificationsStream.listen((_) => emitNotifs());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> mockMarkAllNotificationsRead(String userId) async {
    for (int i = 0; i < _notifications.length; i++) {
      if (_notifications[i]['userId'] == userId) {
        _notifications[i]['isRead'] = true;
      }
    }
    _notificationsController.add(List.from(_notifications));
  }

  // --- Bank & Withdrawals Simulation ---
  Future<Map<String, String>> getBankDetails() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'accountNumber': prefs.getString('mock_bank_account') ?? '',
      'ifsc': prefs.getString('mock_bank_ifsc') ?? '',
      'bankName': prefs.getString('mock_bank_name') ?? '',
      'holderName': prefs.getString('mock_bank_holder') ?? '',
    };
  }

  Future<void> saveBankDetails({
    required String accountNumber,
    required String ifsc,
    required String bankName,
    required String holderName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_bank_account', accountNumber);
    await prefs.setString('mock_bank_ifsc', ifsc);
    await prefs.setString('mock_bank_name', bankName);
    await prefs.setString('mock_bank_holder', holderName);
  }

  final List<Map<String, dynamic>> _withdrawals = [];
  final StreamController<List<Map<String, dynamic>>> _withdrawalsController = StreamController<List<Map<String, dynamic>>>.broadcast();
  Stream<List<Map<String, dynamic>>> get withdrawalsStream => _withdrawalsController.stream;

  Future<void> loadWithdrawals() async {
    if (_withdrawals.isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('mock_withdrawals') ?? [];
      _withdrawals.clear();
      for (var jsonStr in list) {
        _withdrawals.add(Map<String, dynamic>.from(json.decode(jsonStr)));
      }
      _withdrawalsController.add(List.from(_withdrawals));
    } catch (e) {
      // ignore
    }
  }

  Future<void> addWithdrawal(double amount, String method, String destination) async {
    final prefs = await SharedPreferences.getInstance();
    final withdrawal = {
      'id': 'wd_${DateTime.now().millisecondsSinceEpoch}',
      'amount': amount,
      'method': method,
      'destination': destination,
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'success',
    };
    
    // Load existing first if not loaded
    await loadWithdrawals();
    
    _withdrawals.insert(0, withdrawal);
    
    // Save to prefs
    final list = _withdrawals.map((w) => json.encode(w)).toList();
    await prefs.setStringList('mock_withdrawals', list);
    
    _withdrawalsController.add(List.from(_withdrawals));

    // Send notifications to current user
    if (_currentUser != null) {
      await mockAddNotification(
        _currentUser!.id,
        'Withdrawal Initiated! 💸',
        '₹${amount.toStringAsFixed(2)} has been successfully withdrawn to your $method ($destination) via Razorpay.',
      );
    }
  }

  Stream<List<Map<String, dynamic>>> watchWithdrawals() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitWithdrawals() {
      controller.add(List.from(_withdrawals));
    }
    loadWithdrawals().then((_) => emitWithdrawals());
    final subscription = withdrawalsStream.listen((_) => emitWithdrawals());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  // Support & FAQ Query Database Mock
  final List<Map<String, dynamic>> _supportQueries = [];
  final StreamController<List<Map<String, dynamic>>> _supportQueriesController = StreamController<List<Map<String, dynamic>>>.broadcast();
  Stream<List<Map<String, dynamic>>> get supportQueriesStream => _supportQueriesController.stream;

  Future<void> loadSupportQueries() async {
    if (_supportQueries.isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('mock_support_queries') ?? [];
      _supportQueries.clear();
      for (var jsonStr in list) {
        _supportQueries.add(Map<String, dynamic>.from(json.decode(jsonStr)));
      }
      _supportQueriesController.add(List.from(_supportQueries));
    } catch (e) {
      // ignore
    }
  }

  Future<void> submitSupportQuery({
    required String contact,
    required String queryType,
    required String description,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final query = {
      'id': 'q_${DateTime.now().millisecondsSinceEpoch}',
      'contact': contact,
      'queryType': queryType,
      'description': description,
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'submitted',
    };
    
    await loadSupportQueries();
    
    _supportQueries.insert(0, query);
    
    final list = _supportQueries.map((q) => json.encode(q)).toList();
    await prefs.setStringList('mock_support_queries', list);
    
    _supportQueriesController.add(List.from(_supportQueries));

    if (_currentUser != null) {
      await mockAddNotification(
        _currentUser!.id,
        'Support Query Submitted 📝',
        'Thank you! Your query regarding "$queryType" has been received. Our team will contact you at $contact shortly.',
      );
    }
  }

  Stream<List<Map<String, dynamic>>> watchSupportQueries() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitQueries() {
      controller.add(List.from(_supportQueries));
    }
    loadSupportQueries().then((_) => emitQueries());
    final subscription = supportQueriesStream.listen((_) => emitQueries());
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    return controller.stream;
  }

  // --- Admin Specific Mock Operations ---
  Stream<List<UserModel>> watchAllUsers() {
    final controller = StreamController<List<UserModel>>();
    void emitUsers() => controller.add(List.from(_users));
    emitUsers();
    final sub = _authStreamController.stream.listen((_) => emitUsers());
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> mockToggleUserVerification(String userId, bool isVerified) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      _users[index] = UserModel(
        id: _users[index].id,
        name: _users[index].name,
        phone: _users[index].phone,
        city: _users[index].city,
        role: _users[index].role,
        rating: _users[index].rating,
        totalTrips: _users[index].totalTrips,
        totalDeliveries: _users[index].totalDeliveries,
        createdAt: _users[index].createdAt,
        isVerified: isVerified,
        email: _users[index].email,
        pincode: _users[index].pincode,
        panNumber: _users[index].panNumber,
      );
      await _saveSession(_users[index]);
      _authStreamController.add(_currentUser);
    }
  }

  final List<Map<String, dynamic>> _disputes = [
    {
      'id': 'disp_1',
      'bookingId': 'trip_103',
      'senderId': 'sender_1',
      'travellerId': 'traveller_1',
      'reason': 'Traveller was unreachable for 24 hours after booking.',
      'status': 'pending',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': 'disp_2',
      'bookingId': 'trip_101',
      'senderId': 'sender_2',
      'travellerId': 'traveller_2',
      'reason': 'Parcel was damaged during transit. Box is torn.',
      'status': 'pending',
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
    }
  ];
  final StreamController<List<Map<String, dynamic>>> _disputesController = StreamController<List<Map<String, dynamic>>>.broadcast();

  Stream<List<Map<String, dynamic>>> watchDisputes() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitDisputes() => controller.add(List.from(_disputes));
    emitDisputes();
    final sub = _disputesController.stream.listen((_) => emitDisputes());
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> resolveDispute(String id, String resolution) async {
    final index = _disputes.indexWhere((d) => d['id'] == id);
    if (index != -1) {
      _disputes[index]['status'] = 'resolved';
      _disputes[index]['resolution'] = resolution;
      _disputesController.add(List.from(_disputes));
    }
  }

  Future<void> updateWithdrawalStatus(String id, String status) async {
    final index = _withdrawals.indexWhere((w) => w['id'] == id);
    if (index != -1) {
      _withdrawals[index]['status'] = status;
      
      final prefs = await SharedPreferences.getInstance();
      final list = _withdrawals.map((w) => json.encode(w)).toList();
      await prefs.setStringList('mock_withdrawals', list);
      
      _withdrawalsController.add(List.from(_withdrawals));
    }
  }

  Future<void> resolveSupportQuery(String queryId) async {
    final index = _supportQueries.indexWhere((q) => q['id'] == queryId);
    if (index != -1) {
      _supportQueries[index]['status'] = 'resolved';
      
      final prefs = await SharedPreferences.getInstance();
      final list = _supportQueries.map((q) => json.encode(q)).toList();
      await prefs.setStringList('mock_support_queries', list);
      
      _supportQueriesController.add(List.from(_supportQueries));
    }
  }
}
