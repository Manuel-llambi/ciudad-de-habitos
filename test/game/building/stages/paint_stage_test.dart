import 'package:ciudad_de_habitos/domain/building_stage.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_plot_marked.dart';
import 'package:ciudad_de_habitos/game/building/stages/paint_stage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'spy_canvas.dart';

void main() {
  test('1.1 paintStage(plotMarked) draws exactly paintPlotMarked', () {
    final viaStage = SpyCanvas();
    paintStage(viaStage, BuildingStage.plotMarked);
    final direct = SpyCanvas();
    paintPlotMarked(direct);

    expect(viaStage.calls, hasLength(direct.calls.length));
    for (var i = 0; i < direct.calls.length; i++) {
      final a = viaStage.calls[i], b = direct.calls[i];
      expect(a.method, b.method, reason: 'call $i');
      expect(a.paint?.color, b.paint?.color, reason: 'call $i');
      expect(a.bounds, b.bounds, reason: 'call $i');
    }
  });

  test('1.3 stageTopHeight(plotMarked) is the real drawing height', () {
    final spy = SpyCanvas();
    paintStage(spy, BuildingStage.plotMarked);
    expect(stageTopHeight(BuildingStage.plotMarked), realTopHeight(spy));
    expect(stageTopHeight(BuildingStage.plotMarked), lessThanOrEqualTo(136));
  });

  test('1.1 / 1.3 every stage paints and fits in 136 px', () {
    for (final stage in BuildingStage.values) {
      expect(() => paintStage(SpyCanvas(), stage), returnsNormally);
      expect(stageTopHeight(stage), lessThanOrEqualTo(136), reason: '$stage');
    }
  });
}
