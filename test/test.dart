import 'package:test/test.dart';
import 'package:hospital_system/domain/admin.dart';
import 'package:hospital_system/domain/appointment.dart';
import 'package:hospital_system/domain/doctor.dart';
import 'package:hospital_system/domain/patient.dart';
import 'package:hospital_system/domain/hospital_system.dart';

void main() {
  late HospitalSystem system;

  setUp(() {
    system = HospitalSystem();

    // Create base users
    system.addUser(Admin('A001', 'admin1', 'pass', '0123456789'));
    system.addUser(
      Doctor('D001', 'Dr. Jed', 'pass', '011111111', 'Cardiology'),
    );
    system.addUser(
      Patient('P001', 'Nika', 'pass', '099999999', 'No allergies'),
    );
  });

  group('Appointment Creation', () {
    test('should create a valid appointment', () {
      final appt = system.addAppointment(
        'D001',
        'P001',
        DateTime.now().add(Duration(days: 1)),
      );

      expect(appt, isNotNull);
      expect(appt!.status, AppointmentStatus.pending);
      expect(appt.doctorId, equals('D001'));
      expect(appt.patientId, equals('P001'));
    });
  });

  group('Appointment Scheduling & Completion', () {
    test('doctor can schedule and complete appointment', () {
      final appt = system.addAppointment(
        'D001',
        'P001',
        DateTime.now().add(Duration(days: 1)),
      )!;
      final scheduled = system.scheduleAppointment(appt.id, 'D001');
      expect(scheduled, isTrue);
      expect(appt.status, AppointmentStatus.scheduled);

      final completed = system.completeAppointment(appt.id, 'D001');
      expect(completed, isTrue);
      expect(appt.status, AppointmentStatus.completed);
      expect(appt.completedAt, isNotNull);
    });

    test('cannot complete unscheduled appointment', () {
      final appt = system.addAppointment(
        'D001',
        'P001',
        DateTime.now().add(Duration(days: 2)),
      )!;
      final completed = system.completeAppointment(appt.id, 'D001');
      expect(completed, isFalse);
      expect(appt.status, AppointmentStatus.pending);
    });
  });

  group('Appointment Cancellation', () {
    test('doctor can cancel appointment with reason', () {
      final appt = system.addAppointment(
        'D001',
        'P001',
        DateTime.now().add(Duration(days: 1)),
      )!;
      system.scheduleAppointment(appt.id, 'D001');
      final canceled = system.cancelAppointmentByDoctor(
        'D001',
        appt.id,
        'Doctor unavailable',
      );

      expect(canceled, isTrue);
      expect(appt.status, AppointmentStatus.canceled);
      expect(appt.cancellationReason, equals('Doctor unavailable'));
    });

    test('patient cannot cancel another patients appointment', () {
      final appt = system.addAppointment(
        'D001',
        'P001',
        DateTime.now().add(Duration(days: 1)),
      )!;
      final canceled = system.cancelAppointmentByPatient(
        'P002',
        appt.id,
        'Changed mind',
      );
      expect(canceled, isFalse);
    });
  });

  group('Conflict Detection', () {
    test(
      'should detect conflict if same doctor has overlapping appointments',
      () {
        final date = DateTime.now().add(Duration(days: 1, hours: 10));
        system.addAppointment('D001', 'P001', date);
        final conflict = system.addAppointment(
          'D001',
          'P001',
          date.add(Duration(minutes: 30)),
        );

        expect(conflict, isNull);
      },
    );
  });
}
