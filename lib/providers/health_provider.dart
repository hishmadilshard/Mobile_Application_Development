import 'package:flutter/material.dart';
import 'package:healthmate_app/services/database_service.dart';
import '../models/health_record.dart';

class HealthProvider with ChangeNotifier {
  final DatabaseService _databaseService;

  HealthProvider(this._databaseService);

  List<HealthRecord> _records = [];
  List<HealthRecord> _filteredRecords = [];
  bool _isLoading = false;

  List<HealthRecord> get records => _filteredRecords;
  bool get isLoading => _isLoading;

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();
    try {
      _records = await _databaseService.getRecords();
      _filteredRecords = List.from(_records);
    } catch (e) {
      // ignore: avoid_print
      print("Error loading records: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  HealthRecord? getTodayRecord() {
    final today = DateTime.now().toString().split('T')[0];
    try {
      return _records.firstWhere(
        (record) => record.date.trim() == today.trim(),
      );
    } catch (e) {
      return null;
    }
  }

  int getTodayWaterIntake() {
    return getTodayRecord()?.water ?? 0;
  }

  int getTodaySteps() {
    return getTodayRecord()?.steps ?? 0;
  }

  int getTodayCalories() {
    return getTodayRecord()?.calories ?? 0;
  }

  Future<void> addRecord(HealthRecord record) async {
    try {
      await _databaseService.insertRecord(record);
      await loadRecords();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRecord(HealthRecord record) async {
    try {
      await _databaseService.updateRecord(record);
      await loadRecords();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteRecord(int id) async {
    try {
      await _databaseService.deleteRecord(id);
      await loadRecords();
    } catch (e) {
      rethrow;
    }
  }

  void filterRecordsByDate(String date) {
    if (date.isEmpty) {
      _filteredRecords = List.from(_records);
    } else {
      _filteredRecords = _records
          .where((record) => record.date.trim() == date.trim())
          .toList();
    }
    notifyListeners();
  }
}
