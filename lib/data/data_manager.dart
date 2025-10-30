import 'dart:io';
import 'dart:convert';

import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/user.dart';



class DataManager {
  static void saveData(HospitalSystem system, String filePath) {
    // Convert them to JSON lists
    var userList = system.users.map((user) => user.toJson()).toList();
    var appointmentList = system.appointments
        .map((appointmnet) => appointmnet.toJson())
        .toList();

    // Combine into one big map
    var data = {'users': userList, 'appointments': appointmentList};

    // Convert map to JSON string
    var jString = jsonEncode(data);

    // Write string to file
    File(filePath).writeAsStringSync(jString);
  }

  static void loadData(HospitalSystem system, String filePath) {
    // Check if file exist
    if (!File(filePath).existsSync()) {
      print("No file path found");
      return;
    }
    // Read JSON string
    var jString = File(filePath).readAsStringSync();

    // Decode JSON into a map
    var data = jsonDecode(jString);

    // Clear current system data
    system.users.clear();
    system.appointments.clear();

    // Load users
    for (var userJson in data['users']) {
      User? user;
      switch (userJson['role']) {
        case 'admin':
          user = Admin.fromJson(userJson);
          break;
        case 'doctor':
          user = Doctor.fromJson(userJson);
          break;
        case 'patient':
          user = Patient.fromJson(userJson);
          break;
      }
      if (user != null) system.users.add(user);
    }

    // Load appointments
    for (var appointmentJson in data['appointments']) {
      try {
        var appointment = Appointment.fromJson(appointmentJson);
        system.appointments.add(appointment);
      } catch (_) {
        // skip bad record
      }
    }
  }
}
