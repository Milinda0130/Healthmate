import 'package:flutter/material.dart';
import '../../../core/database_helper.dart';
import '../models/health_record.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  List<HealthRecord> get records => _records;

  Future<void> loadRecords() async {
    _records = await DatabaseHelper.instance.readAllRecords();
    notifyListeners();
  }

  Future<void> addRecord(HealthRecord record) async {
    await DatabaseHelper.instance.create(record);
    await loadRecords();
  }

  Future<void> updateRecord(HealthRecord record) async {
    await DatabaseHelper.instance.update(record);
    await loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    await DatabaseHelper.instance.delete(id);
    await loadRecords();
  }

  Map<String, int> getTodaySummary() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    int totalSteps = 0;
    int totalCalories = 0;
    int totalWater = 0;

    final todayRecords = _records.where((record) => record.date == today);

    for (var record in todayRecords) {
      totalSteps += record.steps;
      totalCalories += record.calories;
      totalWater += record.water;
    }

    return {
      'steps': totalSteps,
      'calories': totalCalories,
      'water': totalWater,
    };
  }
}
