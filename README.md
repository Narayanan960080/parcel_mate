# Parcel Mate

A Flutter-based logistics and delivery application.

---

## 🌐 Admin Web Portal

The Admin Web Portal is an isolated, web-targeted module (`lib/admin_web`) built to manage all platform operations.

### 🔑 Authentication & Access Control
* **Super Admin Login**: Secure login with role check verification.
* **Forgot Password**: Password reset link sent directly via email.
* **Access Restrict**: Automatically logs out non-admin or inactive accounts.

### 👥 Admin Management
* **Create Admins**: Easily register new administrators by entering their **Name**, **Email**, **Mobile Number**, **Password**, **Gender**, and **Role** (Admin vs. Super Admin).
* **Control Status**: Instantly enable or disable any admin account using a status toggle.

### 📋 Operations Dashboard
* **Overview & Stats**: Live counters for total users, active bookings, resolved disputes, and platform earnings.
* **User Verification**: Review user accounts and toggle their verification status.
* **Booking & OTP Management**: Track deliveries and input delivery OTPs to complete packages.
* **Withdrawals & Disputes**: Approve traveler payment withdrawals and resolve support queries/customer disputes.

---

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
