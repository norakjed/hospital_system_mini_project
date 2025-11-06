import 'user.dart';

class Doctor extends User {
  final String _specialization;

  Doctor(
    String id,
    String username,
    String password,
    String phoneNumber,
    this._specialization,
  ) : super(id, username, password, phoneNumber);

  String get specialization => _specialization;
}
