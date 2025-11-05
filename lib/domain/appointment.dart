enum AppointmentStatus {
  pending,    // Initial state when created
  scheduled,  // Confirmed by doctor
  completed,  // Appointment finished
  canceled    // Canceled by doctor or patient
}

class Appointment {
  int id;
  String doctorId;
  String patientId;
  DateTime date;
  AppointmentStatus status;
  String? cancellationReason;
  DateTime createdAt;
  DateTime? completedAt;
  DateTime? canceledAt;

  Appointment({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.date,
    this.status = AppointmentStatus.pending,
    this.cancellationReason,
    DateTime? createdAt,
    this.completedAt,
    this.canceledAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    _validate();
  }

  /// Validation rules
  void _validate() {
    // Check if appointment date is in the past
    if (date.isBefore(DateTime.now()) && status == AppointmentStatus.pending) {
      throw Exception('Cannot create appointment in the past');
    }

    // Check if IDs are not empty
    if (doctorId.isEmpty || patientId.isEmpty) {
      throw Exception('Doctor ID and Patient ID cannot be empty');
    }

    // Same person cannot be both doctor and patient
    if (doctorId == patientId) {
      throw Exception('Doctor and Patient cannot be the same person');
    }
  }

  /// Check if appointment can be modified
  bool canBeModified() {
    return status == AppointmentStatus.pending || 
           status == AppointmentStatus.scheduled;
  }

  /// Check if appointment can be canceled
  bool canBeCanceled() {
    return status != AppointmentStatus.completed && 
           status != AppointmentStatus.canceled;
  }

  /// Check if appointment is in the past
  bool isPast() {
    return date.isBefore(DateTime.now());
  }

  /// Check if appointment is today
  bool isToday() {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  /// Check if appointment is upcoming (within next 7 days) - AI
  bool isUpcoming() {
    final now = DateTime.now();
    final weekFromNow = now.add(Duration(days: 7));
    return date.isAfter(now) && date.isBefore(weekFromNow);
  }

  /// Confirm/Schedule the appointment
  bool schedule() {
    if (status != AppointmentStatus.pending) {
      return false;
    }
    if (isPast()) {
      return false;
    }
    status = AppointmentStatus.scheduled;
    return true;
  }

  /// Complete the appointment
  bool complete() {
    if (status != AppointmentStatus.scheduled) {
      return false;
    }
    status = AppointmentStatus.completed;
    completedAt = DateTime.now();
    return true;
  }

  /// Cancel the appointment
  bool cancel(String reason) {
    if (!canBeCanceled()) {
      return false;
    }
    status = AppointmentStatus.canceled;
    cancellationReason = reason;
    canceledAt = DateTime.now();
    return true;
  }

  /// Get status display name
  String getStatusDisplay() {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.scheduled:
        return 'Scheduled';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.canceled:
        return 'Canceled';
    }
  }

  /// Get formatted date - AI
  String getFormattedDate() {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
           '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}