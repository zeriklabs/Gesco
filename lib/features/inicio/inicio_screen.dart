import 'package:flutter/material.dart';

import '../../core/data/datos_demo.dart';
import '../../core/layout/breakpoints.dart';
import '../../core/layout/secciones.dart';
import '../../core/models/documento.dart';
import '../../core/models/expediente.dart';
import '../../core/models/tramite.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/boton_notificaciones.dart';
import '../../widgets/gesco_card.dart';
import '../../widgets/status_pill.dart';
import '../solicitudes/dictamen_screen.dart';


/// La pantalla que GESCO no tiene.
///
/// Hoy el alumno no tiene dónde ver en qué van sus trámites: la simbología de
/// estatus está como leyenda al pie de cada página de subida, y para saber si
/// le falta algo tiene que entrar a cada sección. Aquí se lo decimos de
/// entrada, y lo que está bloqueado va hasta arriba.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key, required this.onIr});

  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    final expediente = DatosDemo.expediente;
    final tramites = DatosDemo.tramites;
    final bloqueado = _primerBloqueo(tramites);
    final compacto = context.isCompact;

    return ListView(
      padding: EdgeInsets.all(
        compacto ? AppSpacing.gutterMobile : AppSpacing.gutterDesktop,
      ),
      children: [
        if (compacto)
          _PerfilHeaderCard(
            bloqueo: bloqueado,
            onIr: onIr,
          )
        else
          CabeceraPantalla(
            contexto: 'Boleta ${DatosDemo.boleta} · ${DatosDemo.carrera} · '
                '${DatosDemo.grupo}',
            titulo: 'Hola, ${DatosDemo.nombreAlumno.split(' ').first}',
            acciones: [
              BotonNotificaciones(
                bloqueo: bloqueado,
                onIr: onIr,
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.lg),

        _TarjetaAlertaDictamen(expediente: expediente),

        _TarjetaPermanenciaEscolar(onIr: onIr),
        const SizedBox(height: AppSpacing.lg),

        _TarjetaExpediente(expediente: expediente, onIr: onIr),
        const SizedBox(height: AppSpacing.lg),

        if (compacto) ...[
          _BloqueSolicitudes(tramites: tramites, onIr: onIr),
          const SizedBox(height: AppSpacing.lg),
          _BloqueDocumentos(tramites: tramites, onIr: onIr),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _BloqueSolicitudes(tramites: tramites, onIr: onIr),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: _BloqueDocumentos(tramites: tramites, onIr: onIr),
              ),
            ],
          ),
      ],
    );
  }

  /// El primer documento con observaciones, de cualquier trámite.
  (Tramite, Documento)? _primerBloqueo(List<Tramite> tramites) {
    for (final t in tramites) {
      final d = t.documentoBloqueante;
      if (d != null) return (t, d);
    }
    return null;
  }
}

/// Tarjeta de perfil del alumno para la vista móvil con botón de cierre de sesión.
class _PerfilHeaderCard extends StatelessWidget {
  const _PerfilHeaderCard({
    required this.bloqueo,
    required this.onIr,
  });

  final (Tramite, Documento)? bloqueo;
  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    return GescoCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.guinda,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: [
                BoxShadow(
                  color: AppColors.guinda.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              DatosDemo.iniciales,
              style: AppTypography.titleLarge.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.onGuinda,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DatosDemo.nombreAlumno,
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Boleta ${DatosDemo.boleta} · ${DatosDemo.grupo}',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  DatosDemo.carrera,
                  style: AppTypography.hint.copyWith(
                    fontSize: 11.5,
                    color: AppColors.inkSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          BotonNotificaciones(
            bloqueo: bloqueo,
            onIr: onIr,
          ),
        ],
      ),
    );
  }
}

/// La tarjeta guinda con el estado del expediente y sus cuatro pasos.
class _TarjetaExpediente extends StatelessWidget {
  const _TarjetaExpediente({required this.expediente, required this.onIr});

  final Expediente expediente;
  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    final completo = expediente.estaCompleto;

    final chips = [
      for (final seccion in SeccionExpediente.values)
        _ChipPaso(
          seccion: seccion,
          completa: expediente.secciones[seccion]?.completa ?? false,
        ),
    ];

