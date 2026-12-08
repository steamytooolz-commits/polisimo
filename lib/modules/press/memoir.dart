import '../../core/state/game_state.dart';
import '../persona/persona_state.dart';

class Memoir {
  final String title;
  final String author;
  final List<String> chapters;

  const Memoir({required this.title, required this.author, required this.chapters});
}

/// The signature feature: at the end of a run your greatest enemy writes a book
/// about you. Every line is built from the real record - bills, elections,
/// scandals, promises, the year you first crossed them.
Memoir rivalMemoirFrom(GameState state) {
  final rival = state.people.greatestRival;
  final player = state.persona;
  final author = rival?.name ?? 'Margit Hale';
  final years = state.year - 1998;
  final chapters = <String>[];

  chapters.add(
    'I met ${player.name} in 1998, when we were both nobody. I was the one with a plan. '
    '${player.name} was the one with a smile and an ability to remember your children\'s names. '
    'I underestimated that for thirty years.',
  );

  if (rival != null && rival.memory.isNotEmpty) {
    final worst = rival.strongestMemory!;
    chapters.add(
      'In ${worst.year} we stopped pretending. ${worst.text} I wrote it in my diary that night, '
      'because I knew I would need the date.',
    );
  }

  final bills = state.legacy.billsPassed;
  if (bills > 0) {
    chapters.add(
      '$bills bills with ${player.name}\'s name on them. I voted against most of them. Some of '
      'them were right, and I have had to live with that.',
    );
  } else {
    chapters.add(
      'Not one bill. Not one. I spent years preparing for a rival who never legislated, and it '
      'took me a decade to understand that was the strategy.',
    );
  }

  final won = state.legacy.electionsWon;
  final fought = state.legacy.electionsFought;
  if (fought > 0) {
    chapters.add(
      'We fought $fought elections. I won some of them. The history book remembers $won. '
      'That is how it works: the count is memory, the rest is footnotes.',
    );
  }

  final scandals = state.press.archive.where((p) => p.tag == 'scandal').length;
  if (scandals > 0) {
    chapters.add(
      'I never gave a single document to a journalist. I did not have to. ${player.name} kept '
      'handing the story to people who did. $scandals headlines, and not one of them was mine.',
    );
  }

  final coalition = state.campaign.coalitionFormed
      ? 'The coalition was the cleverest thing ${player.name} ever did, and the least popular.'
      : (state.campaign.hungParliament
          ? 'When the parliament hung, I watched ${player.name} learn that arithmetic beats speeches.'
          : 'There was never a coalition. There was never anyone else at the table.');

  chapters.add(coalition);

  final ally = state.people.closestAlly;
  if (ally != null) {
    chapters.add(
      '${ally.name} stayed loyal to the end. I asked ${ally.name} once why. The answer was a '
      'sentence I have thought about for years: "Because he asked me about my father."',
    );
  }

  final lastOffice = player.office.title;
  chapters.add(
    'At the end ${player.name} was ${lastOffice.toLowerCase()}, ${player.age(state.year)} years '
    'old, and still working the room. I was in the room. I watched the room work back.',
  );

  chapters.add(
    'People ask me if I hated ${player.name}. No. Hatred is for equals. What I felt was closer '
    'to envy, and it took me $years years to say so in print.',
  );

  chapters.add(
    'This book is the only place where I win. I have made my peace with that, mostly.',
  );

  return Memoir(
    title: "${player.name}: A Life in Other People's Rooms",
    author: author,
    chapters: chapters,
  );
}

/// The record's own obituary, independent of the epitaph the player is shown.
String obituaryFrom(GameState state) {
  final p = state.persona;
  final parts = <String>[];
  parts.add('${p.name}, ${p.office.title.toLowerCase()}, died in ${state.year} at the age of '
      '${p.age(state.year)}.');
  if (state.legacy.billsPassed > 0) {
    parts.add('Entered public life in 1998 as a ${p.background.toLowerCase()} and passed '
        '${state.legacy.billsPassed} bills.');
  } else {
    parts.add('Entered public life in 1998 as a ${p.background.toLowerCase()} and never passed a '
        'bill, which some of his colleagues regarded as a kind of achievement.');
  }
  if (state.legacy.electionsFought > 0) {
    parts.add('Fought ${state.legacy.electionsFought} elections and won '
        '${state.legacy.electionsWon}.');
  }
  if (state.press.archive.isNotEmpty) {
    parts.add('The archive holds ${state.press.archive.length} headlines about '
        '${p.name.split(' ').first}, ${state.press.friendlyCount} of them kind.');
  }
  if (state.press.openArc != null) {
    parts.add('At the time of death the ${state.press.openArc!.title.toLowerCase()} affair was '
        'still unresolved.');
  }
  parts.add('Survived by ${state.relationships.family.length} members of the immediate family and '
      'a party that never quite replaced ${p.name.split(' ').first}.');
  return parts.join(' ');
}

/// A short label for the top of the memoir screen.
String memoirLabel(Memoir memoir) => '${memoir.title} - by ${memoir.author}';
