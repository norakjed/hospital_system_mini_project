import 'dart:io';

import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';

class DoctorUi {
  final HospitalSystem system;
  final String dataFile;

  DoctorUi(this.system, this.dataFile);

  void doctorMenu(Doctor doctor) {
    while (true) {
      print("\n=== Doctor Menu ===");
      print("1. View Profile");
      print("2. View My Appointments");
      print("3. Schedule New Appointment");
      print("4. Cancel Appointment");
      print("5. Back");

      final choice = _readInput("Choose an option: ");
      if (choice == '1') {
        _viewProfile(doctor);
      } else if (choice == '2') {
        _viewMyAppointments(doctor);
      } else if (choice == '3') {
        _scheduleAppointment(doctor);
      } else if (choice == '4') {
        _cancelAppointment(doctor);
      } else if (choice == '5') {
        break;
      } else {
        print("Invalid choice. Try again.");
      }
    }
  }

  void _viewProfile(Doctor doctor) {
    print("\n=== Profile ===");
    print("ID: ${doctor.id}");
    print("Username: ${doctor.username}");
    print("Phone: ${doctor.phoneNumber}");
    print("Specialization: ${doctor.specialization}");
  }

  void _viewMyAppointments(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id);
    print("\n=== My Appointments ===");
    if (list.isEmpty) {
      print("No appointments.");
    } else {
      for (final a in list) {
        print(
            "ID: ${a.id} | Patient: ${a.patientId} | Date: ${a.date} | Status: ${a.status}");
      }
    }
  }

  void _scheduleAppointment(Doctor doctor) {
    final patientId = _readInput("Patient ID: ");
    final dateStr = _readInput("Date (YYYY-MM-DD or YYYY-MM-DD HH:MM): ");
    try {
      final date = DateTime.parse(dateStr);
      final appt = system.addAppointment(doctor.id, patientId, date);
      if (appt == null) {
        print("Failed to create appointment. Check IDs and date.");
      } else {
        print("Appointment created (ID: ${appt.id}).");
        _printAppt(appt);
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _cancelAppointment(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id);
    if (list.isEmpty) {
      print("\nNo appointments to cancel.");
      return;
    }
    final idStr = _readInput("Appointment ID to cancel: ");
    try {
      final id = int.parse(idStr);
      final ok = system.cancelAppointmentByDoctor(doctor.id, id);
      print(ok ? "Cancelled." : "Appointment not found.");
      DataManager.saveData(system, dataFile);
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _printAppt(Appointment a) {
    print(
        "ID: ${a.id} | Doctor: ${a.doctorId} | Patient: ${a.patientId} | Date: ${a.date} | Status: ${a.status}");
  }

  String _readInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync() ?? '';
  }
}