    final encabezado = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'TU EXPEDIENTE',
          style: AppTypography.overline.copyWith(color: AppColors.dorado),
        ),
        const SizedBox(height: 6),
        Text(
          completo ? 'Completo' : 'Te faltan ${expediente.pendientes.length}',
          style: AppTypography.displaySmall.copyWith(
            fontSize: 25,
            color: AppColors.onGuinda,
          ),
        ),
      ],
    );

    return GescoCard(
      color: AppColors.guinda,
      colorBorde: AppColors.guinda,
      onTap: () => onIr(Seccion.expediente),
      child: context.isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: encabezado),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.dorado),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: chips),
              ],
            )
          : Row(
              children: [
                encabezado,
                const SizedBox(width: AppSpacing.lg),
                Container(
                  width: 1,
                  height: 36,
                  color: AppColors.overlayBorderOnGuinda,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: chips,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Revisar →',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.dorado,
                  ),
                ),
              ],
            ),
    );
  }
}

class _ChipPaso extends StatelessWidget {
  const _ChipPaso({required this.seccion, required this.completa});

  final SeccionExpediente seccion;
  final bool completa;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + 2,
        vertical: AppSpacing.xs - 1,
      ),
      decoration: BoxDecoration(
        color: AppColors.overlayOnGuinda,
        borderRadius: BorderRadius.circular(AppRadius.sm + 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            completa ? Icons.check_rounded : Icons.remove_rounded,
            size: 15,
            color: completa
                ? AppColors.successOnGuinda
                : AppColors.onGuindaFaint,
          ),
          const SizedBox(width: AppSpacing.xxs + 2),
          Flexible(
            child: Text(
              seccion.titulo.replaceFirst('Datos ', ''),
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: completa
                    ? AppColors.onGuinda
                    : AppColors.onGuindaMuted,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _BloqueSolicitudes extends StatelessWidget {
  const _BloqueSolicitudes({required this.tramites, required this.onIr});

  final List<Tramite> tramites;
  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    return GescoCard(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TituloBloque(
                texto: 'Mis solicitudes',
              ),
              const SizedBox(height: AppSpacing.xs),
              for (var i = 0; i < tramites.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _FilaTramite(
                  tramite: tramites[i],
                  onTap: () => onIr(Seccion.solicitudes),
                ),
              ],
            ],
          ),
          Positioned(
            top: -2,
            right: -4,
            child: TextButton(
              onPressed: () => onIr(Seccion.solicitudes),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.guinda,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Ver historial →'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaTramite extends StatelessWidget {
  const _FilaTramite({required this.tramite, required this.onTap});

  final Tramite tramite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final compacto = context.isCompact;

    final subtitulo = tramite.resumen ??
        'Generada el ${_fechaCorta(tramite.creadoEl)} · '
            'Periodo ${tramite.periodo}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tramite.estado.fondo == AppColors.danger
                    ? AppColors.dangerTint
                    : tramite.estado.fondo,
                borderRadius: BorderRadius.circular(AppRadius.sm + 1),
              ),
              child: Icon(
                tramite.tipo.icono,
                size: 19,
                color: tramite.estado == EstadoTramite.conObservaciones
                    ? AppColors.guinda
                    : tramite.estado.tinta,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tramite.tipo.titulo,
                    style: AppTypography.bodyLarge.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: AppTypography.bodySmall.copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            StatusPill(tramite.estado, compacta: compacto),
          ],
        ),
      ),
    );
  }
}

String _fechaCorta(DateTime? f) {
  if (f == null) return '—';
  const meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  return '${f.day} ${meses[f.month - 1]}';
}

class _BloqueDocumentos extends StatelessWidget {
  const _BloqueDocumentos({required this.tramites, required this.onIr});

  final List<Tramite> tramites;
  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    final aplicables = [
      for (final t in tramites) ...t.documentosAplicables,
    ];
    final aprobados = aplicables.where((d) => d.estaAprobado).length;

