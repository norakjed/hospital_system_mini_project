import 'dart:io';

import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';

class PatientUi {
  final HospitalSystem system;
  final String dataFile; 

  PatientUi(this.system, this.dataFile);

  void patientMenu(Patient patient) {
    while (true) {
      print("\n=== Patient Menu ===");
      print("1. View Profile");
      print("2. View My Appointments");
      print("3. Book Appointment");
      print("4. Cancel My Appointment");
      print("5. Back");

      final choice = _readInput("Choose an option: ");
      if (choice == '1') {
        _viewProfile(patient);
      } else if (choice == '2') {
        _viewMyAppointments(patient);
      } else if (choice == '3') {
        _bookAppointment(patient);
      } else if (choice == '4') {
        _cancelMyAppointment(patient);
      } else if (choice == '5') {
        break;
      } else {
        print("Invalid choice. Try again.");
      }
    }
  }

  void _viewProfile(Patient patient) {
    print("\n=== Profile ===");
    print("ID: ${patient.id}");
    print("Username: ${patient.username}");
    print("Phone: ${patient.phoneNumber}");
    print("History: ${patient.medicalHistory}");
  }

  void _viewMyAppointments(Patient patient) {
    final list = system.getAppointmentsForPatient(patient.id);
    if (list.isEmpty) {
      print("\nNo appointments.");
      return;
    }
    print("\n=== My Appointments ===");
    for (final a in list) {
      print(
          "ID: ${a.id} | Doctor: ${a.doctorId} | Date: ${a.date} | Status: ${a.status}");
    }
  }

  void _bookAppointment(Patient patient) {
    final doctors = system.getDoctors();
    if (doctors.isEmpty) {
      print("\nNo doctors available.");
      return;
    }
    print("\n=== Doctors ===");
    for (final d in doctors) {
      print("ID: ${d.id} | Dr. ${d.username} | ${d.specialization}");
    }
    final doctorId = _readInput("Doctor ID: ");
    final dateStr = _readInput("Date (YYYY-MM-DD or YYYY-MM-DD HH:MM): ");
    try {
      final date = DateTime.parse(dateStr);
      final appt = system.addAppointment(doctorId, patient.id, date);
      if (appt == null) {
        print("Failed to book appointment. Check IDs and date.");
      } else {
        print("Appointment booked (ID: ${appt.id}).");
        _printAppt(appt);
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _cancelMyAppointment(Patient patient) {
    final list = system.getAppointmentsForPatient(patient.id);
    if (list.isEmpty) {
      print("\nNo appointments to cancel.");
      return;
    }
    final idStr = _readInput("Appointment ID to cancel: ");
    try {
      final id = int.parse(idStr);
      final ok = system.cancelAppointmentByPatient(patient.id, id);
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
