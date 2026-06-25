class DeepLinkService {
  static String? _pendingRoute;

  static void setPendingRoute(String? route) {
    _pendingRoute = route;
  }

  static String? get pendingRoute => _pendingRoute;

  static void clearPendingRoute() {
    _pendingRoute = null;
  }
}
