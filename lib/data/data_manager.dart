import 'dart:io';
import 'dart:convert';
import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/user.dart';

class DataManager {
  /// Save data to JSON
  static void saveData(HospitalSystem system, String filePath) {
    try {
      // Convert users and appointments to JSON
      var userList = system.users.map((user) => _userToJson(user)).toList();
      var appointmentList = system.appointments
          .map((appointment) => _appointmentToJson(appointment))
          .toList();

      // Combine into one map
      var data = {
        'users': userList,
        'appointments': appointmentList,
      };

      // Use JsonEncoder with indent for pretty printing (2 spaces)
      const encoder = JsonEncoder.withIndent('  ');
      var prettyJson = encoder.convert(data);

      // Write to file
      File(filePath).writeAsStringSync(prettyJson);
      
      print('Data saved successfully');
    } catch (e) {
      print('Error saving data: $e');
    }
  }

  /// Load data from JSON
  static void loadData(HospitalSystem system, String filePath) {
    try {
      // Check if file exists
      if (!File(filePath).existsSync()) {
        print('No data file found, starting fresh');
        return;
      }

      // Read JSON string
      var jsonString = File(filePath).readAsStringSync();

      // Decode JSON into a map
      var data = jsonDecode(jsonString) as Map;

      // Clear current system data
      system.users.clear();
      system.appointments.clear();

      // Load users
      if (data['users'] != null) {
        for (var userJson in data['users']) {
          User? user = _jsonToUser(userJson);
          if (user != null) {
            system.users.add(user);
          }
        }
      }

      // Load appointments
      if (data['appointments'] != null) {
        for (var appointmentJson in data['appointments']) {
          try {
            var appointment = _jsonToAppointment(appointmentJson);
            system.appointments.add(appointment);
            
            // Update appointment counter if needed
            if (appointment.id >= system.getAppointmentIdCounter()) {
              system.setAppointmentIdCounter(appointment.id + 1);
            }
          } catch (e) {
            print('Skipped invalid appointment: $e');
          }
        }
      }

      print('Data loaded successfully');
    } catch (e) {
      print('Error loading data: $e');
    }
  }

  /// Convert User object to JSON
  static Map _userToJson(User user) {
    var json = {
      'id': user.id,
      'username': user.username,
      'password': user.password,
      'phoneNumber': user.phoneNumber,
    };

    if (user is Admin) {
      json['role'] = 'admin';
    } else if (user is Doctor) {
      json['role'] = 'doctor';
      json['specialization'] = user.specialization;
    } else if (user is Patient) {
      json['role'] = 'patient';
      json['medicalHistory'] = user.medicalHistory;
    }

    return json;
  }

  /// Convert JSON to User object
   static User? _jsonToUser(Map json) {
    try {
      var role = json['role'] as String?;
      
      switch (role) {
        case 'admin':
          return Admin(
            json['id'] as String,
            json['username'] as String,
            json['password'] as String,
            json['phoneNumber'] as String,
          );
        case 'doctor':
          return Doctor(
            json['id'] as String,
            json['username'] as String,
            json['password'] as String,
            json['phoneNumber'] as String,
            json['specialization'] as String,
          );
        case 'patient':
          return Patient(
            json['id'] as String,
            json['username'] as String,
            json['password'] as String,
            json['phoneNumber'] as String,
            json['medicalHistory'] as String,
          );
        default:
          print('Unknown role: $role');
          return null;
      }
    } catch (e) {
      print('Error parsing user: $e');
      return null;
    }
  }

  /// Convert Appointment to JSON
  static Map _appointmentToJson(Appointment appointment) {
    return {
      'id': appointment.id,
      'doctorId': appointment.doctorId,
      'patientId': appointment.patientId,
      'date': appointment.date.toIso8601String(),
      'status': appointment.status.name,
      'cancellationReason': appointment.cancellationReason,
      'createdAt': appointment.createdAt.toIso8601String(),
      'completedAt': appointment.completedAt?.toIso8601String(),
      'canceledAt': appointment.canceledAt?.toIso8601String(),
    };
  }

  /// Convert JSON to Appointment
  static Appointment _jsonToAppointment(Map json) {
    // Parse status from string to enum - AI
    AppointmentStatus status;
    try {
      status = AppointmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AppointmentStatus.pending,
      );
    } catch (_) {
      status = AppointmentStatus.pending;
    }

    return Appointment(
      id: json['id'],
      doctorId: json['doctorId'],
      patientId: json['patientId'],
      date: DateTime.parse(json['date']),
      status: status,
      cancellationReason: json['cancellationReason'],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
      canceledAt: json['canceledAt'] != null 
          ? DateTime.parse(json['canceledAt']) 
          : null,
    );
  }
}