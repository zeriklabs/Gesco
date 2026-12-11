/// Una materia del periodo.
///
/// En los formatos oficiales se llama **unidad de aprendizaje** (UAp). En la
/// interfaz le decimos materia, que es como le dice todo el mundo; el término
/// oficial aparece donde el alumno lo va a ver impreso.
class Materia {
  const Materia({
    required this.id,
    required this.nombre,
    required this.nivel,
    required this.creditos,
    this.grupo,
    this.semestre,
    this.estado = 'NORMAL',
  });

  final String id;
  final String nombre;
  final String nivel;
  final int creditos;
  final String? grupo;
  final String? semestre;

  /// NORMAL, RECURSAMIENTO, ETS… el mismo catálogo que los adeudos.
  final String estado;

  /// Para guardarla en el almacén local.
  Map<String, dynamic> aJson() => {
        'id': id,
        'nombre': nombre,
        'nivel': nivel,
        'creditos': creditos,
        'grupo': grupo,
        'semestre': semestre,
        'estado': estado,
      };

  factory Materia.deJson(Map<String, dynamic> json) => Materia(
        id: json['id'] as String? ?? '',
        nombre: json['nombre'] as String? ?? '',
        nivel: json['nivel'] as String? ?? '',
        creditos: json['creditos'] as int? ?? 0,
        grupo: json['grupo'] as String?,
        semestre: json['semestre'] as String?,
        estado: json['estado'] as String? ?? 'NORMAL',
      );

  /// La línea corta que la identifica debajo del nombre.
  String get detalle {
    final partes = <String>[
      nivel,
      if (grupo != null) 'Grupo $grupo',
      '$creditos créditos',
    ];
    return partes.join(' · ');
  }
}
