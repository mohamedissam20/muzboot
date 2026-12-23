class GuestRegisterSlideUpAnimationTracker {
  static final Set<String> activeGuestRegisterSlideUpRoutePageKeys = <String>{};

  static bool registerGuestRegisterSlideUpRouteOnce({
    required String pageKey,
  }) {
    return activeGuestRegisterSlideUpRoutePageKeys.add(pageKey);
  }

  static void removeGuestRegisterSlideUpRoute({required String pageKey}) {
    activeGuestRegisterSlideUpRoutePageKeys.remove(pageKey);
  }
}
