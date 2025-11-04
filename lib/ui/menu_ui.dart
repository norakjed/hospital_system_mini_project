import 'dart:io';
import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/ui/admin_ui.dart';
import 'package:hospital_system/ui/doctor_ui.dart';
import 'package:hospital_system/ui/patient_ui.dart';

class MenuUi {
  final HospitalSystem system = HospitalSystem();
  final String dataFile = 'lib/data/data.json';

  void start() {
    print("Welcome to Hospital Management System");
    print("Loading data...\n");
    
    DataManager.loadData(system, dataFile);
    
    loginMenu();
    
    DataManager.saveData(system, dataFile);
    print("Exiting... Goodbye!");
  }

  void loginMenu() {
    while (true) {
      print("\n=== Login Menu ===");
      print("1. Login");
      print("2. Exit");

      var choice = readInput("Choose an option: ");
      
      if (choice == '1') {
        var username = readInput("Username: ");
        var password = readInput("Password: ");

        var user = system.login(username, password);

        if (user == null) {
          print("❌ Incorrect Username or Password!");
        } else if (user is Admin) {
          var ui = AdminUi(system, dataFile);
          ui.adminMenu(user);
        } else if (user is Doctor) {
          var ui = DoctorUi(system, dataFile);
          ui.doctorMenu(user);
        } else if (user is Patient) {
          var ui = PatientUi(system, dataFile);
          ui.patientMenu(user);
        }
      } else if (choice == '2') {
        break;
      } else {
        print("Invalid Choice! Please try again");
      }
    }
  }

  String readInput(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync() ?? '';
  }
}