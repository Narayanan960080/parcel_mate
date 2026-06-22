import 'dart:async';
import '../models/user_model.dart';
import '../models/booking_model.dart';

class MockDatabase {
  static final MockDatabase _instance = MockDatabase._internal();
  factory MockDatabase() => _instance;
  MockDatabase._internal() {
    _initData();
  }

  // Active user session (Admin)
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  
  final StreamController<UserModel?> _authStreamController = StreamController<UserModel?>.broadcast();
  Stream<UserModel?> get authStateStream => _authStreamController.stream;

  final List<UserModel> _users = [];
  final List<BookingModel> _bookings = [];
  
  final StreamController<List<BookingModel>> _bookingsStreamController = StreamController<List<BookingModel>>.broadcast();
  Stream<List<BookingModel>> get bookingsStream {
    late StreamSubscription<List<BookingModel>> sub;
    late final StreamController<List<BookingModel>> controller;
    controller = StreamController<List<BookingModel>>.broadcast(
      onListen: () {
        controller.add(List.from(_bookings));
        sub = _bookingsStreamController.stream.listen((data) => controller.add(data));
      },
      onCancel: () {
        sub.cancel();
      },
    );
    return controller.stream;
  }

  Future<void> initSession() async {
    _authStreamController.add(_currentUser);
  }

  Future<void> mockSignOut() async {
    _currentUser = null;
    _authStreamController.add(null);
  }

  void _initData() {
    // Seed default admin user
    _currentUser = UserModel(
      id: 'admin_user_id',
      name: 'Super Admin',
      phone: '+919999999999',
      city: 'Chennai',
      role: 'super_admin',
      rating: 5.0,
      totalTrips: 0,
      totalDeliveries: 0,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isVerified: true,
      email: 'admin@parcelmate.com',
    );

    // Seed mock users
    _users.addAll([
      UserModel(
        id: 'sender_1',
        name: 'Aravind Swamy',
        phone: '+919876543210',
        city: 'Chennai',
        role: 'sender',
        rating: 4.8,
        totalTrips: 0,
        totalDeliveries: 5,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        isVerified: true,
        email: 'aravind@gmail.com',
      ),
      UserModel(
        id: 'traveller_1',
        name: 'Vikram Seth',
        phone: '+918765432109',
        city: 'Bangalore',
        role: 'traveller',
        rating: 4.9,
        totalTrips: 12,
        totalDeliveries: 10,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        isVerified: true,
        email: 'vikram@gmail.com',
      ),
      UserModel(
        id: 'sender_2',
        name: 'Priya Sharma',
        phone: '+917654321098',
        city: 'Mumbai',
        role: 'sender',
        rating: 4.5,
        totalTrips: 0,
        totalDeliveries: 3,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        isVerified: false,
        email: 'priya@gmail.com',
      ),
      UserModel(
        id: 'traveller_2',
        name: 'Rahul Dravid',
        phone: '+916543210987',
        city: 'Delhi',
        role: 'both',
        rating: 4.7,
        totalTrips: 8,
        totalDeliveries: 6,
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
        isVerified: true,
        email: 'rahul@gmail.com',
      ),
    ]);

    // Seed mock bookings
    _bookings.addAll([
      BookingModel(
        id: 'trip_101',
        senderId: 'sender_1',
        tripId: 'trip_vikram_1',
        travellerId: 'traveller_1',
        parcelDescription: 'MacBook Air Box & Documents',
        parcelWeight: '1.8',
        parcelSize: 'medium',
        pickupPoint: 'Phoenix Mall, Chennai',
        receiverName: 'Rohan Seth',
        receiverPhone: '+919988776655',
        deliveryAddress: 'Indiranagar, Bangalore',
        price: 800.0,
        platformFee: 96.0,
        totalAmount: 896.0,
        status: 'pending',
        otp: '123456',
        parcelPhoto: '',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      BookingModel(
        id: 'trip_102',
        senderId: 'sender_2',
        tripId: 'trip_rahul_1',
        travellerId: 'traveller_2',
        parcelDescription: 'Home Cooked Sweets & Clothes',
        parcelWeight: '3.5',
        parcelSize: 'large',
        pickupPoint: 'Andheri West, Mumbai',
        receiverName: 'Suresh Dravid',
        receiverPhone: '+918877665544',
        deliveryAddress: 'Connaught Place, Delhi',
        price: 1200.0,
        platformFee: 144.0,
        totalAmount: 1344.0,
        status: 'in_transit',
        otp: '123456',
        parcelPhoto: '',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      BookingModel(
        id: 'trip_103',
        senderId: 'sender_1',
        tripId: 'trip_rahul_2',
        travellerId: 'traveller_2',
        parcelDescription: 'Important Business Documents',
        parcelWeight: '0.4',
        parcelSize: 'small',
        pickupPoint: 'Guindy, Chennai',
        receiverName: 'Ajay Sharma',
        receiverPhone: '+917766554433',
        deliveryAddress: 'Noida Sector 62',
        price: 450.0,
        platformFee: 54.0,
        totalAmount: 504.0,
        status: 'delivered',
        otp: '123456',
        parcelPhoto: '',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        deliveredAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ]);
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
      _users[index] = _users[index].copyWith(isVerified: isVerified);
      _authStreamController.add(_currentUser);
    }
  }

  // Bookings status updates
  Future<void> mockUpdateBookingStatus(String bookingId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final oldBooking = _bookings[index];
      _bookings[index] = oldBooking.copyWith(
        status: status,
        deliveredAt: status == 'delivered' ? DateTime.now() : oldBooking.deliveredAt,
      );
      _bookingsStreamController.add(List.from(_bookings));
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
      );
      _bookingsStreamController.add(List.from(_bookings));

      // Update traveller deliveries count
      final travellerIndex = _users.indexWhere((u) => u.id == booking.travellerId);
      if (travellerIndex != -1) {
        final traveller = _users[travellerIndex];
        _users[travellerIndex] = traveller.copyWith(
          totalDeliveries: traveller.totalDeliveries + 1,
        );
        _authStreamController.add(_currentUser);
      }
      return true;
    }
    return false;
  }

