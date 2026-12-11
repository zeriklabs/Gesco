/// Un periodo escolar, con la aritmética que el sistema actual hace a mano.
///
/// Los doce textos de dictamen traen el periodo **escrito adentro del
/// párrafo**: "EN EL PERIODO ESCOLAR 27/1", "E.T.S. DE ENERO 2027". Cada
/// semestre alguien tiene que entrar a editar los doce, y si se le pasa uno,
/// el dictamen sale impreso con el periodo del año pasado y nadie se entera
/// hasta que el alumno llega con el papel.
class Periodo {
  const Periodo(this.anio, this.mitad);

  /// Los dos dígitos: 27 en "27/1".
  final int anio;

  /// 1 = agosto–enero · 2 = febrero–julio.
  final int mitad;

  factory Periodo.deTexto(String texto) {
    final partes = texto.split('/');
    return Periodo(
      int.tryParse(partes.first.trim()) ?? 27,
      int.tryParse(partes.last.trim()) ?? 1,
    );
  }

  Periodo get siguiente =>
      mitad == 1 ? Periodo(anio, 2) : Periodo(anio + 1, 1);

  /// El año de calendario en que cae el E.T.S. de enero de este periodo.
  int get anioEtsEnero => mitad == 1 ? 2000 + anio : 2000 + anio + 1;

  int get anioEtsJulio => 2000 + anio;

  @override
  String toString() => '$anio/$mitad';
}

/// Uno de los doce textos que el Consejo imprime en un dictamen.
///
/// Aquí es una **plantilla**: el periodo entra como variable y se resuelve al
/// imprimir. El texto se escribe una vez y vale para siempre.
class TextoDictamen {
  const TextoDictamen({
    required this.id,
    required this.titulo,
    required this.plantilla,
  });

  final String id;

  /// Como lo nombra quien captura: "recursa y avanza carga media (2 p.e.)".
  final String titulo;

  /// El párrafo con variables entre llaves.
  final String plantilla;

  /// Las variables que acepta una plantilla, con lo que significan.
  static const variables = <String, String>{
    '{periodo}': 'El periodo activo, por ejemplo 27/1',
    '{periodo_sig}': 'El que sigue: 27/2',
    '{periodo_sig2}': 'El de después: 28/1',
    '{ets_enero}': 'El E.T.S. de enero con su año',
    '{ets_julio}': 'El E.T.S. de julio con su año',
  };

  /// Cambia las variables por sus valores del periodo activo.
  String resolver(Periodo periodo) {
    final sig = periodo.siguiente;
    final sig2 = sig.siguiente;

    return plantilla
        .replaceAll('{periodo}', periodo.toString())
        .replaceAll('{periodo_sig}', sig.toString())
        .replaceAll('{periodo_sig2}', sig2.toString())
        .replaceAll('{ets_enero}', 'ENERO ${periodo.anioEtsEnero}')
        .replaceAll('{ets_julio}', 'JULIO ${periodo.anioEtsJulio}');
  }

  /// Las variables que de verdad usa este texto.
  List<String> get variablesUsadas =>
      [for (final v in variables.keys) if (plantilla.contains(v)) v];

  TextoDictamen copyWith({String? titulo, String? plantilla}) {
    return TextoDictamen(
      id: id,
      titulo: titulo ?? this.titulo,
      plantilla: plantilla ?? this.plantilla,
    );
  }
}

/// En qué va un alumno dentro del proceso de dictamen.
///
/// [enConsejoGeneral] no es el final del camino de arriba: es una rama. Uno
/// de los doce textos, `cosie cg`, dice *"se manda a la Comisión de Situación
/// Escolar del Consejo General Consultivo"* — o sea, el Consejo Técnico no
/// resuelve el caso, lo pasa hacia arriba. Por eso no existe ningún texto de
/// extensión de tiempo: esa no la resuelve el CT.
enum EtapaPredictamen {
  solicito('Solicitó predictamen'),
  entregoDocumentos('Entregó documentos'),
  dictaminado('Con dictamen'),
  enConsejoGeneral('Se mandó al Consejo General');

  const EtapaPredictamen(this.etiqueta);

  final String etiqueta;
}

/// Un dictamen que ya se emitió.
///
/// Es una cosa con nombre propio y no un par de campos del caso, porque **un
/// alumno puede tener varios**: dos del Consejo Técnico por la misma causa, y
/// de ahí el caso se va al Consejo General.
///
/// Lo importante es [sesion]. Los datos del consejo que firma —número, fecha,
/// presidente, secretario— se copian aquí **al emitirlo** y ya no se vuelven
/// a tocar. Antes se leían de la sesión activa al momento de imprimir, así
/// que reimprimir un dictamen del año pasado lo sacaba firmado por el
/// presidente de hoy y con la fecha de hoy. Es un documento oficial: dice lo
/// que dijo el consejo que lo resolvió, no lo que diga el de ahorita.
class Dictamen {
  const Dictamen({
    required this.periodo,
    required this.textoId,
    required this.sesion,
    this.nota3 = '',
    this.periodosQueCubre = 1,
  });

  /// El periodo escolar en que se emitió, para resolver su texto con las
  /// fechas de entonces y no con las de hoy.
  final Periodo periodo;

