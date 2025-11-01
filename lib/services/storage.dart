import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import 'notifications.dart';

class Storage {
	static late SharedPreferences _prefs;
	static const _petsKey = 'pets_v1';
	static const _remindersKey = 'reminders_v1';

	static Future<void> init() async {
		_prefs = await SharedPreferences.getInstance();
	}

	// Pets
	static List<Pet> loadPets() {
		final raw = _prefs.getString(_petsKey);
		if (raw == null || raw.isEmpty) return [];
		final List data = jsonDecode(raw);
		return data.map((e) => Pet.fromJson(Map<String, dynamic>.from(e))).toList();
	}

	static Future<void> savePets(List<Pet> pets) async {
		final raw = jsonEncode(pets.map((p) => p.toJson()).toList());
		await _prefs.setString(_petsKey, raw);
	}

	static Future<void> addPet(Pet pet) async {
		final list = loadPets();
		list.add(pet);
		await savePets(list);
	}

	static Future<void> updatePet(Pet pet) async {
		final list = loadPets();
		final idx = list.indexWhere((p) => p.id == pet.id);
		if (idx != -1) {
			list[idx] = pet;
			await savePets(list);
		}
	}

	static Future<void> deletePet(String id) async {
		final list = loadPets();
		list.removeWhere((p) => p.id == id);
		await savePets(list);
		// Also remove reminders related to this pet
		final rems = loadReminders();
		final removed = rems.where((r) => r.petId == id).toList();
		if (removed.isNotEmpty) {
			rems.removeWhere((r) => r.petId == id);
			await saveReminders(rems);
			// cancel notifications for removed reminders
			for (final r in removed) {
				try {
					await Notifications.cancelNotification(r.id);
				} catch (_) {}
			}
		}
	}

	// Reminders
	static List<Reminder> loadReminders() {
		final raw = _prefs.getString(_remindersKey);
		if (raw == null || raw.isEmpty) return [];
		final List data = jsonDecode(raw);
		return data.map((e) => Reminder.fromJson(Map<String, dynamic>.from(e))).toList();
	}

	static Future<void> saveReminders(List<Reminder> rems) async {
		final raw = jsonEncode(rems.map((r) => r.toJson()).toList());
		await _prefs.setString(_remindersKey, raw);
	}

	static Future<void> addReminder(Reminder r) async {
		final list = loadReminders();
		list.add(r);
		await saveReminders(list);
		// Try to schedule a local notification for the reminder (best-effort).
		try {
			final when = DateTime.parse(r.datetime);
			await Notifications.scheduleNotification(r.id, r.title, r.notes, when);
		} catch (e) {
			// Ignore scheduling errors in storage layer for MVP.
		}
	}

	static List<Reminder> remindersForPet(String petId) {
		return loadReminders().where((r) => r.petId == petId).toList();
	}

	static Future<void> updateReminder(Reminder r) async {
		final list = loadReminders();
		final idx = list.indexWhere((e) => e.id == r.id);
		if (idx != -1) {
			list[idx] = r;
			await saveReminders(list);
			try {
				await Notifications.cancelNotification(r.id);
			} catch (_) {}
			try {
				final when = DateTime.parse(r.datetime);
				await Notifications.scheduleNotification(r.id, r.title, r.notes, when);
			} catch (_) {}
		}
	}

	static Future<void> deleteReminder(String id) async {
		final list = loadReminders();
		list.removeWhere((r) => r.id == id);
		await saveReminders(list);
		try {
			await Notifications.cancelNotification(id);
		} catch (_) {}
	}
}

