class Registro {
  final String tipo, detalle, hora;

  Registro(this.tipo, this.detalle, this.hora);

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'detalle': detalle,
      'hora': hora,
      'timestamp': DateTime.now(), 
    };
  }

  factory Registro.fromFirestore(Map<String, dynamic> data) {
    return Registro(
      data['tipo'] ?? '',
      data['detalle'] ?? '',
      data['hora'] ?? '',
    );
  }
}

