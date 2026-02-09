import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/employee.dart';
import '../models/attendance.dart';

class AttendanceScreen extends StatefulWidget {
  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Employee> employees = [];
  Map<int, Attendance?> todayAttendance = {};
  String currentTime = '';

  @override
  void initState() {
    super.initState();
    _loadData();
    _updateTime();
  }

  void _updateTime() {
    setState(() {
      currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    });
    Future.delayed(Duration(seconds: 1), _updateTime);
  }

  Future<void> _loadData() async {
    final employeeList = await _databaseHelper.getAllEmployees();
    Map<int, Attendance?> attendanceMap = {};
    
    for (Employee employee in employeeList) {
      final attendance = await _databaseHelper.getTodayAttendance(employee.id!);
      attendanceMap[employee.id!] = attendance;
    }

    setState(() {
      employees = employeeList;
      todayAttendance = attendanceMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mark Attendance'),
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Current Time Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            color: Colors.green[50],
            child: Column(
              children: [
                Text(
                  currentTime,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green[700]),
                ),
                Text(
                  DateFormat('EEEE, MMMM dd, yyyy').format(DateTime.now()),
                  style: TextStyle(fontSize: 16, color: Colors.green[600]),
                ),
              ],
            ),
          ),

          // Employee List
          Expanded(
            child: employees.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                        SizedBox(height: 16),
                        Text(
                          'No employees found',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add employees first to mark attendance',
                          style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final employee = employees[index];
                      final attendance = todayAttendance[employee.id];
                      
                      return Card(
                        margin: EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: _getStatusColor(attendance?.status),
                                    child: Text(
                                      employee.name.substring(0, 1).toUpperCase(),
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          employee.name,
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          employee.department,
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _buildStatusChip(attendance?.status ?? 'Not Marked'),
                                ],
                              ),
                              
                              if (attendance != null) ...[
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    if (attendance.checkIn != null)
                                      Expanded(
                                        child: _buildTimeCard(
                                          'Check In',
                                          DateFormat('HH:mm').format(attendance.checkIn!),
                                          Colors.green,
                                        ),
                                      ),
                                    if (attendance.checkIn != null && attendance.checkOut != null)
                                      SizedBox(width: 8),
                                    if (attendance.checkOut != null)
                                      Expanded(
                                        child: _buildTimeCard(
                                          'Check Out',
                                          DateFormat('HH:mm').format(attendance.checkOut!),
                                          Colors.red,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                              
                              SizedBox(height: 12),
                              Row(
                                children: [
                                  if (attendance == null || attendance.checkIn == null)
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _markCheckIn(employee),
                                        icon: Icon(Icons.login, color: Colors.white),
                                        label: Text('Check In', style: TextStyle(color: Colors.white)),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                      ),
                                    ),
                                  if (attendance != null && attendance.checkIn != null && attendance.checkOut == null) ...[
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _markCheckOut(employee),
                                        icon: Icon(Icons.logout, color: Colors.white),
                                        label: Text('Check Out', style: TextStyle(color: Colors.white)),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      ),
                                    ),
                                  ],
                                  if (attendance == null || attendance.status != 'Present')
                                    SizedBox(width: 8),
                                  if (attendance == null || attendance.status != 'Present')
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _markAbsent(employee),
                                        icon: Icon(Icons.close),
                                        label: Text('Mark Absent'),
                                        style: OutlinedButton.styleFrom(foregroundColor: Colors.orange),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'Present':
        color = Colors.green;
        break;
      case 'Absent':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildTimeCard(String label, String time, Color color) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: color)),
          Text(time, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _markCheckIn(Employee employee) async {
    final now = DateTime.now();
    final attendance = Attendance(
      employeeId: employee.id!,
      date: now,
      checkIn: now,
      status: 'Present',
    );

    await _databaseHelper.insertAttendance(attendance);
    _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${employee.name} checked in at ${DateFormat('HH:mm').format(now)}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _markCheckOut(Employee employee) async {
    final existingAttendance = todayAttendance[employee.id];
    if (existingAttendance != null) {
      final now = DateTime.now();
      final updatedAttendance = Attendance(
        id: existingAttendance.id,
        employeeId: employee.id!,
        date: existingAttendance.date,
        checkIn: existingAttendance.checkIn,
        checkOut: now,
        status: 'Present',
      );

      await _databaseHelper.insertAttendance(updatedAttendance);
      _loadData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${employee.name} checked out at ${DateFormat('HH:mm').format(now)}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _markAbsent(Employee employee) async {
    final now = DateTime.now();
    final attendance = Attendance(
      employeeId: employee.id!,
      date: now,
      status: 'Absent',
      notes: 'Marked absent',
    );

    await _databaseHelper.insertAttendance(attendance);
    _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${employee.name} marked as absent'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
