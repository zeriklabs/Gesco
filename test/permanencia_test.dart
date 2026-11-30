import 'package:flutter_test/flutter_test.dart';
import 'package:gesco/core/data/catalogos.dart';
import 'package:gesco/core/models/expediente.dart';

void main() {
  group('RelojEscolar', () {
    test('sin bajas cuenta todos los periodos', () {
      const reloj = RelojEscolar(periodoActual: '27/1');
      expect(reloj.periodosDesde('25/2'), 3);
      expect(reloj.semestreDesde('23/1'), 9);
    });

    test('la baja temporal para el reloj del desfase', () {
      const reloj = RelojEscolar(periodoActual: '27/1', periodosDeBaja: ['26/1']);
      expect(reloj.periodosDesde('25/2'), 2);
    });

    test('una baja anterior a la materia no la toca', () {
      const reloj = RelojEscolar(periodoActual: '27/1', periodosDeBaja: ['24/2']);
      expect(reloj.periodosDesde('25/2'), 3);
    });

    test('la baja temporal para el reloj de la permanencia', () {
      const reloj = RelojEscolar(periodoActual: '27/1', periodosDeBaja: ['24/2']);
      expect(reloj.semestreDesde('21/1'), 12);
      expect(reloj.bajasDesde('21/1'), ['24/2']);
    });

    test('una baja repetida cuenta una sola vez', () {
      const reloj = RelojEscolar(
        periodoActual: '27/1',
        periodosDeBaja: ['24/2', '24/2'],
      );
      expect(reloj.semestreDesde('21/1'), 12);
      expect(reloj.bajasDesde('21/1'), ['24/2']);
    });
  });

  group('Desfase con baja temporal', () {
    const adeudo = Adeudo(
      unidadAprendizaje: 'Teoría de la Computación',
      nivel: 'NIVEL II',
      periodoReprobada: '25/2',
    );

    test('sin baja, tres periodos ya es desfase', () {
      expect(adeudo.enDesfase(const RelojEscolar(periodoActual: '27/1')), isTrue);
    });

    test('con una baja en medio todavía va a tiempo', () {
      const reloj = RelojEscolar(periodoActual: '27/1', periodosDeBaja: ['26/1']);
      expect(adeudo.enDesfase(reloj), isFalse);
      expect(adeudo.periodosParaDesfase(reloj), 1);
    });
  });

  group('Permanencia', () {
    test('el límite es la duración del plan más 4', () {
      const p = Permanencia(semestreActual: 9, duracionPlan: 8);
      expect(p.limite, 12);
      expect(p.restantes, 3);
      expect(p.enSemestresExtra, isTrue);
      expect(p.enUltimoSemestre, isFalse);
      expect(p.excedido, isFalse);
    });

    test('en el 12 de 12 es el último, y todavía no se pasa', () {
      const p = Permanencia(semestreActual: 12, duracionPlan: 8);
      expect(p.enUltimoSemestre, isTrue);
      expect(p.excedido, isFalse);
    });

    test('en el 11 todavía no hay aviso', () {
      const p = Permanencia(semestreActual: 11, duracionPlan: 8);
      expect(p.enUltimoSemestre, isFalse);
    });

    test('en el 13 ya se pasó', () {
      const p = Permanencia(semestreActual: 13, duracionPlan: 8);
      expect(p.excedido, isTrue);
      expect(p.enUltimoSemestre, isFalse);
      expect(p.enSemestresExtra, isFalse);
    });

    test('sin duración confirmada no hay límite ni avisos', () {
      const p = Permanencia(semestreActual: 15, duracionPlan: null);
      expect(p.limite, isNull);
      expect(p.excedido, isFalse);
      expect(p.enUltimoSemestre, isFalse);
    });
  });

  group('Catalogos.duracionPlanDe', () {
    test('los planes confirmados duran 8', () {
      for (final c in const [
        'ING. EN INTELIGENCIA ARTIFICIAL',
        'ING. EN SISTEMAS COMPUTACIONALES',
        'ING. EN ALIMENTOS',
        'ING. AMBIENTAL',
        'ING. METALÚRGICA',
      ]) {
        expect(Catalogos.duracionPlanDe(c), 8, reason: c);
      }
    });

    test('no distingue mayúsculas', () {
      expect(Catalogos.duracionPlanDe('Ing. en Sistemas Computacionales'), 8);
    });

    test('Mecatrónica sigue sin confirmar', () {
      expect(Catalogos.duracionPlanDe('ING. MECATRÓNICA'), isNull);
    });
  });
  group('No se inscribió el periodo pasado', () {
    const reloj = RelojEscolar(periodoActual: '27/1');

    test('el anterior a 27/1 es 26/2, y el de 26/2 es 26/1', () {
      expect(reloj.periodoAnterior, '26/2');
      expect(
        const RelojEscolar(periodoActual: '26/2').periodoAnterior,
        '26/1',
      );
    });

    test('si el último inscrito es el anterior, no aplica', () {
      expect(reloj.noSeInscribioAlAnterior('26/2'), isFalse);
    });

    test('si ya está inscrito en el actual, no aplica', () {
      expect(reloj.noSeInscribioAlAnterior('27/1'), isFalse);
    });

    test('si el último inscrito es más viejo, se saltó el anterior', () {
      expect(reloj.noSeInscribioAlAnterior('26/1'), isTrue);
      expect(reloj.noSeInscribioAlAnterior('24/2'), isTrue);
    });

    test('un periodo mal escrito no dispara nada', () {
      expect(reloj.noSeInscribioAlAnterior(''), isFalse);
    });
  });

  group('Catalogos.causasCosie', () {
    const conNombre = [
      Catalogos.causaAgotoOportunidades,
      Catalogos.causaExcedioTiempo,
      Catalogos.causaCargaMinima,
      Catalogos.causaReingresoBaja,
      Catalogos.causaNoInscripcion,
      Catalogos.causaExtemporanea,
      Catalogos.causaOtra,
    ];

    test('cada causa con nombre está en el desplegable, una sola vez', () {
      for (final c in conNombre) {
        expect(
          Catalogos.causasCosie.where((x) => x == c).length,
          1,
          reason: c,
        );
      }
    });

    test('el desplegable no trae causas sin nombre', () {
      expect(Catalogos.causasCosie.toSet(), conNombre.toSet());
    });

    test('la de extensión de tiempo se queda como está', () {
      expect(
        Catalogos.causaExcedioTiempo,
        'Excedió el tiempo reglamentario para concluir el programa',
      );
    });

    test('el motivo que se prellena desde el desfase existe', () {
      expect(
        Catalogos.motivosFueraReglamento,
        contains(Catalogos.motivoReproboMaterias),
      );
      expect(Catalogos.motivosFueraReglamento, contains(Catalogos.motivoOtro));
    });
  });
}
