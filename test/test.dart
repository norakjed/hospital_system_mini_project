import 'package:test/test.dart';
import 'package:hospital_system/data/data_manager.dart';
import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/hospital_system.dart';
import 'package:hospital_system/domain/patient.dart';

void main() {
var system = HospitalSystem();
const testFile = './test/test.json'; // Save inside /test folder for clarity

test('Save and load users from JSON', () {
// Create sample users
var admin = Admin('A001', 'admin1', 'admin123', '0123456789');
var doctor = Doctor('D001', 'Jed', '1234', '0987654321', 'Surgeon');
var patient = Patient('P001', 'Nika', '1234', '011111111', 'No allergies');

// Add users to the system
system.addUser(admin);
system.addUser(doctor);
system.addUser(patient);

// Save data
DataManager.saveData(system, testFile);

// Clear memory
system.users.clear();
expect(system.getAllUsers().isEmpty, isTrue);

// Load data from file
DataManager.loadData(system, testFile);

// Validate loaded data
expect(system.getAllUsers().length, equals(3));
expect(system.getAllUsers()[0].username, equals('admin1'));
expect(system.getAllUsers()[1].username, equals('Jed'));
expect(system.getAllUsers()[2].username, equals('Nika'));

});
}
