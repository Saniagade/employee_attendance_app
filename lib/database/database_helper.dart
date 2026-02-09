import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/employee.dart';
import '../models/attendance.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _employeesKey = 'employees';
  static const String _attendanceKey = 'attendance';
  static int _nextEmployeeId = 1;
  static int _nextAttendanceId = 1;

  Future<SharedPreferences> get _prefs async {
    return await SharedPreferences.getInstance();
  }

  // Employee CRUD operations
  Future<int> insertEmployee(Employee employee) async {
    print('DatabaseHelper: insertEmployee called');
    final prefs = await _prefs;
    
    // Get existing employees
    List<Employee> employees = await getAllEmployees();
    
    // Check if email already exists
    if (employees.any((emp) => emp.email == employee.email)) {
      throw Exception('Email already exists');
    }
    
    // Create new employee with ID
    final newEmployee = Employee(
      id: _nextEmployeeId++,
      name: employee.name,
      email: employee.email,
      department: employee.department,
      phone: employee.phone,
      createdAt: employee.createdAt,
    );
    
    employees.add(newEmployee);
    
    // Save to shared preferences
    List<String> employeeStrings = employees.map((emp) => jsonEncode(emp.toMap())).toList();
    await prefs.setStringList(_employeesKey, employeeStrings);
    
    print('Insert successful, result: ${newEmployee.id}');
    return newEmployee.id!;
  }

  Future<List<Employee>> getAllEmployees() async {
    final prefs = await _prefs;
    List<String>? employeeStrings = prefs.getStringList(_employeesKey);
    
    if (employeeStrings == null) return [];
    
    return employeeStrings.map((str) {
      Map<String, dynamic> map = jsonDecode(str);
      return Employee.fromMap(map);
    }).toList();
  }

  Future<Employee?> getEmployee(int id) async {
    List<Employee> employees = await getAllEmployees();
    try {
      return employees.firstWhere((emp) => emp.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<int> updateEmployee(Employee employee) async {
    final prefs = await _prefs;
    List<Employee> employees = await getAllEmployees();
    
    int index = employees.indexWhere((emp) => emp.id == employee.id);
    if (index != -1) {
      employees[index] = employee;
      List<String> employeeStrings = employees.map((emp) => jsonEncode(emp.toMap())).toList();
      await prefs.setStringList(_employeesKey, employeeStrings);
      return 1;
    }
    return 0;
  }

  Future<int> deleteEmployee(int id) async {
    final prefs = await _prefs;
    List<Employee> employees = await getAllEmployees();
    
    employees.removeWhere((emp) => emp.id == id);
    List<String> employeeStrings = employees.map((emp) => jsonEncode(emp.toMap())).toList();
    await prefs.setStringList(_employeesKey, employeeStrings);
    
    return 1;
  }

  // Attendance CRUD operations
  Future<int> insertAttendance(Attendance attendance) async {
    final prefs = await _prefs;
    List<Attendance> attendanceList = await getAllAttendance();
    
    // Remove existing attendance for same employee and date
    attendanceList.removeWhere((att) => 
      att.employeeId == attendance.employeeId && 
      att.date.toIso8601String().split('T')[0] == attendance.date.toIso8601String().split('T')[0]
    );
    
    // Create new attendance with ID
    final newAttendance = Attendance(
      id: _nextAttendanceId++,
      employeeId: attendance.employeeId,
      date: attendance.date,
      checkIn: attendance.checkIn,
      checkOut: attendance.checkOut,
      status: attendance.status,
      notes: attendance.notes,
    );
    
    attendanceList.add(newAttendance);
    
    // Save to shared preferences
    List<String> attendanceStrings = attendanceList.map((att) => jsonEncode(att.toMap())).toList();
    await prefs.setStringList(_attendanceKey, attendanceStrings);
    
    return newAttendance.id!;
  }

  Future<List<Attendance>> getAllAttendance() async {
    final prefs = await _prefs;
    List<String>? attendanceStrings = prefs.getStringList(_attendanceKey);
    
    if (attendanceStrings == null) return [];
    
    return attendanceStrings.map((str) {
      Map<String, dynamic> map = jsonDecode(str);
      return Attendance.fromMap(map);
    }).toList();
  }

  Future<Attendance?> getTodayAttendance(int employeeId) async {
    List<Attendance> attendanceList = await getAllAttendance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      return attendanceList.firstWhere((att) => 
        att.employeeId == employeeId && 
        att.date.toIso8601String().split('T')[0] == today
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getEmployeeAttendanceReport(int employeeId) async {
    List<Employee> employees = await getAllEmployees();
    List<Attendance> attendanceList = await getAllAttendance();
    
    Employee? employee = employees.where((emp) => emp.id == employeeId).firstOrNull;
    if (employee == null) return [];
    
    List<Attendance> employeeAttendance = attendanceList
        .where((att) => att.employeeId == employeeId)
        .toList();
    
    return employeeAttendance.map((att) => {
      'name': employee.name,
      'department': employee.department,
      'date': att.date.toIso8601String().split('T')[0],
      'check_in': att.checkIn?.toIso8601String(),
      'check_out': att.checkOut?.toIso8601String(),
      'status': att.status,
    }).toList();
  }
}
