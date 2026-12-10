/// A simulation event. Modules publish these on the [EventBus] instead of
/// calling each other, which is what makes decisions ripple across systems.
///
/// Kept as a small value type (type + payload) so events are cheap to create,
/// trivially serialisable and easy to assert on in tests.
class SimEvent {
  final String type;
  final int tick;
  final Map<String, Object?> data;

  /// Human readable reason supplied by the emitting module, e.g.
  /// "bill passed with 212 votes". Shown in the "why did that happen" log.
  final String? because;

  const SimEvent(this.type, {this.tick = 0, this.data = const {}, this.because});

  num n(String key) => (data[key] as num?) ?? 0;

  double d(String key) => (data[key] as num?)?.toDouble() ?? 0;

  String str(String key) => '${data[key] ?? ''}';

  bool flag(String key) => data[key] == true;

  SimEvent copyWithTick(int newTick) =>
      SimEvent(type, tick: newTick, data: data, because: because);

  Map<String, Object?> toJson() => {
        'type': type,
        'tick': tick,
        'data': data,
        if (because != null) 'because': because,
      };

  static SimEvent fromJson(Map<String, Object?> json) => SimEvent(
        json['type'] as String? ?? 'Unknown',
        tick: (json['tick'] as num?)?.toInt() ?? 0,
        data: Map<String, Object?>.from(json['data'] as Map? ?? const {}),
        because: json['because'] as String?,
      );

  @override
  String toString() => because == null ? '$type($data)' : '$type($data) because $because';
}

/// Every event name used by the simulation. Central list so modules can
/// subscribe without importing each other.
class EventTypes {
  // Calendar / career
  static const weekAdvanced = 'WeekAdvanced';
  static const yearEnded = 'YearEnded';
  static const campaignStarted = 'CampaignStarted';
  static const electionCalled = 'ElectionCalled';
  static const promotionGained = 'PromotionGained';
  static const demoted = 'Demoted';
  static const fired = 'Fired';
  static const resigned = 'Resigned';
  static const ministerResigned = 'MinisterResigned';
  static const retired = 'Retired';
  static const death = 'Death';
  static const healthCrisis = 'HealthCrisis';

  // Persona / life
  static const broke = 'Broke';
  static const skillLearned = 'SkillLearned';

  // Relationships
  static const relationshipBetrayed = 'RelationshipBetrayed';
  static const marriage = 'Marriage';
  static const childBorn = 'ChildBorn';
  static const npcDied = 'NpcDied';
  static const npcScandal = 'NpcScandal';

  // Parties
  static const primaryHeld = 'PrimaryHeld';
  static const partyLeaderElected = 'PartyLeaderElected';
  static const factionSplit = 'FactionSplit';
  static const whipIssued = 'WhipIssued';
  static const coalitionFormed = 'CoalitionFormed';
  static const dealStruck = 'DealStruck';

  // Elections
  static const electionHeld = 'ElectionHeld';
  static const electionLost = 'ElectionLost';
  static const electionWon = 'ElectionWon';
  static const constituencyWon = 'ConstituencyWon';

  // Legislature
  static const billProposed = 'BillProposed';
  static const billPassed = 'BillPassed';
  static const billFailed = 'BillFailed';
  static const billAmended = 'BillAmended';
  static const clauseBuried = 'ClauseBuried';
  static const voteTraded = 'VoteTraded';
  static const filibuster = 'Filibuster';
  static const budgetPassed = 'BudgetPassed';
  static const voteWon = 'VoteWon';
  static const voteLost = 'VoteLost';

  // Economy
  static const recessionStarted = 'RecessionStarted';
  static const recessionEnded = 'RecessionEnded';
  static const boomStarted = 'BoomStarted';
  static const taxChanged = 'TaxChanged';
  static const budgetCrisis = 'BudgetCrisis';
  static const austerity = 'Austerity';

  // Media
  static const scandalExposed = 'ScandalExposed';
  static const pressTurned = 'PressTurned';
  static const interviewGiven = 'InterviewGiven';
  static const leakPublished = 'LeakPublished';

  // Corruption & law
  static const bribeAccepted = 'BribeAccepted';
  static const bribeRefused = 'BribeRefused';
  static const investigationOpened = 'InvestigationOpened';
  static const trialVerdict = 'TrialVerdict';
  static const imprisoned = 'Imprisoned';
  static const releasedFromPrison = 'ReleasedFromPrison';
  static const pardoned = 'Pardoned';
  static const assetsSeized = 'AssetsSeized';

  // Security
  static const protestStarted = 'ProtestStarted';
  static const strikeStarted = 'StrikeStarted';
  static const riotBrokeOut = 'RiotBrokeOut';
  static const terrorAttack = 'TerrorAttack';
  static const disaster = 'Disaster';
  static const assassinationAttempted = 'AssassinationAttempted';
  static const coupAttempted = 'CoupAttempted';

