import 'estatus_alumno.dart';
import 'servicio_estatus.dart';

/// El servicio de verdad: el web service de la escuela.
///
/// TODAVÍA NO SE USA. Está aquí para dejar claro por dónde entra y, sobre
/// todo, por dónde **no** debe entrar la llave.
///
/// ## La llave no se escribe aquí
///
/// Ni aquí ni en ningún archivo del repo. Se pasa al compilar:
///
/// ```
/// flutter run --dart-define=GESCO_API_KEY=loquesea
/// ```
///
/// Y se lee con `String.fromEnvironment`, como abajo. Así nunca toca un
/// commit, que es lo único que no se puede deshacer: borrar una llave de un
/// archivo no la saca del historial, y los clones que ya existen se la
/// quedan. Si alguna vez se cuela en un commit, no se borra: se rota.
///
/// ## Esto no alcanza para producción
///
/// GESCO es Flutter web. Todo lo que se compila se le entrega al navegador
/// del alumno, así que una llave que viva en la app —venga de donde venga—
/// se puede sacar desde las herramientas del navegador. `--dart-define`
/// sirve para que no quede en el repo, no para esconderla del usuario.
///
/// Lo que sí lo resuelve es que la llave nunca llegue al cliente: un backend
/// propio que la guarde y que la app le pegue a él. Mientras eso no exista,
/// esta clase se queda sin conectar.
///
/// TODO(backend): implementar cuando haya servidor intermedio. Antes no.
class ServicioEstatusHttp implements ServicioEstatus {
  const ServicioEstatusHttp({this.baseUrl = _baseUrlPorOmision});

  /// La dirección del servicio. También por `--dart-define`, para que el de
  /// pruebas y el de verdad no se confundan.
  static const _baseUrlPorOmision =
      String.fromEnvironment('GESCO_API_URL', defaultValue: '');

  static const _apiKey = String.fromEnvironment('GESCO_API_KEY');

  final String baseUrl;

  /// ¿Se puede siquiera intentar? Sirve para decidir en el arranque si se usa
  /// este o el falso, sin que truene.
  static bool get configurado =>
      _apiKey.isNotEmpty && _baseUrlPorOmision.isNotEmpty;

  @override
  Future<EstatusAlumno> estatusDe(String boleta) async {
    throw const EstatusNoDisponible(
      'El servicio de la escuela todavía no está conectado. Falta el backend '
      'que guarde la llave: desde la app no se puede llamar directo.',
    );
  }
}
