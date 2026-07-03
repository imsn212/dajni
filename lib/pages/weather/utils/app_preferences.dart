// lib/utils/app_preferences.dart
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  // Keys for different values
  static const String _selectedGovernorateKey = 'selected_governorate';
  static const String _selectedCityKey = 'selected_city';
  static const String _cachedWeatherDataKey = 'cached_weather_data';
  static const String _cachedLastUpdatedKey = 'cached_last_updated';
  static const String _cachedLastUpdatedDateKey = 'cached_last_updated_date';

  // static variable to hold the SharedPreferences instance
  static SharedPreferences? _preferences;

  // A new init function to ensure SharedPreferences is initialized before use
  static Future<void> init() async {
    _preferences ??= await SharedPreferences.getInstance();
  }
  
  // Asynchronous helper function to get a String
  static Future<String?> _asyncGetString(String key) async {
    await init();
    return _preferences?.getString(key);
  }
  
  // Asynchronous helper function to save a String
  static Future<void> _asyncSetString(String key, String value) async {
    await init();
    await _preferences?.setString(key, value);
  }

  // ========== Governorate and City functions ==========
  
  /// Save the selected governorate
  static Future<void> saveSelectedGovernorate(String governorate) async {
    await _asyncSetString(_selectedGovernorateKey, governorate);
  }
  
  /// Get the selected governorate
  static Future<String?> getSelectedGovernorate() async {
    return await _asyncGetString(_selectedGovernorateKey);
  }
  
  /// Save the selected city
  static Future<void> saveSelectedCity(String city) async {
    await _asyncSetString(_selectedCityKey, city);
  }
  
  /// Get the selected city
  static Future<String?> getSelectedCity() async {
    return await _asyncGetString(_selectedCityKey);
  }
  
  // ========== Cached Weather Data functions ==========
  
  /// Save weather data as JSON
  static Future<void> saveCachedWeatherData(String weatherJson) async {
    await _asyncSetString(_cachedWeatherDataKey, weatherJson);
  }
  
  /// Get saved weather data as JSON
  static Future<String?> getCachedWeatherData() async {
    return await _asyncGetString(_cachedWeatherDataKey);
  }
  
  /// Save last updated time
  static Future<void> saveCachedLastUpdated(String lastUpdated) async {
    await _asyncSetString(_cachedLastUpdatedKey, lastUpdated);
  }
  
  /// Get last updated time
  static Future<String?> getCachedLastUpdated() async {
    return await _asyncGetString(_cachedLastUpdatedKey);
  }
  
  /// Save last updated date
  static Future<void> saveCachedLastUpdatedDate(String lastUpdatedDate) async {
    await _asyncSetString(_cachedLastUpdatedDateKey, lastUpdatedDate);
  }
  
  /// Get last updated date
  static Future<String?> getCachedLastUpdatedDate() async {
    return await _asyncGetString(_cachedLastUpdatedDateKey);
  }
  
  // ========== Additional helpful functions ==========
  
  /// Clear all saved data
  static Future<void> clearAllData() async {
    await init();
    await _preferences?.clear();
  }
  
  /// Clear only saved weather data (keep governorate and city)
  static Future<void> clearCachedWeatherData() async {
    await init();
    await _preferences?.remove(_cachedWeatherDataKey);
    await _preferences?.remove(_cachedLastUpdatedKey);
    await _preferences?.remove(_cachedLastUpdatedDateKey);
  }
  
  /// Clear selected governorate and city data
  static Future<void> clearLocationData() async {
    await init();
    await _preferences?.remove(_selectedGovernorateKey);
    await _preferences?.remove(_selectedCityKey);
  }
  
  /// Check if weather data exists
  static Future<bool> hasCachedWeatherData() async {
    final weatherData = await getCachedWeatherData();
    return weatherData != null && weatherData.isNotEmpty;
  }
  
  /// Check if a governorate and city are saved
  static Future<bool> hasSelectedLocation() async {
    final governorate = await getSelectedGovernorate();
    final city = await getSelectedCity();
    return governorate != null && city != null;
  }
  
  /// Get all saved keys (for development and diagnosis)
  static Future<Set<String>> getAllKeys() async {
    await init();
    return _preferences?.getKeys() ?? {};
  }
  
  /// Print all saved data (for development and diagnosis)
  static Future<void> printAllSavedData() async {
    await init();
    final keys = _preferences?.getKeys() ?? {};
    
    print('=== All data saved in SharedPreferences ===');
    for (String key in keys) {
      final value = _preferences?.get(key);
      print('$key: $value');
    }
    print('=== End of saved data ===');
  }
  
  // ========== Data validation functions ==========
  
  /// Check if cached data is still valid (less than 30 minutes old)
  static Future<bool> isCachedDataValid() async {
    final lastUpdatedStr = await getCachedLastUpdated();
    if (lastUpdatedStr == null || lastUpdatedStr.isEmpty) {
      return false;
    }
    
    try {
      // Convert the saved time to DateTime
      final timeParts = lastUpdatedStr.split(':');
      if (timeParts.length != 2) return false;
      
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      
      final now = DateTime.now();
      final savedTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      // Check if the difference is less than 30 minutes
      final difference = now.difference(savedTime).inMinutes;
      return difference.abs() < 30;
    } catch (e) {
      print('Error in validating cached data: $e');
      return false;
    }
  }
  
  /// Get the age of the cached data in minutes
  static Future<int?> getCachedDataAgeInMinutes() async {
    final lastUpdatedStr = await getCachedLastUpdated();
    if (lastUpdatedStr == null || lastUpdatedStr.isEmpty) {
      return null;
    }
    
    try {
      final timeParts = lastUpdatedStr.split(':');
      if (timeParts.length != 2) return null;
      
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      
      final now = DateTime.now();
      final savedTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      return now.difference(savedTime).inMinutes.abs();
    } catch (e) {
      print('Error in calculating data age: $e');
      return null;
    }
  }
}
