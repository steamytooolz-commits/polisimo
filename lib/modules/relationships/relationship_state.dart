/// Roles an NPC can hold in the player's life.
class NpcRoles {
  static const spouse = 'Spouse';
  static const parent = 'Parent';
  static const child = 'Child';
  static const sibling = 'Sibling';
  static const friend = 'Friend';
  static const mentor = 'Mentor';
  static const rival = 'Rival';
  static const enemy = 'Enemy';
  static const aide = 'Aide';
  static const journalist = 'Journalist';
  static const donor = 'Donor';
  static const fixer = 'Fixer';
  static const unionBoss = 'Union boss';
  static const partyBoss = 'Party boss';

  static const family = {spouse, parent, child, sibling};
}

/// A person in the world. NPCs age, drift loyalties, marry into power, betray
/// and die whether or not the player is paying attention.
class Npc {
  final String id;
  String name;
  String role;
  int age;
  bool alive;

  /// 0-100. How likely they are to stand by the player under pressure.
  int loyalty;

  /// 0-100. Personal warmth, separate from political loyalty.
  int affection;

  /// 0-100. How much they can move events on their own.
  int power;

  /// In thousands, for display purposes.
  int wealth;
  String? note;
  String? partyId;
  int lastInteractionTick;

  Npc({
    required this.id,
    required this.name,
    required this.role,
    required this.age,
    this.alive = true,
    this.loyalty = 50,
    this.affection = 50,
    this.power = 20,
    this.wealth = 20,
    this.note,
    this.partyId,
    this.lastInteractionTick = 0,
  });

  bool get isFamily => NpcRoles.family.contains(role);

  bool get isHostile => role == NpcRoles.rival || role == NpcRoles.enemy;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'age': age,
        'alive': alive,
        'loyalty': loyalty,
        'affection': affection,
        'power': power,
        'wealth': wealth,
        'note': note,
        'partyId': partyId,
        'lastInteractionTick': lastInteractionTick,
      };

  static Npc fromJson(Map<String, Object?> json) => Npc(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown',
        role: json['role'] as String? ?? NpcRoles.friend,
        age: (json['age'] as num?)?.toInt() ?? 40,
        alive: json['alive'] as bool? ?? true,
        loyalty: (json['loyalty'] as num?)?.toInt() ?? 50,
        affection: (json['affection'] as num?)?.toInt() ?? 50,
        power: (json['power'] as num?)?.toInt() ?? 20,
        wealth: (json['wealth'] as num?)?.toInt() ?? 20,
        note: json['note'] as String?,
        partyId: json['partyId'] as String?,
        lastInteractionTick: (json['lastInteractionTick'] as num?)?.toInt() ?? 0,
      );
}

class RelationshipState {
  List<Npc> npcs;
  int marriageTension;

  /// Set when a mentor or spouse is caught up in a public scandal.
  String? familyScandal;

  RelationshipState({List<Npc>? npcs, this.marriageTension = 15, this.familyScandal})
      : npcs = npcs ?? [];

  List<Npc> get living => npcs.where((n) => n.alive).toList();

  Npc? byId(String? id) {
    if (id == null) return null;
    for (final n in npcs) {
      if (n.id == id) return n;
    }
    return null;
  }

  Npc? byRole(String role) {
    for (final n in npcs) {
      if (n.alive && n.role == role) return n;
    }
    return null;
  }

  List<Npc> withRole(String role) => npcs.where((n) => n.alive && n.role == role).toList();

  List<Npc> get family => living.where((n) => n.isFamily).toList();

  List<Npc> get allies =>
      living.where((n) => !n.isHostile && (n.loyalty >= 55 || n.affection >= 60)).toList();

  List<Npc> get enemies => living.where((n) => n.isHostile).toList();

  /// Average loyalty of everyone the player can actually call on.
  int get networkStrength {
    final key = living.where((n) => !n.isHostile).toList();
    if (key.isEmpty) return 0;
    return (key.map((n) => n.loyalty).reduce((a, b) => a + b) / key.length).round();
  }

  Map<String, Object?> toJson() => {
        'npcs': npcs.map((n) => n.toJson()).toList(),
        'marriageTension': marriageTension,
        'familyScandal': familyScandal,
      };

  static RelationshipState fromJson(Map<String, Object?> json) => RelationshipState(
        npcs: ((json['npcs'] as List?) ?? const [])
            .map((e) => Npc.fromJson(Map<String, Object?>.from(e as Map)))
            .toList(),
        marriageTension: (json['marriageTension'] as num?)?.toInt() ?? 15,
        familyScandal: json['familyScandal'] as String?,
      );
}
