import 'user.dart';

class Patient extends User {
  final String _medicalHistory;

  Patient(
    String id,
    String username,
    String password,
    String phoneNumber,
    this._medicalHistory,
  ) : super(id, username, password, phoneNumber);

  String get medicalHistory => _medicalHistory;
}
