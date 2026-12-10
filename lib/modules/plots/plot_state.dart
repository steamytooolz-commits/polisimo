/// A plan with a target, agents and a discovery risk.
///
/// The same shape runs for the player and for anyone who wants the player gone.
/// A plot is never one card: it takes weeks, agents can refuse or talk, and the
/// fallout outlives the act.
class Plot {
  final String id;
  final String plotterId;
  final String targetId;
  final String kind; // blackmail, sabotage, murder, framing
  final String motive;
  final List<String> agentIds;
  int step;
  int stepsTotal;
  int risk;
  bool discovered;
  bool done;
  int year;
  String? outcome;

  Plot({
    required this.id,
    required this.plotterId,
    required this.targetId,
    required this.kind,
    required this.motive,
    List<String>? agentIds,
    this.step = 0,
    this.stepsTotal = 4,
    this.risk = 20,
    this.discovered = false,
    this.done = false,
    required this.year,
    this.outcome,
  }) : agentIds = agentIds ?? [];

  String get kindLabel => switch (kind) {
        'blackmail' => 'Blackmail',
        'sabotage' => 'Sabotage',
        'murder' => 'Murder',
        'framing' => 'Framing',
        _ => 'A quiet plan',
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'plotterId': plotterId,
        'targetId': targetId,
        'kind': kind,
        'motive': motive,
        'agentIds': agentIds,
        'step': step,
        'stepsTotal': stepsTotal,
        'risk': risk,
        'discovered': discovered,
        'done': done,
        'year': year,
        'outcome': outcome,
      };

  static Plot fromJson(Map<String, Object?> json) => Plot(
        id: json['id'] as String? ?? '',
        plotterId: json['plotterId'] as String? ?? '',
        targetId: json['targetId'] as String? ?? 'player',
        kind: json['kind'] as String? ?? 'sabotage',
        motive: json['motive'] as String? ?? '',
        agentIds: ((json['agentIds'] as List?) ?? const []).map((e) => e.toString()).toList(),
        step: (json['step'] as num?)?.toInt() ?? 0,
        stepsTotal: (json['stepsTotal'] as num?)?.toInt() ?? 4,
        risk: (json['risk'] as num?)?.toInt() ?? 20,
        discovered: json['discovered'] as bool? ?? false,
        done: json['done'] as bool? ?? false,
        year: (json['year'] as num?)?.toInt() ?? 0,
        outcome: json['outcome'] as String?,
      );
}

class PlotState {
  List<Plot> plots;
  int plotsLanded;
  int plotsFoiled;

  PlotState({List<Plot>? plots, this.plotsLanded = 0, this.plotsFoiled = 0})
      : plots = plots ?? [];

  List<Plot> get active =>
      plots.where((p) => !p.done && !p.discovered).toList();

  List<Plot> get known =>
      plots.where((p) => p.discovered || p.plotterId == 'player').toList();

  List<Plot> get againstPlayer =>
      active.where((p) => p.targetId == 'player').toList();

  Map<String, Object?> toJson() => {
        'plots': plots.map((p) => p.toJson()).toList(),
        'plotsLanded': plotsLanded,
        'plotsFoiled': plotsFoiled,
      };

  static PlotState fromJson(Map<String, Object?> json) => PlotState(
        plots: ((json['plots'] as List?) ?? const [])
            .map((e) => Plot.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        plotsLanded: (json['plotsLanded'] as num?)?.toInt() ?? 0,
        plotsFoiled: (json['plotsFoiled'] as num?)?.toInt() ?? 0,
      );
}
