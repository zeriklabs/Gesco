import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expediente.dart';
import '../models/materia.dart';
import 'datos_demo.dart';

/// Guarda en el equipo lo que el alumno captura, para que no se le pierda al
/// recargar la página.
///
/// No es la base de datos. Es el parche de mientras: hoy todo vive en
/// [DatosDemo], que son variables en memoria, así que un F5 borraba el
/// expediente completo y había que recapturarlo para volver a enseñar la
/// demo. Aquí se vuelca a disco lo único que el alumno puede cambiar:
///
/// - sus datos personales, su domicilio y los de su tutor,
/// - las materias que inscribió en el GE-01,
/// - y los adeudos.
///
/// Todo lo demás (catálogos, trámites, documentos, el lado de administración)
/// se queda en memoria a propósito: no se captura, se lee.
///
/// En web esto termina en el `localStorage` del navegador; en Android y iOS,
/// en las preferencias de la app. Es por equipo y por navegador: no sincroniza
/// nada ni sustituye al servidor.
///
/// TODO(backend): cuando exista la API, esto se cambia por las llamadas de
/// verdad. La forma de usarlo no tiene que cambiar: [cargar] al abrir y
/// [guardar] después de cada cambio.
class AlmacenLocal {
  AlmacenLocal._();

  /// La llave. Lleva versión porque si mañana cambian los campos, lo viejo se
  /// descarta solo en vez de leerse mal.
  static const _llave = 'gesco.alumno.v1';

  static SharedPreferences? _prefs;

  /// Se llama una vez, antes de `runApp`.
  ///
  /// Si lo guardado no se puede leer —formato viejo, JSON a medias, el usuario
  /// le movió al localStorage— se descarta y se sigue con los datos de
  /// ejemplo. Nunca tumba el arranque de la app: es preferible abrir con la
  /// demo limpia que no abrir.
  static Future<void> cargar() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final crudo = _prefs?.getString(_llave);
      if (crudo == null || crudo.isEmpty) return;

      final json = jsonDecode(crudo) as Map<String, dynamic>;
      DatosDemo.datosPersonales = _mapa(json['datosPersonales']) ??
          DatosDemo.datosPersonales;
      DatosDemo.domicilioActual = _mapa(json['domicilioActual']) ??
          DatosDemo.domicilioActual;
      DatosDemo.datosTutor =
          _mapa(json['datosTutor']) ?? DatosDemo.datosTutor;

      final materias = json['materiasInscritas'];
      if (materias is List) {
        DatosDemo.materiasInscritas = materias
            .whereType<Map<String, dynamic>>()
            .map(Materia.deJson)
            .toList();
      }

      final adeudos = json['adeudos'];
      if (adeudos is List) {
        DatosDemo.adeudos = adeudos
            .whereType<Map<String, dynamic>>()
            .map(Adeudo.deJson)
            .toList();
      }
    } catch (_) {
      // Lo guardado no sirve. Se tira y la app abre con la semilla.
      await borrar();
    }
  }

  /// Se llama después de cada cambio del alumno.
  ///
  /// No se espera el resultado en las pantallas: guardar es un efecto de lado,
  /// no algo que el alumno tenga que esperar para seguir capturando.
  static Future<void> guardar() async {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.setString(
        _llave,
        jsonEncode({
          'datosPersonales': DatosDemo.datosPersonales,
          'domicilioActual': DatosDemo.domicilioActual,
          'datosTutor': DatosDemo.datosTutor,
          'materiasInscritas':
              DatosDemo.materiasInscritas.map((m) => m.aJson()).toList(),
          'adeudos': DatosDemo.adeudos.map((a) => a.aJson()).toList(),
        }),
      );
    } catch (_) {
      // Si no se pudo guardar, lo capturado sigue en memoria y la sesión
      // continúa normal. Se pierde al recargar, que es como estaba antes.
    }
  }

  /// Borra lo guardado y deja los datos de ejemplo como al principio.
  static Future<void> borrar() async {
    DatosDemo.restablecer();
    try {
      await _prefs?.remove(_llave);
    } catch (_) {
      // Nada que hacer: la memoria ya quedó limpia, que es lo que se ve.
    }
  }

  /// ¿Hay algo guardado de una sesión anterior?
  static bool get hayGuardado => (_prefs?.getString(_llave) ?? '').isNotEmpty;

  static Map<String, String>? _mapa(Object? valor) {
    if (valor is! Map) return null;
    return valor.map((k, v) => MapEntry('$k', '$v'));
  }
}
