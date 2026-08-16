import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_constants.dart';

class RecentSearchesLocalDataSource {
  RecentSearchesLocalDataSource({required this.preferences});

  final SharedPreferences preferences;

  Future<List<String>> getRecentSearches() async {
    return List<String>.from(
      preferences.getStringList(StorageConstants.recentSearchesKey) ??
          const <String>[],
    );
  }

  Future<void> addSearch(String username) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return;

    final searches = await getRecentSearches();
    searches.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    searches.insert(0, trimmed);

    await preferences.setStringList(
      StorageConstants.recentSearchesKey,
      searches.take(StorageConstants.maxRecentSearches).toList(),
    );
  }

  Future<void> clearRecentSearches() async {
    await preferences.remove(StorageConstants.recentSearchesKey);
  }
}
