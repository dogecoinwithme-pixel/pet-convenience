import 'package:flutter/material.dart';
import '../models/reminder.dart';

class ReminderForm extends StatefulWidget {
  final Reminder? reminder;
  const ReminderForm({super.key, this.reminder});

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _when;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final r = widget.reminder;
    if (r != null) {
      _title.text = r.title;
      _notes.text = r.notes;
      _when = DateTime.tryParse(r.datetime);
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null) return;
    setState(() {
      _when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _submit() {
    if ((_formKey.currentState?.validate() ?? false) && _when != null) {
      Navigator.pop(context, {
        'title': _title.text.trim(),
        'datetime': _when!.toIso8601String(),
        'notes': _notes.text.trim(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.reminder == null ? 'Add Reminder' : 'Edit Reminder')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(_when == null ? 'No date/time selected' : _when!.toLocal().toString()),
                  ),
                  ElevatedButton(onPressed: _pickDateTime, child: const Text('Pick')),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _submit, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
