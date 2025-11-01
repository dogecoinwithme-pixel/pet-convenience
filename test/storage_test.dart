import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pet_convenience/services/storage.dart';
import 'package:pet_convenience/models/pet.dart';
import 'package:pet_convenience/models/reminder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Storage', () {
    setUp(() async {
      // Provide an empty in-memory SharedPreferences for tests
      SharedPreferences.setMockInitialValues({});
      await Storage.init();
    });

    test('pets save and load', () async {
      final pet = Pet(id: '1', name: 'Rex', species: 'Dog', breed: 'Beagle', dob: '2020-01-01');
      await Storage.addPet(pet);
      final list = Storage.loadPets();
      expect(list.length, 1);
      expect(list.first.name, 'Rex');
    });

    test('reminders save and load', () async {
      final r = Reminder(id: 'r1', petId: '1', title: 'Med', datetime: DateTime.now().toIso8601String(), notes: 'note');
      await Storage.addReminder(r);
      final rems = Storage.loadReminders();
      expect(rems.length, 1);
      expect(rems.first.title, 'Med');
    });
  });
}