  // Diplomacy
  static const diplomacyShift = 'DiplomacyShift';
  static const summitHeld = 'SummitHeld';
  static const sanctionImposed = 'SanctionImposed';
  static const warDeclared = 'WarDeclared';

  // Intelligence & patronage
  static const spyRecruited = 'SpyRecruited';
  static const blackmailUsed = 'BlackmailUsed';
  static const infoLeaked = 'InfoLeaked';
  static const appointed = 'Appointed';
  static const cronyExposed = 'CronyExposed';

  // People (life-like NPCs)
  static const personPromoted = 'PersonPromoted';
  static const personSetback = 'PersonSetback';
  static const personRetired = 'PersonRetired';
  static const personIllness = 'PersonIllness';
  static const personDied = 'PersonDied';
  static const personMarried = 'PersonMarried';
  static const personLeak = 'PersonLeak';
  static const personFavour = 'PersonFavour';
  static const personThreat = 'PersonThreat';
  static const personEndorsement = 'PersonEndorsement';
  static const personUltimatum = 'PersonUltimatum';
  static const gossipSpread = 'GossipSpread';

  // Cast, messages and dirt
  static const messageSent = 'MessageSent';
  static const castMarried = 'CastMarried';
  static const castFellOut = 'CastFellOut';
  static const cityChanged = 'CityChanged';
  static const conditionStarted = 'ConditionStarted';
  static const conditionEnded = 'ConditionEnded';
  static const crimeCommitted = 'CrimeCommitted';
  static const crimeArrested = 'CrimeArrested';
  static const crimeTrial = 'CrimeTrial';
  static const plotStarted = 'PlotStarted';
  static const plotExposed = 'PlotExposed';
  static const plotLanded = 'PlotLanded';
  static const scandalResurfaced = 'ScandalResurfaced';
  static const arcStarted = 'ArcStarted';
  static const arcStep = 'ArcStep';
  static const arcFinished = 'ArcFinished';
  static const heirTookOver = 'HeirTookOver';

  // Campaign
  static const campaignEvent = 'CampaignEvent';
  static const campaignPoll = 'CampaignPoll';
  static const campaignSpend = 'CampaignSpend';
  static const campaignFinished = 'CampaignFinished';
  static const opponentMove = 'OpponentMove';
  static const mapChanged = 'MapChanged';
  static const campaignStartRequested = 'CampaignStartRequested';
  static const byElectionCalled = 'ByElectionCalled';
  static const hungParliament = 'HungParliament';
  static const coalitionFailed = 'CoalitionFailed';
  static const leadershipSpill = 'LeadershipSpill';

  // Offices
  static const officeAdopted = 'OfficeAdopted';
  static const officeSeek = 'OfficeSeek';
  static const budgetAllocated = 'BudgetAllocated';
  static const serviceCollapse = 'ServiceCollapse';
  static const departmentTargetMet = 'DepartmentTargetMet';
  static const ministerBlamed = 'MinisterBlamed';
  static const crisisStarted = 'CrisisStarted';
  static const crisisWorsened = 'CrisisWorsened';

  // Press
  static const scandalEscalated = 'ScandalEscalated';
  static const scandalSurvived = 'ScandalSurvived';
  static const scandalDamaged = 'ScandalDamaged';

  // Life sim
  static const yearAdvanced = 'YearAdvanced';
  static const lifeEvent = 'LifeEvent';
  static const lifeStageChanged = 'LifeStageChanged';
  static const politicsStarted = 'PoliticsStarted';
  static const jobChanged = 'JobChanged';
  static const boughtHome = 'BoughtHome';
  static const debtCrisis = 'DebtCrisis';
  static const marriageEnded = 'MarriageEnded';
  static const childGrown = 'ChildGrown';
  static const inheritanceReceived = 'InheritanceReceived';
  static const lifeEnded = 'LifeEnded';
  static const lifeMarriage = 'LifeMarriage';
  static const lifePartner = 'LifePartner';
  static const lifeChild = 'LifeChild';
  static const lifeJob = 'LifeJob';
  static const lifeHome = 'LifeHome';
  static const lifeCar = 'LifeCar';
  static const lifeDivorce = 'LifeDivorce';
  static const lifeAffair = 'LifeAffair';
  static const lifeEducation = 'LifeEducation';
  static const lifeFriend = 'LifeFriend';
  static const lifeHobby = 'LifeHobby';
  static const lifeCrime = 'LifeCrime';
  static const lifePrison = 'LifePrison';
  static const lifeIllness = 'LifeIllness';
  static const lifeMove = 'LifeMove';
  static const lifePolitics = 'LifePolitics';
  static const lifeRetire = 'LifeRetire';
  static const lifeDebt = 'LifeDebt';

  // Meta
  static const stateLoaded = 'StateLoaded';
  static const achievementUnlocked = 'AchievementUnlocked';
  static const gameOver = 'GameOver';
}
