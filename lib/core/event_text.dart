import 'bus/sim_event.dart';

/// Turns machine events into the one-liners the player reads, always with a
/// reason when the world provides one ("the press turned on you after...").
class EventText {
  static const Set<String> quiet = {
    EventTypes.weekAdvanced,
    EventTypes.stateLoaded,
  };

  static bool isNotable(SimEvent event) => !quiet.contains(event.type);

  static String describe(SimEvent event) {
    final cause = event.because;
    final suffix = cause == null || cause.isEmpty ? '' : ' - because: $cause';
    switch (event.type) {
      case EventTypes.yearEnded:
        return '${event.n('year').toInt()} ended.$suffix';
      case EventTypes.campaignStarted:
        return 'The campaign has begun.$suffix';
      case EventTypes.electionCalled:
        return 'The country goes to the polls.$suffix';
      case EventTypes.electionHeld:
        final winner = event.str('leadingPartyName');
        return 'Election held. ${winner.isEmpty ? "No clear winner" : "$winner leads"}.$suffix';
      case EventTypes.electionWon:
        return 'You won. Share: ${event.n('share').toStringAsFixed(1)}%.$suffix';
      case EventTypes.electionLost:
        return 'You lost${event.str('rival').isEmpty ? "" : " to ${event.str('rival')}"}.$suffix';
      case EventTypes.billPassed:
        return '${event.str('title')} passed.$suffix';
      case EventTypes.billFailed:
        return '${event.str('title')} was defeated.$suffix';
      case EventTypes.billProposed:
        return '${event.str('title')} was introduced.$suffix';
      case EventTypes.billAmended:
        return '${event.str('title')} was amended.$suffix';
      case EventTypes.budgetPassed:
        return 'The finance act passed.$suffix';
      case EventTypes.scandalExposed:
        return 'Scandal: ${event.str('title')}.$suffix';
      case EventTypes.pressTurned:
        return 'The press turned on you.$suffix';
      case EventTypes.recessionStarted:
        return 'A recession has started.$suffix';
      case EventTypes.recessionEnded:
        return 'The recession is over.$suffix';
      case EventTypes.boomStarted:
        return 'An economic boom is under way.$suffix';
      case EventTypes.budgetCrisis:
        return 'A budget crisis is brewing.$suffix';
      case EventTypes.austerity:
        return 'Austerity measures are biting.$suffix';
      case EventTypes.factionSplit:
        return '${event.str('newPartyName')} split from your party.$suffix';
      case EventTypes.primaryHeld:
        return 'A leadership ballot was held.$suffix';
      case EventTypes.partyLeaderElected:
        return 'You were elected party leader.$suffix';
      case EventTypes.whipIssued:
        return 'The whips are active.$suffix';
      case EventTypes.coalitionFormed:
        return 'A coalition was formed.$suffix';
      case EventTypes.bribeAccepted:
        return 'You took ${event.str('donor')}\'s money.$suffix';
      case EventTypes.bribeRefused:
        return 'You refused an envelope.$suffix';
      case EventTypes.investigationOpened:
        return 'An investigation was opened.$suffix';
      case EventTypes.trialVerdict:
        return event.flag('guilty') ? 'You were convicted.$suffix' : 'You were acquitted.$suffix';
      case EventTypes.imprisoned:
        return 'You were imprisoned.$suffix';
      case EventTypes.releasedFromPrison:
        return 'You were released.$suffix';
      case EventTypes.protestStarted:
        return 'Protests: ${event.str('title')}.$suffix';
      case EventTypes.strikeStarted:
        return 'Strike: ${event.str('title')}.$suffix';
      case EventTypes.riotBrokeOut:
        return 'Riots: ${event.str('title')}.$suffix';
      case EventTypes.terrorAttack:
        return 'Terror attack: ${event.str('title')}.$suffix';
      case EventTypes.disaster:
        return 'Disaster: ${event.str('title')}.$suffix';
      case EventTypes.assassinationAttempted:
        return 'An attempt was made on your life.$suffix';
      case EventTypes.coupAttempted:
        return event.flag('success') ? 'A coup succeeded.$suffix' : 'A coup attempt failed.$suffix';
      case EventTypes.death:
        return 'You died.${event.str('cause').isEmpty ? "" : " Cause: ${event.str('cause')}."}';
      case EventTypes.healthCrisis:
        return 'A health crisis.$suffix';
      case EventTypes.promotionGained:
        return 'Promoted to ${event.str('to')}.$suffix';
      case EventTypes.demoted:
        return 'You were demoted.$suffix';
      case EventTypes.fired:
        return 'You lost your post.$suffix';
      case EventTypes.resigned:
        return 'You resigned.$suffix';
      case EventTypes.relationshipBetrayed:
        return 'Betrayal.${event.str('name').isEmpty ? "" : " ${event.str('name')} sold you out."}';
      case EventTypes.npcDied:
        return '${event.str('name')} died at ${event.n('age').toInt()}.';
      case EventTypes.childBorn:
        return '${event.str('name')} was born.';
      case EventTypes.cronyExposed:
        return 'Cronyism exposed.$suffix';
      case EventTypes.appointed:
        return 'An appointment was made.${event.str('holder').isEmpty ? "" : " ${event.str('holder')}."}';
      case EventTypes.blackmailUsed:
        return 'Blackmail was used on the ${event.str('target')}.$suffix';
      case EventTypes.infoLeaked:
        return 'Information leaked.$suffix';
      case EventTypes.sanctionImposed:
        return '${event.str('name')} imposed sanctions.$suffix';
      case EventTypes.warDeclared:
        return 'War declared on ${event.str('name')}.$suffix';
      case EventTypes.summitHeld:
        return 'A summit was held.$suffix';
      case EventTypes.diplomacyShift:
        return 'Diplomatic shift.$suffix';
      case EventTypes.personPromoted:
        return '${event.str('name')} is now ${event.str('career').toLowerCase()}.';
      case EventTypes.personSetback:
        return '${event.str('name')} was passed over for promotion.';
      case EventTypes.personRetired:
        return '${event.str('name')} left public life.';
      case EventTypes.personDied:
        return '${event.str('name')} died at ${event.n('age').toInt()}.';
      case EventTypes.personMarried:
        return '${event.str('name')} married ${event.str('partner')}.';
      case EventTypes.personLeak:
        return '${event.str('name')} briefed the press.';
      case EventTypes.personUltimatum:
        return '${event.str('name')} demands ${event.str('demand')}.';
      case EventTypes.gossipSpread:
        return event.str('text');
      case EventTypes.campaignFinished:
        return event.flag('won')
            ? 'You won the ${event.str('office')} campaign, ${event.n('wardsWon')} wards.'
            : 'You lost the ${event.str('office')} campaign.';
      case EventTypes.campaignPoll:
        return 'Poll: ${event.n('polling').toStringAsFixed(1)} percent, plus or minus '
            '${event.n('moe').toStringAsFixed(1)}.';
      case EventTypes.hungParliament:
        return 'Hung parliament. You must negotiate to govern.';
      case EventTypes.byElectionCalled:
        return 'A by-election has been called.';
      case EventTypes.leadershipSpill:
        return event.flag('won') ? 'You survived a leadership spill.' : 'You lost a leadership spill.';
      case EventTypes.coalitionFailed:
        return 'Coalition talks failed.';
      case EventTypes.officeAdopted:
        return 'You took up the ${event.str('office')} post.';
      case EventTypes.serviceCollapse:
        return 'City services are failing.';
      case EventTypes.crisisStarted:
        return 'Crisis: ${event.str('title')}.';
      case EventTypes.departmentTargetMet:
        return '${event.str('department')} met its target.';
      case EventTypes.scandalEscalated:
        return 'Scandal stage ${event.n('stage').toInt()}: ${event.str('title')}.';
      case EventTypes.scandalSurvived:
        return 'You survived the ${event.str('title')} affair.';
      case EventTypes.scandalDamaged:
        return 'The ${event.str('title')} affair damaged you.';
      case EventTypes.skillLearned:
        return 'Perk taken: ${event.str('name')}.';
      case EventTypes.achievementUnlocked:
        return 'Achievement: ${event.str('label')}.';
      case EventTypes.gameOver:
        return 'Your political life is over.';
      case EventTypes.spyRecruited:
        return 'A new intelligence asset was recruited.$suffix';
      default:
        return '${event.type}.$suffix';
    }
  }

  /// 0 = background noise, 1 = worth a banner, 2 = stop the world.
  static int importance(SimEvent event) {
    switch (event.type) {
      case EventTypes.death:
      case EventTypes.assassinationAttempted:
      case EventTypes.coupAttempted:
      case EventTypes.imprisoned:
      case EventTypes.electionHeld:
      case EventTypes.gameOver:
      case EventTypes.partyLeaderElected:
        return 2;
      case EventTypes.scandalExposed:
      case EventTypes.billPassed:
      case EventTypes.billFailed:
      case EventTypes.recessionStarted:
      case EventTypes.riotBrokeOut:
      case EventTypes.factionSplit:
      case EventTypes.promotionGained:
      case EventTypes.electionWon:
      case EventTypes.electionLost:
      case EventTypes.relationshipBetrayed:
      case EventTypes.warDeclared:
        return 1;
      default:
        return 0;
    }
  }
}
