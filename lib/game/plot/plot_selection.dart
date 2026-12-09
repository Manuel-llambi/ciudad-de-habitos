import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plot.dart';
import '../habit/habit_providers.dart';
import 'plot_placement.dart';

/// Where the user is in choosing the plot for the habit's building.
sealed class PlotSelectionState {
  const PlotSelectionState();
}

/// No plot on screen.
final class NoPlot extends PlotSelectionState {
  const NoPlot();

  @override
  bool operator ==(Object other) => other is NoPlot;

  @override
  int get hashCode => (NoPlot).hashCode;

  @override
  String toString() => 'NoPlot()';
}

/// A plot is on screen, valid or not, waiting for "Construir acá" or
/// "Cancelar".
final class ChoosingPlot extends PlotSelectionState {
  const ChoosingPlot(this.plot);

  final Plot plot;

  /// Derived from [plot], never stored.
  bool get isValid => isPlotValid(plot);

  @override
  bool operator ==(Object other) => other is ChoosingPlot && other.plot == plot;

  @override
  int get hashCode => Object.hash(ChoosingPlot, plot);

  @override
  String toString() => 'ChoosingPlot($plot)';
}

/// The user confirmed a valid plot. Always valid.
final class ConfirmedPlot extends PlotSelectionState {
  const ConfirmedPlot(this.plot);

  final Plot plot;

  @override
  bool operator ==(Object other) =>
      other is ConfirmedPlot && other.plot == plot;

  @override
  int get hashCode => Object.hash(ConfirmedPlot, plot);

  @override
  String toString() => 'ConfirmedPlot($plot)';
}

/// Owns the selection rules, so neither the scene nor the buttons can
/// skip them.
class PlotSelection extends Notifier<PlotSelectionState> {
  /// Watches the habit so the selection resets to [NoPlot] when the habit
  /// is created; from then on there is nothing left to choose.
  @override
  PlotSelectionState build() {
    ref.watch(habitStoreProvider);
    return const NoPlot();
  }

  /// Shows or moves the plot, valid or not. Ignored once confirmed or once
  /// the habit exists.
  void select(Plot plot) {
    if (state is ConfirmedPlot || ref.read(habitStoreProvider) != null) return;
    state = ChoosingPlot(plot);
  }

  /// Removes the plot on screen. Ignored otherwise.
  void cancel() {
    if (state is ChoosingPlot) state = const NoPlot();
  }

  /// Confirms the plot on screen if it is valid. Ignored otherwise.
  void confirm() {
    final current = state;
    if (current is ChoosingPlot && current.isValid) {
      state = ConfirmedPlot(current.plot);
    }
  }

  /// Goes back from a confirmed plot to choosing that same plot, so the
  /// form can be left without losing it. Ignored otherwise.
  void back() {
    final current = state;
    if (current is ConfirmedPlot) state = ChoosingPlot(current.plot);
  }
}

final plotSelectionProvider =
    NotifierProvider<PlotSelection, PlotSelectionState>(PlotSelection.new);
