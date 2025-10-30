import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/user.dart';

class HospitalSystem {
  List<User> users = [];
  List<Appointment> appointments = [];
  int _appointmentIdCounter = 1;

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

  // Generate User ID
  String generateUserId(String role) {
  int count = 0;
  switch (role) {
    case 'admin':
      count = users.where((u) => u is Admin).length + 1;
      return 'A${count.toString().padLeft(3, '0')}';
    case 'doctor':
      count = users.where((u) => u is Doctor).length + 1;
      return 'D${count.toString().padLeft(3, '0')}';
    case 'patient':
      count = users.where((u) => u is Patient).length + 1;
      return 'P${count.toString().padLeft(3, '0')}';
    default:
      throw Exception('Invalid role');
  }
}



  ///  Admin Methods ///
  void addUser(User user) {
    users.add(user);
  }

  bool removeUserById(String id) {
    var countLength = users.length;
    users.removeWhere((user) => user.id == id);
    if (countLength > users.length) {
      return true;
    } else {
      return false;
    }
  }

  List<User> getAllUsers() {
    return users;
  }

  // Convenience lists for UIs
  List<Doctor> getDoctors() => users.whereType<Doctor>().toList();
  List<Patient> getPatients() => users.whereType<Patient>().toList();

  // Find user by ID
  User? findUserById(String id) {
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Appointment Method ///
  // creates an Appointment, assigns an ID, adds to list
  Appointment? addAppointment(String doctorId, String patientId, DateTime date) {
    if (findUserById(doctorId) == null || findUserById(patientId) == null) {
      return null;
    }
    final appt = Appointment(
        _appointmentIdCounter++, doctorId, patientId, date, 'scheduled');
    appointments.add(appt);
    return appt;
  }

  // finds and removes appointment by ID
  bool cancelAppointment(int appointmentId) {
    final before = appointments.length;
    appointments.removeWhere((a) => a.id == appointmentId);
    return appointments.length < before;
  }

  // Role-scoped cancellation helpers
  bool cancelAppointmentByDoctor(String doctorId, int appointmentId) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);
      if (appt.doctorId != doctorId) return false;
      return cancelAppointment(appointmentId);
    } catch (_) {
      return false;
    }
  }

  bool cancelAppointmentByPatient(String patientId, int appointmentId) {
    try {
      final appt = appointments.firstWhere((a) => a.id == appointmentId);
      if (appt.patientId != patientId) return false;
      return cancelAppointment(appointmentId);
    } catch (_) {
      return false;
    }
  }

  // returns all appointments with that doctor’s ID
  List<Appointment> getAppointmentsForDoctor(String doctorId) {
    return appointments.where((a) => a.doctorId == doctorId).toList();
  }

  // returns all appointments with that patient’s ID
  List<Appointment> getAppointmentsForPatient(String patientId) {
    return appointments.where((a) => a.patientId == patientId).toList();
  }

  List<Appointment> getAppointments() => appointments;
}
