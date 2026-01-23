import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceProvider with ChangeNotifier {
  static const String _attendanceKey = 'attendance';

  Map<String, Map<String, bool>> _attendance = {};

  AttendanceProvider() {
    _loadAttendance();
  }
  Future<void> _loadAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    final String? attendanceJson = prefs.getString(_attendanceKey);

    if (attendanceJson == null) {
      _attendance = {};
      return;
    }
    final Map<String, dynamic> decoded = jsonDecode(attendanceJson);
    _attendance = decoded.map(
          (date, value) => MapEntry(
        date,
        Map<String, bool>.from(value),
      ),
    );
    notifyListeners();
  }
  Future<void> _saveAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_attendanceKey, jsonEncode(_attendance));
  }

  bool? getAttendanceStatus(DateTime date, int studentId) {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final idStr = studentId.toString();

    return _attendance[dateKey]?[idStr];
  }

  Future<void> markAttendance(
      DateTime date,
      int studentId,
      bool isPresent,
      ) async {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final idStr = studentId.toString();

    _attendance.putIfAbsent(dateKey, () => {});
    _attendance[dateKey]![idStr] = isPresent;

    await _saveAttendance();
    notifyListeners();
  }

  Map<String, dynamic> getStudentStats(
      int studentId,
      int month,
      int year,
      ) {
    int present = 0;
    int absent = 0;
    final idStr = studentId.toString();

    _attendance.forEach((dateString, statusMap) {
      final date = DateTime.parse(dateString);
      if (date.month == month && date.year == year) {
        if (statusMap.containsKey(idStr)) {
          statusMap[idStr]! ? present++ : absent++;
        } else {
          absent++;
        }
      }
    });

    final total = present + absent;
    final percentage = total == 0 ? 0.0 : (present / total) * 100;

    return {
      'present': present,
      'absent': absent,
      'percentage': percentage,
    };
  }
}
