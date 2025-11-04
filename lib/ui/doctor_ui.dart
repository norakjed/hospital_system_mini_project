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
      print("4. Confirm Appointment");
      print("5. Complete Appointment");
      print("6. Cancel Appointment");
      print("7. View Upcoming Appointments");
      print("8. Back");

      final choice = _readInput("Choose an option: ");
      
      switch (choice) {
        case '1':
          _viewProfile(doctor);
          break;
        case '2':
          _viewMyAppointments(doctor);
          break;
        case '3':
          _scheduleAppointment(doctor);
          break;
        case '4':
          _confirmAppointment(doctor);
          break;
        case '5':
          _completeAppointment(doctor);
          break;
        case '6':
          _cancelAppointment(doctor);
          break;
        case '7':
          _viewUpcomingAppointments(doctor);
          break;
        case '8':
          return;
        default:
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
        _printAppt(a);
      }
    }
  }

  void _viewUpcomingAppointments(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id)
        .where((a) => a.isUpcoming())
        .toList();
    print("\n=== Upcoming Appointments (Next 7 Days) ===");
    if (list.isEmpty) {
      print("No upcoming appointments.");
    } else {
      for (final a in list) {
        _printAppt(a);
      }
    }
  }

  void _scheduleAppointment(Doctor doctor) {
    final patientId = _readInput("Patient ID: ");
    final dateStr = _readInput("Date (YYYY-MM-DD HH:MM): ");
    try {
      final date = DateTime.parse(dateStr.replaceAll(' ', 'T'));
      final appt = system.addAppointment(doctor.id, patientId, date);
      if (appt == null) {
        print("Failed to create appointment.");
      } else {
        print("Appointment created (ID: ${appt.id}).");
        print("   Status: ${appt.getStatusDisplay()}");
        _printAppt(appt);
        DataManager.saveData(system, dataFile);
      }
    } catch (e) {
      print("Invalid input: $e");
    }
  }

  void _confirmAppointment(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id)
        .where((a) => a.status == AppointmentStatus.pending)
        .toList();
    
    if (list.isEmpty) {
      print("\nNo pending appointments to confirm.");
      return;
    }

    print("\n=== Pending Appointments ===");
    for (final a in list) {
      _printAppt(a);
    }

    final idStr = _readInput("Appointment ID to confirm: ");
    try {
      final id = int.parse(idStr);
      if (system.scheduleAppointment(id, doctor.id)) {
        print("Appointment confirmed.");
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _completeAppointment(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id)
        .where((a) => a.status == AppointmentStatus.scheduled)
        .toList();
    
    if (list.isEmpty) {
      print("\nNo scheduled appointments to complete.");
      return;
    }

    print("\n=== Scheduled Appointments ===");
    for (final a in list) {
      _printAppt(a);
    }

    final idStr = _readInput("Appointment ID to complete: ");
    try {
      final id = int.parse(idStr);
      if (system.completeAppointment(id, doctor.id)) {
        print("Appointment marked as completed.");
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _cancelAppointment(Doctor doctor) {
    final list = system.getAppointmentsForDoctor(doctor.id)
        .where((a) => a.canBeCanceled())
        .toList();
    
    if (list.isEmpty) {
      print("\nNo appointments to cancel.");
      return;
    }

    print("\n=== Cancelable Appointments ===");
    for (final a in list) {
      _printAppt(a);
    }

    final idStr = _readInput("Appointment ID to cancel: ");
    final reason = _readInput("Cancellation reason: ");
    
    try {
      final id = int.parse(idStr);
      if (system.cancelAppointmentByDoctor(doctor.id, id, reason)) {
        print("Appointment cancelled.");
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _printAppt(Appointment a) {
    var patientName = system.findUserById(a.patientId)?.username ?? 'Unknown';
    print(
      "ID: ${a.id} | Patient: $patientName (${a.patientId}) | "
      "Date: ${a.getFormattedDate()} | Status: ${a.getStatusDisplay()}"
    );
    if (a.cancellationReason != null) {
      print("  └─ Reason: ${a.cancellationReason}");
    }
  }

  String _readInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync() ?? '';
  }
}