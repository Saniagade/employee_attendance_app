import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import 'employee_screen.dart';
import 'attendance_screen.dart';
import 'reports_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  int totalEmployees = 0;
  int presentToday = 0;
  int absentToday = 0;
  String currentTime = '';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _updateTime();
  }

  void _updateTime() {
    setState(() {
      currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    });
    Future.delayed(Duration(seconds: 1), _updateTime);
  }

  Future<void> _loadDashboardData() async {
    final employees = await _databaseHelper.getAllEmployees();
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    int present = 0;
    for (Employee employee in employees) {
      final attendance = await _databaseHelper.getTodayAttendance(employee.id!);
      if (attendance != null && attendance.status == 'Present') {
        present++;
      }
    }

    setState(() {
      totalEmployees = employees.length;
      presentToday = present;
      absentToday = totalEmployees - present;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Employee Attendance System'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Current Time Display
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        'Current Time',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        currentTime,
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue[600]),
                      ),
                      Text(
                        DateFormat('EEEE, MMMM dd, yyyy').format(DateTime.now()),
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard('Total Employees', totalEmployees.toString(), Colors.blue),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard('Present Today', presentToday.toString(), Colors.green),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard('Absent Today', absentToday.toString(), Colors.red),
                  ),
                ],
              ),
              SizedBox(height: 30),

              // Navigation Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: Column(
                  children: [
                    // Top Row - Two cards side by side
                    Row(
                      children: [
                        Expanded(
                          child: _buildNavigationCard(
                            'Manage Employees',
                            Icons.people,
                            Colors.blue,
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => EmployeeScreen())),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: _buildNavigationCard(
                            'Mark Attendance',
                            Icons.access_time,
                            Colors.green,
                            () => Navigator.push(context, MaterialPageRoute(builder: (context) => AttendanceScreen())),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // Bottom Row - Full width Reports card
                    SizedBox(
                      width: double.infinity,
                      height: 120,
                      child: _buildWideNavigationCard(
                        'View Reports',
                        Icons.bar_chart,
                        Colors.orange,
                        () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReportsScreen())),
                      ),
                    ),
                    
                    // Add bottom spacing
                    SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Statistics card builder method
  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Regular navigation card for top row
  Widget _buildNavigationCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Wide navigation card for bottom row (reports)
  Widget _buildWideNavigationCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
