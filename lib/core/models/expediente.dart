import 'package:flutter/material.dart';

/// Las cuatro secciones del expediente, más los adeudos.
///
/// El expediente es el corazón del sistema: se captura una vez y los cinco
/// trámites lo leen. En el GESCO actual cada solicitud vuelve a pedir lo
/// mismo — los adeudos, por ejemplo, se recapturan en cuatro formularios.
enum SeccionExpediente {
  personales('Datos personales', Icons.person_outline_rounded, 21),
  tutor('Datos del tutor', Icons.people_outline_rounded, 14),
  generales('Datos generales', Icons.work_outline_rounded, 3),
  escolares('Datos escolares', Icons.school_outlined, 11);

  const SeccionExpediente(this.titulo, this.icono, this.totalCampos);

  final String titulo;
  final IconData icono;
  final int totalCampos;

  int get paso => index + 1;
}

/// En qué vuelta va una materia que se debe.
///
/// **Esto no decide el desfase** — eso lo decide el artículo 98 y es por
/// tiempo, no por oportunidades. Lo que esto cuenta es el camino que lleva el
/// alumno con la materia:
///
/// 1. La cursa y reprueba el ordinario.
/// 2. Extraordinario. Si lo pasa, sigue regular.
/// 3. E.T.S. Si lo pasa, sigue regular.
/// 4. Truena el E.T.S. → **nace el adeudo**.
///
/// De ahí puede seguir presentando E.T.S. al final de cada semestre, o
/// registrarla en recursamiento. Saber en cuál de esas va sirve para decirle
/// algo útil —"esta es tu última vuelta"— y para cuadrar sus adeudos con las
/// materias que inscribió. Pero el reloj del dictamen corre aparte.
enum VueltaAdeudo {
  sinRecursar(
    'Sin recursar',
    'Puedes presentar E.T.S. o registrarla en recursamiento.',
  ),
  recursando(
    'En recursamiento',
    'La estás llevando otra vez este periodo.',
  ),
  reprobadaEnRecursamiento(
    'Recursada y reprobada',
    'Ya la recursaste una vez y la volviste a reprobar.',
  );

  const VueltaAdeudo(this.etiqueta, this.queSignifica);

  final String etiqueta;

  /// Qué quiere decir, en una línea, para el alumno.
  final String queSignifica;
}

/// Una unidad de aprendizaje reprobada.
///
/// Vive en el expediente, no dentro de cada solicitud. Ese es el cambio de
/// fondo: hoy este mismo formulario aparece dentro de la baja de UAp, el
/// dictamen, la baja de unidad académica y el GE-01, idéntico en los cuatro.
class Adeudo {
  const Adeudo({
    required this.unidadAprendizaje,
    required this.nivel,
    required this.periodoReprobada,
    this.semestreReprobada,
    this.estado = 'NORMAL',
    this.vuelta = VueltaAdeudo.sinRecursar,
    this.periodoRecursada,
  });

  final String unidadAprendizaje;
  final String nivel;

  /// El periodo en que la cursó y la reprobó la primera vez.
  final String periodoReprobada;
  final String? semestreReprobada;

  /// Qué piensa hacer con ella **este** periodo: NORMAL, RECURSAMIENTO o
  /// E.T.S. Es un plan, no historial; el historial es [vuelta].
  final String estado;

  /// Si ya la recursó y cómo le fue. Es lo único que decide el desfase.
  final VueltaAdeudo vuelta;

  /// En qué periodo la registró en recursamiento. `null` si todavía no.
  final String? periodoRecursada;

  /// La está llevando otra vez ahorita; todavía no se sabe en qué queda.
  bool get enRecursamiento => vuelta == VueltaAdeudo.recursando;

  /// Ya usó su recursamiento y no le alcanzó.
  bool get yaRecursoYReprobo =>
      vuelta == VueltaAdeudo.reprobadaEnRecursamiento;

  Adeudo copyWith({
    String? unidadAprendizaje,
    String? nivel,
    String? periodoReprobada,
    String? semestreReprobada,
    String? estado,
    VueltaAdeudo? vuelta,
    String? periodoRecursada,
  }) {
    return Adeudo(
      unidadAprendizaje: unidadAprendizaje ?? this.unidadAprendizaje,
      nivel: nivel ?? this.nivel,
      periodoReprobada: periodoReprobada ?? this.periodoReprobada,
      semestreReprobada: semestreReprobada ?? this.semestreReprobada,
      estado: estado ?? this.estado,
      vuelta: vuelta ?? this.vuelta,
      periodoRecursada: periodoRecursada ?? this.periodoRecursada,
    );
  }
}