    return GescoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloBloque(
            texto: 'Documentos',
            accion: Text(
              '$aprobados de ${aplicables.length}',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          BarraSegmentos(
            colores: [
              for (final d in aplicables)
                d.estado == EstadoTramite.sinSubir
                    ? AppColors.border
                    : d.estado.fondo == AppColors.danger
                        ? AppColors.danger
                        : d.estado == EstadoTramite.aprobado
                            ? AppColors.success
                            : AppColors.dorado,
            ],
            alto: 8,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final d in aplicables.take(4)) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  StatusDot(d.estado, size: 22),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      d.nombre,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: d.necesitaAccion
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: d.necesitaAccion
                            ? AppColors.ink
                            : AppColors.inkSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xxs),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => onIr(Seccion.solicitudes),
              icon: const Icon(Icons.north_east_rounded, size: 18),
              label: const Text('Ir al trámite que los pide'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppSize.touchTarget),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Los avisos que terminan en un dictamen.
///
/// Son varios a la vez a propósito, porque las dos cosas pueden pasarle al
/// mismo alumno: quedarse sin oportunidades en una materia y quedarse sin
/// tiempo de permanencia. Son dictámenes distintos y los dos lo frenan.
class _TarjetaAlertaDictamen extends StatelessWidget {
  const _TarjetaAlertaDictamen({required this.expediente});

  final Expediente expediente;

  @override
  Widget build(BuildContext context) {
    final desfasadas = expediente.adeudosEnDesfase(DatosDemo.reloj);
    final porDesfasarse =
        expediente.adeudosPorDesfasarse(DatosDemo.reloj);
    final recursando = expediente.adeudosEnRecursamiento;
    final permanencia = DatosDemo.permanencia;

    // Cada aviso va en su propia tarjeta. Antes era un if/else que enseñaba
    // nada más el más grave, y los dos pueden pasar a la vez: te puedes
    // quedar sin oportunidades en una materia **y** sin tiempo de
    // permanencia. Son dos dictámenes distintos, y el alumno se enteraba del
    // segundo hasta que resolvía el primero.
    final avisos = <Widget>[
      if (desfasadas.isNotEmpty) _AvisoDesfase(materias: desfasadas),
      if (permanencia.excedido)
        _AvisoPermanencia(permanencia: permanencia)
      else if (permanencia.enUltimoSemestre)
        _AvisoUltimoSemestre(permanencia: permanencia),
      // Estos dos solo cuando no hay desfase: si ya le toca dictamen por otra
      // materia, un recordatorio más estorba.
      if (desfasadas.isEmpty && porDesfasarse.isNotEmpty)
        _AvisoPorDesfasarse(materias: porDesfasarse)
      else if (desfasadas.isEmpty && recursando.isNotEmpty)
        _AvisoUltimaVuelta(materia: recursando.first),
    ];

    if (avisos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final aviso in avisos)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: aviso,
          ),
      ],
    );
  }
}

/// Una o más materias se pasaron de los dos periodos del artículo 98.
class _AvisoDesfase extends StatelessWidget {
  const _AvisoDesfase({required this.materias});

  final List<Adeudo> materias;

  @override
  Widget build(BuildContext context) {
    final m = materias.first;
    final periodos = m.periodosTranscurridos(DatosDemo.reloj);

    return _TarjetaAviso(
      critica: true,
      icono: Icons.gavel_rounded,
      titulo: 'TE TOCA SOLICITAR DICTAMEN',
      subtitulo: materias.length == 1
          ? m.unidadAprendizaje
          : '${materias.length} materias desfasadas',
      detalle: materias.length == 1
          ? 'La debes desde ${m.periodoReprobada}, hace $periodos periodos. '
              'No puedes deber materias de más de dos periodos atrás, así '
              'que para reinscribirte necesitas el dictamen de la comisión.'
          : 'Las debes desde hace más de dos periodos. No puedes deber '
              'materias tan atrasadas, así que para reinscribirte necesitas '
              'el dictamen de la comisión.',
      insignia: materias.length > 1 ? '${materias.length} materias' : null,
      textoBoton: materias.length == 1
          ? 'Solicitar dictamen por esta materia →'
          : 'Solicitar dictamen por estas materias →',
      motivo: MotivoDictamen.desfase,
    );
  }
}

/// Todavía no se desfasa, pero cae el periodo que entra.
///
/// Este aviso no existía y es el que más sirve: hoy el alumno se entera de
/// que está desfasado cuando ya lo está y no hay nada que hacer. Avisarle un
/// periodo antes es la diferencia entre acreditarla por E.T.S. y acabar
/// armando una solicitud de dictamen.
class _AvisoPorDesfasarse extends StatelessWidget {
  const _AvisoPorDesfasarse({required this.materias});

