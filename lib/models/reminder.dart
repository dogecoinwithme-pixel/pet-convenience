class Reminder {
  String id;
  String petId;
  String title;
  String datetime; // ISO string
  String notes;

  Reminder({
    required this.id,
    required this.petId,
    required this.title,
    required this.datetime,
    required this.notes,
  });

  factory Reminder.fromJson(Map<String, dynamic> j) => Reminder(
        id: j['id'] as String,
        petId: j['petId'] as String,
        title: j['title'] as String,
        datetime: j['datetime'] as String,
        notes: j['notes'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'title': title,
        'datetime': datetime,
        'notes': notes,
      };
}
