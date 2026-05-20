import 'package:shared_preferences/shared_preferences.dart';

String shopName = "SHREE SHYAM COLLECTION BAGAWAS";
String ownerName = "Aashish Yadav";
String ownerMobile = "9876543210";

class AppConstants {
  static const String shopNameKey = 'shop_name';
  static const String ownerNameKey = 'owner_name';
  static const String ownerMobileKey = 'owner_mobile';

  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    shopName = prefs.getString(shopNameKey) ?? "SHREE SHYAM COLLECTION BAGAWAS";
    ownerName = prefs.getString(ownerNameKey) ?? "Aashish Yadav";
    ownerMobile = prefs.getString(ownerMobileKey) ?? "9876543210";
  }

  static Future<void> saveSettings({
    required String newShopName,
    required String newOwnerName,
    required String newOwnerMobile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(shopNameKey, newShopName);
    await prefs.setString(ownerNameKey, newOwnerName);
    await prefs.setString(ownerMobileKey, newOwnerMobile);
    shopName = newShopName;
    ownerName = newOwnerName;
    ownerMobile = newOwnerMobile;
  }
}
