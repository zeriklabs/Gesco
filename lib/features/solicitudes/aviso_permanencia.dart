import 'package:flutter/material.dart';

import '../../core/data/datos_demo.dart';
import '../../core/models/expediente.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/gesco_card.dart';
import 'dictamen_screen.dart';

/// El aviso de permanencia donde el alumno se inscribe: GE-01 y
/// Reinscripción.
///
/// En Inicio ya sale, pero ahí se ve de pasada. Donde de verdad se topa con
/// el problema es al inscribirse, así que aquí se repite. Son dos casos y
/// **ninguno bloquea**: el alumno puede seguir con su inscripción.
///
/// - **Último semestre de los permitidos**: aviso dorado, sin botón. Todavía
///   no hay nada que tramitar.
/// - **Pasado el límite**: alerta con los pasos para sacar el dictamen de
///   extensión de tiempo, y un botón que abre la solicitud con la causa
///   puesta.
class AvisoPermanenciaAlInscribirte extends StatelessWidget {
  const AvisoPermanenciaAlInscribirte({super.key});

  /// Si hay algo que avisar. Sirve para no dejar un hueco cuando no.
  static bool get aplica {
    final p = DatosDemo.permanencia;
    return p.excedido || p.enUltimoSemestre;
  }

  @override
  Widget build(BuildContext context) {
    final p = DatosDemo.permanencia;
    if (p.excedido) return _AlertaLimiteExcedido(permanencia: p);
    if (p.enUltimoSemestre) {
      return BannerAviso(
        tono: TonoAviso.informativo,
        titulo: 'Este es tu último semestre reglamentario',
        mensaje: 'Vas en el semestre ${p.semestreActual} de ${p.limite}. Si '
            'te vas a inscribir al siguiente, vas a necesitar un dictamen de '
            'extensión de tiempo. Por ahora puedes inscribirte normal.',
      );
    }
    return const SizedBox.shrink();
  }
}

/// Ya pasó el límite: qué hacer para sacar el dictamen.
///
/// Explica solo los pasos que viven dentro de la plataforma. Los de afuera
/// no se saben todavía y no se inventan.
class _AlertaLimiteExcedido extends StatelessWidget {
  const _AlertaLimiteExcedido({required this.permanencia});

  final Permanencia permanencia;

  void _abrirDictamen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const DictamenScreen(motivo: MotivoDictamen.tiempoReglamentario),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = permanencia;

    return GescoCard(
      color: AppColors.dangerTint,
      colorBorde: AppColors.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Expanded(
                child: Text(
                  'Necesitas un dictamen de extensión de tiempo',
                  style: AppTypography.titleLarge.copyWith(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.guinda,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Vas en el semestre ${p.semestreActual} y el máximo en '
            '${DatosDemo.carrera} es ${p.limite}: los ${p.duracionPlan} del '
            'plan más los ${Permanencia.semestresExtra} que da el reglamento. '
            'Puedes seguir con tu inscripción, esto no la detiene; pero '
            'necesitas el dictamen.',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13.5,
              color: AppColors.ink,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'LO QUE HACES AQUÍ EN LA PLATAFORMA',
            style: AppTypography.overline.copyWith(
              color: AppColors.guinda,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const _PasoNumerado(
            numero: 1,
            texto: 'Llena la solicitud de dictamen. La causa ya te llega '
                'puesta.',
          ),
          const _PasoNumerado(
            numero: 2,
            texto: 'Sube los cinco documentos de COSIE. Están en el último '
                'paso de esa misma solicitud.',
          ),
          const _PasoNumerado(
            numero: 3,
            texto: 'Cuando te los aprueben, genera el PDF de la solicitud.',
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _abrirDictamen(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.guinda,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Llenar la solicitud de dictamen →'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          // TODO(gescolar): los pasos de fuera de la plataforma —dónde se
          // entrega, fechas límite, si se paga algo— no se saben todavía. No
          // inventarlos: cuando Gestión Escolar los confirme, van aquí como
          // pasos 4 en adelante.
          Text(
            'Lo que sigue fuera de la plataforma (dónde se entrega, fechas '
            'límite y si se paga algo) todavía no está confirmado. Pregúntalo '
            'en Gestión Escolar.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.inkSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PasoNumerado extends StatelessWidget {
  const _PasoNumerado({required this.numero, required this.texto});

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.guinda,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$numero',
              style: AppTypography.pill.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                texto,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.5,
                  color: AppColors.ink,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
