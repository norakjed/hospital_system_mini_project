import 'dart:io';
import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';

class AdminUi {
  final HospitalSystem system;
  final String dataFile;

  AdminUi(this.system, this.dataFile);

  void adminMenu(Admin admin) {
    while (true) {
      print("\n=== Admin Menu ===");
      print("1. View All Users");
      print("2. Add User");
      print("3. Delete User");
      print("4. Logout");

      stdout.write("Enter your choice: ");
      var choice = stdin.readLineSync();

      switch (choice) {
        case '1':
          viewAllUsers();
          break;
        case '2':
          addUser();
          break;
        case '3':
          deleteUser();
          break;
        case '4':
          print("Logging out...");
          return;
        default:
          print("Invalid choice. Try again.");
      }
    }
  }

  // 1. View all users
  void viewAllUsers() {
    if (system.users.isEmpty) {
      print("No users found.");
      return;
    }

    print("\n=== All Users ===");
    for (var user in system.users) {
      var roleInfo = '';
      if (user is Doctor) {
        roleInfo = ' | Specialization: ${user.specialization}';
      } else if (user is Patient) {
        roleInfo = ' | Medical History: ${user.medicalHistory}';
      }
      
      print(
        "ID: ${user.id} | Username: ${user.username} | "
        "Phone: ${user.phoneNumber} | Role: ${user.runtimeType}$roleInfo",
      );
    }
  }

  // 2. Add users
  void addUser() {
    print("\n=== Add New User ===");
    stdout.write("Enter user role (admin/doctor/patient): ");
    var role = stdin.readLineSync()?.toLowerCase();

    stdout.write("Username: ");
    var username = stdin.readLineSync() ?? '';
    stdout.write("Password: ");
    var password = stdin.readLineSync() ?? '';
    stdout.write("Phone number: ");
    var phone = stdin.readLineSync() ?? '';

    switch (role) {
      case 'admin':
        final id = system.generateUserId('admin');
        system.addUser(Admin(id, username, password, phone));
        break;
      case 'doctor':
        final id = system.generateUserId('doctor');
        stdout.write("Specialization: ");
        var specialization = stdin.readLineSync() ?? '';
        system.addUser(Doctor(id, username, password, phone, specialization));
        break;
      case 'patient':
        final id = system.generateUserId('patient');
        stdout.write("Medical history: ");
        var medicalHistory = stdin.readLineSync() ?? '';
        system.addUser(Patient(id, username, password, phone, medicalHistory));
        break;
      default:
        print("Invalid role entered!");
        return;
    }

    print("✅ User added successfully!");
    DataManager.saveData(system, dataFile);
  }

  // 3. Delete user
  void deleteUser() {
    print("\n=== Delete User ===");
    stdout.write("Enter user ID to delete: ");
    var id = stdin.readLineSync();

    if (id == null || id.isEmpty) {
      print("Invalid input.");
      return;
    }

    if (system.removeUserById(id)) {
      print("✅ User deleted successfully.");
      DataManager.saveData(system, dataFile);
    } else {
      print("❌ No user found with ID $id.");
    }
  }
}