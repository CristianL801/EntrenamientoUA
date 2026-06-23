class ExerciseModel {
  final String name;
  final String description;
  final String sets;
  final String reps;
  final String imageUrl;

  ExerciseModel({
    required this.name,
    required this.description,
    required this.sets,
    required this.reps,
    required this.imageUrl,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json, {String defaultSets = '4', String defaultReps = '10-12'}) {
    var instructionsRaw = json['instructions'];
    String cleanDesc = 'Añade este movimiento a tu sesión de entrenamiento de hoy.';
    
    if (instructionsRaw is List && instructionsRaw.isNotEmpty) {
      cleanDesc = instructionsRaw.join(' ');
    } else if (instructionsRaw != null && instructionsRaw.toString().isNotEmpty) {
      cleanDesc = instructionsRaw.toString();
    }

    String rawName = json['name'] ?? 'Ejercicio';
    String capitalizedName = rawName.isNotEmpty 
        ? '${rawName[0].toUpperCase()}${rawName.substring(1)}' 
        : rawName;

    return ExerciseModel(
      name: capitalizedName,
      description: cleanDesc,
      sets: defaultSets,
      reps: defaultReps,
      imageUrl: json['gifUrl'] ?? 'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?q=80&w=500&auto=format&fit=crop',
    );
  }
}