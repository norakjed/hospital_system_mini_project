enum AppointmentStatus {
  pending, // Initial state when created
  scheduled, // Confirmed by doctor
  completed, // Appointment finished
  canceled, // Canceled by doctor or patient
}

class Appointment {
  final int _id;
  final String _doctorId;
  final String _patientId;
  final DateTime _date;
  AppointmentStatus _status;
  String? _cancellationReason;
  final DateTime _createdAt;
  DateTime? _completedAt;
  DateTime? _canceledAt;

  Appointment({
    required int id,
    required String doctorId,
    required String patientId,
    required DateTime date,
    AppointmentStatus status = AppointmentStatus.pending,
    String? cancellationReason,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? canceledAt,
  }) : _id = id,
       _doctorId = doctorId,
       _patientId = patientId,
       _date = date,
       _status = status,
       _cancellationReason = cancellationReason,
       _createdAt = createdAt ?? DateTime.now(),
       _completedAt = completedAt,
       _canceledAt = canceledAt {
    _validate();
  }

  // Getters
  int get id => _id;
  String get doctorId => _doctorId;
  String get patientId => _patientId;
  DateTime get date => _date;
  AppointmentStatus get status => _status;
  String? get cancellationReason => _cancellationReason;
  DateTime get createdAt => _createdAt;
  DateTime? get completedAt => _completedAt;
  DateTime? get canceledAt => _canceledAt;

  // Setters (only for fields that can be changed)
  set status(AppointmentStatus newStatus) => _status = newStatus;
  set cancellationReason(String? reason) => _cancellationReason = reason;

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
    _status = AppointmentStatus.completed;
    _completedAt = DateTime.now();
    return true;
  }

  /// Cancel the appointment
  bool cancel(String reason) {
    if (!canBeCanceled()) {
      return false;
    }
    _status = AppointmentStatus.canceled;
    _cancellationReason = reason;
    _canceledAt = DateTime.now();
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
