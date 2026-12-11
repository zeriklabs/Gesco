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

/// Normaliza el nombre de una materia para poder compararlo.
String claveDeMateria(String texto) {
  const con = 'áéíóúüñ';
  const sin = 'aeiouun';
  var s = texto.toLowerCase();
  for (var i = 0; i < con.length; i++) {
    s = s.replaceAll(con[i], sin[i]);
  }
  return s.replaceAll(RegExp('[^a-z0-9]'), '');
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

  /// Si ya la recursó y cómo le fue. **No** decide el desfase: eso es por
  /// tiempo (ver [AdeudoCalculo]).
  final VueltaAdeudo vuelta;

  /// En qué periodo la registró en recursamiento. `null` si todavía no.
  final String? periodoRecursada;

  /// El nombre sin acentos, sin mayúsculas y sin espacios, para comparar.
  ///
  /// El alumno teclea la materia a mano y casi nunca la escribe igual dos
  /// veces. Sin esto, "Métodos Numéricos" y "metodos numericos" entraban
  /// como dos adeudos distintos y los contadores salían inflados.
  String get clave => claveDeMateria(unidadAprendizaje);

  /// Para guardarlo en el almacén local. La vuelta se guarda por nombre y no
  /// por posición: si mañana se agrega un valor al enum en medio, lo que ya
  /// estaba guardado sigue leyéndose bien.
  Map<String, dynamic> aJson() => {
        'unidadAprendizaje': unidadAprendizaje,
        'nivel': nivel,
        'periodoReprobada': periodoReprobada,
        'semestreReprobada': semestreReprobada,
        'estado': estado,
        'vuelta': vuelta.name,
        'periodoRecursada': periodoRecursada,
      };

  /// Lo contrario. Si el JSON trae basura en un campo opcional, se usa el
  /// valor por omisión en vez de tronar: es preferible un adeudo incompleto a
  /// perder todo el expediente guardado.
  factory Adeudo.deJson(Map<String, dynamic> json) => Adeudo(
        unidadAprendizaje: json['unidadAprendizaje'] as String? ?? '',
        nivel: json['nivel'] as String? ?? '',
        periodoReprobada: json['periodoReprobada'] as String? ?? '',
        semestreReprobada: json['semestreReprobada'] as String?,
        estado: json['estado'] as String? ?? 'NORMAL',
        vuelta: VueltaAdeudo.values.firstWhere(
          (v) => v.name == json['vuelta'],
          orElse: () => VueltaAdeudo.sinRecursar,
        ),
        periodoRecursada: json['periodoRecursada'] as String?,
      );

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

/// Por dónde va el alumno en el calendario del IPN.
///
/// Junta el periodo actual con los periodos en que estuvo de **baja
/// temporal**, porque los dos relojes del reglamento —el del desfase y el de
/// la permanencia— cuentan periodos cursados, y un periodo de baja no se
/// cursa: el reloj se para y vuelve a correr cuando se reinscribe.
///
/// Las cuentas reciben esto y no el puro `String` del periodo a propósito:
/// con el periodo solo, a quien estuvo de baja se le contaba de más y se le
/// marcaba en rojo antes de tiempo.
class RelojEscolar {
  const RelojEscolar({
    required this.periodoActual,
    this.periodosDeBaja = const [],
  });

  final String periodoActual;

  /// Los periodos en que estuvo de baja temporal ('24/2', …).
  final List<String> periodosDeBaja;

  /// Convierte un periodo del IPN ('25/2', '27/1') a un entero continuo.
  static int valorPeriodo(String p) {
    final partes = p.split('/');
    if (partes.length < 2) return 0;
    final anio = int.tryParse(partes[0]) ?? 0;
    final sem = int.tryParse(partes[1]) ?? 0;
    return anio * 2 + sem;
  }

  /// Los periodos de baja que caen después de [desde] y hasta [hasta].
  ///
  /// Los dos van como valor de [valorPeriodo]; [desde] no se incluye. Un
  /// periodo repetido en la lista cuenta una vez.
  Set<int> _bajasEntre(int desde, int hasta) => periodosDeBaja
      .map(valorPeriodo)
      .where((v) => v > desde && v <= hasta)
      .toSet();

  /// Cuántos periodos ha cursado después de [desde] y hasta el actual.
  ///
  /// [desde] no cuenta; los periodos de baja tampoco.
  int periodosDesde(String desde) {
    final vActual = valorPeriodo(periodoActual);
    final vDesde = valorPeriodo(desde);
    if (vActual <= 0 || vDesde <= 0 || vActual <= vDesde) return 0;
    return vActual - vDesde - _bajasEntre(vDesde, vActual).length;
  }

  /// En qué semestre va, contando desde [ingreso].
  ///
  /// El de ingreso es el 1 y el actual cuenta. Los de baja no.
  int semestreDesde(String ingreso) {
    final vActual = valorPeriodo(periodoActual);
    final vIngreso = valorPeriodo(ingreso);
    if (vActual <= 0 || vIngreso <= 0 || vActual < vIngreso) return 1;
    final n =
        vActual - vIngreso + 1 - _bajasEntre(vIngreso - 1, vActual).length;
    return n < 1 ? 1 : n;
  }

  /// Convierte de vuelta un valor de [valorPeriodo] a texto: 54 → '26/2'.
  static String textoPeriodo(int valor) {
    final anio = (valor - 1) ~/ 2;
    return '$anio/${valor - anio * 2}';
  }

  /// El periodo inmediato anterior al actual: '27/1' → '26/2'.
  String get periodoAnterior => textoPeriodo(valorPeriodo(periodoActual) - 1);

  /// Si no se inscribió en el periodo inmediato anterior al actual.
  ///
  /// Es la causa "No se inscribió en el periodo inmediato anterior". Basta
  /// comparar: si el último periodo en que se inscribió es más viejo que el
  /// anterior, se lo saltó.
  bool noSeInscribioAlAnterior(String ultimoInscrito) {
    final vUltimo = valorPeriodo(ultimoInscrito);
    final vActual = valorPeriodo(periodoActual);
    if (vUltimo <= 0 || vActual <= 0) return false;
    return vUltimo < vActual - 1;
  }

  /// Las bajas que cayeron desde [ingreso] hasta hoy, en orden.
  ///
  /// Sirve para decírselo al alumno: si no se le dice, ve "semestre 12" con
  /// trece periodos encima y cree que el sistema contó mal.
  List<String> bajasDesde(String ingreso) {
    final vIngreso = valorPeriodo(ingreso);
    final vActual = valorPeriodo(periodoActual);
    final vistos = <int>{};
    return [
      for (final b in periodosDeBaja)
        if (valorPeriodo(b) >= vIngreso &&
            valorPeriodo(b) <= vActual &&
            vistos.add(valorPeriodo(b)))
          b,
    ]..sort((a, b) => valorPeriodo(a).compareTo(valorPeriodo(b)));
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
/// Lo único que sí lo detiene es la baja temporal: ese periodo no se cursó y
/// no cuenta. Por eso todo aquí recibe un [RelojEscolar].
///
/// TODO(gescolar): confirmar si "periodo escolar" aquí es el semestre o el
/// nivel del plan. La primera mitad del artículo dice "asignaturas que
/// **correspondan a** periodos escolares", que suena a nivel. Esto está
/// implementado como semestre; si fuera nivel, cambia aquí y nada más.
extension AdeudoCalculo on Adeudo {
  /// Cuántos periodos se pueden deber antes de caer en desfase.
  static const periodosDeGracia = 2;

  /// Cuántos periodos ha cursado desde que la reprobó, sin contar bajas.
  int periodosTranscurridos(RelojEscolar reloj) =>
      reloj.periodosDesde(periodoReprobada);

  /// Se pasó de los dos periodos del artículo 98: le toca dictamen.
  bool enDesfase(RelojEscolar reloj) =>
      periodosTranscurridos(reloj) > periodosDeGracia;

  /// Cuántos periodos le quedan antes de caer en desfase. `0` = ya cayó.
  ///
  /// Sirve para avisarle antes y no cuando ya no hay nada que hacer, que es
  /// lo que pasa hoy: el alumno se entera en ventanilla.
  int periodosParaDesfase(RelojEscolar reloj) {
    final quedan = periodosDeGracia + 1 - periodosTranscurridos(reloj);
    return quedan < 0 ? 0 : quedan;
  }
}

/// Cuánto tiempo le queda para terminar la carrera.
///
/// El límite es la duración del plan **más cuatro semestres**. Esos cuatro no
/// se piden: el reglamento ya los da, así que mientras esté dentro de ellos no
/// hay dictamen que tramitar ni botón que lo mande a uno. Solo pasado el
/// límite le toca dictamen de extensión de tiempo.
///
/// Lo que se guarda en el catálogo es la duración, no el límite. Guardar el
/// límite a mano fue lo que dejó un 10 que no salía de ningún lado.
class Permanencia {
  const Permanencia({
    required this.semestreActual,
    required this.duracionPlan,
    this.bajas = const [],
  });

  /// Los semestres que el reglamento da encima de la duración del plan.
  static const semestresExtra = 4;

  /// En qué semestre va, contando el actual y sin contar las bajas.
  final int semestreActual;

  /// Cuántos semestres dura el plan. `null` mientras Gestión Escolar no lo
  /// confirme: sin ese dato no se inventa un límite ni se avisa nada.
  final int? duracionPlan;

  /// Los periodos de baja temporal que no contaron.
  final List<String> bajas;

  /// El último semestre permitido. `null` si no hay duración confirmada.
  int? get limite {
    final d = duracionPlan;
    return d == null ? null : d + semestresExtra;
  }

  /// Cuántos le quedan **después** del actual. `null` si no hay límite.
  int? get restantes {
    final l = limite;
    return l == null ? null : l - semestreActual;
  }

  /// Ya pasó el límite: para reinscribirse necesita dictamen.
  bool get excedido {
    final r = restantes;
    return r != null && r < 0;
  }

  /// Va en el último de los permitidos. Si no termina este, el siguiente ya
  /// pide dictamen. Es el único momento en que sale el aviso.
  bool get enUltimoSemestre => restantes == 0;

  /// Ya terminó los del plan y va en los cuatro que da el reglamento.
  bool get enSemestresExtra {
    final d = duracionPlan;
    return d != null && semestreActual > d && !excedido;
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
  List<Adeudo> adeudosEnDesfase(RelojEscolar reloj) =>
      adeudos.where((a) => a.enDesfase(reloj)).toList();

  /// Las que todavía no se desfasan pero caen el periodo que entra.
  List<Adeudo> adeudosPorDesfasarse(RelojEscolar reloj) => adeudos
      .where((a) => !a.enDesfase(reloj) && a.periodosParaDesfase(reloj) <= 1)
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
