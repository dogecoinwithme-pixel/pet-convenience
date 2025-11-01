import 'dart:io';

import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../models/reminder.dart';
import '../services/storage.dart';
import 'reminder_form.dart';
import 'package:uuid/uuid.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;
  const PetDetailScreen({super.key, required this.pet});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  List<Reminder> reminders = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      reminders = Storage.remindersForPet(widget.pet.id);
    });
  }

  Future<void> _addReminder() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReminderForm()));
    if (result is Map<String, dynamic>) {
      final r = Reminder(
        id: const Uuid().v4(),
        petId: widget.pet.id,
        title: result['title'],
        datetime: result['datetime'],
        notes: result['notes'] ?? '',
      );
      await Storage.addReminder(r);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pet.name)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.pet.photoUrl != null && widget.pet.photoUrl!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: widget.pet.photoUrl!.startsWith('assets/')
                      ? Image.asset(widget.pet.photoUrl!, height: 160, fit: BoxFit.cover)
                      : Image.file(File(widget.pet.photoUrl!), height: 160, fit: BoxFit.cover),
                ),
              ),
            const SizedBox(height: 12),
            Text('Species: ${widget.pet.species}'),
            Text('Breed: ${widget.pet.breed}'),
            Text('DOB: ${widget.pet.dob}'),
            const SizedBox(height: 12),
            const Text('Reminders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: reminders.isEmpty
                  ? const Center(child: Text('No reminders yet.'))
                  : ListView.builder(
                      itemCount: reminders.length,
                      itemBuilder: (context, i) {
                        final r = reminders[i];
                        return ListTile(
                          title: Text(r.title),
                          subtitle: Text('${r.datetime}\n${r.notes}'),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'edit') {
                                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => ReminderForm(reminder: r)));
                                if (result is Map<String, dynamic>) {
                                  final updated = Reminder(
                                    id: r.id,
                                    petId: r.petId,
                                    title: result['title'],
                                    datetime: result['datetime'],
                                    notes: result['notes'] ?? '',
                                  );
                                  await Storage.updateReminder(updated);
                                  _load();
                                }
                              } else if (v == 'delete') {
                                final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                                  title: const Text('Delete reminder?'),
                                  content: Text('Delete reminder "${r.title}"?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                  ],
                                ));
                                if (ok ?? false) {
                                  await Storage.deleteReminder(r.id);
                                  _load();
                                }
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addReminder,
        child: const Icon(Icons.add_alarm),
      ),
    );
  }
}
