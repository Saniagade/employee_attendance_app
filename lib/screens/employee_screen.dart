import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/employee.dart';

class EmployeeScreen extends StatefulWidget {
  @override
  _EmployeeScreenState createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Employee> employees = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _departmentController = TextEditingController();
  final _phoneController = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Employees'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: employees.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                        SizedBox(height: 16),
                        Text(
                          'No employees added yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap the + button to add your first employee',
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
                      return Card(
                        margin: EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[600],
                            child: Text(
                              employee.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(employee.name, style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(employee.email),
                              Text('${employee.department} • ${employee.phone}'),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 20),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 20, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showEmployeeDialog(employee: employee);
                              } else if (value == 'delete') {
                                _deleteEmployee(employee);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEmployeeDialog(),
        backgroundColor: Colors.blue[600],
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showEmployeeDialog({Employee? employee}) {
  final isEdit = employee != null;
  if (isEdit) {
    _nameController.text = employee.name;
    _emailController.text = employee.email;
    _departmentController.text = employee.department;
    _phoneController.text = employee.phone;
  } else {
    _nameController.clear();
    _emailController.clear();
    _departmentController.clear();
    _phoneController.clear();
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isEdit ? 'Edit Employee' : 'Add Employee'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // REPLACE YOUR EXISTING TextFormField widgets WITH THESE:
              
              // Name field (STEP 2 CODE HERE)
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  print('Validating name: $value'); // Debug print
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter employee name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Email field (STEP 2 CODE HERE)
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  print('Validating email: $value'); // Debug print
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Department field (STEP 2 CODE HERE)
              TextFormField(
                controller: _departmentController,
                decoration: InputDecoration(
                  labelText: 'Department',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (value) {
                  print('Validating department: $value'); // Debug print
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter department';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              
              // Phone field (STEP 2 CODE HERE)
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  print('Validating phone: $value'); // Debug print
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            print('Save button pressed'); // Debug print
            _saveEmployee(employee);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600]),
          child: Text(isEdit ? 'Update' : 'Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}


  Future<void> _saveEmployee(Employee? existingEmployee) async {
  print('Save button clicked'); // Debug print
  
  if (_formKey.currentState!.validate()) {
    print('Form validation passed'); // Debug print
    
    final employee = Employee(
      id: existingEmployee?.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      department: _departmentController.text.trim(),
      phone: _phoneController.text.trim(),
      createdAt: existingEmployee?.createdAt ?? DateTime.now(),
    );

    print('Employee object created: ${employee.name}, ${employee.email}'); // Debug print

    try {
      if (existingEmployee != null) {
        print('Updating existing employee'); // Debug print
        final result = await _databaseHelper.updateEmployee(employee);
        print('Update result: $result'); // Debug print
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Employee updated successfully')),
        );
      } else {
        print('Inserting new employee'); // Debug print
        final result = await _databaseHelper.insertEmployee(employee);
        print('Insert result: $result'); // Debug print
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Employee added successfully')),
        );
      }
      Navigator.pop(context);
      _loadEmployees();
    } catch (e) {
      print('Error occurred: $e'); // Debug print
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving employee: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } else {
    print('Form validation failed'); // Debug print
  }
}



  Future<void> _deleteEmployee(Employee employee) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Employee'),
        content: Text('Are you sure you want to delete ${employee.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _databaseHelper.deleteEmployee(employee.id!);
              Navigator.pop(context);
              _loadEmployees();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Employee deleted successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
