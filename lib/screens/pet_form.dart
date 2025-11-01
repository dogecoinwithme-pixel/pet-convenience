import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../models/pet.dart';
import '../models/pet.dart';

class PetForm extends StatefulWidget {
  final Pet? pet;
  const PetForm({super.key, this.pet});

  @override
  State<PetForm> createState() => _PetFormState();
}

class _PetFormState extends State<PetForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _species = TextEditingController();
  final _breed = TextEditingController();
  final _dob = TextEditingController();
  final _photo = TextEditingController();
  String? _pickedPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _name.dispose();
    _species.dispose();
    _breed.dispose();
    _dob.dispose();
    _photo.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final p = widget.pet;
    if (p != null) {
      _name.text = p.name;
      _species.text = p.species;
      _breed.text = p.breed;
      _dob.text = p.dob;
      _photo.text = p.photoUrl ?? '';
      _pickedPath = p.photoUrl;
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, {
        'name': _name.text.trim(),
        'species': _species.text.trim(),
        'breed': _breed.text.trim(),
        'dob': _dob.text.trim(),
        'photoUrl': (_pickedPath ?? _photo.text.trim()).toString().isEmpty ? null : (_pickedPath ?? _photo.text.trim()),
      });
    }
  }

  Future<void> _pickImage(ImageSource src) async {
    try {
      final XFile? file = await _picker.pickImage(source: src, maxWidth: 1600, imageQuality: 85);
      if (file != null) {
        setState(() {
          _pickedPath = file.path;
          _photo.text = file.path;
        });
      }
    } catch (e) {
      // ignore errors for picker on unsupported platforms
    }
  }

  Future<void> _pickFromDevice() async {
    // Use file_picker for desktop and platforms where image_picker may not support
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false);
      if (result != null && result.files.isNotEmpty) {
        final p = result.files.first.path;
        if (p != null) {
          setState(() {
            _pickedPath = p;
            _photo.text = p;
          });
        }
      }
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pet == null ? 'Add Pet' : 'Edit Pet')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _species,
                decoration: const InputDecoration(labelText: 'Species'),
              ),
              TextFormField(
                controller: _breed,
                decoration: const InputDecoration(labelText: 'Breed'),
              ),
              TextFormField(
                controller: _dob,
                decoration: const InputDecoration(labelText: 'DOB (YYYY-MM-DD)'),
              ),
              TextFormField(
                controller: _photo,
                decoration: const InputDecoration(labelText: 'Photo URL (optional)'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Choose Photo'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take Photo'),
                  ),
                  const SizedBox(width: 8),
                  // Offer a desktop-friendly file picker for local files
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (!kIsWeb) await _pickFromDevice();
                    },
                    icon: const Icon(Icons.file_open),
                    label: const Text('Pick from device'),
                  ),
                ],
              ),
              if (_pickedPath != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: _pickedPath!.startsWith('assets/')
                      ? Image.asset(_pickedPath!, height: 120, fit: BoxFit.cover)
                      : Image.file(File(_pickedPath!), height: 120, fit: BoxFit.cover),
                ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _submit, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
