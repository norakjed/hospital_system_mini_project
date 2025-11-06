import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/user.dart';

class HospitalSystem {
  List users = [];
  List appointments = [];
  int _appointmentIdCounter = 1;

  // Getter for private field
  int getAppointmentIdCounter() => _appointmentIdCounter;

  // Setter for private field
  void setAppointmentIdCounter(int value) => _appointmentIdCounter = value;

  // Validate login
  User? login(String username, String password) {
    for (var user in users) {
      if (user.username == username && user.password == password) {
        return user;
      }
    }
    return null;
  }

  // Generate User ID - AI
  String generateUserId(String role) {
    int count = 0;
    switch (role) {
      case 'admin':
        count = users.whereType<Admin>().length + 1;
        return 'A${count.toString().padLeft(3, '0')}';
      case 'doctor':
        count = users.whereType<Doctor>().length + 1;
        return 'D${count.toString().padLeft(3, '0')}';
      case 'patient':
        count = users.whereType<Patient>().length + 1;
        return 'P${count.toString().padLeft(3, '0')}';
      default:
        throw Exception('Invalid role');
    }
  }

  /// Admin Methods ///
  void addUser(User user) {
    users.add(user);
  }

  bool removeUserById(String id) {
    var countLength = users.length;
    users.removeWhere((user) => user.id == id);
    return countLength > users.length;
  }

  List getAllUsers() {
    return users;
  }

  // Lists for UIs
  List getDoctors() => users.whereType().toList();
  List getPatients() => users.whereType().toList();

  // Find user by ID
  User? findUserById(String id) {
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Appointment Methods ///

  // Creates an Appointment, assigns an ID, adds to list
  Appointment? addAppointment(
    String doctorId,
    String patientId,
    DateTime date,
  ) {
    // Validate users exist
    var doctor = findUserById(doctorId);
    var patient = findUserById(patientId);

    if (doctor == null) {
      print('Doctor not found');
      return null;
    }
    if (patient == null) {
      print('Patient not found');
      return null;
    }
    if (doctor is! Doctor) {
      print('User $doctorId is not a doctor');
      return null;
    }
    if (patient is! Patient) {
      print('User $patientId is not a patient');
      return null;
    }

    // Check for conflicting appointments
    if (hasConflictingAppointment(doctorId, date)) {
      print('Doctor already has an appointment at this time');
      return null;
    }

    try {
      final appt = Appointment(
        id: _appointmentIdCounter++,
        doctorId: doctorId,
        patientId: patientId,
        date: date,
        status: AppointmentStatus.pending,
      );
      appointments.add(appt);
      return appt;
    } catch (e) {
      print('Error creating appointment: $e');
      return null;
    }
  }

  // Check if doctor has conflicting appointment (within 1 hour) - AI
  bool hasConflictingAppointment(String doctorId, DateTime date) {
    return appointments.any((appt) {
      if (appt.doctorId != doctorId) return false;
      if (appt.status == AppointmentStatus.canceled) return false;

      var diff = appt.date.difference(date).inMinutes.abs();
      return diff < 60; // Conflict if within 1 hour
    });
  }

  // Schedule/Confirm an appointment
  bool scheduleAppointment(int appointmentId, String doctorId) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);

      if (appt.doctorId != doctorId) {
        print('You can only schedule your own appointments');
        return false;
      }

      if (!appt.schedule()) {
        print(
          'Cannot schedule this appointment (status: ${appt.getStatusDisplay()})',
        );
        return false;
      }

      return true;
    } catch (_) {
      print('Appointment not found');
      return false;
    }
  }

  // Complete an appointment
  bool completeAppointment(int appointmentId, String doctorId) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);

      if (appt.doctorId != doctorId) {
        print('You can only complete your own appointments');
        return false;
      }

      if (!appt.complete()) {
        print(
          'Cannot complete this appointment (status: ${appt.getStatusDisplay()})',
        );
        return false;
      }

      return true;
    } catch (_) {
      print('Appointment not found');
      return false;
    }
  }

  // Cancel appointment with reason
  bool cancelAppointment(int appointmentId, String reason) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);

      if (!appt.cancel(reason)) {
        print(
          'Cannot cancel this appointment (status: ${appt.getStatusDisplay()})',
        );
        return false;
      }

      return true;
    } catch (_) {
      print('Appointment not found');
      return false;
    }
  }

  // Role-scoped cancellation
  bool cancelAppointmentByDoctor(
    String doctorId,
    int appointmentId,
    String reason,
  ) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);
      if (appt.doctorId != doctorId) {
        print('You can only cancel your own appointments');
        return false;
      }
      return cancelAppointment(appointmentId, reason);
    } catch (_) {
      return false;
    }
  }

  bool cancelAppointmentByPatient(
    String patientId,
    int appointmentId,
    String reason,
  ) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);
      if (appt.patientId != patientId) {
        print('You can only cancel your own appointments');
        return false;
      }
      return cancelAppointment(appointmentId, reason);
    } catch (_) {
      return false;
    }
  }

  // Get appointment by ID
  Appointment? getAppointmentById(int id) {
    try {
      return appointments.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  // Returns all appointments with that doctor's ID
  List getAppointmentsForDoctor(String doctorId) {
    return appointments.where((a) => a.doctorId == doctorId).toList();
  }

  // Returns all appointments with that patient's ID
  List getAppointmentsForPatient(String patientId) {
    return appointments.where((a) => a.patientId == patientId).toList();
  }

  // Get appointments by status
  List getAppointmentsByStatus(AppointmentStatus status) {
    return appointments.where((a) => a.status == status).toList();
  }

  // Get upcoming appointments
  List getUpcomingAppointments() {
    return appointments
        .where((a) => a.isUpcoming() && a.canBeModified())
        .toList();
  }

  // Get today's appointments
  List getTodayAppointments() {
    return appointments.where((a) => a.isToday()).toList();
  }

  List getAppointments() => appointments;
}
