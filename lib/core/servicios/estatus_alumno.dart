import '../models/expediente.dart';
import '../models/materia.dart';

/// Todo lo que el sistema sabe de un alumno sin que él lo teclee.
///
/// Es lo que hoy está escrito a mano en `DatosDemo` y mañana va a venir del
/// servicio web de la escuela. Tenerlo como un objeto, y no como constantes
/// sueltas, es lo que permite cambiar de dónde sale sin tocar las pantallas.
///
/// No trae calificaciones ni kardex: eso vive en el SAES y GESCO no lo lee.
class EstatusAlumno {
  const EstatusAlumno({
    required this.boleta,
    required this.nombre,
    required this.carrera,
    required this.grupo,
    required this.periodoActual,
    required this.periodoLegible,
    required this.periodoIngreso,
    required this.ultimoPeriodoInscrito,
    required this.ultimoNivel,
    required this.ultimoGrupo,
    required this.periodosBajaTemporal,
    required this.tipoCarga,
    required this.materiasInscritas,
    required this.adeudos,
  });

  final String boleta;
  final String nombre;
  final String carrera;
  final String grupo;

  /// El periodo que va a cursar.
  final String periodoActual;

  /// El mismo, escrito como lo lee una persona: "Ago 2026 – Ene 2027".
  final String periodoLegible;

  final String periodoIngreso;
  final String ultimoPeriodoInscrito;
  final String ultimoNivel;
  final String ultimoGrupo;

  /// Periodos en que estuvo de baja temporal. Paran el reloj del desfase y el
  /// de la permanencia.
  final List<String> periodosBajaTemporal;

  /// NORMAL, POR DEBAJO DE LA MÍNIMA… decide si le toca la causa de carga
  /// mínima en el dictamen.
  final String tipoCarga;

  /// Lo que inscribió en el GE-01 este periodo.
  final List<Materia> materiasInscritas;

  /// Lo que debe. Hoy lo captura el alumno; cuando exista el servicio, sale
  /// de ahí y lo de él pasa a ser nada más una corrección.
  final List<Adeudo> adeudos;
}

/// El servicio no supo del alumno, o no se pudo preguntar.
///
/// Se separa del error genérico para poder decirle al alumno algo distinto
/// según el caso: "no apareces en el sistema" no es lo mismo que "no hay
/// conexión", y hoy el GESCO actual enseña el mismo error para los dos.
class EstatusNoDisponible implements Exception {
  const EstatusNoDisponible(this.motivo);

  final String motivo;

  @override
  String toString() => 'EstatusNoDisponible: $motivo';
}
