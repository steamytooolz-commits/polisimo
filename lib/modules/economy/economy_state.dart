/// Macro model. Everything feeds back: bills move taxes and spending, the
/// cycle moves unemployment, unemployment moves unrest and elections.
class EconomyState {
  double gdp;
  double growth;
  double inflation;
  double unemployment;
  double debt;
  double taxRate;
  double spending;
  double interestRate;
  bool inRecession;
  int recessionWeeks;
  bool boom;
  int austerityWeeks;
  List<double> growthHistory;
  List<double> approvalHistory;

  EconomyState({
    this.gdp = 1000,
    this.growth = 2.0,
    this.inflation = 2.5,
    this.unemployment = 6.5,
    this.debt = 55,
    this.taxRate = 38,
    this.spending = 40,
    this.interestRate = 3.0,
    this.inRecession = false,
    this.recessionWeeks = 0,
    this.boom = false,
    this.austerityWeeks = 0,
    List<double>? growthHistory,
    List<double>? approvalHistory,
  })  : growthHistory = growthHistory ?? [2.0],
        approvalHistory = approvalHistory ?? [50];

  /// Misery index: the classic incumbent-killer.
  double get misery => inflation + unemployment;

  /// How much the economy is helping or hurting the government, -1..1.
  double get publicMood {
    final score = 50 - (misery - 9) * 3.2 + growth * 2.4 - (inRecession ? 14 : 0);
    return (score.clamp(0, 100) / 100) * 2 - 1;
  }

  Map<String, Object?> toJson() => {
        'gdp': gdp,
        'growth': growth,
        'inflation': inflation,
        'unemployment': unemployment,
        'debt': debt,
        'taxRate': taxRate,
        'spending': spending,
        'interestRate': interestRate,
        'inRecession': inRecession,
        'recessionWeeks': recessionWeeks,
        'boom': boom,
        'austerityWeeks': austerityWeeks,
        'growthHistory': growthHistory,
        'approvalHistory': approvalHistory,
      };

  static EconomyState fromJson(Map<String, Object?> json) => EconomyState(
        gdp: (json['gdp'] as num?)?.toDouble() ?? 1000,
        growth: (json['growth'] as num?)?.toDouble() ?? 2,
        inflation: (json['inflation'] as num?)?.toDouble() ?? 2.5,
        unemployment: (json['unemployment'] as num?)?.toDouble() ?? 6.5,
        debt: (json['debt'] as num?)?.toDouble() ?? 55,
        taxRate: (json['taxRate'] as num?)?.toDouble() ?? 38,
        spending: (json['spending'] as num?)?.toDouble() ?? 40,
        interestRate: (json['interestRate'] as num?)?.toDouble() ?? 3,
        inRecession: json['inRecession'] as bool? ?? false,
        recessionWeeks: (json['recessionWeeks'] as num?)?.toInt() ?? 0,
        boom: json['boom'] as bool? ?? false,
        austerityWeeks: (json['austerityWeeks'] as num?)?.toInt() ?? 0,
        growthHistory: ((json['growthHistory'] as List?) ?? const [2.0])
            .map((e) => (e as num).toDouble())
            .toList(),
        approvalHistory: ((json['approvalHistory'] as List?) ?? const [50.0])
            .map((e) => (e as num).toDouble())
            .toList(),
      );
}