/// El reloj del desfase: artículo 98 del Reglamento Interno del IPN.
///
/// > *"Ningún alumno podrá cursar asignaturas o equivalentes que correspondan
/// > a más de tres periodos escolares consecutivos y no podrá adeudar las
/// > correspondientes de más de dos periodos escolares previos al que
/// > curse."*
///
/// O sea: parado en un periodo, puedes deber materias de los dos periodos
/// anteriores. En cuanto una se va al tercero, estás desfasado y necesitas
/// dictamen — **la hayas recursado o no**. Haber agotado el recursamiento no
/// adelanta el reloj ni lo detiene; es otra cosa, y vive en [Adeudo.vuelta].
///
/// TODO(gescolar): confirmar si "periodo escolar" aquí es el semestre o el
/// nivel del plan. La primera mitad del artículo dice "asignaturas que
/// **correspondan a** periodos escolares", que suena a nivel. Esto está
/// implementado como semestre; si fuera nivel, cambia aquí y nada más.
extension AdeudoCalculo on Adeudo {
  /// Cuántos periodos se pueden deber antes de caer en desfase.
  static const periodosDeGracia = 2;

  /// Convierte un periodo del IPN ('25/2', '27/1') a un entero continuo.
  static int valorPeriodo(String p) {
    final partes = p.split('/');
    if (partes.length < 2) return 0;
    final anio = int.tryParse(partes[0]) ?? 0;
    final sem = int.tryParse(partes[1]) ?? 0;
    return anio * 2 + sem;
  }

  /// Cuántos periodos escolares han pasado desde que la reprobó.
  int periodosTranscurridos(String periodoActual) {
    final vActual = valorPeriodo(periodoActual);
    final vRepro = valorPeriodo(periodoReprobada);
    if (vActual <= 0 || vRepro <= 0) return 0;
    return (vActual - vRepro).clamp(0, 99);
  }

  /// Se pasó de los dos periodos del artículo 98: le toca dictamen.
  bool enDesfase(String periodoActual) =>
      periodosTranscurridos(periodoActual) > periodosDeGracia;

  /// Cuántos periodos le quedan antes de caer en desfase. `0` = ya cayó.
  ///
  /// Sirve para avisarle antes y no cuando ya no hay nada que hacer, que es
  /// lo que pasa hoy: el alumno se entera en ventanilla.
  int periodosParaDesfase(String periodoActual) {
    final quedan =
        periodosDeGracia + 1 - periodosTranscurridos(periodoActual);
    return quedan < 0 ? 0 : quedan;
  }
}

/// El estado del expediente de un alumno.
class Expediente {
  const Expediente({
    required this.secciones,
    required this.adeudos,
    this.actualizadoEl,
  });

  /// Cuántos campos lleva capturados de cada sección.
  final Map<SeccionExpediente, ResumenSeccion> secciones;

  final List<Adeudo> adeudos;
  final DateTime? actualizadoEl;

  int get seccionesCompletas =>
      secciones.values.where((s) => s.completa).length;

  int get totalSecciones => SeccionExpediente.values.length;

  bool get estaCompleto => seccionesCompletas == totalSecciones;

  /// Las que se pasaron del artículo 98. Son las que piden dictamen.
  List<Adeudo> adeudosEnDesfase(String periodoActual) =>
      adeudos.where((a) => a.enDesfase(periodoActual)).toList();

  /// Las que todavía no se desfasan pero caen el periodo que entra.
  List<Adeudo> adeudosPorDesfasarse(String periodoActual) => adeudos
      .where((a) =>
          !a.enDesfase(periodoActual) && a.periodosParaDesfase(periodoActual) <= 1)
      .toList();

  /// Las que está recursando este periodo: se la está jugando en esta vuelta.
  List<Adeudo> get adeudosEnRecursamiento =>
      adeudos.where((a) => a.enRecursamiento).toList();

  /// Las que le faltan, en orden. Es lo que se le dice al alumno en el inicio.
  List<SeccionExpediente> get pendientes => [
        for (final s in SeccionExpediente.values)
          if (!(secciones[s]?.completa ?? false)) s,
      ];
}

/// Lo capturado en una sección.
class ResumenSeccion {
  const ResumenSeccion({
    required this.camposLlenos,
    required this.total,
    this.lineas = const [],
  });

  final int camposLlenos;
  final int total;

  /// Dos o tres datos representativos, para que el alumno reconozca la
  /// sección sin tener que entrar.
  final List<(String, String)> lineas;

  bool get completa => camposLlenos >= total;

  double get avance => total == 0 ? 0 : (camposLlenos / total).clamp(0, 1);
}
