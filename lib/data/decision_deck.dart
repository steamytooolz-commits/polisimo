import '../core/bus/sim_event.dart';
import '../core/decision_card.dart';
import '../core/module.dart';
import '../modules/persona/persona_state.dart';

/// One authored dilemma. Eligibility is a rank window and an optional perk or
/// season tag, so a minister sees different cards than a ward councillor.
class StoryCard {
  final String id;
  final int minRank;
  final int maxRank;
  final String? season;
  final String? perk;

  /// Whether the card is still relevant to this exact state.
  final bool Function(SimContext ctx) eligible;
  final DecisionCard Function(SimContext ctx) build;

  const StoryCard({
    required this.id,
    required this.build,
    this.minRank = 0,
    this.maxRank = 99,
    this.season,
    this.perk,
    this.eligible = _always,
  });

  static bool _always(SimContext ctx) => true;
}

/// The authored deck. Every card is a real trade-off with a cost in another
/// system, and most of them leave a mark on a named person's memory.
final List<StoryCard> storyDeck = [
  StoryCard(
    id: 'expenses',
    minRank: Office.councillor.rank,
    build: (ctx) => DecisionCard(
      id: 'story_expenses',
      module: 'story',
      category: 'politics',
      title: 'The second home question',
      body: 'A researcher has your expenses: four claims for a house you rarely sleep in. The '
          'rules are ambiguous. The newspaper is not.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'repay',
          label: 'Repay it all and apologise',
          hint: 'Costly, clean.',
          outcome: 'You paid back eleven thousand and said the word "mistake" nine times.',
          deltas: {'p.cash': -11000, 'p.integrity': 4, 'p.approval': 1},
          requires: {'cash': 11000},
        ),
        CardOption(
          id: 'defend',
          label: 'Defend every claim',
          hint: 'Saves money, feeds the story.',
          outcome: 'You argued the rules for two weeks. The story outlived the argument.',
          deltas: {'media.heat': 8, 'p.approval': -3, 'party.standing': -2},
          emits: [
            {'type': EventTypes.scandalExposed, 'severity': 12, 'title': 'The second home claims'},
          ],
        ),
        CardOption(
          id: 'staff',
          label: 'Blame the office manager',
          hint: 'Saves you, ruins someone loyal.',
          outcome: 'She resigned on Friday. She had worked for you for nine years.',
          deltas: {'p.integrity': -6, 'p.notoriety': 4},
          emits: [
            {'type': EventTypes.relationshipBetrayed, 'name': 'your office manager'},
          ],
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'picket',
    minRank: Office.partyWorker.rank,
    build: (ctx) => DecisionCard(
      id: 'story_picket',
      module: 'story',
      category: 'politics',
      title: 'The depot is on strike',
      body: 'Two hundred drivers walked out this morning. The union wants you on the picket '
          'line. The party wants you nowhere near it.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'picket',
          label: 'Join the picket',
          hint: 'Union love, party anger.',
          outcome: 'You stood in the rain with a placard and a very cold coffee.',
          deltas: {'party.standing': -5, 'p.fame': 3, 'p.approval': 4},
          emits: [
            {'type': EventTypes.personFavour, 'personId': 'person_union', 'delta': 20},
          ],
        ),
        const CardOption(
          id: 'condemn',
          label: 'Condemn the strike',
          hint: 'Party love, union fury.',
          outcome: 'Your quote ran under the headline "politician tells drivers to get back to work".',
          deltas: {'party.standing': 3, 'p.approval': -3},
          emits: [
            {'type': EventTypes.personThreat, 'personId': 'person_union', 'delta': -20},
          ],
        ),
        const CardOption(
          id: 'mediate',
          label: 'Offer to mediate quietly',
          hint: 'Slow, unglamorous, may work.',
          outcome: 'You spent nine hours in a hotel conference room. It nearly worked.',
          deltas: {'p.stress': 6, 'p.influence': 1, 'p.integrity': 2},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'hospital',
    minRank: Office.councillor.rank,
    maxRank: Office.mp.rank,
    build: (ctx) => DecisionCard(
      id: 'story_hospital',
      module: 'story',
      category: 'life',
      title: 'The ward hospital is closing',
      body: 'The trust says the numbers do not work. Two thousand people have signed a petition '
          'and they are all standing outside your office.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'save',
          label: 'Fight to keep it open',
          hint: 'Approval up, budget down.',
          outcome: 'You campaigned for six weeks. The closure was paused for a year.',
          deltas: {'p.approval': 6, 'p.stress': 7, 'econ.spending': 2},
        ),
        CardOption(
          id: 'accept',
          label: 'Accept the decision',
          hint: 'Pragmatic, painful.',
          outcome: 'You explained the numbers to a hall that did not want them.',
          deltas: {'p.approval': -6, 'p.integrity': 2},
        ),
        CardOption(
          id: 'protest',
          label: 'Turn up at the protest',
          hint: 'Fame up, party embarrassed.',
          outcome: 'You were photographed with a megaphone. It travelled further than you did.',
          deltas: {'p.fame': 5, 'party.standing': -3, 'p.approval': 3},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'donor',
    minRank: Office.councillor.rank,
    build: (ctx) => DecisionCard(
      id: 'story_donor',
      module: 'story',
      category: 'politics',
      title: 'A donation with a date on it',
      body: 'A developer offers your campaign forty thousand. He mentions a planning committee '
          'meeting, then says he is sure you have not seen the plans.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'take',
          label: 'Take the money',
          hint: 'Forty thousand, and an obligation.',
          outcome: 'The cheque cleared. So did the plans.',
          deltas: {'p.cash': 40000, 'patron.cronyism': 6, 'p.integrity': -4},
          emits: [
            {'type': EventTypes.personFavour, 'personId': 'person_donor', 'delta': 25},
            {'type': EventTypes.bribeAccepted, 'donor': 'the developer'},
          ],
        ),
        CardOption(
          id: 'refuse',
          label: 'Refuse, and say why',
          hint: 'Clean, poorer.',
          outcome: 'You sent the cheque back with a letter you knew would be leaked. It was.',
          deltas: {'p.integrity': 5, 'p.approval': 2},
          emits: [
            {'type': EventTypes.personThreat, 'personId': 'person_donor', 'delta': -18},
            {'type': EventTypes.bribeRefused},
          ],
        ),
        CardOption(
          id: 'report',
          label: 'Report him to the standards board',
          hint: 'Brave, and he will fight back.',
          outcome: 'The board opened a case. He hired four lawyers and a private investigator.',
          deltas: {'p.integrity': 7, 'p.stress': 8},
          emits: [
            {'type': EventTypes.personThreat, 'personId': 'person_donor', 'delta': -30},
          ],
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'dossier',
    minRank: Office.mp.rank,
    perk: 'fixer',
    build: (ctx) => DecisionCard(
      id: 'story_dossier',
      module: 'story',
      category: 'politics',
      title: 'A folder arrives without a note',
      body: 'Inside: photographs, a bank statement and a name you recognise. The fixer who sent '
          'it wants nothing. That is the frightening part.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'use',
          label: 'Use it on the minister',
          hint: 'Power, exposure.',
          outcome: 'The minister resigned within the week. Nobody asked how you knew.',
          deltas: {'intel.exposure': 10, 'p.notoriety': 5, 'legacy.score': 3},
          emits: [
            {'type': EventTypes.infoLeaked, 'target': 'the minister'},
            {'type': EventTypes.scandalExposed, 'severity': 18, 'title': 'Minister resigns over bank records'},
          ],
        ),
        const CardOption(
          id: 'return',
          label: 'Return it unopened',
          hint: 'Integrity, and no leverage.',
          outcome: 'You sent it back. The fixer called you "a very unusual man".',
          deltas: {'p.integrity': 5, 'intel.exposure': -2},
        ),
        const CardOption(
          id: 'keep',
          label: 'Keep it in a drawer',
          hint: 'Insurance. It will be found eventually.',
          outcome: 'You put it behind the filing cabinet and did not think about it for a month.',
          deltas: {'intel.assets': 1, 'p.stress': 3},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'mayor_bins',
    minRank: Office.mayor.rank,
    maxRank: Office.mayor.rank,
    build: (ctx) => DecisionCard(
      id: 'story_bins',
      module: 'story',
      category: 'life',
      title: 'The bins have not been collected in three weeks',
      body: 'Your city. Your contractor. Your photograph on the front of the local paper, standing '
          'next to a pile of rubbish.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'pay',
          label: 'Pay the contractor what he wants',
          hint: 'Services recover, budget hit.',
          outcome: 'The bins went out on Tuesday. So did a large part of the roads budget.',
          deltas: {'p.cash': -5000},
          emits: [
            {'type': EventTypes.budgetAllocated, 'service': 'Safety', 'amount': 10},
          ],
        ),
        CardOption(
          id: 'seize',
          label: 'Seize the depot and run it yourself',
          hint: 'Popular, expensive, chaotic.',
          outcome: 'Council staff drove the trucks. Two of them broke down before lunch.',
          deltas: {'econ.spending': 3, 'p.approval': 6, 'p.stress': 8},
        ),
        CardOption(
          id: 'blame',
          label: 'Blame the contractor on camera',
          hint: 'Cheap, and he will talk.',
          outcome: 'He produced a signed variation order with your name on it.',
          deltas: {'media.heat': 6, 'p.integrity': -3},
          emits: [
            {'type': EventTypes.scandalExposed, 'severity': 8, 'title': 'The rubbish contract'},
          ],
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'reshuffle',
    minRank: Office.partyLeader.rank,
    build: (ctx) => DecisionCard(
      id: 'story_reshuffle',
      module: 'story',
      category: 'politics',
      title: 'The reshuffle',
      body: 'You have one big job to give away and three people who believe they were promised it. '
          'Two of them have the votes to hurt you.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'rival',
          label: 'Give it to the rival',
          hint: 'Buys peace, makes him stronger.',
          outcome: 'He took the job and thanked you with a speech about loyalty.',
          deltas: {'party.standing': 4, 'party.discipline': 5},
          emits: [
            {'type': EventTypes.personFavour, 'personId': 'person_rival', 'delta': 25},
          ],
        ),
        CardOption(
          id: 'ally',
          label: 'Give it to your ally',
          hint: 'Loyalty rewarded, rival furious.',
          outcome: 'Your ally got the department. Your rival started counting names.',
          deltas: {'party.standing': -2, 'p.influence': 2},
          emits: [
            {'type': EventTypes.personThreat, 'personId': 'person_rival', 'delta': -20},
          ],
        ),
        const CardOption(
          id: 'delay',
          label: 'Delay the decision',
          hint: 'Nobody happy, nobody gone.',
          outcome: 'You kept the job yourself and said the moment had passed.',
          deltas: {'party.discipline': -3, 'p.stress': 4},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'border',
    minRank: Office.president.rank,
    build: (ctx) => DecisionCard(
      id: 'story_border',
      module: 'story',
      category: 'world',
      title: 'A border incident at dawn',
      body: 'Three soldiers are dead on the eastern line. The officer corps wants a response by '
          'noon. The foreign minister wants a phone call. The country wants someone to blame.',
      expiresTick: ctx.tick + 2,
      options: [
        const CardOption(
          id: 'mobilise',
          label: 'Mobilise the border brigades',
          hint: 'Strength, risk of war.',
          outcome: 'The brigades moved within four hours. So did the other side.',
          deltas: {'sec.coup': 5, 'dip.reputation': -8, 'p.fame': 5},
          emits: [
            {'type': EventTypes.warDeclared, 'name': 'the Karsk Federation'},
          ],
        ),
        const CardOption(
          id: 'talk',
          label: 'Call the other side',
          hint: 'Slow, may look weak.',
          outcome: 'You spent the day on a secure line. The shooting stopped by dusk.',
          deltas: {'dip.reputation': 6, 'p.approval': -2},
          emits: [
            {'type': EventTypes.summitHeld, 'name': 'the eastern line'},
          ],
        ),
        const CardOption(
          id: 'inquiry',
          label: 'Announce an inquiry',
          hint: 'Buys time, angers the army.',
          outcome: 'You appointed a judge. The officer corps read it as an accusation.',
          deltas: {'sec.coup': 8, 'p.approval': 1},
          emits: [
            {'type': EventTypes.crisisStarted, 'title': 'An inquiry into the border deaths'},
          ],
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'family_school',
    minRank: 1,
    build: (ctx) => DecisionCard(
      id: 'story_family_school',
      module: 'story',
      category: 'life',
      title: 'The school called',
      body: 'Your child has stopped going to lessons. The head teacher wants a meeting at three. '
          'You have a vote at three.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'go',
          label: 'Go to the school',
          hint: 'Family first, career cost.',
          outcome: 'You sat in a small chair and listened. The vote passed without you.',
          deltas: {'party.standing': -3, 'p.mental': 6, 'rel.marriage': -5},
        ),
        CardOption(
          id: 'vote',
          label: 'Send your partner and vote',
          hint: 'Career first, and they know it.',
          outcome: 'The vote was won. The head teacher noted who did not come.',
          deltas: {'party.standing': 2, 'rel.marriage': 8, 'p.mental': -4},
        ),
        CardOption(
          id: 'both',
          label: 'Try to do both',
          hint: 'Stress, but maybe.',
          outcome: 'You arrived at the school at four, sweating, and at the chamber at five.',
          deltas: {'p.stress': 10, 'p.health': -2, 'p.mental': 2},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'friend_job',
    minRank: Office.councillor.rank,
    build: (ctx) => DecisionCard(
      id: 'story_friend_job',
      module: 'story',
      category: 'life',
      title: 'An old friend needs a job',
      body: 'He stood outside the count for you in 1998. He has been out of work since March and he '
          'is asking, for the first time, for something.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'hire',
          label: 'Find him a post',
          hint: 'Loyalty, cronyism.',
          outcome: 'He got a job with a body you fund. He is grateful and not very good at it.',
          deltas: {'patron.cronyism': 4, 'p.influence': -1, 'p.mental': 4},
        ),
        CardOption(
          id: 'money',
          label: 'Give him money instead',
          hint: 'Costs two thousand, keeps it clean.',
          outcome: 'He took the envelope and did not call again for a year.',
          deltas: {'p.cash': -2000, 'p.mental': -2},
          requires: {'cash': 2000},
        ),
        CardOption(
          id: 'no',
          label: 'Say no',
          hint: 'Nothing spent, something lost.',
          outcome: 'He said he understood. You both knew he did not.',
          deltas: {'p.mental': -4, 'p.integrity': 1},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'police',
    minRank: Office.mayor.rank,
    maxRank: Office.mayor.rank,
    build: (ctx) => DecisionCard(
      id: 'story_police',
      module: 'story',
      category: 'politics',
      title: 'The chief constable will not go',
      body: 'He has three years left on his contract, a hostile relationship with your office and '
          'a very good lawyer.',
      expiresTick: ctx.tick + 2,
      options: [
        CardOption(
          id: 'payoff',
          label: 'Buy out his contract',
          hint: 'Costs the city, solves the problem.',
          outcome: 'He left with a settlement and a statement about "political interference".',
          deltas: {'patron.cronyism': 3, 'sec.safety': 4, 'p.approval': 2},
        ),
        const CardOption(
          id: 'work',
          label: 'Work with him',
          hint: 'Slow, safer.',
          outcome: 'You met every fortnight. Crime fell by two percent and nobody noticed.',
          deltas: {'sec.safety': 6, 'p.stress': 4, 'p.integrity': 2},
        ),
        const CardOption(
          id: 'attack',
          label: 'Brief against him',
          hint: 'Risky, decisive.',
          outcome: 'The briefings worked. So did his lawyer\'s letter.',
          deltas: {'p.notoriety': 5, 'media.heat': 5},
          emits: [
            {'type': EventTypes.scandalExposed, 'severity': 7, 'title': 'Briefing war at city hall'},
          ],
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'funeral',
    minRank: 1,
    build: (ctx) => DecisionCard(
      id: 'story_funeral',
      module: 'story',
      category: 'politics',
      title: 'A rival has died',
      body: 'He spent twenty years trying to end your career. His family has asked you to speak at '
          'the funeral. The party is watching to see what you say.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'speak',
          label: 'Speak generously',
          hint: 'Respect, some honesty lost.',
          outcome: 'You told the truth about his kindness and skipped the rest. The hall stood.',
          deltas: {'p.approval': 3, 'p.integrity': 3, 'p.mental': -2},
        ),
        CardOption(
          id: 'attend',
          label: 'Attend, say nothing',
          hint: 'Safe.',
          outcome: 'You sat at the back and left before the sandwiches.',
          deltas: {'p.mental': 1},
        ),
        CardOption(
          id: 'skip',
          label: 'Do not go',
          hint: 'No cost today.',
          outcome: 'You worked through the afternoon. The empty chair was noticed.',
          deltas: {'party.standing': -2, 'p.mental': -3},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'press_archive',
    minRank: 2,
    perk: 'media_savvy',
    build: (ctx) => DecisionCard(
      id: 'story_press_archive',
      module: 'story',
      category: 'politics',
      title: 'A journalist wants the archive',
      body: 'She is writing a long piece about your career and has requested every interview you '
          'ever gave. Some of those quotes have not aged well.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'open',
          label: 'Open the whole archive',
          hint: 'Risky, builds trust.',
          outcome: 'She found the 2003 quote about buses. She also found the follow-up apology.',
          deltas: {'media.press': 8, 'p.approval': -1, 'p.integrity': 4},
        ),
        CardOption(
          id: 'select',
          label: 'Give her a curated file',
          hint: 'Safer, and she will know.',
          outcome: 'She used what you gave her and asked, in print, what was missing.',
          deltas: {'media.press': 2, 'p.notoriety': 2},
        ),
        CardOption(
          id: 'refuse',
          label: 'Refuse the request',
          hint: 'Privacy, at a price.',
          outcome: 'She wrote around you. It was worse than being quoted.',
          deltas: {'media.press': -6, 'media.heat': 4},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'dept_cut',
    minRank: Office.minister.rank,
    build: (ctx) => DecisionCard(
      id: 'story_dept_cut',
      module: 'story',
      category: 'politics',
      title: 'The Treasury wants ten percent',
      body: 'Your department has been asked for savings. Your officials have produced a list. Every '
          'line on it closes something somebody loves.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'frontline',
          label: 'Cut the back office',
          hint: 'Unpopular internally, defended publicly.',
          outcome: 'You closed three directorates. The unions called it "efficiency with a body count".',
          deltas: {'econ.spending': -2, 'p.approval': 2, 'party.standing': -2},
        ),
        CardOption(
          id: 'capital',
          label: 'Delay the capital projects',
          hint: 'Nothing visible for five years.',
          outcome: 'The bridges can wait. The photo opportunities cannot.',
          deltas: {'econ.debt': -2, 'p.approval': -2},
        ),
        CardOption(
          id: 'refuse_cut',
          label: 'Refuse to cut',
          hint: 'Popular in the department, dangerous with the Treasury.',
          outcome: 'You told the Chancellor no. He wrote it down.',
          deltas: {'party.standing': 3, 'p.influence': -3, 'p.integrity': 3},
        ),
      ],
    ),
  ),
  StoryCard(
    id: 'hustings',
    minRank: 0,
    season: 'campaign',
    build: (ctx) => DecisionCard(
      id: 'story_hustings',
      module: 'story',
      category: 'politics',
      title: 'A hostile hustings',
      body: 'Four hundred people in a church hall, three candidates, one microphone and a question '
          'about your record that you cannot answer honestly and cannot dodge.',
      expiresTick: ctx.tick + 2,
      options: const [
        CardOption(
          id: 'honest',
          label: 'Answer it honestly',
          hint: 'Costs votes in the room, builds the story.',
          outcome: 'You admitted the mistake. The room went quiet, then asked a better question.',
          deltas: {'p.integrity': 5, 'p.approval': -1, 'campaign.momentum': 3},
        ),
        CardOption(
          id: 'pivot',
          label: 'Pivot to your plan',
          hint: 'Safe, forgettable.',
          outcome: 'You talked about buses for ninety seconds. Nobody remembered it.',
          deltas: {'p.stress': 2},
        ),
        CardOption(
          id: 'attack',
          label: 'Attack the questioner',
          hint: 'Clip gold, and a cost.',
          outcome: 'The clip went viral by midnight. So did the phrase "nasty politician".',
          deltas: {'p.fame': 4, 'media.heat': 6, 'p.notoriety': 3, 'campaign.momentum': 5},
        ),
      ],
    ),
  ),
];
