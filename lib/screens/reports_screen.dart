import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/employee.dart';
import '../models/attendance.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Employee> employees = [];
  Employee? selectedEmployee;
  List<Map<String, dynamic>> attendanceReport = [];
  DateTimeRange? selectedDateRange;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final employeeList = await _databaseHelper.getAllEmployees();
    setState(() {
      employees = employeeList;
    });
  }

  Future<void> _loadAttendanceReport() async {
    if (selectedEmployee != null) {
      final report = await _databaseHelper.getEmployeeAttendanceReport(selectedEmployee!.id!);
      setState(() {
        attendanceReport = report;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance Reports'),
        backgroundColor: Colors.orange[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadAttendanceReport,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters Section
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.orange[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generate Report',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                
                // Employee Selector
                DropdownButtonFormField<Employee>(
                  value: selectedEmployee,
                  decoration: InputDecoration(
                    labelText: 'Select Employee',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: employees.map((employee) {
                    return DropdownMenuItem<Employee>(
                      value: employee,
                      child: Text('${employee.name} (${employee.department})'),
                    );
                  }).toList(),
                  onChanged: (Employee? value) {
                    setState(() {
                      selectedEmployee = value;
                      attendanceReport.clear();
                    });
                    if (value != null) {
                      _loadAttendanceReport();
                    }
                  },
                ),
                SizedBox(height: 16),
                
                // Date Range Selector
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectDateRange,
                        icon: Icon(Icons.date_range),
                        label: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('MMM dd').format(selectedDateRange!.start)} - ${DateFormat('MMM dd').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: selectedEmployee != null ? _generateReport : null,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[600]),
                      child: Text('Generate', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Reports Content
          Expanded(
            child: selectedEmployee == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bar_chart, size: 64, color: Colors.grey[400]),
                        SizedBox(height: 16),
                        Text(
                          'Select an employee to view reports',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : attendanceReport.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.info_outline, size: 64, color: Colors.grey[400]),
                            SizedBox(height: 16),
                            Text(
                              'No attendance records found',
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          // Summary Cards
                          Container(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(child: _buildSummaryCard('Total Days', _getTotalDays().toString(), Colors.blue)),
                                SizedBox(width: 8),
                                Expanded(child: _buildSummaryCard('Present', _getPresentDays().toString(), Colors.green)),
                                SizedBox(width: 8),
                                Expanded(child: _buildSummaryCard('Absent', _getAbsentDays().toString(), Colors.red)),
                                SizedBox(width: 8),
                                Expanded(child: _buildSummaryCard('Attendance %', '${_getAttendancePercentage()}%', Colors.purple)),
                              ],
                            ),
                          ),

                          // Attendance List
                          Expanded(
                            child: ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              itemCount: attendanceReport.length,
                              itemBuilder: (context, index) {
                                final record = attendanceReport[index];
                                if (record['date'] == null) return SizedBox.shrink();
                                
                                final date = DateTime.parse(record['date']);
                                final status = record['status'] ?? 'No Record';
                                
                                return Card(
                                  margin: EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: _getStatusColor(status),
                                      child: Icon(
                                        _getStatusIcon(status),
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      DateFormat('EEEE, MMM dd, yyyy').format(date),
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: _buildAttendanceSubtitle(record),
                                    trailing: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(status).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: _getStatusColor(status)),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          color: _getStatusColor(status),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSubtitle(Map<String, dynamic> record) {
    if (record['status'] == 'Present') {
      final checkIn = record['check_in'] != null 
          ? DateFormat('HH:mm').format(DateTime.parse(record['check_in']))
          : '--:--';
      final checkOut = record['check_out'] != null 
          ? DateFormat('HH:mm').format(DateTime.parse(record['check_out']))
          : '--:--';
      return Text('In: $checkIn • Out: $checkOut');
    }
    return Text('No attendance recorded');
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Present':
        return Icons.check;
      case 'Absent':
        return Icons.close;
      default:
        return Icons.help_outline;
    }
  }

  int _getTotalDays() {
    return attendanceReport.where((record) => record['date'] != null).length;
  }

  int _getPresentDays() {
    return attendanceReport.where((record) => record['status'] == 'Present').length;
  }

  int _getAbsentDays() {
    return attendanceReport.where((record) => record['status'] == 'Absent').length;
  }

  String _getAttendancePercentage() {
    final total = _getTotalDays();
    if (total == 0) return '0';
    final present = _getPresentDays();
    return ((present / total) * 100).toStringAsFixed(1);
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: selectedDateRange,
    );
    if (picked != null) {
      setState(() {
        selectedDateRange = picked;
      });
    }
  }

  void _generateReport() {
    if (selectedEmployee != null) {
      _loadAttendanceReport();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Report generated for ${selectedEmployee!.name}')),
      );
    }
  }
}
