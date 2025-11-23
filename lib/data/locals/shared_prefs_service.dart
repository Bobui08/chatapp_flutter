import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chatapp_flutter/data/locals/cache_keys.dart';
import 'package:chatapp_flutter/models/chat_model.dart';
import 'package:chatapp_flutter/models/user_profile_model.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_prefs_service.g.dart';

@Riverpod(keepAlive: true)
SharedPrefsService sharedPrefsService(SharedPrefsServiceRef ref) {
  throw UnimplementedError(
    'SharedPrefsService must be initialized in main.dart',
  );
}

class SharedPrefsService {
  final SharedPreferences _prefs;

  SharedPrefsService(this._prefs);

  // 1. Draft Messages
  Future<void> saveDraft(String chatId, String text) async {
    await _prefs.setString('${CacheKeys.draftPrefix}$chatId', text);
  }

  String? getDraft(String chatId) {
    return _prefs.getString('${CacheKeys.draftPrefix}$chatId');
  }

  Future<void> clearDraft(String chatId) async {
    await _prefs.remove('${CacheKeys.draftPrefix}$chatId');
  }

  Map<String, String> getAllDrafts() {
    final drafts = <String, String>{};
    final keys = _prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(CacheKeys.draftPrefix)) {
        final chatId = key.substring(CacheKeys.draftPrefix.length);
        final text = _prefs.getString(key);
        if (text != null && text.isNotEmpty) {
          drafts[chatId] = text;
        }
      }
    }
    return drafts;
  }

  // 2. User Profile
  Future<void> cacheUserProfile(ProfileState profile) async {
    final jsonString = jsonEncode(profile.toJson());
    await _prefs.setString(CacheKeys.userProfileJson, jsonString);
  }

  ProfileState? getCachedUserProfile() {
    final jsonString = _prefs.getString(CacheKeys.userProfileJson);
    if (jsonString == null) return null;
    try {
      final Map<String, dynamic> map = jsonDecode(jsonString);
      return ProfileState.fromJson(map);
    } catch (e) {
      debugPrint('Error decoding cached profile: $e');
      return null;
    }
  }

  Future<void> clearUserData() async {
    await _prefs.remove(CacheKeys.userProfileJson);
    final keys = _prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(CacheKeys.draftPrefix)) {
        await _prefs.remove(key);
      }
    }
    await _prefs.remove(CacheKeys.searchHistory);
    await _prefs.remove(CacheKeys.recentChatsJson);
    await _prefs.remove(CacheKeys.callHistoryFilter);
  }

  // 3. Theme
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setInt(CacheKeys.themeMode, mode.index);
  }

  ThemeMode getThemeMode() {
    final index = _prefs.getInt(CacheKeys.themeMode);
    if (index == null) return ThemeMode.system;
    return ThemeMode.values[index];
  }

  // 4. Search History
  Future<void> addToSearchHistory(String query) async {
    final history = getSearchHistory();
    history.remove(query);
    history.insert(0, query);
    if (history.length > 10) {
      history.removeRange(10, history.length);
    }
    await _prefs.setStringList(CacheKeys.searchHistory, history);
  }

  List<String> getSearchHistory() {
    return _prefs.getStringList(CacheKeys.searchHistory) ?? [];
  }

  Future<void> clearSearchHistory() async {
    await _prefs.remove(CacheKeys.searchHistory);
  }

  // 5. Call Filter
  Future<void> saveCallHistoryFilter(int filterIndex) async {
    await _prefs.setInt(CacheKeys.callHistoryFilter, filterIndex);
  }

  int getCallHistoryFilter() {
    return _prefs.getInt(CacheKeys.callHistoryFilter) ?? 0;
  }

  // 6. Chat Preview
  Future<void> cacheRecentChats(List<ChatModel> chats) async {
    final List<Map<String, dynamic>> jsonList = chats.map((chat) {
      final map = Map<String, dynamic>.from(chat.toMap());
      if (map['lastMessageTime'] is Timestamp) {
        map['lastMessageTime'] = (map['lastMessageTime'] as Timestamp)
            .toDate()
            .toIso8601String();
      }
      return map;
    }).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs.setString(CacheKeys.recentChatsJson, jsonString);
  }

  List<ChatModel>? getCachedChats() {
    final jsonString = _prefs.getString(CacheKeys.recentChatsJson);
    if (jsonString == null) return null;
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => ChatModel.fromMap(json)).toList();
    } catch (e) {
      debugPrint('Error decoding cached chats: $e');
      return null;
    }
  }
}
