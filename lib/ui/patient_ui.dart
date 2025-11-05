import 'dart:io';
import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/doctor.dart';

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
      print("5. View Upcoming Appointments");
      print("6. Back");

      final choice = _readInput("Choose an option: ");
      
      switch (choice) {
        case '1':
          _viewProfile(patient);
          break;
        case '2':
          _viewMyAppointments(patient);
          break;
        case '3':
          _bookAppointment(patient);
          break;
        case '4':
          _cancelMyAppointment(patient);
          break;
        case '5':
          _viewUpcomingAppointments(patient);
          break;
        case '6':
          return;
        default:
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
      _printAppt(a);
    }
  }

  void _viewUpcomingAppointments(Patient patient) {
    final list = system.getAppointmentsForPatient(patient.id)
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

void _bookAppointment(Patient patient) {
    final allDoctors = system.getDoctors();
    
    // Extra safety: filter to ensure only Doctor instances
    final doctors = allDoctors.where((u) => u is Doctor).cast().toList(); //AI
    
    if (doctors.isEmpty) {
      print("\nNo doctors available.");
      return;
    }
    
    print("\n=== Available Doctors ===");
    for (final d in doctors) {
      print("ID: ${d.id} | Dr. ${d.username} | ${d.specialization}");
    }
    
    final doctorId = _readInput("Doctor ID: ");
    final dateStr = _readInput("Date (YYYY-MM-DD HH:MM): ");
    
    try {
      final date = DateTime.parse(dateStr.replaceAll(' ', 'T'));
      
      // Check if date is in the future
      if (date.isBefore(DateTime.now())) {
        print("Cannot book appointment in the past.");
        return;
      }
      
      final appt = system.addAppointment(doctorId, patient.id, date);
      if (appt == null) {
        print("Failed to book appointment.");
      } else {
        print("Appointment booked (ID: ${appt.id}).");
        print("Status: ${appt.getStatusDisplay()} (Waiting for doctor confirmation)");
        _printAppt(appt);
        DataManager.saveData(system, dataFile);
      }
    } catch (e) {
      print("Invalid input: $e");
    }
  }

  void _cancelMyAppointment(Patient patient) {
    final list = system.getAppointmentsForPatient(patient.id)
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
      if (system.cancelAppointmentByPatient(patient.id, id, reason)) {
        print("Appointment cancelled.");
        DataManager.saveData(system, dataFile);
      }
    } catch (_) {
      print("Invalid input.");
    }
  }

  void _printAppt(Appointment a) {
    var doctorName = system.findUserById(a.doctorId)?.username ?? 'Unknown';
    print(
      "ID: ${a.id} | Doctor: Dr. $doctorName (${a.doctorId}) | "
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