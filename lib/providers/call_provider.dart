import 'package:flutter/material.dart';
import 'package:call_log/call_log.dart';
import 'package:sqflite/sqflite.dart';
import '../models/phone_number.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/call_log_service.dart';

class CallProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService();
  final CallLogService _callLogService = CallLogService();
  
  List<PhoneNumber> _spamList = [];
  List<CallLogEntry> _recentCalls = [];
  List<Map<String, dynamic>> _searchHistory = [];
  bool _isLoading = false;
  String? _error;

  List<PhoneNumber> get spamList => _spamList;
  List<CallLogEntry> get recentCalls => _recentCalls;
  List<Map<String, dynamic>> get searchHistory => _searchHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  CallProvider() {
    fetchHistory();
  }

  Future<void> fetchSpamList() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _spamList = await _apiService.getSpamList();
      await _dbService.syncBlockedNumbers(_spamList);
    } catch (e) {
      _error = "Offline mode: showing saved data";
      _spamList = await _dbService.getOfflineBlockedNumbers();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRecentCalls() async {
    _isLoading = true;
    notifyListeners();
    try {
      _recentCalls = await _callLogService.getRecentCalls();
    } catch (e) {
      _error = "Failed to fetch call logs";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHistory() async {
    try {
       final db = await _dbService.database;
       _searchHistory = await db.query('search_history', orderBy: 'timestamp DESC', limit: 10);
       notifyListeners();
    } catch (e) {
       debugPrint("History fetch error: $e");
    }
  }

  Future<void> addToHistory(PhoneNumber number) async {
    try {
      final db = await _dbService.database;
      await db.insert(
        'search_history',
        {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'phoneNumber': number.phoneNumber,
          'displayName': number.displayName,
          'isSpam': number.isSpam ? 1 : 0,
          'timestamp': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await fetchHistory();
    } catch (e) {
      debugPrint("History add error: $e");
    }
  }

  Future<void> deleteHistoryItem(String id) async {
    try {
      final db = await _dbService.database;
      await db.delete('search_history', where: 'id = ?', whereArgs: [id]);
      await fetchHistory();
    } catch (e) {
      debugPrint("History delete error: $e");
    }
  }

  Future<PhoneNumber?> lookupNumber(String number) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.lookupNumber(number);
      await addToHistory(result);
      return result;
    } catch (e) {
      final isBlocked = await _dbService.isNumberBlockedLocally(number);
      if (isBlocked) {
        final offlineList = await _dbService.getOfflineBlockedNumbers();
        return offlineList.firstWhere((p) => p.phoneNumber == number);
      }
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> reportSpam(String number, String category, String? name) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.reportSpam(number, category, name);
      await fetchSpamList();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
