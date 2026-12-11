import 'municipios.dart';

/// Listas de los desplegables.
///
/// Van separadas en dos grupos a propósito:
///
/// - **Confirmadas**: las vi en las capturas del GESCO actual o salen de una
///   norma (las entidades del CURP, por ejemplo).
/// - **Por confirmar**: las armé por deducción. Antes de liberar hay que
///   validarlas con Gestión Escolar, porque si una carrera o un grupo no
///   existe, el trámite se cae en ventanilla y el alumno no se entera hasta
///   que va.
///
/// Cuando haya backend, casi todas deberían venir de la API en vez de estar
/// escritas aquí: los grupos y los periodos cambian cada semestre.
abstract final class Catalogos {
  // === Confirmadas =========================================================

  /// Las 32 entidades más "nacido en el extranjero", igual que el CURP.
  static const estados = <String>[
    'AGUASCALIENTES', 'BAJA CALIFORNIA', 'BAJA CALIFORNIA SUR', 'CAMPECHE',
    'CHIAPAS', 'CHIHUAHUA', 'CIUDAD DE MÉXICO', 'COAHUILA', 'COLIMA',
    'DURANGO', 'GUANAJUATO', 'GUERRERO', 'HIDALGO', 'JALISCO', 'MÉXICO',
    'MICHOACÁN', 'MORELOS', 'NAYARIT', 'NUEVO LEÓN', 'OAXACA', 'PUEBLA',
    'QUERÉTARO', 'QUINTANA ROO', 'SAN LUIS POTOSÍ', 'SINALOA', 'SONORA',
    'TABASCO', 'TAMAULIPAS', 'TLAXCALA', 'VERACRUZ', 'YUCATÁN', 'ZACATECAS',
    'NACIDO EN EL EXTRANJERO',
  ];

  static const estadoCivil = <String>[
    'SOLTERO', 'CASADO', 'UNIÓN LIBRE', 'DIVORCIADO', 'VIUDO',
  ];

  static const parentesco = <String>[
    'MADRE', 'PADRE', 'ABUELO(A)', 'HERMANO(A)', 'TÍO(A)', 'CÓNYUGE', 'OTRO',
  ];

  /// Diez niveles. El GESCO actual los muestra como "8VO".
  static const semestres = <String>[
    '1RO', '2DO', '3RO', '4TO', '5TO', '6TO', '7MO', '8VO', '9NO', '10MO',
  ];

  // === Por confirmar con Gestión Escolar ===================================

  /// Programas académicos ofertados en la UPIIZ - IPN.
  static const carreras = <String>[
    'ING. EN SISTEMAS COMPUTACIONALES',
    'ING. AMBIENTAL',
    'ING. MECATRÓNICA',
    'ING. EN ALIMENTOS',
    'ING. METALÚRGICA',
    'ING. EN INTELIGENCIA ARTIFICIAL',
  ];

  /// Cuántos semestres dura el plan de cada carrera.
  ///
  /// Se guarda la duración y no el límite: el límite de permanencia es
  /// duración + 4 y lo calcula `Permanencia`. Antes aquí venía el límite
  /// tecleado, un 10 para todas, y estaba mal.
  ///
  /// Del Excel de Gestión Escolar: IA, Sistemas 2020, Alimentos, Ambiental y
  /// Metalurgia 2015 duran 8 → límite 12.
  ///
  /// TODO(gescolar): Mecatrónica viene en el Excel sin la columna de
  /// semestres por nivel. Queda en `null` y la app no le enseña límite ni
  /// avisos hasta confirmarla. Lo mismo Sistemas 2009: aquí Sistemas vale por
  /// el plan 2020. Si el 2009 resulta distinto, la duración tiene que bajar
  /// de la carrera al plan.
  static const _duracionPlanPorCarrera = <String, int?>{
    'ING. EN SISTEMAS COMPUTACIONALES': 8,
    'ING. AMBIENTAL': 8,
    'ING. MECATRÓNICA': null,
    'ING. EN ALIMENTOS': 8,
    'ING. METALÚRGICA': 8,
    'ING. EN INTELIGENCIA ARTIFICIAL': 8,
  };

  /// Cuántos semestres dura el plan de [carrera]. `null` si no está
  /// confirmado o la carrera no está en el catálogo.
  ///
  /// No distingue mayúsculas: el expediente trae "Ing. en Sistemas…" y el
  /// catálogo la tiene en mayúsculas. Con la comparación exacta nunca la
  /// encontraba y siempre caía en el valor de respaldo.
  static int? duracionPlanDe(String? carrera) {
    if (carrera == null || carrera.trim().isEmpty) return null;
    return _duracionPlanPorCarrera[carrera.trim().toUpperCase()];
  }

