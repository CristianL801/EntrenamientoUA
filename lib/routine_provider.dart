import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'routine_model.dart';

class RoutineProvider extends ChangeNotifier {
  List<ExerciseModel> _routine = [];
  bool _isLoading = false;
  String _error = '';
  String _currentTitle = '';

  List<ExerciseModel> get routine => _routine;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get currentTitle => _currentTitle;

  Future<void> loadRoutine(String type) async {
    _isLoading = true;
    _error = '';
    _routine = [];
    notifyListeners();

    String targetBodyPart = 'chest';
    if (type == 'pecho') {
      _currentTitle = 'PECHO Y TRÍCEPS';
      targetBodyPart = 'chest';
    } else if (type == 'espalda') {
      _currentTitle = 'ESPALDA Y BÍCEPS';
      targetBodyPart = 'back';
    } else if (type == 'piernas') {
      _currentTitle = 'PIERNAS';
      targetBodyPart = 'upper legs'; 
    }

    try {
      final url = Uri.parse('https://oss.exercisedb.dev/api/v1/exercises?limit=150');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final dynamic jsonResponse = json.decode(response.body);
        List<dynamic> rawDataList = [];

        if (jsonResponse is List) {
          rawDataList = jsonResponse;
        } else if (jsonResponse is Map) {
          rawDataList = jsonResponse['data'] ?? 
                        jsonResponse['results'] ?? 
                        jsonResponse['exercises'] ?? 
                        jsonResponse.values.firstWhere((v) => v is List, orElse: () => []) as List<dynamic>;
        }

        final filteredData = rawDataList.where((item) {
          final bodyPartStr = item['bodyPart']?.toString() ?? '';
          final bodyPartsList = item['bodyParts'] as List<dynamic>? ?? [];
          
          return bodyPartStr == targetBodyPart || bodyPartsList.contains(targetBodyPart);
        }).take(5).toList();

        
        _routine = filteredData.map<ExerciseModel>((item) {
          return ExerciseModel.fromJson(
            item as Map<String, dynamic>, 
            defaultSets: '4',
            defaultReps: type == 'pecho' ? '8-10' : '12',
          );
        }).toList();

        if (_routine.isEmpty) {
          _error = 'No se encontraron ejercicios para esta zona.';
        }
      } else {
        _error = 'Error de API: Código ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error de conexión. Revisa si hay bloqueos de red: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}