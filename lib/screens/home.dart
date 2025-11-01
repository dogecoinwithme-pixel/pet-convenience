import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/pet.dart';
import '../services/storage.dart';
import 'pet_form.dart';
import 'pet_detail.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Pet> pets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      pets = Storage.loadPets();
    });
  }

  Future<void> _addPet() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PetForm()));
    if (result is Map<String, dynamic>) {
      final pet = Pet(
        id: const Uuid().v4(),
        name: result['name'],
        species: result['species'],
        breed: result['breed'],
        dob: result['dob'],
        photoUrl: result['photoUrl'],
      );
      await Storage.addPet(pet);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = pets.isEmpty
        ? const Center(child: Text('No pets yet. Tap + to add one.'))
        : ListView.builder(
            itemCount: pets.length,
            itemBuilder: (context, i) {
              final p = pets[i];
              return ListTile(
                title: Text(p.name),
                subtitle: Text('${p.species} • ${p.breed}'),
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => PetDetailScreen(pet: p)));
                  _load();
                },
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => PetForm(pet: p)));
                      if (result is Map<String, dynamic>) {
                        final updated = Pet(
                          id: p.id,
                          name: result['name'],
                          species: result['species'],
                          breed: result['breed'],
                          dob: result['dob'],
                          photoUrl: result['photoUrl'],
                        );
                        await Storage.updatePet(updated);
                        _load();
                      }
                    } else if (v == 'delete') {
                      final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                            title: const Text('Delete pet?'),
                            content: Text('Delete ${p.name} and its reminders?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                            ],
                          ));
                      if (ok ?? false) {
                        await Storage.deletePet(p.id);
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
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Pet Convenience')),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: SvgPicture.asset(
                'assets/images/pets_background.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(0),
            child: content,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPet,
        child: const Icon(Icons.add),
      ),
    );
  }
}
