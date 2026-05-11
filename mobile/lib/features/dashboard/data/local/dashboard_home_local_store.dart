import 'package:shared_preferences/shared_preferences.dart';

/// Local prefs for home header until API-backed location/notifications exist.
class DashboardHomeLocalStore {
  static const String _deliveryLocationKey = 'home_delivery_location';
  static const String _unreadNotificationsKey = 'home_unread_notification_count';

  Future<String?> getDeliveryLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_deliveryLocationKey);
    if (v == null || v.trim().isEmpty) return null;
    return v.trim();
  }

  Future<void> setDeliveryLocation(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deliveryLocationKey, name.trim());
  }

  Future<void> clearDeliveryLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deliveryLocationKey);
  }

  Future<int> getUnreadNotificationCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_unreadNotificationsKey) ?? 0;
  }

  Future<void> setUnreadNotificationCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _unreadNotificationsKey,
      count < 0 ? 0 : count,
    );
  }
}