  final List<Adeudo> materias;

  @override
  Widget build(BuildContext context) {
    final m = materias.first;
    final varias = materias.length > 1;

    return _TarjetaAviso(
      critica: false,
      icono: Icons.hourglass_bottom_rounded,
      titulo: 'ÚLTIMO PERIODO PARA ACREDITARLA',
      subtitulo: varias
          ? '${materias.length} materias'
          : m.unidadAprendizaje,
      detalle: varias
          ? 'Si llegan al periodo que entra sin acreditarse, vas a necesitar '
              'dictamen. Todavía te alcanza para sacarlas por E.T.S.'
          : 'La debes desde ${m.periodoReprobada}. Si llega al periodo que '
              'entra sin acreditarse, vas a necesitar dictamen. Todavía te '
              'alcanza para sacarla por E.T.S.',
    );
  }
}

/// Ya se pasó del límite de permanencia: le toca dictamen.
class _AvisoPermanencia extends StatelessWidget {
  const _AvisoPermanencia({required this.permanencia});

  final Permanencia permanencia;

  @override
  Widget build(BuildContext context) {
    final p = permanencia;

    return _TarjetaAviso(
      critica: true,
      icono: Icons.gavel_rounded,
      titulo: 'TE TOCA DICTAMEN DE EXTENSIÓN DE TIEMPO',
      subtitulo: 'Ya pasaste tus ${p.limite} semestres',
      detalle: 'Vas en el semestre ${p.semestreActual} y el máximo en '
          '${DatosDemo.carrera} es ${p.limite}: los ${p.duracionPlan} del plan '
          'más los ${Permanencia.semestresExtra} que da el reglamento. Para '
          'reinscribirte necesitas que la comisión te dé una extensión de '
          'tiempo.',
      textoBoton: 'Solicitar extensión de tiempo →',
      motivo: MotivoDictamen.tiempoReglamentario,
    );
  }
}

/// Va en el último semestre de los permitidos.
///
/// Solo sale aquí, no antes: los cuatro semestres extra los da el reglamento
/// solo, así que mientras esté dentro de ellos no hay nada que avisarle. Y no
/// lleva botón por lo mismo: todavía no le toca pedir nada, y un botón al
/// dictamen lo mandaría a tramitar algo que no necesita.
class _AvisoUltimoSemestre extends StatelessWidget {
  const _AvisoUltimoSemestre({required this.permanencia});

  final Permanencia permanencia;

  @override
  Widget build(BuildContext context) {
    final p = permanencia;

    return _TarjetaAviso(
      critica: false,
      icono: Icons.schedule_rounded,
      titulo: 'ESTE ES TU ÚLTIMO SEMESTRE',
      subtitulo: 'Vas en el ${p.semestreActual} de ${p.limite}',
      detalle: 'Es el último de los ${Permanencia.semestresExtra} semestres '
          'extra que da el reglamento. Si no terminas en este periodo, para '
          'reinscribirte al siguiente vas a necesitar un dictamen de '
          'extensión de tiempo.',
    );
  }
}

/// Está recursando: todavía no debe nada, pero esta es su última oportunidad.
///
/// No lleva botón a propósito. Todavía no le toca pedir nada, y un botón ahí
/// lo mandaría a tramitar algo que no le corresponde.
class _AvisoUltimaVuelta extends StatelessWidget {
  const _AvisoUltimaVuelta({required this.materia});

  final Adeudo materia;

  @override
  Widget build(BuildContext context) {
    return _TarjetaAviso(
      critica: false,
      icono: Icons.replay_rounded,
      titulo: 'ESTA ES TU ÚLTIMA VUELTA',
      subtitulo: materia.unidadAprendizaje,
      detalle: 'La estás recursando este periodo. Si la acreditas, aquí se '
          'acaba el asunto; si la vuelves a reprobar, el siguiente paso es '
          'solicitar dictamen.',
    );
  }
}

/// La tarjeta de un aviso, con su botón al trámite que le corresponde.
class _TarjetaAviso extends StatelessWidget {
  const _TarjetaAviso({
    required this.critica,
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.detalle,
    this.insignia,
    this.textoBoton,
    this.motivo,
  });

