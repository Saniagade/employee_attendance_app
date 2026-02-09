class Attendance {
  final int? id;
  final int employeeId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String status;
  final String? notes;

  Attendance({
    this.id,
    required this.employeeId,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employee_id': employeeId,
      'date': date.toIso8601String().split('T')[0],
      'check_in': checkIn?.toIso8601String(),
      'check_out': checkOut?.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id']?.toInt(),
      employeeId: map['employee_id']?.toInt() ?? 0,
      date: DateTime.parse(map['date']),
      checkIn: map['check_in'] != null ? DateTime.parse(map['check_in']) : null,
      checkOut: map['check_out'] != null ? DateTime.parse(map['check_out']) : null,
      status: map['status'] ?? '',
      notes: map['notes'],
    );
  }
}
