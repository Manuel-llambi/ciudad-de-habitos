import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/domain/reminder_time.dart';
import 'package:ciudad_de_habitos/ui/habit_detail_texts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('drawer texts', () {
    test('the drawer title is "Ver mis edificios"', () {
      expect(drawerTitle, 'Ver mis edificios');
    });

    test('the building count is singular for 1 and plural otherwise', () {
      expect(buildingCountLabel(1), '1 edificio');
      expect(buildingCountLabel(0), '0 edificios');
      expect(buildingCountLabel(4), '4 edificios');
    });

    test('the title row label joins the title and the building count', () {
      expect(drawerTitleSemantics(1), 'Ver mis edificios, 1 edificio');
      expect(drawerTitleSemantics(4), 'Ver mis edificios, 4 edificios');
    });
  });

  group('viewOnMapLabel', () {
    test('the card button says "Ver en el mapa"', () {
      expect(viewOnMapLabel, 'Ver en el mapa');
    });
  });

  group('stageLabel', () {
    test('plotMarked is "Parcela marcada"', () {
      expect(stageLabel(BuildingStage.plotMarked), 'Parcela marcada');
    });

    test('excavation is "Excavación"', () {
      expect(stageLabel(BuildingStage.excavation), 'Excavación');
    });

    test('foundations is "Cimientos"', () {
      expect(stageLabel(BuildingStage.foundations), 'Cimientos');
    });

    test('structure is "Estructura"', () {
      expect(stageLabel(BuildingStage.structure), 'Estructura');
    });

    test('lowerFloors is "Pisos bajos"', () {
      expect(stageLabel(BuildingStage.lowerFloors), 'Pisos bajos');
    });

    test('upperFloors is "Pisos altos"', () {
      expect(stageLabel(BuildingStage.upperFloors), 'Pisos altos');
    });

    test('roofAndGlass is "Techo y vidrios"', () {
      expect(stageLabel(BuildingStage.roofAndGlass), 'Techo y vidrios');
    });

    test('inaugurated is "Inaugurado"', () {
      expect(stageLabel(BuildingStage.inaugurated), 'Inaugurado');
    });
  });

  group('percentLabel', () {
    test('the percent has no space before the % sign', () {
      expect(percentLabel(0), '0%');
      expect(percentLabel(14), '14%');
      expect(percentLabel(29), '29%');
      expect(percentLabel(43), '43%');
      expect(percentLabel(57), '57%');
      expect(percentLabel(71), '71%');
      expect(percentLabel(86), '86%');
    });

    test('a finished building shows "100%"', () {
      expect(percentLabel(100), '100%');
    });
  });

  group('dayProgressLabel', () {
    test('a habit completed today says "cumplido hoy"', () {
      expect(
        dayProgressLabel(3, completedToday: true),
        'Día 3 de 7 · cumplido hoy',
      );
      expect(
        dayProgressLabel(7, completedToday: true),
        'Día 7 de 7 · cumplido hoy',
      );
    });

    test('a habit not completed today says "pendiente hoy"', () {
      expect(
        dayProgressLabel(3, completedToday: false),
        'Día 3 de 7 · pendiente hoy',
      );
      expect(
        dayProgressLabel(0, completedToday: false),
        'Día 0 de 7 · pendiente hoy',
      );
    });
  });

  group('reminderLabel', () {
    test('the reminder is shown in 24 h with two-digit hour and minute', () {
      expect(reminderLabel(ReminderTime(8, 0)), '08:00');
      expect(reminderLabel(ReminderTime(21, 30)), '21:30');
      expect(reminderLabel(ReminderTime(0, 5)), '00:05');
    });
  });

  group('checkTodayLabel', () {
    test(
      'the label wraps the habit name in «» between "Cumplir" and "hoy"',
      () {
        expect(
          checkTodayLabel('Leer 20 minutos'),
          'Cumplir «Leer 20 minutos» hoy',
        );
        expect(checkTodayLabel('Correr'), 'Cumplir «Correr» hoy');
      },
    );

    test('a 60-character name goes in whole, with no ellipsis', () {
      const name =
          'Leer veinte minutos de un libro de historia antes de dormir.';
      expect(name.length, 60);
      expect(
        checkTodayLabel(name),
        'Cumplir «Leer veinte minutos de un libro de historia antes de '
        'dormir.» hoy',
      );
    });
  });
}