  final bool critica;
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final String detalle;
  final String? insignia;

  /// Sin botón, el aviso es solo informativo.
  final String? textoBoton;
  final MotivoDictamen? motivo;

  /// Abre el dictamen directo, no el menú de Solicitudes.
  ///
  /// Mandarlo al menú era dejarlo en una pantalla con cinco trámites después
  /// de haberle picado a un aviso que decía exactamente cuál necesitaba.
  void _abrirDictamen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DictamenScreen(motivo: motivo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GescoCard(
      color: critica ? AppColors.dangerTint : AppColors.surfaceAlt,
      colorBorde: critica ? AppColors.danger : AppColors.dorado,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: critica ? AppColors.danger : AppColors.dorado,
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, size: 18, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  titulo,
                  style: AppTypography.overline.copyWith(
                    color: critica ? AppColors.guinda : AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (insignia != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.guinda,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    insignia!,
                    style: AppTypography.pill.copyWith(color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitulo,
            style: AppTypography.titleLarge.copyWith(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: critica ? AppColors.guinda : AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detalle,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.5,
              color: critica ? AppColors.ink : AppColors.inkSecondary,
              height: 1.4,
            ),
          ),
          if (textoBoton != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _abrirDictamen(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.guinda,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: Text(textoBoton!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta de tiempo de permanencia en la unidad académica.
///
/// Cuenta semestres cursados: los de baja temporal no entran, y se dice
/// cuáles fueron para que el número no parezca un error.
class _TarjetaPermanenciaEscolar extends StatelessWidget {
  const _TarjetaPermanenciaEscolar({required this.onIr});

  final IrASeccion onIr;

  @override
  Widget build(BuildContext context) {
    final p = DatosDemo.permanencia;
    final limite = p.limite;
    final restantes = p.restantes;
    final excedido = p.excedido;
    final ultimo = p.enUltimoSemestre;

    // Texto, fondo y color de la píldora de la esquina.
    final (String, Color, Color) pildora;
    if (excedido) {
      pildora = ('EXCEDIDO', AppColors.danger, Colors.white);
    } else if (limite == null) {
      pildora = ('Por confirmar', AppColors.surfaceMuted, AppColors.inkSecondary);
    } else if (ultimo) {
      pildora = ('Último semestre', AppColors.dangerTint, AppColors.guinda);
    } else {
      pildora = (
        restantes == 1 ? 'Queda 1 sem.' : 'Quedan $restantes sem.',
        AppColors.surfaceMuted,
        AppColors.inkSecondary,
      );
    }
    final (textoPildora, fondoPildora, colorPildora) = pildora;

    final bajas = p.bajas;
    final notaBajas = bajas.isEmpty
        ? null
        : bajas.length == 1
            ? 'Tu baja temporal de ${bajas.first} no cuenta.'
            : 'Tus bajas temporales (${bajas.join(', ')}) no cuentan.';
    final notaExtra = p.enSemestresExtra
        ? 'Ya pasaste los ${p.duracionPlan} del plan; vas en los '
            '${Permanencia.semestresExtra} extra, que no se piden.'
        : null;

    return GescoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_toggle_off_rounded,
                size: 20,
                color: AppColors.guinda,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Permanencia en la Unidad',
                  style: AppTypography.titleLarge,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: fondoPildora,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Text(
                  textoPildora,
                  style: AppTypography.pill.copyWith(
                    color: colorPildora,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            limite == null
                ? 'Ingreso en periodo ${DatosDemo.periodoIngresoIpn} · '
                    'Semestre ${p.semestreActual} · El límite de '
                    '${DatosDemo.carrera} está por confirmar'
                : 'Ingreso en periodo ${DatosDemo.periodoIngresoIpn} · '
                    'Semestre ${p.semestreActual} de $limite permitidos '
                    '(${p.duracionPlan} del plan + ${Permanencia.semestresExtra})',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (limite != null) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: LinearProgressIndicator(
                value: (p.semestreActual / limite).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: AppColors.borderSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(
                  excedido
                      ? AppColors.danger
                      : ultimo
                          ? AppColors.dorado
                          : AppColors.guinda,
                ),
              ),
            ),
          ],
          for (final nota in [notaExtra, notaBajas])
            if (nota != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                nota,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ],
        ],
      ),
    );
  }
}
