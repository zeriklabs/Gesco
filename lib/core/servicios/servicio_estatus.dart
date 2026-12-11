import '../data/datos_demo.dart';
import 'estatus_alumno.dart';

/// De dónde salen los datos escolares del alumno.
///
/// Una sola puerta. Hoy la cruza [ServicioEstatusFalso], que devuelve los
/// datos de ejemplo; mañana la va a cruzar el servicio web de la escuela sin
/// que las pantallas se enteren.
///
/// La regla: ninguna pantalla le pega al servicio directo. Todas leen de
/// `DatosDemo`, que es la copia en memoria, y quien la llena es [Servicios].
/// Así no hay veinte lugares esperando una respuesta de red.
abstract interface class ServicioEstatus {
  /// Trae todo lo que la escuela sabe del alumno.
  ///
  /// Avienta [EstatusNoDisponible] si no lo encuentra o no se pudo preguntar.
  Future<EstatusAlumno> estatusDe(String boleta);
}

/// El de mientras: devuelve los datos de ejemplo que ya traía la app.
///
/// No es código desechable. Es lo que deja seguir trabajando sin servidor, y
/// lo que van a usar las pruebas cuando el servicio de verdad exista: una
/// prueba que depende de la red no sirve de prueba.
class ServicioEstatusFalso implements ServicioEstatus {
  const ServicioEstatusFalso();

  @override
  Future<EstatusAlumno> estatusDe(String boleta) async => EstatusAlumno(
        boleta: DatosDemo.boleta,
        nombre: DatosDemo.nombreAlumno,
        carrera: DatosDemo.carrera,
        grupo: DatosDemo.grupo,
        periodoActual: DatosDemo.periodoActual,
        periodoLegible: DatosDemo.periodoLegible,
        periodoIngreso: DatosDemo.periodoIngresoIpn,
        ultimoPeriodoInscrito: DatosDemo.ultimoPeriodoInscrito,
        ultimoNivel: DatosDemo.ultimoNivel,
        ultimoGrupo: DatosDemo.ultimoGrupo,
        periodosBajaTemporal: DatosDemo.periodosBajaTemporal,
        tipoCarga: DatosDemo.tipoCarga,
        materiasInscritas: DatosDemo.materiasInscritas,
        adeudos: DatosDemo.adeudos,
      );
}

/// Quién contesta cuando la app pregunta por los datos del alumno.
///
/// Se cambia en un solo lugar. Mientras no haya servidor, aquí está el falso;
/// cuando lo haya, se pone el de verdad y nada más se toca esta línea.
abstract final class Servicios {
  static ServicioEstatus estatus = const ServicioEstatusFalso();

  /// Para las pruebas: poner un servicio de mentiras y luego dejarlo como
  /// estaba.
  static void usar(ServicioEstatus otro) => estatus = otro;

  static void restablecer() => estatus = const ServicioEstatusFalso();
}
