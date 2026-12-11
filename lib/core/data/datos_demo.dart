import '../../widgets/status_pill.dart';
import '../models/documento.dart';
import '../models/expediente.dart';
import '../servicios/estatus_alumno.dart';
import '../models/materia.dart';
import '../models/tramite.dart';
import 'catalogos.dart';

/// Datos de ejemplo mientras no hay backend.
///
/// TODO(backend): esto desaparece cuando exista la API.
///
/// **Todo lo que hay aquí es inventado.** Ni el nombre, ni la boleta, ni el
/// domicilio, ni las materias salen de una persona real, y así tiene que
/// seguir: este repo es público y una boleta es un dato que identifica a
/// alguien. Si necesitas probar con tus datos, hazlo en local y no lo
/// commitees.
///
/// Está en un solo archivo a propósito: cuando llegue el servidor, se cambia
/// el origen en un lugar y las pantallas no se enteran.
abstract final class DatosDemo {
  static String periodoActual = '27/1';
  static String periodoLegible = 'Ago 2026 – Ene 2027';

  static String nombreAlumno = 'Ana Martínez';
  static String boleta = '2020670000';
  static String carrera = 'Ing. en Sistemas Computacionales';
  static String grupo = '8CM1';

  // Historial escolar. En el sistema actual el alumno lo teclea otra vez en
  // cada solicitud que lo pide; aquí sale del expediente.
  //
  // Ana ingresó en 21/1 y tuvo una baja temporal en 24/2 a propósito: sin la
  // baja iría en el semestre 13 y ya estaría excedida; con ella va en el 12 de
  // 12, el último, que es el único en que sale el aviso de permanencia. La
  // boleta y la fecha de nacimiento se movieron con el ingreso para que
  // cuadren: la boleta empieza con el año en que entró.
  static String periodoIngresoIpn = '21/1';
  static String ultimoPeriodoInscrito = '26/2';
  static String ultimoNivel = 'NIVEL III';
  static String ultimoGrupo = '8CM1';

  /// Periodos en que estuvo de baja temporal.
  ///
  /// Un periodo de baja no se cursa, así que no cuenta ni para el desfase ni
  /// para la permanencia: el reloj se para.
  /// TODO(backend): sale del historial del alumno.
  static List<String> periodosBajaTemporal = <String>['24/2'];

  /// Con esto se cuentan el desfase y la permanencia. Todo lo que pregunte
  /// "¿cuántos periodos lleva?" tiene que pasar por aquí, o se salta las
  /// bajas.
  static RelojEscolar get reloj => RelojEscolar(
        periodoActual: periodoActual,
        periodosDeBaja: periodosBajaTemporal,
      );

  /// Cuánto le queda para terminar la carrera: duración del plan + 4.
  static Permanencia get permanencia => Permanencia(
        semestreActual: reloj.semestreDesde(periodoIngresoIpn),
        duracionPlan: Catalogos.duracionPlanDe(carrera),
        bajas: reloj.bajasDesde(periodoIngresoIpn),
      );

  // Datos escolares que el dictamen usa para proponerle una causa al alumno.
  // Los captura él mismo en el paso 4 del registro.
  static String tipoCarga = 'POR DEBAJO DE LA MÍNIMA';
  static const provieneDeBaja = false;
  static const cuentaConDictamen = false;

  /// Los datos que de verdad cambian de un periodo a otro.
  ///
  /// El aviso del GESCO actual lo dice él mismo: "reingreso solo actualiza
  /// domicilio, teléfono y seguro social". Por eso la reinscripción no vuelve
  /// a pedir los 49 campos del expediente: enseña estos cinco y pregunta si
  /// siguen igual.
  ///
  /// TODO(backend): inventados. Ninguno sale de una persona real.
  static const fechaNacimiento = '08 / Septiembre / 2002';

  /// Los datos personales que de verdad se revisan en la reinscripción.
  static Map<String, String> _semillaDatosPersonales() => <String, String>{
    'Género': 'Femenino',
    'Estado civil': 'Soltero/a',
    'Teléfono fijo': '000 000 0000',
    'Celular': '000 000 0000',
    '¿Trabajas?': 'No',
  };

  /// Arranca con la semilla y la sobrescribe lo guardado, si hay.
  static Map<String, String> datosPersonales = _semillaDatosPersonales();