  /// Planes de estudio correspondientes a cada carrera (ej. Sistemas 2020, Ambiental 2009).
  static List<String> planesDe(String? carrera) {
    if (carrera == null || carrera.isEmpty) {
      return const ['PLAN 2020', 'PLAN 2009'];
    }
    if (carrera.contains('SISTEMAS')) {
      return const ['SISTEMAS 2020', 'SISTEMAS 2009'];
    }
    if (carrera.contains('AMBIENTAL')) {
      return const ['AMBIENTAL 2009', 'AMBIENTAL 2020'];
    }
    if (carrera.contains('MECATRÓNICA')) {
      return const ['MECATRÓNICA 2020', 'MECATRÓNICA 2009'];
    }
    if (carrera.contains('ALIMENTOS')) {
      return const ['ALIMENTOS 2020', 'ALIMENTOS 2009'];
    }
    if (carrera.contains('METALÚRGICA')) {
      return const ['METALÚRGICA 2020', 'METALÚRGICA 2009'];
    }
    return const ['PLAN 2020', 'PLAN 2009'];
  }

  /// TODO(gescolar): confirmar el catálogo. En las capturas aparecieron
  /// 1CM1, 1MM1, 3CM1, 8CM1 y 9CM1 — el patrón parece ser
  /// `<nivel><carrera><turno><número>`, pero no está documentado.
  ///
  /// Esto debería venir de la API: los grupos cambian cada periodo.
  static const grupos = <String>[
    '1CM1', '2CM1', '3CM1', '4CM1', '5CM1', '6CM1', '7CM1', '8CM1', '9CM1',
    '1MM1', '2MM1', '3MM1',
  ];

  /// TODO(gescolar): confirmar. De las capturas solo salió "ALUMNO REGULAR".
  static const situacionAcademica = <String>[
    'ALUMNO REGULAR',
    'ALUMNO IRREGULAR',
    'ALUMNO CON DICTAMEN',
    'REINGRESO',
  ];

  static const tipoCarga = <String>[
    'Debajo de la mínima',
    'Mínima',
    'Por encima de la mínima',
    'Debajo de la media',
    'Media',
    'Por encima de la media',
    'Máxima',
  ];

  /// Los tres niveles del plan de estudios del IPN.
  static const niveles = <String>['NIVEL I', 'NIVEL II', 'NIVEL III'];

  /// Cómo va a cursar la unidad que debe.
  ///
  /// TODO(gescolar): confirmar. El campo "estado" del formulario de adeudos
  /// aparece en las capturas, pero no se alcanzaron a ver todas sus opciones.
  static const estadosAdeudo = <String>[
    'NORMAL',
    'RECURSAMIENTO',
    'ETS',
    'SIN CURSAR',
  ];

  /// Periodos escolares para capturar "en qué periodo la reprobé".
  ///
  /// Se generan hacia atrás desde el periodo actual: nadie reprobó algo en un
  /// periodo que todavía no ocurre. Ocho años cubren cualquier caso real,
  /// incluido el de quien va a dictamen por exceder el tiempo reglamentario.
  /// Los periodos en que ya se pudo haber reprobado algo.
  ///
  /// Es [periodosHasta] sin el periodo actual: ese todavía no termina, así
  /// que no hay calificaciones y no se puede deber nada de él. Dejarlo en la
  /// lista permitía decir que reprobaste una materia en un periodo que no ha
  /// pasado, y de ahí salían desfases negativos.
  static List<String> periodosReprobables(String actual, {int anios = 8}) =>
      periodosHasta(actual, anios: anios).skip(1).toList();

  static List<String> periodosHasta(String actual, {int anios = 8}) {
    final partes = actual.split('/');
    final anio = int.tryParse(partes.first) ?? 27;
    final semestre = int.tryParse(partes.last) ?? 1;

    final lista = <String>[];
    var a = anio;
    var s = semestre;
    for (var i = 0; i < anios * 2; i++) {
      lista.add('${a.toString().padLeft(2, '0')}/$s');
      if (s == 1) {
        s = 2;
        a -= 1;
      } else {
        s = 1;
      }
    }
    return lista;
  }

