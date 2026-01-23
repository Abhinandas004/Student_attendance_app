import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';

class StudentProvider extends ChangeNotifier {

  List<Student> _students = [];

  List<Student> get students => _students;

  StudentProvider() {
    loadStudents();
  }

  Future<void> loadStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('students');

    if (data != null) {
      final List decoded = jsonDecode(data);
      _students = decoded.map((e) => Student.fromJson(e)).toList();
      notifyListeners();
    }
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'students',
      jsonEncode(_students.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addStudent(Student student) async {
    _students.add(student);
    await _save();
    notifyListeners();
  }
  Future<void> updateStudent(Student updatedStudent) async {
    final index = _students.indexWhere(
          (s) => s.id == updatedStudent.id,
    );

    if (index != -1) {
      _students[index] = updatedStudent;
      await _save();
      notifyListeners();
    }
  }

  // Robust ID-based deletion to support filtered lists
  Future<void> deleteStudent(int id) async {
    _students.removeWhere((s) => s.id == id);
    await _save();
    notifyListeners();
  }
  // Get a specific student by ID
  Student? getStudentById(int id) {
    try {
      return _students.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}