  /// Cuál de los doce textos le tocó.
  final String textoId;

  /// La sesión del consejo que lo resolvió, congelada.
  final SesionConsejo sesion;

  /// El texto libre, normalmente la lista de materias.
  final String nota3;

  /// Cuántos periodos escolares cubre: el `(1 p.e.)` / `(2 p.e.)` del título
  /// del texto. **No es el número de dictamen** — ese se cuenta aparte, y
  /// confundirlos era justo el error que tenía la nota 3.
  final int periodosQueCubre;
}

/// Un alumno en el proceso del Consejo Técnico.
class CasoConsejo {
  const CasoConsejo({
    required this.boleta,
    required this.nombre,
    required this.carrera,
    required this.etapa,
    this.documentos = const [],
    this.materiasAdeudadas = const [],
    this.dictamenes = const [],
    this.solicitadoEl,
  });

  final String boleta;
  final String nombre;
  final String carrera;
  final EtapaPredictamen etapa;

  /// Los cinco de COSIE que entregó, por nombre corto.
  final List<String> documentos;

  /// Lo que debe. Sale de su expediente: es lo que el revisor copia a mano en
  /// la nota 3 cada vez.
  final List<String> materiasAdeudadas;

  /// Los dictámenes que ya se le emitieron, del más viejo al más nuevo.
  final List<Dictamen> dictamenes;

  final DateTime? solicitadoEl;

  bool get tieneDictamen => dictamenes.isNotEmpty;

  /// El último que se le emitió, que es el que vale hoy.
  Dictamen? get vigente => dictamenes.isEmpty ? null : dictamenes.last;

  /// Cuántos lleva. Esto —y no los periodos que cubre cada uno— es lo que
  /// hace que un dictamen sea el primero, el segundo o el tercero.
  int get cuantos => dictamenes.length;

  /// La nota 3 armada con lo que el sistema ya sabe, para el dictamen que
  /// está por emitirse.
  ///
  /// Hoy quien captura la escribe a mano, mirando el expediente en otra
  /// pantalla. Las materias ya están en la base.
  ///
  /// El ordinal sale de cuántos dictámenes lleva. Antes salía del `(1 p.e.)`
  /// / `(2 p.e.)` del texto, que es **cuántos periodos cubre** el dictamen:
  /// con eso, un alumno con dos dictámenes de un periodo cada uno salía con
  /// "PRIMER DICTAMEN" las dos veces, impreso.
  String get nota3Sugerida {
    if (materiasAdeudadas.isEmpty) return '';
    final cuales = materiasAdeudadas.join(', ');
    return '${ordinalDictamen(cuantos + 1)} DICTAMEN POR: $cuales.';
  }

  static String ordinalDictamen(int numero) => switch (numero) {
        1 => 'PRIMER',
        2 => 'SEGUNDO',
        3 => 'TERCER',
        4 => 'CUARTO',
        _ => '$numeroº',
      };

  CasoConsejo copyWith({
    EtapaPredictamen? etapa,
    List<Dictamen>? dictamenes,
  }) {
    return CasoConsejo(
      boleta: boleta,
      nombre: nombre,
      carrera: carrera,
      etapa: etapa ?? this.etapa,
      documentos: documentos,
      materiasAdeudadas: materiasAdeudadas,
      dictamenes: dictamenes ?? this.dictamenes,
      solicitadoEl: solicitadoEl,
    );
  }

  /// Agrega un dictamen y deja el caso dictaminado.
  CasoConsejo con(Dictamen dictamen) => copyWith(
        etapa: EtapaPredictamen.dictaminado,
        dictamenes: [...dictamenes, dictamen],
      );

  /// Reemplaza el último dictamen, para cuando se corrige el que se acaba de
  /// emitir en vez de emitir otro.
  CasoConsejo conVigenteCambiado(Dictamen dictamen) => copyWith(
        etapa: EtapaPredictamen.dictaminado,
        dictamenes: [...dictamenes.take(dictamenes.length - 1), dictamen],
      );
}

/// Los datos de la sesión del consejo que se imprimen en cada dictamen.
class SesionConsejo {
  const SesionConsejo({
    required this.numeroConsejo,
    required this.fechaSesion,
    required this.numeroSesion,
    required this.numeroAbreviado,
    required this.presidente,
    required this.secretario,
  });

  final String numeroConsejo;
  final String fechaSesion;
  final String numeroSesion;
  final String numeroAbreviado;
  final String presidente;
  final String secretario;

  SesionConsejo copyWith({
    String? numeroConsejo,
    String? fechaSesion,
    String? numeroSesion,
    String? numeroAbreviado,
    String? presidente,
    String? secretario,
  }) {
    return SesionConsejo(
      numeroConsejo: numeroConsejo ?? this.numeroConsejo,
      fechaSesion: fechaSesion ?? this.fechaSesion,
      numeroSesion: numeroSesion ?? this.numeroSesion,
      numeroAbreviado: numeroAbreviado ?? this.numeroAbreviado,
      presidente: presidente ?? this.presidente,
      secretario: secretario ?? this.secretario,
    );
  }
}