  /// Domicilio estructurado. Si el alumno no lo edita, se oculta el formulario.
  static Map<String, String> _semillaDomicilioActual() => <String, String>{
    'Calle': 'Av. Siempre Viva',
    'Colonia': 'Centro',
    'N° ext': '100',
    'N° int': '',
    'C.P.': '98000',
    'Estado': 'Zacatecas',
    'Municipio': 'Zacatecas',
  };

  /// Arranca con la semilla y la sobrescribe lo guardado, si hay.
  static Map<String, String> domicilioActual = _semillaDomicilioActual();

  static Map<String, String> _semillaDatosTutor() => <String, String>{
    'Nombre del tutor': 'Rosa Reyes Luna',
    'Parentesco': 'Madre',
    'Teléfono del tutor': '000 000 0000',
    'Correo del tutor': 'tutor@example.com',
    'Domicilio del tutor': 'Mismo que el alumno',
  };

  /// Arranca con la semilla y la sobrescribe lo guardado, si hay.
  static Map<String, String> datosTutor = _semillaDatosTutor();

  /// Las materias del periodo actual.
  ///
  /// Salen del GE-01, que es donde el alumno las inscribe. Tenerlas aquí es
  /// lo que permite que la baja de materias sea una lista con palomitas en
  /// vez de dos listas que el alumno recaptura a mano.
  static List<Materia> _semillaMateriasInscritas() => <Materia>[
    const Materia(
      id: 'm-1',
      nombre: 'Bases de Datos Avanzadas',
      nivel: 'NIVEL III',
      creditos: 8,
      grupo: '8CM1',
    ),
    const Materia(
      id: 'm-2',
      nombre: 'Ingeniería de Software',
      nivel: 'NIVEL III',
      creditos: 8,
      grupo: '8CM1',
    ),
    const Materia(
      id: 'm-3',
      nombre: 'Redes de Computadoras',
      nivel: 'NIVEL III',
      creditos: 8,
      grupo: '8CM1',
    ),
    const Materia(
      id: 'm-4',
      nombre: 'Métodos Numéricos',
      nivel: 'NIVEL I',
      creditos: 6,
      grupo: '4CM1',
      estado: 'RECURSAMIENTO',
    ),
  ];

  /// Arranca con la semilla y la sobrescribe lo guardado, si hay.
  static List<Materia> materiasInscritas = _semillaMateriasInscritas();

  static int get creditosInscritos =>
      materiasInscritas.fold(0, (suma, m) => suma + m.creditos);

  /// El mínimo de créditos del periodo.
  ///
  /// TODO(gescolar): este número es inventado para poder enseñar el aviso.
  /// El real lo tiene Gestión Escolar y cambia por programa académico; abajo
  /// de él, el alumno necesita oficio de la dirección.
  static const creditosMinimos = 24;

  /// Unidades de aprendizaje reprobadas.
  ///
  /// Es lo único de carácter académico que GESCO sí tiene, porque lo captura
  /// el alumno. Las calificaciones y el kardex viven en el SAES.
  ///
  /// Es `final` y no `const` a propósito: la pantalla de Adeudos agrega y
  /// quita elementos aquí para que el cambio se note de inmediato en el
  /// dictamen, que lee esta misma lista.
  /// TODO(backend): esto se vuelve una llamada a la API.
  ///
  /// Los tres de ejemplo están puestos para ver que el reloj del desfase y la
  /// vuelta son cosas distintas: hay una desfasada que ya recursó, una
  /// desfasada que nunca recursó, y una que va a tiempo aunque la esté
  /// recursando.
  static List<Adeudo> _semillaAdeudos() => <Adeudo>[
    // Tres periodos: desfasada. Además ya gastó su recursamiento.
    const Adeudo(
      unidadAprendizaje: 'Análisis y Diseño de Algoritmos',
      nivel: 'NIVEL II',
      periodoReprobada: '25/2',
      semestreReprobada: '5to',
      estado: 'ETS',
      vuelta: VueltaAdeudo.reprobadaEnRecursamiento,
      periodoRecursada: '26/2',
    ),
    // Tres periodos y nunca la recursó: desfasada igual. El artículo 98 no
    // pregunta si la recursaste.
    const Adeudo(
      unidadAprendizaje: 'Teoría de la Computación',
      nivel: 'NIVEL II',
      periodoReprobada: '25/2',
      semestreReprobada: '5to',
      estado: 'ETS',
    ),
    // Dos periodos: todavía a tiempo, y la está recursando ahorita. Coincide
    // a propósito con una de las materias inscritas, para que se vea el
    // cruce de las dos listas.
    Adeudo(
      unidadAprendizaje: 'Métodos Numéricos',
      nivel: 'NIVEL I',
      periodoReprobada: '26/1',
      semestreReprobada: '4to',
      estado: 'RECURSAMIENTO',
      vuelta: VueltaAdeudo.recursando,
      periodoRecursada: periodoActual,
    ),
  ];

