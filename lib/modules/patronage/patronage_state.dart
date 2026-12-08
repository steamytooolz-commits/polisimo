class Appointment {
  final String id;
  String title;
  String category;
  String? holderNpcId;
  String holderName;
  int competence;
  int loyalty;
  int cost;

  Appointment({
    required this.id,
    required this.title,
    required this.category,
    this.holderNpcId,
    this.holderName = 'Vacant',
    this.competence = 50,
    this.loyalty = 50,
    this.cost = 1,
  });

  bool get filled => holderNpcId != null;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'holderNpcId': holderNpcId,
        'holderName': holderName,
        'competence': competence,
        'loyalty': loyalty,
        'cost': cost,
      };

  static Appointment fromJson(Map<String, Object?> json) => Appointment(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Post',
        category: json['category'] as String? ?? 'agency',
        holderNpcId: json['holderNpcId'] as String?,
        holderName: json['holderName'] as String? ?? 'Vacant',
        competence: (json['competence'] as num?)?.toInt() ?? 50,
        loyalty: (json['loyalty'] as num?)?.toInt() ?? 50,
        cost: (json['cost'] as num?)?.toInt() ?? 1,
      );
}

class PatronageState {
  List<Appointment> appointments;

  /// 0-100. Visible nepotism; feeds media and security modules.
  int cronyism;
  int jobsHandedOut;

  PatronageState({
    List<Appointment>? appointments,
    this.cronyism = 5,
    this.jobsHandedOut = 0,
  }) : appointments = appointments ?? [];

  int get totalCost => appointments.fold(0, (sum, a) => sum + (a.filled ? a.cost : 0));

  int get averageCompetence {
    final filled = appointments.where((a) => a.filled).toList();
    if (filled.isEmpty) return 50;
    return (filled.map((a) => a.competence).reduce((a, b) => a + b) / filled.length).round();
  }

  Map<String, Object?> toJson() => {
        'appointments': appointments.map((a) => a.toJson()).toList(),
        'cronyism': cronyism,
        'jobsHandedOut': jobsHandedOut,
      };

  static PatronageState fromJson(Map<String, Object?> json) => PatronageState(
        appointments: ((json['appointments'] as List?) ?? const [])
            .map((e) => Appointment.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        cronyism: (json['cronyism'] as num?)?.toInt() ?? 5,
        jobsHandedOut: (json['jobsHandedOut'] as num?)?.toInt() ?? 0,
      );
}
