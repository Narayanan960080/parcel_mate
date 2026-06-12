import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parcel_mate/features/auth/data/models/user_model.dart';
import 'package:parcel_mate/features/trip/data/models/trip_model.dart';
import 'package:parcel_mate/features/booking/data/models/booking_model.dart';
import 'package:parcel_mate/features/chat/data/models/message_model.dart';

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
    final controller = StreamController<UserModel?>.broadcast();
    // Emit the current user immediately upon subscription to restore active session in BLoC
    controller.add(_currentUser);
    
    final subscription = _authStreamController.stream.listen(
      (user) => controller.add(user),
      onError: (e) => controller.addError(e),
    );
    
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    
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
    if (index != -1 && otp == '123456') {
      final booking = _bookings[index];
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
}