  /// Arranca con la semilla y la sobrescribe lo guardado, si hay.
  static List<Adeudo> adeudos = _semillaAdeudos();

  /// ¿Trae esta materia inscrita como recursamiento en el periodo actual?
  ///
  /// No hay que preguntárselo: ya lo contestó cuando inscribió sus materias
  /// en el GE-01. Cruzar las dos listas es lo que deja avisarle cuando no
  /// cuadran.
  static bool laTraeEnRecursamiento(Adeudo adeudo) => materiasInscritas.any(
        (m) =>
            claveDeMateria(m.nombre) == adeudo.clave &&
            m.estado.toUpperCase().contains('RECURSA'),
      );

  /// Adeudos que dicen no estar recursándose pero aparecen inscritos como
  /// recursamiento este periodo.
  ///
  /// Es un descuadre entre lo que capturó en el expediente y lo que inscribió
  /// en el GE-01. No se corrige solo: se le enseña para que él decida cuál de
  /// los dos está bien.
  static List<Adeudo> get adeudosDescuadrados => adeudos
      .where(
        (a) => a.vuelta == VueltaAdeudo.sinRecursar && laTraeEnRecursamiento(a),
      )
      .toList();

  /// Vuelca al estado en memoria lo que contestó el servicio.
  ///
  /// Las pantallas no le preguntan nada a la red: leen de aquí. Esta es la
  /// única puerta por la que entra lo que viene de fuera, y corre una sola
  /// vez al arrancar, antes de que se pinte nada.
  static void aplicar(EstatusAlumno e) {
    boleta = e.boleta;
    nombreAlumno = e.nombre;
    carrera = e.carrera;
    grupo = e.grupo;
    periodoActual = e.periodoActual;
    periodoLegible = e.periodoLegible;
    periodoIngresoIpn = e.periodoIngreso;
    ultimoPeriodoInscrito = e.ultimoPeriodoInscrito;
    ultimoNivel = e.ultimoNivel;
    ultimoGrupo = e.ultimoGrupo;
    periodosBajaTemporal = List.of(e.periodosBajaTemporal);
    tipoCarga = e.tipoCarga;
    materiasInscritas = List.of(e.materiasInscritas);
    adeudos = List.of(e.adeudos);
  }

  /// Regresa los cinco campos capturables a los datos de ejemplo.
  ///
  /// Es lo que usa el botón de borrar datos guardados. Se reconstruyen desde
  /// las semillas en vez de vaciarse: la demo tiene que volver a arrancar con
  /// las tres materias desfasadas, que son las que enseñan el caso.
  static void restablecer() {
    datosPersonales = _semillaDatosPersonales();
    domicilioActual = _semillaDomicilioActual();
    datosTutor = _semillaDatosTutor();
    materiasInscritas = _semillaMateriasInscritas();
    adeudos = _semillaAdeudos();
  }

  static String get iniciales {
    final partes = nombreAlumno.split(' ');
    if (partes.length < 2) return nombreAlumno.substring(0, 2).toUpperCase();
    return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
  }

  static Expediente get expediente => Expediente(
        actualizadoEl: DateTime(2026, 9, 24, 11, 42),
        adeudos: adeudos,
        secciones: const {
          SeccionExpediente.personales: ResumenSeccion(
            camposLlenos: 21,
            total: 21,
            lineas: [
              ('Nombre', 'Ana Martínez Reyes'),
              ('Domicilio', 'Zacatecas, Zacatecas'),
            ],
          ),
          SeccionExpediente.tutor: ResumenSeccion(
            camposLlenos: 14,
            total: 14,
            lineas: [
              ('Tutor', 'Rosa Reyes Luna'),
              ('Parentesco', 'Madre · Maestra'),
              ('Domicilio', 'Mismo que el alumno'),
            ],
          ),
          SeccionExpediente.generales: ResumenSeccion(
            camposLlenos: 3,
            total: 3,
            lineas: [
              ('¿Trabajas?', 'No'),
              ('Visible al tutor', 'No'),
            ],
          ),
          SeccionExpediente.escolares: ResumenSeccion(
            camposLlenos: 9,
            total: 11,
            lineas: [
              ('Semestre', '8vo · Grupo 8CM1'),
              ('Carga', 'Por debajo de la mínima'),
            ],
          ),
        },
      );