  // --- Withdrawals ---
  final List<Map<String, dynamic>> _withdrawals = [
    {
      'id': 'w_1',
      'travellerId': 'traveller_1',
      'travellerName': 'Vikram Seth',
      'amount': 3500.0,
      'method': 'UPI',
      'destination': 'vikram@okaxis',
      'status': 'pending',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': 'w_2',
      'travellerId': 'traveller_2',
      'travellerName': 'Rahul Dravid',
      'amount': 7200.0,
      'method': 'Bank Account',
      'destination': 'A/C: ******7890 (IFSC: HDFC0000123)',
      'status': 'pending',
      'timestamp': DateTime.now().subtract(const Duration(hours: 18)).toIso8601String(),
    },
    {
      'id': 'w_3',
      'travellerId': 'traveller_1',
      'travellerName': 'Vikram Seth',
      'amount': 1500.0,
      'method': 'UPI',
      'destination': 'vikram@okaxis',
      'status': 'approved',
      'timestamp': DateTime.now().subtract(const Duration(days: 4)).toIso8601String(),
    }
  ];
  final StreamController<List<Map<String, dynamic>>> _withdrawalsController = StreamController<List<Map<String, dynamic>>>.broadcast();

  Stream<List<Map<String, dynamic>>> watchWithdrawals() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitWithdrawals() => controller.add(List.from(_withdrawals));
    emitWithdrawals();
    final sub = _withdrawalsController.stream.listen((_) => emitWithdrawals());
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> updateWithdrawalStatus(String id, String status) async {
    final index = _withdrawals.indexWhere((w) => w['id'] == id);
    if (index != -1) {
      _withdrawals[index]['status'] = status;
      _withdrawalsController.add(List.from(_withdrawals));
    }
  }

  // --- Disputes ---
  final List<Map<String, dynamic>> _disputes = [
    {
      'id': 'disp_1',
      'bookingId': 'trip_102',
      'senderId': 'sender_2',
      'travellerId': 'traveller_2',
      'reason': 'Traveller was unreachable for 24 hours after booking.',
      'status': 'pending',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': 'disp_2',
      'bookingId': 'trip_101',
      'senderId': 'sender_1',
      'travellerId': 'traveller_1',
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

  // --- Support FAQ queries ---
  final List<Map<String, dynamic>> _supportQueries = [
    {
      'id': 'q_1',
      'contact': 'aravind@gmail.com',
      'queryType': 'Payment Settlement Delay',
      'description': 'My payment is still in escrow even though the item was marked as delivered yesterday.',
      'status': 'submitted',
      'timestamp': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
    },
    {
      'id': 'q_2',
      'contact': '+918765432109',
      'queryType': 'Verification Issues',
      'description': 'I uploaded my PAN card details 3 days ago but my traveler profile is still showing unverified.',
      'status': 'submitted',
      'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    }
  ];
  final StreamController<List<Map<String, dynamic>>> _supportQueriesController = StreamController<List<Map<String, dynamic>>>.broadcast();

  Stream<List<Map<String, dynamic>>> watchSupportQueries() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitQueries() => controller.add(List.from(_supportQueries));
    emitQueries();
    final sub = _supportQueriesController.stream.listen((_) => emitQueries());
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> resolveSupportQuery(String queryId) async {
    final index = _supportQueries.indexWhere((q) => q['id'] == queryId);
    if (index != -1) {
      _supportQueries[index]['status'] = 'resolved';
      _supportQueriesController.add(List.from(_supportQueries));
    }
  }

  // --- Admin User Management Mock ---
  final List<Map<String, dynamic>> _mockAdmins = [
    {
      'id': 'admin_user_id',
      'name': 'Super Admin',
      'email': 'admin@parcelmate.com',
      'role': 'super_admin',
      'phone': '+919999999999',
      'gender': 'Male',
      'isActive': true,
      'createdAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
    }
  ];
  final StreamController<List<Map<String, dynamic>>> _adminsController = StreamController<List<Map<String, dynamic>>>.broadcast();

  Stream<List<Map<String, dynamic>>> watchAllAdmins() {
    final controller = StreamController<List<Map<String, dynamic>>>();
    void emitAdmins() => controller.add(List.from(_mockAdmins));
    emitAdmins();
    final sub = _adminsController.stream.listen((_) => emitAdmins());
    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };
    return controller.stream;
  }

  Future<void> mockCreateAdmin(String name, String email, String role, String phone, String gender) async {
    _mockAdmins.add({
      'id': 'mock_admin_${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'gender': gender,
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    });
    _adminsController.add(List.from(_mockAdmins));
  }

  Future<void> mockToggleAdminStatus(String id, bool isActive) async {
    final index = _mockAdmins.indexWhere((a) => a['id'] == id);
    if (index != -1) {
      _mockAdmins[index]['isActive'] = isActive;
      _adminsController.add(List.from(_mockAdmins));
    }
  }
}