  /// La documentación soporte de la baja de la escuela.
  ///
  /// En el sistema actual son **once preguntas de sí/no**: veintidós controles
  /// para decir "ninguna". Aquí es una selección múltiple.
  ///
  /// TODO(gescolar): confirmar la lista contra el formato vigente.
  static const motivosBajaEscuela = <String>[
    'Cambio de domicilio',
    'Enfermedad de un hijo',
    'Enfermedad de los padres',
    'Enfermedad de un familiar',
    'Enfermedad propia',
    'Enfermedad del cónyuge',
    'Problemas económicos',
    'Problemas familiares',
    'Trabajo u horario incompatible',
    'Oficio de aceptación de otra unidad o programa académico',
    'Otro',
  ];

  // === Causas por las que se acude a COSIE ==================================
  //
  // Cada causa tiene nombre propio y el código usa el nombre, nunca la
  // posición. Antes la propuesta automática y el prellenado desde los avisos
  // las tomaban por índice (la primera, la segunda…): reordenar la lista o
  // meter una en medio hacía que se propusiera la causa equivocada sin que
  // nada tronara, y salía mal impresa en el dictamen.
  //
  // TODO(gescolar): el catálogo real está en el desplegable de la solicitud de
  // dictamen; en las capturas no se alcanzó a leer completo. Estas son las
  // causas que contempla el reglamento, pero hay que confirmarlas: una causa
  // mal elegida cambia el dictamen que emite la comisión.
  //
  // Van en tercera persona, como las del sistema real: este texto acaba
  // impreso en el dictamen. Las dos que se agregaron el 30 nov 2026 también
  // están pendientes de confirmar con el departamento, redacción incluida.

  /// Agotó el recursamiento o se desfasó (artículo 98).
  static const causaAgotoOportunidades =
      'Agotó las oportunidades para acreditar una unidad de aprendizaje';

  /// La de la extensión de tiempo. Confirmado el 30 nov 2026: se queda así.
  static const causaExcedioTiempo =
      'Excedió el tiempo reglamentario para concluir el programa';

  static const causaCargaMinima = 'No cumple con la carga mínima de créditos';

  static const causaReingresoBaja = 'Solicita reingreso después de una baja';

  /// Texto del dictamen: `regular no inscripción p.e. inmediato`.
  ///
  /// El sistema la detecta solo: el último periodo inscrito es más viejo que
  /// el inmediato anterior al actual.
  static const causaNoInscripcion =
      'No se inscribió en el periodo inmediato anterior';

  /// Texto del dictamen: `reinscripción extemporánea`.
  ///
  /// Esta la elige el alumno a mano. Para detectarla hacen falta las fechas
  /// de inicio y fin del periodo como campos, y hoy viven dentro del nombre
  /// ('27/1 (AGO 2026 - ENE 2027)').
  static const causaExtemporanea = 'Se le pasó el plazo de reinscripción';

  /// La que abre el campo de "especifica cuál".
  static const causaOtra = 'Otra';

  /// Las causas, para llenar el desplegable y nada más.
  ///
  /// El orden es solo el que ve el alumno. Nadie la lee por posición: para
  /// referirse a una causa se usa su constante.
  static const causasCosie = <String>[
    causaAgotoOportunidades,
    causaExcedioTiempo,
    causaCargaMinima,
    causaReingresoBaja,
    causaNoInscripcion,
    causaExtemporanea,
    causaOtra,
  ];

  // === Qué lo dejó fuera del reglamento =====================================

  /// El que se prellena cuando llega desde el aviso de una materia desfasada.
  static const motivoReproboMaterias = 'Reprobó unidades de aprendizaje';

  /// El que abre el campo de "especifica cuál".
  static const motivoOtro = 'Otra';

  /// Los motivos, para el desplegable. Igual que [causasCosie]: nadie los lee
  /// por posición.
  ///
  /// TODO(gescolar): confirmar contra el sistema, igual que las causas.
  static const motivosFueraReglamento = <String>[
    motivoReproboMaterias,
    'Problemas de salud',
    'Problemas económicos',
    'Problemas familiares',
    'Trabajo u horario incompatible',
    motivoOtro,
  ];

  static final Map<String, List<String>> _municipiosCache = {};

  /// Los municipios que corresponden a un estado.
  static List<String> municipiosDe(String? estado) {
    if (estado == null) return const <String>[];
    return _municipiosCache.putIfAbsent(estado, () {
      final lista = municipiosPorEstado[estado];
      if (lista != null) {
        return [...lista, 'OTRO'];
      }
      return const <String>[];
    });
  }
}
