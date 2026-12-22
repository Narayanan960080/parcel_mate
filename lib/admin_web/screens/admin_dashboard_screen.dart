import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:intl/intl.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/snackbar_utils.dart';
import '../core/network/mock_database.dart';
import '../core/models/user_model.dart';
import '../core/models/booking_model.dart';
import '../../core/services/cities_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTabIndex = 0;
  String _userSearchQuery = '';
  String _citySearchQuery = '';
  String _orderStatusFilter = 'all';
  String _userRoleFilter = 'all';
  bool _isValidatingAuth = true;
  String _adminRole = 'admin';
  String _adminName = 'Admin';
  
  bool get _isFirebase => AppConfig.isFirebaseAvailable;

  @override
  void initState() {
    super.initState();
    _checkAuthorization();
  }

  void _checkAuthorization() async {
    try {
      if (_isFirebase) {
        final user = fb.FirebaseAuth.instance.currentUser;
        if (user == null) {
          _redirectLogin();
          return;
        }

        // Verify that this user exists in admin_users and is active
        final doc = await FirebaseFirestore.instance
            .collection('admin_users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final isActive = doc.data()?['isActive'] ?? false;
          if (isActive == true) {
            _adminRole = doc.data()?['role'] ?? 'admin';
            _adminName = doc.data()?['name'] ?? 'Admin';
            await CitiesService().initialize();
            setState(() => _isValidatingAuth = false);
          } else {
            await fb.FirebaseAuth.instance.signOut();
            _redirectLogin('Access denied. Account is inactive.');
          }
        } else {
          await fb.FirebaseAuth.instance.signOut();
          _redirectLogin('Access denied. Account is not a registered administrator.');
        }
      } else {
        // Mock Mode check
        final user = MockDatabase().currentUser;
        if (user == null) {
          _redirectLogin();
        } else {
          _adminRole = user.role;
          _adminName = user.name;
          await CitiesService().initialize();
          setState(() => _isValidatingAuth = false);
        }
      }
    } catch (e) {
      if (_isFirebase) {
        try {
          await fb.FirebaseAuth.instance.signOut();
        } catch (_) {}
      }
      _redirectLogin('Authorization failed. Please log in.');
    }
  }

  void _redirectLogin([String? message]) {
    if (!mounted) return;
    if (message != null) {
      SnackBarUtils.showError(context, message);
    }
    Navigator.of(context).pushReplacementNamed('/login');
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.cardBg : AppTheme.lightCardBg,
          title: Text(
            'Confirm Logout',
            style: TextStyle(color: isDark ? Colors.white : AppTheme.lightOnSurface),
          ),
          content: Text(
            'Are you sure you want to log out of the Super Admin Portal?',
            style: TextStyle(color: isDark ? Colors.white70 : AppTheme.lightMutedText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Close dialog
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                _logout(); // Proceed with logout
              },
              child: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }

  // Sign out admin
  void _logout() async {
    try {
      if (_isFirebase) {
        await fb.FirebaseAuth.instance.signOut();
      } else {
        await MockDatabase().mockSignOut();
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'Signed out of Super Admin Portal.');
      Navigator.of(context).pushReplacementNamed('/login');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Logout failed: $e');
    }
  }

  Widget _buildSidebar(BuildContext context, {bool isDrawer = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurf = isDark ? Colors.white : AppTheme.lightOnSurface;
    
    // Glass sidebar backgrounds
    final sideBg = isDark 
        ? const Color(0xFF0F172A).withValues(alpha: 0.35) 
        : const Color(0xFFFFFFFF).withValues(alpha: 0.45);
    final sideBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          width: 260,
          decoration: BoxDecoration(
            color: isDrawer ? null : sideBg,
            border: isDrawer
                ? null
                : Border(
                    right: BorderSide(color: sideBorderColor, width: 1.5),
                  ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Brand Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.admin_panel_settings, color: AppTheme.accentGold, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'PARCEL MATE',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 16,
                      color: onSurf,
                    ),
                  ),
                ],
              ),
              Text(
                'SUPER ADMIN PANEL',
                style: textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.0,
                  color: AppTheme.accentBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              const Divider(indent: 16, endIndent: 16),
              
              // Nav Items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    _sidebarItem(0, 'Dashboard', Icons.analytics_outlined, isDrawer),
                    _sidebarItem(1, 'Users Management', Icons.people_outline, isDrawer),
                    _sidebarItem(2, 'Orders & Bookings', Icons.local_shipping_outlined, isDrawer),
                    _sidebarItem(3, 'Payments & Withdrawals', Icons.account_balance_wallet_outlined, isDrawer),
                    _sidebarItem(4, 'Disputes Handling', Icons.gavel_outlined, isDrawer),
                    _sidebarItem(5, 'Support Queries', Icons.question_answer_outlined, isDrawer),
                    if (_adminRole == 'super_admin') ...[
                      _sidebarItem(6, 'Admin Management', Icons.security_outlined, isDrawer),
                      _sidebarItem(7, 'Master Data Management', Icons.storage_outlined, isDrawer),
                    ],
                  ],
                ),
              ),

              // Super Admin Info & Logout
              const Divider(indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppTheme.accentGold,
                      radius: 18,
                      child: Icon(Icons.person, color: Colors.black, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _adminName,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: onSurf,
                            ),
                          ),
                          Text(
                            _isFirebase ? 'Production DB' : 'High-Fi Mock DB',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout_outlined, size: 20, color: Colors.redAccent),
                      onPressed: () {
                        if (isDrawer) Navigator.of(context).pop();
                        _showLogoutConfirmation();
                      },
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurf = isDark ? Colors.white : AppTheme.lightOnSurface;
    final textTheme = Theme.of(context).textTheme;

    if (_isValidatingAuth) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.accentGold),
              const SizedBox(height: 16),
              Text(
                'Verifying authorization...',
                style: TextStyle(
                  color: onSurf,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 900;
    
    final scaffoldBody = Stack(
      children: [
        // Background mesh
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF0F172A), const Color(0xFF1E1E38), const Color(0xFF0D0D1E)]
                  : [const Color(0xFFEEF2F6), const Color(0xFFE2E8F0), const Color(0xFFCBD5E1)],
            ),
          ),
        ),
        Positioned(
          top: 100,
          left: 100,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accentBlue.withValues(alpha: isDark ? 0.12 : 0.18),
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          right: 150,
          child: Container(
            width: 450,
            height: 450,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accentGold.withValues(alpha: isDark ? 0.08 : 0.15),
            ),
          ),
        ),
        
        // Actual Content
        Padding(
          padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMobile) ...[
                // Top Title Bar (Desktop Only)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getTabTitle(),
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: onSurf,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                      style: textTheme.bodyMedium?.copyWith(
                        color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              
              // Central View (Translucent Glass Card)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                      child: Container(
                        padding: EdgeInsets.all(isMobile ? 12.0 : 24.0),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark 
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.white.withValues(alpha: 0.65),
                            width: 1.2,
                          ),
                        ),
                        child: _buildSelectedTab(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (isMobile) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: onSurf),
          title: Text(
            _getTabTitle(),
            style: TextStyle(color: onSurf, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        extendBodyBehindAppBar: true,
        drawer: Drawer(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: SafeArea(
            child: _buildSidebar(context, isDrawer: true),
          ),
        ),
        body: scaffoldBody,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(context, isDrawer: false),
          Expanded(
            child: scaffoldBody,
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, String label, IconData icon, bool isDrawer) {
    final isSelected = _selectedTabIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.accentGold.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        onTap: () {
          setState(() => _selectedTabIndex = index);
          if (isDrawer) {
            Navigator.of(context).pop();
          }
        },
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.accentGold : (isDark ? Colors.white60 : Colors.black54),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.accentGold : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
        dense: true,
      ),
    );
  }

  String _getTabTitle() {
    switch (_selectedTabIndex) {
      case 0:
        return 'System Overview';
      case 1:
        return 'Users Directory';
      case 2:
        return 'Active Bookings & Orders';
      case 3:
        return 'Payments & Settlements';
      case 4:
        return 'Disputes Center';
      case 5:
        return 'Support & Help FAQ Tickets';
      case 6:
        return 'Admin Access Management';
      case 7:
        return 'Master Data Management';
      default:
        return 'Admin Dashboard';
    }
  }

  Widget _buildSelectedTab() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildUsersTab();
      case 2:
        return _buildOrdersTab();
      case 3:
        return _buildPaymentsTab();
      case 4:
        return _buildDisputesTab();
      case 5:
        return _buildSupportQueriesTab();
      case 6:
        return _buildAdminManagementTab();
      case 7:
        if (_adminRole != 'super_admin') {
          return const Center(child: Text('Access Denied. Super Admin only.'));
        }
        return _buildMasterDataTab();
      default:
        return const Center(child: Text('Tab not implemented'));
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 0: ANALYTICS OVERVIEW
  // ────────────────────────────────────────────────────────
  Widget _buildOverviewTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subhead = isDark ? Colors.white70 : Colors.black87;

    return StreamBuilder<List<UserModel>>(
      stream: _isFirebase
          ? FirebaseFirestore.instance.collection('users').snapshots().map(
              (s) => s.docs.map((d) => UserModel.fromJson(d.data(), d.id)).toList())
          : MockDatabase().watchAllUsers(),
      builder: (context, userSnapshot) {
        return StreamBuilder<List<BookingModel>>(
          stream: _isFirebase
              ? FirebaseFirestore.instance.collection('bookings').snapshots().map(
                  (s) => s.docs.map((d) => BookingModel.fromJson(d.data(), d.id)).toList())
              : MockDatabase().bookingsStream,
          builder: (context, bookingSnapshot) {
            final users = userSnapshot.data ?? [];
            final bookings = bookingSnapshot.data ?? [];

            // Calculate Metrics
            final totalUsers = users.length;
            final verifiedUsers = users.where((u) => u.isVerified).length;
            final totalBookings = bookings.length;
            final completedBookings = bookings.where((b) => b.status == 'delivered' || b.status == 'payment_requested').length;
            
            double totalEscrow = 0;
            double totalCommission = 0;
            
            for (var b in bookings) {
              if (b.status != 'delivered' && b.status != 'payment_requested' && b.status != 'cancelled') {
                totalEscrow += b.price;
              }
              totalCommission += b.platformFee;
            }

            final screenWidth = MediaQuery.of(context).size.width;
            int crossAxisCount = 4;
            double childAspectRatio = 2.2;
            if (screenWidth < 600) {
              crossAxisCount = 1;
              childAspectRatio = 3.5;
            } else if (screenWidth < 1100) {
              crossAxisCount = 2;
              childAspectRatio = 2.4;
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // KPI Grid
                  GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: childAspectRatio,
                    children: [
                      _kpiCard('TOTAL USERS', '$totalUsers', '$verifiedUsers Verified', Icons.people, AppTheme.accentBlue),
                      _kpiCard('TOTAL BOOKINGS', '$totalBookings', '$completedBookings Delivered', Icons.local_shipping, AppTheme.accentGold),
                      _kpiCard('ESCROW VOLUME', '₹${totalEscrow.toStringAsFixed(0)}', 'Safely Held', Icons.lock, AppTheme.accentGreen),
                      _kpiCard('PLATFORM EARNINGS', '₹${totalCommission.toStringAsFixed(0)}', 'Platform Fee (12%)', Icons.monetization_on, Colors.purpleAccent),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Visual Chart Summary
                  Text(
                    'WEEKLY TRANSACTION VOLUMES (COMMISSION VS ESCROW)',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.accentGold : AppTheme.lightLabelCaps,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 240,
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isDark ? AppTheme.borderColor : AppTheme.lightBorderColor),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Custom Bars representing daily volumes
                          _chartBar('Mon', 12000, 1400, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Tue', 18500, 2200, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Wed', 25000, 3000, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Thu', 15000, 1800, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Fri', 32000, 3840, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Sat', 40000, 4800, isDark),
                          const SizedBox(width: 16),
                          _chartBar('Sun', 28000, 3360, isDark),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Recent bookings
                  Text(
                    'RECENT SYSTEM ACTIVITY Logs',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.accentGold : AppTheme.lightLabelCaps,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: bookings.length > 5 ? 5 : bookings.length,
                    separatorBuilder: (c, i) => const Divider(),
                    itemBuilder: (context, index) {
                      final b = bookings[bookings.length - 1 - index];
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.white10,
                          child: Icon(Icons.shopping_bag_outlined, color: AppTheme.accentBlue, size: 20),
                        ),
                        title: Text(
                          b.parcelDescription,
                          style: TextStyle(fontWeight: FontWeight.bold, color: subhead),
                        ),
                        subtitle: Text('Sender: ${b.senderId} • Route: Trip #${b.tripId}'),
                        trailing: Text(
                          '₹${b.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold),
                        ),
                      );
                    },
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _kpiCard(String label, String value, String sub, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final onSurf = isDark ? Colors.white : AppTheme.lightOnSurface;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: onSurf,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          )
        ],
      ),
    );
  }

  Widget _chartBar(String day, double volume, double commission, bool isDark) {
    // scale max values
    final maxVol = 50000.0;
    final volHeight = (volume / maxVol) * 160.0;
    final commHeight = (commission / (maxVol * 0.12)) * 160.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 14,
              height: volHeight.clamp(10, 160),
              decoration: BoxDecoration(
                color: AppTheme.accentGold,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 14,
              height: commHeight.clamp(10, 160),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────
  // TAB 1: USERS DIRECTORY
  // ────────────────────────────────────────────────────────
  Widget _buildUsersTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      children: [
        // Filter Bar
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) => setState(() => _userSearchQuery = val.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search user directory (name, email, phone)...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.accentBlue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: _userRoleFilter,
              onChanged: (val) => setState(() => _userRoleFilter = val!),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Roles')),
                DropdownMenuItem(value: 'sender', child: Text('Senders')),
                DropdownMenuItem(value: 'traveller', child: Text('Travelers')),
                DropdownMenuItem(value: 'both', child: Text('Both Roles')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Users List
        Expanded(
          child: StreamBuilder<List<UserModel>>(
            stream: _isFirebase
                ? FirebaseFirestore.instance.collection('users').snapshots().map(
                    (s) => s.docs.map((d) => UserModel.fromJson(d.data(), d.id)).toList())
                : MockDatabase().watchAllUsers(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              var list = snapshot.data!;
              
              // Apply filters
              if (_userSearchQuery.isNotEmpty) {
                list = list.where((u) =>
                    u.name.toLowerCase().contains(_userSearchQuery) ||
                    u.email.toLowerCase().contains(_userSearchQuery) ||
                    u.phone.toLowerCase().contains(_userSearchQuery)).toList();
              }
              if (_userRoleFilter != 'all') {
                list = list.where((u) => userRoleFilterMatches(u.role, _userRoleFilter)).toList();
              }

              if (list.isEmpty) {
                return Center(
                  child: Text('No users match query.', style: TextStyle(color: muted)),
                );
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('USER PROFILE')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('RATING')),
                      DataColumn(label: Text('ACTIVITY')),
                      DataColumn(label: Text('VERIFIED')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: list.map((user) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  user.name.isNotEmpty ? user.name : 'Skeleton Profile',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  user.email.isNotEmpty ? user.email : user.phone,
                                  style: TextStyle(fontSize: 11, color: muted),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(user.role.toUpperCase())),
                          DataCell(
                            Row(
                              children: [
                                const Icon(Icons.star, color: AppTheme.accentGold, size: 14),
                                const SizedBox(width: 4),
                                Text(user.rating.toStringAsFixed(1)),
                              ],
                            ),
                          ),
                          DataCell(Text('${user.totalTrips} Trips / ${user.totalDeliveries} Deliv.')),
                          DataCell(
                            Icon(
                              user.isVerified ? Icons.verified : Icons.hourglass_empty,
                              color: user.isVerified ? AppTheme.accentGreen : AppTheme.accentGold,
                              size: 18,
                            ),
                          ),
                          DataCell(
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: user.isVerified ? Colors.redAccent.withValues(alpha: 0.12) : AppTheme.accentGreen.withValues(alpha: 0.12),
                                foregroundColor: user.isVerified ? Colors.redAccent : AppTheme.accentGreen,
                                side: BorderSide(color: user.isVerified ? Colors.redAccent : AppTheme.accentGreen, width: 1.0),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () => _toggleUserVerification(user.id, !user.isVerified),
                              child: Text(user.isVerified ? 'Unverify' : 'Verify'),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool userRoleFilterMatches(String userRole, String filter) {
    if (filter == 'all') return true;
    if (filter == 'both') return userRole == 'both';
    return userRole == filter || userRole == 'both';
  }

  void _toggleUserVerification(String userId, bool isVerified) async {
    try {
      if (_isFirebase) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'isVerified': isVerified,
        });
      } else {
        await MockDatabase().mockToggleUserVerification(userId, isVerified);
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'User verification status updated.');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Update failed: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 2: ORDERS & BOOKINGS
  // ────────────────────────────────────────────────────────
  Widget _buildOrdersTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      children: [
        // Status Filter Row
        Row(
          children: [
            const Text('Filter by Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            ...['all', 'pending', 'accepted', 'picked_up', 'in_transit', 'delivered', 'payment_requested', 'cancelled'].map((status) {
              final isSel = _orderStatusFilter == status;
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(status.replaceAll('_', ' ').toUpperCase()),
                  selected: isSel,
                  onSelected: (selected) {
                    if (selected) setState(() => _orderStatusFilter = status);
                  },
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 20),

        // Bookings Grid/Table
        Expanded(
          child: StreamBuilder<List<BookingModel>>(
            stream: _isFirebase
                ? FirebaseFirestore.instance.collection('bookings').snapshots().map(
                    (s) => s.docs.map((d) => BookingModel.fromJson(d.data(), d.id)).toList())
                : MockDatabase().bookingsStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              var list = snapshot.data!;
              if (_orderStatusFilter != 'all') {
                list = list.where((b) => b.status == _orderStatusFilter).toList();
              }

              if (list.isEmpty) {
                return Center(child: Text('No bookings found for selected status.', style: TextStyle(color: muted)));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('BOOKING DETAILS')),
                      DataColumn(label: Text('TRIP ID')),
                      DataColumn(label: Text('SENDER ID')),
                      DataColumn(label: Text('ESCROW AMOUNT')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: list.map((booking) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(booking.parcelDescription, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('Weight: ${booking.parcelWeight} kg • Size: ${booking.parcelSize}', style: TextStyle(fontSize: 10, color: muted)),
                              ],
                            ),
                          ),
                          DataCell(Text(booking.tripId)),
                          DataCell(Text(booking.senderId)),
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('₹${booking.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
                                Text('Fee: ₹${booking.platformFee}', style: TextStyle(fontSize: 9, color: muted)),
                              ],
                            ),
                          ),
                          DataCell(_statusBadge(booking.status)),
                          DataCell(
                            DropdownButton<String>(
                              underline: const SizedBox(),
                              icon: const Icon(Icons.edit, size: 16),
                              items: const [
                                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                                DropdownMenuItem(value: 'accepted', child: Text('Accepted')),
                                DropdownMenuItem(value: 'picked_up', child: Text('Picked Up')),
                                DropdownMenuItem(value: 'in_transit', child: Text('In Transit')),
                                DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                                DropdownMenuItem(value: 'payment_requested', child: Text('Payment Requested')),
                                DropdownMenuItem(value: 'cancelled', child: Text('Cancel Order')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  _updateBookingStatus(booking.id, val);
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color bg = Colors.grey;
    Color fg = Colors.white;

    switch (status) {
      case 'pending':
        bg = Colors.amber.withValues(alpha: 0.15);
        fg = Colors.amber;
      case 'accepted':
        bg = Colors.orange.withValues(alpha: 0.15);
        fg = Colors.orange;
      case 'picked_up':
        bg = Colors.blue.withValues(alpha: 0.15);
        fg = Colors.blue;
      case 'in_transit':
        bg = Colors.deepOrange.withValues(alpha: 0.15);
        fg = Colors.deepOrange;
      case 'delivered':
        bg = Colors.green.withValues(alpha: 0.15);
        fg = Colors.green;
      case 'payment_requested':
        bg = Colors.teal.withValues(alpha: 0.15);
        fg = Colors.teal;
      case 'cancelled':
        bg = Colors.red.withValues(alpha: 0.15);
        fg = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _updateBookingStatus(String bookingId, String status) async {
    try {
      if (_isFirebase) {
        await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
          'status': status,
        });
      } else {
        await MockDatabase().mockUpdateBookingStatus(bookingId, status);
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'Booking status updated successfully.');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Status update failed: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 3: PAYMENTS & WITHDRAWALS
  // ────────────────────────────────────────────────────────
  Widget _buildPaymentsTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PENDING WITHDRAWALS & BANK SETTLEMENTS',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            letterSpacing: 1.0,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.accentGold : AppTheme.lightLabelCaps,
          ),
        ),
        const SizedBox(height: 16),
        
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _isFirebase
                ? FirebaseFirestore.instance.collection('withdrawals').snapshots().map(
                    (s) => s.docs.map((d) {
                      final data = d.data();
                      data['id'] = d.id;
                      return data;
                    }).toList())
                : MockDatabase().watchWithdrawals(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final list = snapshot.data!;

              if (list.isEmpty) {
                return Center(child: Text('No withdrawal requests found.', style: TextStyle(color: muted)));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('TRANSACTION ID')),
                      DataColumn(label: Text('USER ID')),
                      DataColumn(label: Text('AMOUNT')),
                      DataColumn(label: Text('METHOD & ACCOUNT')),
                      DataColumn(label: Text('TIMESTAMP')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: list.map((wd) {
                      final status = wd['status'] ?? 'pending';
                      final dateStr = wd['timestamp'] ?? '';
                      final formattedDate = dateStr.isNotEmpty
                          ? DateFormat('dd MMM, hh:mm a').format(DateTime.parse(dateStr))
                          : '';

                      return DataRow(
                        cells: [
                          DataCell(Text(wd['id'] ?? '')),
                          DataCell(Text(wd['userId'] ?? 'Unknown')),
                          DataCell(Text('₹${wd['amount']}', style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataCell(Text('${wd['method']?.toUpperCase()} (${wd['destination']})')),
                          DataCell(Text(formattedDate)),
                          DataCell(_statusBadge(status)),
                          DataCell(
                            status == 'pending'
                                ? Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.check_circle_outline, color: AppTheme.accentGreen),
                                        onPressed: () => _processWithdrawal(wd['id'], 'success'),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                                        onPressed: () => _processWithdrawal(wd['id'], 'failed'),
                                      ),
                                    ],
                                  )
                                : const Text('-'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _processWithdrawal(String id, String status) async {
    try {
      if (_isFirebase) {
        await FirebaseFirestore.instance.collection('withdrawals').doc(id).update({
          'status': status,
        });
      } else {
        await MockDatabase().updateWithdrawalStatus(id, status);
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'Withdrawal request marked as $status.');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Failed to process withdrawal: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 4: DISPUTES RESOLUTION
  // ────────────────────────────────────────────────────────
  Widget _buildDisputesTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ESCROW DISPUTE SETTLEMENTS',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            letterSpacing: 1.0,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.accentGold : AppTheme.lightLabelCaps,
          ),
        ),
        const SizedBox(height: 16),

        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _isFirebase
                ? FirebaseFirestore.instance.collection('disputes').snapshots().map(
                    (s) => s.docs.map((d) {
                      final data = d.data();
                      data['id'] = d.id;
                      return data;
                    }).toList())
                : MockDatabase().watchDisputes(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final list = snapshot.data!;

              if (list.isEmpty) {
                return Center(child: Text('No active dispute claims.', style: TextStyle(color: muted)));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('DISPUTE ID')),
                      DataColumn(label: Text('BOOKING ID')),
                      DataColumn(label: Text('CLAIM STATEMENT')),
                      DataColumn(label: Text('TIMESTAMP')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('RESOLUTIONS')),
                    ],
                    rows: list.map((disp) {
                      final status = disp['status'] ?? 'pending';
                      final dateStr = disp['timestamp'] ?? '';
                      final formattedDate = dateStr.isNotEmpty
                          ? DateFormat('dd MMM, hh:mm a').format(DateTime.parse(dateStr))
                          : '';

                      return DataRow(
                        cells: [
                          DataCell(Text(disp['id'] ?? '')),
                          DataCell(Text(disp['bookingId'] ?? '')),
                          DataCell(
                            Container(
                              constraints: const BoxConstraints(maxWidth: 300),
                              child: Text(disp['reason'] ?? '', overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          DataCell(Text(formattedDate)),
                          DataCell(_statusBadge(status)),
                          DataCell(
                            status == 'pending'
                                ? Row(
                                    children: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.accentGold.withValues(alpha: 0.12),
                                          foregroundColor: AppTheme.accentGold,
                                          side: const BorderSide(color: AppTheme.accentGold),
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          minimumSize: Size.zero,
                                        ),
                                        onPressed: () => _resolveDispute(disp, 'refunded_to_sender'),
                                        child: const Text('Refund Sender'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.accentGreen.withValues(alpha: 0.12),
                                          foregroundColor: AppTheme.accentGreen,
                                          side: const BorderSide(color: AppTheme.accentGreen),
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          minimumSize: Size.zero,
                                        ),
                                        onPressed: () => _resolveDispute(disp, 'released_to_traveller'),
                                        child: const Text('Pay Traveler'),
                                      ),
                                    ],
                                  )
                                : Text(disp['resolution']?.replaceAll('_', ' ').toUpperCase() ?? 'RESOLVED'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _resolveDispute(Map<String, dynamic> dispute, String resolution) async {
    final disputeId = dispute['id'];
    final bookingId = dispute['bookingId'];
    final travellerId = dispute['travellerId'];
    
    try {
      if (_isFirebase) {
        // Resolve dispute
        await FirebaseFirestore.instance.collection('disputes').doc(disputeId).update({
          'status': 'resolved',
          'resolution': resolution,
        });

        // Resolve related booking
        if (resolution == 'refunded_to_sender') {
          await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
            'status': 'cancelled',
          });
        } else {
          await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
            'status': 'delivered',
            'deliveredAt': Timestamp.now(),
          });
          
          // Increment deliveries count
          if (travellerId != null) {
            await FirebaseFirestore.instance.collection('users').doc(travellerId).update({
              'totalDeliveries': FieldValue.increment(1),
            });
          }
        }
      } else {
        await MockDatabase().resolveDispute(disputeId, resolution);
        
        if (resolution == 'refunded_to_sender') {
          await MockDatabase().mockUpdateBookingStatus(bookingId, 'cancelled');
        } else {
          await MockDatabase().mockVerifyDeliveryOtp(bookingId, '123456'); // Forces delivered
        }
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'Dispute resolved successfully: ${resolution.replaceAll('_', ' ')}');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Resolution failed: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 5: SUPPORT TICKETS
  // ────────────────────────────────────────────────────────
  Widget _buildSupportQueriesTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'USER HELP & SUPPORT INQUIRIES',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            letterSpacing: 1.0,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.accentGold : AppTheme.lightLabelCaps,
          ),
        ),
        const SizedBox(height: 16),

        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _isFirebase
                ? FirebaseFirestore.instance.collection('support_queries').snapshots().map(
                    (s) => s.docs.map((d) {
                      final data = d.data();
                      data['id'] = d.id;
                      return data;
                    }).toList())
                : MockDatabase().watchSupportQueries(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              // Sort support tickets manually
              final list = snapshot.data!;
              list.sort((a, b) {
                final aTime = a['timestamp'] ?? '';
                final bTime = b['timestamp'] ?? '';
                return bTime.compareTo(aTime);
              });

              if (list.isEmpty) {
                return Center(child: Text('No support queries submitted.', style: TextStyle(color: muted)));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('DATE')),
                      DataColumn(label: Text('CONTACT')),
                      DataColumn(label: Text('TOPIC')),
                      DataColumn(label: Text('DESCRIPTION')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTIONS')),
                    ],
                    rows: list.map((query) {
                      final status = query['status'] ?? 'submitted';
                      final dateStr = query['timestamp'] ?? '';
                      final formattedDate = dateStr.isNotEmpty
                          ? DateFormat('dd MMM, hh:mm a').format(DateTime.parse(dateStr))
                          : '';

                      return DataRow(
                        cells: [
                          DataCell(Text(formattedDate)),
                          DataCell(Text(query['contact'] ?? '')),
                          DataCell(Text(query['queryType'] ?? '')),
                          DataCell(
                            Container(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Text(query['description'] ?? '', overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          DataCell(_statusBadge(status)),
                          DataCell(
                            status == 'submitted'
                                ? ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.accentGreen.withValues(alpha: 0.12),
                                      foregroundColor: AppTheme.accentGreen,
                                      side: const BorderSide(color: AppTheme.accentGreen),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      minimumSize: Size.zero,
                                    ),
                                    onPressed: () => _resolveSupportQuery(query['id']),
                                    child: const Text('Resolve'),
                                  )
                                : const Text('-'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _resolveSupportQuery(String queryId) async {
    try {
      if (_isFirebase) {
        await FirebaseFirestore.instance.collection('support_queries').doc(queryId).update({
          'status': 'resolved',
        });
      } else {
        await MockDatabase().resolveSupportQuery(queryId);
      }
      if (!mounted) return;
      SnackBarUtils.showSuccess(context, 'Ticket marked as resolved.');
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Failed to resolve ticket: $e');
    }
  }

  // ────────────────────────────────────────────────────────
  // TAB 6: ADMIN MANAGEMENT
  // ────────────────────────────────────────────────────────
  Stream<List<Map<String, dynamic>>> _getAdminsStream() {
    if (_isFirebase) {
      return FirebaseFirestore.instance.collection('admin_users').snapshots().map(
        (s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
      );
    } else {
      return MockDatabase().watchAllAdmins();
    }
  }

  void _toggleAdminStatus(String id, String email, bool isActive) async {
    final currentEmail = _isFirebase 
        ? fb.FirebaseAuth.instance.currentUser?.email 
        : MockDatabase().currentUser?.email;
        
    if (email.toLowerCase() == currentEmail?.toLowerCase()) {
      SnackBarUtils.showError(context, 'Cannot deactivate your own administrator account.');
      return;
    }

    try {
      if (_isFirebase) {
        await FirebaseFirestore.instance.collection('admin_users').doc(id).update({
          'isActive': isActive,
        });
      } else {
        await MockDatabase().mockToggleAdminStatus(id, isActive);
      }
      if (mounted) {
        SnackBarUtils.showSuccess(context, 'Admin active status updated.');
      }
    } catch (e) {
      if (mounted) {
        SnackBarUtils.showError(context, 'Failed to toggle status: $e');
      }
    }
  }

  void _showAddAdminDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();
    String selectedGender = 'Male';
    String selectedRole = 'admin';
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            return AlertDialog(
              backgroundColor: isDark ? AppTheme.cardBg : AppTheme.lightCardBg,
              title: Text(
                'Add New Administrator',
                style: TextStyle(
                  color: isDark ? Colors.white : AppTheme.lightOnSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'NAME',
                            hintText: 'Enter full name',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'EMAIL',
                            hintText: 'Enter email address',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Email is required';
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'MOBILE NUMBER',
                            hintText: 'Enter mobile number',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Mobile number is required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'PASSWORD',
                            hintText: 'Enter account password',
                          ),
                          validator: (v) => v == null || v.length < 6 ? 'Password must be >= 6 chars' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: selectedGender,
                          decoration: const InputDecoration(labelText: 'GENDER'),
                          items: const [
                            DropdownMenuItem(value: 'Male', child: Text('Male')),
                            DropdownMenuItem(value: 'Female', child: Text('Female')),
                            DropdownMenuItem(value: 'Other', child: Text('Other')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedGender = val);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: selectedRole,
                          decoration: const InputDecoration(labelText: 'ROLE'),
                          items: const [
                            DropdownMenuItem(value: 'admin', child: Text('Administrator (admin)')),
                            DropdownMenuItem(value: 'super_admin', child: Text('Super Administrator (super_admin)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedRole = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: AppTheme.primaryBg,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          
                          setDialogState(() => isSaving = true);
                          try {
                            final name = nameController.text.trim();
                            final email = emailController.text.trim();
                            final phone = phoneController.text.trim();
                            final password = passwordController.text;
                            
                            if (_isFirebase) {
                              FirebaseApp tempApp = await Firebase.initializeApp(
                                name: 'TempAdminRegister_${DateTime.now().millisecondsSinceEpoch}',
                                options: Firebase.app().options,
                              );
                              try {
                                final tempAuth = fb.FirebaseAuth.instanceFor(app: tempApp);
                                final cred = await tempAuth.createUserWithEmailAndPassword(
                                  email: email,
                                  password: password,
                                );
                                
                                if (cred.user != null) {
                                  await FirebaseFirestore.instance
                                      .collection('admin_users')
                                      .doc(cred.user!.uid)
                                      .set({
                                    'name': name,
                                    'email': email.toLowerCase(),
                                    'phone': phone,
                                    'gender': selectedGender,
                                    'role': selectedRole,
                                    'isActive': true,
                                    'uid': cred.user!.uid,
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                                }
                              } finally {
                                await tempApp.delete();
                              }
                            } else {
                              await MockDatabase().mockCreateAdmin(name, email, selectedRole, phone, selectedGender);
                            }
                            
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              SnackBarUtils.showSuccess(context, 'Admin account created successfully.');
                            }
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (context.mounted) {
                              SnackBarUtils.showError(context, 'Failed to create admin: $e');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBg),
                        )
                      : const Text('Create Admin', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAdminManagementTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manage administrator access roles & accounts.',
              style: TextStyle(color: muted, fontSize: 13),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: AppTheme.primaryBg,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _showAddAdminDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add New Admin', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _getAdminsStream(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error loading admins: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: AppTheme.accentGold));
              }

              final list = snapshot.data!;
              if (list.isEmpty) {
                return Center(child: Text('No administrators found.', style: TextStyle(color: muted)));
              }

              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('NAME')),
                      DataColumn(label: Text('EMAIL')),
                      DataColumn(label: Text('MOBILE')),
                      DataColumn(label: Text('GENDER')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('STATUS')),
                      DataColumn(label: Text('ACTION')),
                    ],
                    rows: list.map((admin) {
                      final name = admin['name'] ?? 'No Name';
                      final email = admin['email'] ?? 'No Email';
                      final phone = admin['phone'] ?? 'N/A';
                      final gender = admin['gender'] ?? 'N/A';
                      final role = admin['role'] ?? 'admin';
                      final isActive = admin['isActive'] ?? false;
                      final id = admin['id'] ?? '';

                      return DataRow(
                        cells: [
                          DataCell(Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataCell(Text(email)),
                          DataCell(Text(phone)),
                          DataCell(Text(gender)),
                          DataCell(_roleBadge(role)),
                          DataCell(_statusBadge(isActive ? 'active' : 'inactive')),
                          DataCell(
                            Switch(
                              value: isActive,
                              activeThumbColor: AppTheme.accentGold,
                              onChanged: (val) => _toggleAdminStatus(id, email, val),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _roleBadge(String role) {
    final isSuper = role == 'super_admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSuper ? Colors.redAccent.withValues(alpha: 0.12) : AppTheme.accentBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSuper ? Colors.redAccent : AppTheme.accentBlue,
          width: 1.0,
        ),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isSuper ? Colors.redAccent : AppTheme.accentBlue,
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────
  // TAB 7: MASTER DATA MANAGEMENT
  // ────────────────────────────────────────────────────────
  Widget _buildMasterDataTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    final allCities = CitiesService().citiesDetailed;
    var filteredCities = allCities;

    if (_citySearchQuery.isNotEmpty) {
      filteredCities = allCities.where((c) =>
          (c['title'] ?? '').toLowerCase().contains(_citySearchQuery.toLowerCase()) ||
          (c['id'] ?? '').toLowerCase().contains(_citySearchQuery.toLowerCase())).toList();
    }

    return Column(
      children: [
        // Action Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TextField(
                onChanged: (val) => setState(() => _citySearchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search cities by display title or city ID...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.accentBlue),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: AppTheme.primaryBg,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _showAddCityDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add City', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Cities Data Table
        Expanded(
          child: filteredCities.isEmpty
              ? Center(child: Text('No cities found.', style: TextStyle(color: muted)))
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - (MediaQuery.of(context).size.width < 900 ? 50 : 340),
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('CITY ID')),
                          DataColumn(label: Text('DISPLAY TITLE')),
                          DataColumn(label: Text('ACTIONS')),
                        ],
                        rows: filteredCities.map((city) {
                          final id = city['id'] ?? '';
                          final title = city['title'] ?? '';

                          return DataRow(
                            cells: [
                              DataCell(Text(id, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold))),
                              DataCell(Text(title)),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, color: AppTheme.accentBlue, size: 20),
                                      onPressed: () => _showEditCityDialog(city),
                                      tooltip: 'Edit City',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                      onPressed: () => _showDeleteCityConfirmation(city),
                                      tooltip: 'Delete City',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  void _showAddCityDialog() {
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            return AlertDialog(
              backgroundColor: isDark ? AppTheme.cardBg : AppTheme.lightCardBg,
              title: Text(
                'Add New City',
                style: TextStyle(
                  color: isDark ? Colors.white : AppTheme.lightOnSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'CITY TITLE',
                          hintText: 'e.g. சென்னை (Chennai)',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'City title is required' : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Note: The City ID will be generated automatically based on the English part of the name.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : Colors.black54,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: AppTheme.primaryBg,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            setDialogState(() => isSaving = true);
                            try {
                              await CitiesService().addCity(titleController.text.trim());
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              SnackBarUtils.showSuccess(context, 'City added successfully!');
                              setState(() {});
                            } catch (e) {
                              setDialogState(() => isSaving = false);
                              SnackBarUtils.showError(context, 'Failed to add city: $e');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBg),
                        )
                      : const Text('Add City', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditCityDialog(Map<String, String> city) {
    final titleController = TextEditingController(text: city['title']);
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            return AlertDialog(
              backgroundColor: isDark ? AppTheme.cardBg : AppTheme.lightCardBg,
              title: Text(
                'Edit City',
                style: TextStyle(
                  color: isDark ? Colors.white : AppTheme.lightOnSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Editing City ID: ${city['id']}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'CITY TITLE',
                          hintText: 'e.g. சென்னை (Chennai)',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'City title is required' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: AppTheme.primaryBg,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (formKey.currentState!.validate()) {
                            setDialogState(() => isSaving = true);
                            try {
                              await CitiesService().updateCity(city['id']!, titleController.text.trim());
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              SnackBarUtils.showSuccess(context, 'City updated successfully!');
                              setState(() {});
                            } catch (e) {
                              setDialogState(() => isSaving = false);
                              SnackBarUtils.showError(context, 'Failed to update city: $e');
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBg),
                        )
                      : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteCityConfirmation(Map<String, String> city) {
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            
            return AlertDialog(
              backgroundColor: isDark ? AppTheme.cardBg : AppTheme.lightCardBg,
              title: Text(
                'Delete City',
                style: TextStyle(
                  color: isDark ? Colors.white : AppTheme.lightOnSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                'Are you sure you want to delete "${city['title']}"? This will remove it from the master list of cities.',
                style: TextStyle(color: isDark ? Colors.white70 : AppTheme.lightMutedText),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() => isSaving = true);
                          try {
                            await CitiesService().deleteCity(city['id']!);
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            SnackBarUtils.showSuccess(context, 'City deleted successfully!');
                            setState(() {});
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            SnackBarUtils.showError(context, 'Failed to delete city: $e');
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