  static List<Tramite> get tramites => [
        Tramite(
          id: 'reins-27-1',
          tipo: TipoTramite.reinscripcion,
          estado: EstadoTramite.conObservaciones,
          periodo: periodoActual,
          creadoEl: DateTime(2026, 9, 24),
          documentos: [
            Documento(
              id: 'donativo',
              nombre: 'Comprobante del donativo',
              estado: EstadoTramite.conObservaciones,
              nombreArchivo: 'donativo_2026.pdf',
              bytes: 860160,
              subidoEl: DateTime(2026, 9, 21),
              revisadoEl: DateTime(2026, 9, 22, 10, 15),
              revisadoPor: 'Gestión Escolar',
              observacion: 'El comprobante está a nombre de otra persona. '
                  'Sube el que tenga tu número de boleta.',
            ),
            Documento(
              id: 'carga-minima',
              nombre: 'Oficio de dirección · carga por debajo de la mínima',
              estado: EstadoTramite.aprobado,
              nombreArchivo: 'oficio_carga.pdf',
              bytes: 420000,
              revisadoEl: DateTime(2026, 9, 19),
            ),
            const Documento(
              id: 'horario-saes',
              nombre: 'Comprobante de horario del SAES',
              estado: EstadoTramite.sinSubir,
            ),
            const Documento(
              id: 'dictamen-ct',
              nombre: 'Dictamen de COSIE del CT',
              estado: EstadoTramite.sinSubir,
              aplica: true,
            ),
            const Documento(
              id: 'baja-temporal',
              nombre: 'Oficio de baja temporal',
              estado: EstadoTramite.noAplica,
              aplica: false,
              porQueNoAplica: 'No provienes de una baja.',
            ),
            const Documento(
              id: 'cambio-pa',
              nombre: 'Documentos de cambio de programa académico',
              estado: EstadoTramite.noAplica,
              aplica: false,
              porQueNoAplica: 'No vienes de otro programa.',
            ),
          ],
        ),
        Tramite(
          id: 'ge01-27-1',
          tipo: TipoTramite.ge01,
          estado: EstadoTramite.enRevision,
          periodo: periodoActual,
          creadoEl: DateTime(2026, 9, 22),
          resumen: '4 materias · 30 créditos',
        ),
        Tramite(
          id: 'baja-26-2',
          tipo: TipoTramite.bajaUnidades,
          estado: EstadoTramite.aprobado,
          periodo: '26/2',
          creadoEl: DateTime(2026, 3, 14),
          resumen: '1 materia dada de baja',
        ),
      ];

  /// Los cinco documentos de COSIE.
  ///
  /// En el GESCO actual son una pestaña propia del menú, desconectada de la
  /// solicitud de dictamen. Aquí son el último paso de esa solicitud, que es
  /// el único lugar donde tienen sentido.
  static List<Documento> get documentosCosie => [
        const Documento(
          id: 'cosie-oficio-consejo',
          nombre: 'Oficio para el consejo',
          estado: EstadoTramite.sinSubir,
        ),
        const Documento(
          id: 'cosie-solicitud',
          nombre: 'Solicitud de dictamen firmada',
          estado: EstadoTramite.sinSubir,
        ),
        Documento(
          id: 'cosie-boleta-global',
          nombre: 'Boleta global',
          estado: EstadoTramite.aprobado,
          nombreArchivo: 'boleta_global.pdf',
          bytes: 310000,
          subidoEl: DateTime(2026, 9, 15),
          revisadoEl: DateTime(2026, 9, 16),
          revisadoPor: 'Gestión Escolar',
        ),
        const Documento(
          id: 'cosie-comprobatorios',
          nombre: 'Documentos comprobatorios',
          estado: EstadoTramite.sinSubir,
        ),
        Documento(
          id: 'cosie-saes',
          nombre: 'Estado general del SAES',
          estado: EstadoTramite.enRevision,
          nombreArchivo: 'estado_saes.pdf',
          bytes: 190000,
          subidoEl: DateTime(2026, 9, 25),
        ),
      ];

  /// Todos los documentos de todos los trámites, para la vista general.
  static List<(Tramite, Documento)> get documentosDeTodosLosTramites => [
        for (final t in tramites)
          for (final d in t.documentos) (t, d),
      ];
}
