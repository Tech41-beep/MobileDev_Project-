class Participant {
  final String id;
  String name;

  Participant({
    required this.id,
    required String name,
  }) : name = name.trim() {
    if (id.trim().isEmpty) {
      throw ArgumentError('Participant ID cannot be empty');
    }
    if (this.name.isEmpty) {
      throw ArgumentError('Participant name cannot be empty');
    }
  }
  
  void updateName(String newName) {
    if (newName.isEmpty) {
      throw ArgumentError('Participant name cannot be empty');
    }

    name = newName.trim();
  }
}
