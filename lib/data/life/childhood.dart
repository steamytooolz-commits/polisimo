import 'life_event.dart';

/// Ages 0-12: family, first words, school, friends, hobbies and the first
/// lessons about money, safety and who you are.
final List<LifeEventDef> childhoodEvents = [
  e('c_first_word', 'Your first word', 'The whole family is leaning over the cot, waiting. Your mother swears she heard something.', 0, 2, [
    o('Say "mama"', 'The room melts.', 'Your mother cried. Your father pretended he had something in his eye.', {'life.happiness': 4, 'life.smarts': 1}),
    o('Say "no"', 'A first act of defiance.', 'Your father laughed for a week. Your mother started reading parenting books.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Say nothing and stare', 'Make them work for it.', 'They argued about whether you were gifted or deaf. You were neither.', {'life.smarts': 1}),
  ]),
  e('c_first_steps', 'First steps', 'The sofa is behind you. The rug is ahead. Everyone is holding their breath.', 0, 2, [
    o('Walk to your father', 'He is closest.', 'You made it four steps and fell into his arms.', {'life.health': 2, 'life.happiness': 3}),
    o('Let go and run', 'Confidence first.', 'You fell, cried, and tried again. The bruise was a badge.', {'life.health': 1, 'life.happiness': 2}),
  ]),
  e('c_night_terror', 'Something in the dark', 'You wake at two in the morning. The wardrobe has a shape it did not have at bedtime.', 3, 7, [
    o('Call for your mother', 'She will come.', 'She sat on the floor until you slept. You still remember the song.', {'life.happiness': 4}),
    o('Hide under the blanket', 'Handle it yourself.', 'You lay still for an hour. The shape stayed. So did the fear.', {'life.happiness': -3, 'life.smarts': 1}),
    o('Turn on the light', 'Practical.', 'It was a coat. You felt foolish and relieved in equal measure.', {'life.smarts': 2}),
  ]),
  e('c_broken_toy', 'The broken toy', 'Your favourite toy is in two pieces. Nobody saw it happen. Your sibling is nearby, looking innocent.', 3, 9, [
    o('Tell on them', 'Justice, or something like it.', 'Your sibling got told off and did not speak to you for two days.', {'life.happiness': -1, 'life.reputation': 1}),
    o('Try to fix it', 'Glue and hope.', 'It never worked again, but you kept it in a drawer for years.', {'life.smarts': 2}),
    o('Say nothing', 'Keep the peace.', 'You buried the pieces in the garden. The silence cost you something small.', {'life.happiness': -2}),
  ], tags: ['sibling']),
  e('c_new_sibling', 'A new baby', 'Your mother comes home with a small, loud person who takes up all the attention.', 2, 8, [
    o('Love them at once', 'Family is family.', 'You held the baby with both arms and refused to let go.', {'life.happiness': 4, 'life.reputation': 2}),
    o('Be jealous', 'You were here first.', 'You sulked for a month. The baby did not notice.', {'life.happiness': -3}),
    o('Become the helper', 'Useful is a kind of love.', 'You fetched nappies and felt important.', {'life.happiness': 2, 'life.smarts': 1}),
  ], tags: ['sibling']),
  e('c_first_day_school', 'The first day of school', 'A room full of strangers, a peg with your name on it, and a teacher who expects something.', 4, 6, [
    o('Sit at the front', 'Be seen.', 'The teacher learned your name first. You learned to answer fast.', {'life.smarts': 3, 'life.reputation': 1}),
    o('Sit at the back', 'Watch first.', 'You spent the morning reading the room. It was useful.', {'life.smarts': 2, 'life.happiness': -1}),
    o('Cry until your mother stays', 'You are four.', 'She stayed an hour. The other children stared.', {'life.happiness': 2, 'life.reputation': -1}),
  ]),
  e('c_school_play', 'The school play', 'You have one line. The hall is full of parents. Your mouth is dry.', 5, 10, [
    o('Say it loud', 'Own the room.', 'You got a laugh that was meant to be a laugh. Something clicked.', {'life.happiness': 4, 'life.reputation': 2, 'life.fame': 1}),
    o('Say it quietly', 'Get through it.', 'Nobody heard. The play went on.', {'life.happiness': -1}),
    o('Freeze', 'The lights are hot.', 'The teacher whispered the line. You have thought about it since.', {'life.happiness': -3}),
  ]),
  e('c_bully', 'The boy at the gate', 'An older boy takes your bag every afternoon and calls it a joke.', 6, 12, [
    o('Tell a teacher', 'The system, such as it is.', 'The teacher had a word. The boy waited a week, then stopped.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Fight back', 'One bad afternoon.', 'You got a split lip and he got a black eye. He found someone else.', {'life.health': -3, 'life.happiness': 1, 'life.reputation': 2}),
    o('Avoid the gate', 'Walk the long way.', 'You learned every back lane in the neighbourhood.', {'life.smarts': 1, 'life.happiness': -2}),
  ]),
  e('c_best_friend', 'A best friend', 'A new child shares your lunch without being asked and laughs at your worst joke.', 6, 11, [
    o('Make them your best friend', 'This one matters.', 'You were inseparable for years. Some friendships outlast the street.', {'life.happiness': 5}, emits: [{'type': 'LifeFriend', 'name': 'a school friend'}]),
    o('Keep it casual', 'Friends are risky.', 'You stayed friendly but never close. You wondered later what you missed.', {'life.happiness': 1}),
  ]),
  e('c_pocket_money', 'Pocket money', 'Your father puts a coin in your hand and says it is yours to spend or save.', 6, 10, [
    o('Spend it on sweets', 'You are six.', 'The sugar was gone in minutes. The memory lasted longer.', {'life.happiness': 3}),
    o('Save it', 'A first bank account.', 'You kept it in a tin under the bed and counted it every week.', {'life.smarts': 2, 'life.money': 200}),
    o('Buy something for your mother', 'A small kindness.', 'She kept it on the kitchen shelf for twenty years.', {'life.happiness': 4, 'life.reputation': 1}),
  ]),
  e('c_math_test', 'The maths test', 'You did not revise. The paper is on the desk and the first question looks like a foreign language.', 7, 12, [
    o('Guess and move on', 'Survive.', 'You got a mark that surprised nobody.', {'life.grades': -2, 'life.happiness': -1}),
    o('Copy from the child beside you', 'Risky.', 'You got away with it and felt sick for a week.', {'life.grades': 2, 'life.reputation': -2}),
    o('Ask for help afterwards', 'Fix it.', 'The teacher stayed late and explained fractions with apples.', {'life.smarts': 3, 'life.grades': 2}),
  ]),
  e('c_sports_day', 'Sports day', 'The whole school is on the field. You are in the relay and nobody expects much.', 7, 12, [
    o('Train for it', 'Take it seriously.', 'You came second and felt like a champion.', {'life.health': 4, 'life.happiness': 3, 'life.reputation': 1}),
    o('Treat it as a joke', 'Laugh it off.', 'You dropped the baton and made everyone laugh. It stung more than you let on.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Fake an injury', 'Avoid the risk.', 'You sat on the grass with a bag of ice and a book.', {'life.happiness': 1, 'life.health': -1}),
  ]),
  e('c_school_report', 'The school report', 'The envelope is sealed. Your parents read it at the kitchen table with serious faces.', 8, 12, [
    o('Own the bad bits', 'Honesty.', 'Your father nodded slowly. The conversation was shorter than you feared.', {'life.reputation': 2, 'life.happiness': -1}),
    o('Blame the teacher', 'It is never your fault.', 'Your mother believed you. Your father did not.', {'life.happiness': 1, 'life.reputation': -2}),
    o('Hide the envelope', 'Delay the problem.', 'They found it in the bin. The delay made it worse.', {'life.happiness': -3}),
  ]),
  e('c_family_money', 'The bills on the table', 'Your parents are arguing in the kitchen about money. They stop when you come in.', 7, 12, [
    o('Pretend not to hear', 'Let them have their dignity.', 'You went to your room and turned the radio up.', {'life.happiness': -2, 'life.smarts': 1}),
    o('Offer your savings', 'A child should not have to.', 'Your mother hugged you and said no. Your father left the room.', {'life.happiness': 2, 'life.reputation': 2}),
    o('Ask what is wrong', 'Face it.', 'They told you a little. It was enough to understand the shape of worry.', {'life.smarts': 2, 'life.happiness': -1}),
  ], tags: ['poor']),
  e('c_holiday', 'The summer holiday', 'Three weeks with no school and a family that has not agreed on anything.', 6, 12, [
    o('Go to the coast', 'Sea and sand.', 'You swam until your lips were blue and ate chips on the promenade.', {'life.happiness': 5, 'life.money': -400}, requires: {'cash': 400}),
    o('Stay home and read', 'Quiet summer.', 'You read twelve books and became briefly insufferable.', {'life.smarts': 4, 'life.happiness': 2}),
    o('Work odd jobs', 'Earn something.', 'You washed cars and mowed lawns. The money felt enormous.', {'life.money': 300, 'life.smarts': 1, 'life.health': -1}),
  ]),
  e('c_pet', 'A pet', 'A stray cat has decided your garden is home. Your parents have not agreed to anything.', 5, 12, [
    o('Feed it secretly', 'A small conspiracy.', 'The cat moved in. Your father pretended not to notice for a year.', {'life.happiness': 4, 'life.money': -100}),
    o('Ask properly', 'Do it the right way.', 'Your mother said yes if you did the cleaning. You did, for a month.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Leave it alone', 'Not your problem.', 'It found another garden. You looked for it for a week.', {'life.happiness': -1}),
  ]),
  e('c_lying', 'The broken window', 'A football, a window, and a clear line of sight from the kitchen. Your father is already at the door.', 7, 12, [
    o('Admit it', 'Take the punishment.', 'You lost your football for a month and gained something harder to name.', {'life.reputation': 3, 'life.happiness': -2}),
    o('Blame the neighbour', 'A useful lie.', 'It worked. The neighbour\'s son was grounded. You felt small.', {'life.reputation': -3, 'life.happiness': -1}),
    o('Run', 'Delay the inevitable.', 'You stayed out until dark. The window was still broken.', {'life.happiness': -1, 'life.health': 1}),
  ]),
  e('c_reading', 'The library card', 'A librarian hands you a card and says you can take any book you want.', 6, 12, [
    o('Take the biggest book', 'Ambition.', 'You did not finish it, but you carried it everywhere.', {'life.smarts': 3, 'life.happiness': 1}),
    o('Take a story about space', 'Wonder.', 'You read it four times and decided the stars were a place you might go.', {'life.smarts': 2, 'life.happiness': 3}),
    o('Take a book about money', 'Practical.', 'It was boring and useful. You remembered the bit about compound interest.', {'life.smarts': 2, 'life.money': 100}),
  ]),
  e('c_teacher', 'The teacher who saw you', 'A teacher keeps your essay and reads it aloud to the class without saying whose it is.', 8, 12, [
    o('Say it was yours', 'Take the credit.', 'The class looked at you differently. So did you.', {'life.reputation': 3, 'life.happiness': 3, 'life.smarts': 1}),
    o('Stay quiet', 'Let the words speak.', 'The teacher smiled at you. That was enough.', {'life.happiness': 2, 'life.smarts': 2}),
  ]),
  e('c_first_crush', 'A first crush', 'Someone in your class laughs and your stomach does something strange.', 9, 12, [
    o('Tell them', 'Say it.', 'You mumbled it at the bus stop. They said "okay" and nothing changed.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Tell a friend', 'A secret shared.', 'The whole class knew by Friday. You survived.', {'life.happiness': -1, 'life.reputation': -1}),
    o('Say nothing', 'Keep it safe.', 'You watched them from across the playground for a year.', {'life.happiness': -1, 'life.smarts': 1}),
  ]),
  e('c_moving_house', 'Moving house', 'Your parents have packed the kitchen into boxes. The new house is two towns away.', 5, 12, [
    o('Say goodbye properly', 'One last afternoon.', 'You gave your best friend a stone from the garden. They kept it.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Refuse to pack', 'Dig in.', 'You sat on a box until dinner. The house moved anyway.', {'life.happiness': -2}),
    o('Treat it as an adventure', 'New start.', 'You chose the bedroom with the window and made it yours.', {'life.happiness': 3, 'life.smarts': 1}),
  ]),
  e('c_birthday', 'Your birthday', 'There is a cake, a room of relatives, and a present you did not ask for.', 5, 12, [
    o('Thank everyone warmly', 'Good manners.', 'Your grandmother said you had been raised right.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Ask for the receipt', 'Honest, badly timed.', 'The room went quiet. Your mother laughed first.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Share the cake with a friend', 'Better than presents.', 'You ate it on the step and talked about nothing important.', {'life.happiness': 4}),
  ]),
  e('c_chores', 'The chores list', 'Your mother has put a list on the fridge. Your name is at the top.', 7, 12, [
    o('Do them without complaint', 'Reliable.', 'The list got longer, but so did the trust.', {'life.reputation': 2, 'life.happiness': -1}),
    o('Do half and hide', 'A middle path.', 'She noticed. She always noticed.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Negotiate payment', 'A first deal.', 'You got a small weekly rate. It was the start of something.', {'life.money': 150, 'life.smarts': 2}),
  ]),
  e('c_swimming', 'Learning to swim', 'The water is cold and the instructor says everyone can float.', 5, 10, [
    o('Trust the water', 'Let go.', 'You floated. It felt like a secret.', {'life.health': 3, 'life.happiness': 3}),
    o('Cling to the side', 'Slow and safe.', 'You learned eventually, on your own terms.', {'life.health': 1, 'life.happiness': 1}),
    o('Refuse to get in', 'Not today.', 'You sat on the bench. The fear stayed a while.', {'life.happiness': -2}),
  ]),
  e('c_sibling_fight', 'The fight', 'Your sibling has taken something of yours and is not sorry.', 5, 12, [
    o('Take it back', 'Direct action.', 'You got it back and a scratch on your arm.', {'life.health': -1, 'life.happiness': 1}),
    o('Tell your parents', 'The authorities.', 'They sided with your sibling. They usually did.', {'life.happiness': -2, 'life.reputation': 1}),
    o('Let it go', 'Not worth it.', 'You decided some things were not worth the noise.', {'life.happiness': 1, 'life.smarts': 1}),
  ], tags: ['sibling']),
  e('c_illness', 'A week in bed', 'You have a fever and the room keeps moving. Your mother is worried.', 3, 12, [
    o('Rest and drink water', 'Let it pass.', 'You slept for two days and woke up hungry.', {'life.health': 2, 'life.happiness': 1}),
    o('Refuse the medicine', 'It tastes awful.', 'You spat it out. The fever lasted longer.', {'life.health': -3}),
    o('Read under the covers', 'Make the best of it.', 'You read by torchlight and forgot you were ill.', {'life.smarts': 2, 'life.happiness': 2}),
  ]),
  e('c_rich_kid', 'The other children', 'Some classmates have newer shoes and holidays abroad. You notice the difference now.', 8, 12, [
    o('Ask your parents for more', 'It comes out wrong.', 'They said no and looked tired. You felt ashamed of asking.', {'life.happiness': -2}),
    o('Pretend not to care', 'Pride.', 'You stopped mentioning the things you could not have.', {'life.happiness': -1, 'life.smarts': 1}),
    o('Find your own thing', 'Status is not everything.', 'You got very good at something that cost nothing.', {'life.smarts': 2, 'life.happiness': 2}),
  ], tags: ['poor']),
  e('c_family_trip', 'The long car journey', 'Four hours in a small car with your family and one cassette.', 5, 12, [
    o('Count the red cars', 'A private game.', 'You got to 214 and lost count at the service station.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Argue about the music', 'A matter of principle.', 'Your father won. The cassette played again.', {'life.happiness': -1}),
    o('Sleep the whole way', 'Efficient.', 'You arrived rested and missed the argument.', {'life.health': 1, 'life.happiness': 1}),
  ]),
  e('c_first_money', 'The first note', 'A relative gives you a ten-pound note and says not to waste it.', 7, 12, [
    o('Buy a book', 'An investment.', 'You read it until the spine cracked.', {'life.smarts': 2, 'life.money': -100}),
    o('Save it', 'A habit starts.', 'You put it with the rest and felt richer than you were.', {'life.money': 100, 'life.smarts': 1}),
    o('Buy a gift for your sibling', 'A surprise.', 'They were suspicious, then delighted.', {'life.happiness': 3, 'life.reputation': 1}),
  ]),
  e('c_school_dinner', 'School dinners', 'The queue smells of boiled cabbage and the dinner lady knows your name.', 5, 11, [
    o('Eat everything', 'No waste.', 'You learned to eat what was put in front of you.', {'life.health': 1, 'life.happiness': -1}),
    o('Trade your pudding', 'A market.', 'You built a small economy around chocolate sponge.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Skip lunch', 'Save the money.', 'You were hungry all afternoon and could not concentrate.', {'life.health': -2, 'life.grades': -1}),
  ]),
  e('c_hobby', 'A hobby', 'A neighbour offers to teach you something after school. It will take years to be good.', 7, 12, [
    o('Music', 'Practice every day.', 'You were terrible for a year, then suddenly not.', {'life.smarts': 2, 'life.happiness': 3}, emits: [{'type': 'LifeHobby', 'name': 'music'}]),
    o('Sport', 'Train with the team.', 'You got fit and found a second family.', {'life.health': 4, 'life.happiness': 2}, emits: [{'type': 'LifeHobby', 'name': 'sport'}]),
    o('Chess', 'Learn to think ahead.', 'You started beating adults and enjoying the silence.', {'life.smarts': 4}, emits: [{'type': 'LifeHobby', 'name': 'chess'}]),
  ]),
  e('c_shop', 'The corner shop', 'You are sent for bread and given a little extra for sweets.', 6, 12, [
    o('Buy the sweets', 'You are only young once.', 'You ate them on the way home and hid the wrappers.', {'life.happiness': 2, 'life.health': -1}),
    o('Keep the change', 'A first secret.', 'You saved it in a jar. It added up.', {'life.money': 100, 'life.smarts': 1}),
    o('Give the change back', 'Honest.', 'Your mother looked at you for a moment and said nothing.', {'life.reputation': 2, 'life.happiness': 1}),
  ]),
  e('c_bad_dream', 'The same dream', 'You keep dreaming about a door at the end of a corridor. You never open it.', 6, 12, [
    o('Tell your father', 'Say it out loud.', 'He listened without laughing and the dream lost some power.', {'life.happiness': 3}),
    o('Draw it', 'Put it on paper.', 'The drawing was strange and good. You kept it.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Ignore it', 'It is only a dream.', 'It came back for years, quieter each time.', {'life.happiness': -1}),
  ]),
  e('c_school_trip', 'The museum trip', 'A coach, a packed lunch and a room full of things older than your country.', 7, 12, [
    o('Read every label', 'Take it seriously.', 'You found one object that changed how you thought about time.', {'life.smarts': 3}),
    o('Mess about with friends', 'The day is yours.', 'You got told off twice and laughed until your sides hurt.', {'life.happiness': 3, 'life.reputation': -1}),
    o('Buy a postcard for your mother', 'A small thought.', 'She put it on the fridge next to your school photo.', {'life.happiness': 2, 'life.reputation': 1}),
  ]),
  e('c_neighbour', 'The neighbour', 'An old man across the road sits on his step every evening and watches the street.', 6, 12, [
    o('Say hello', 'Small courage.', 'He told you stories about the street when it had a bakery.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Help with his garden', 'Work for free.', 'He paid you in lemonade and advice.', {'life.health': 1, 'life.reputation': 2}),
    o('Avoid him', 'He is strange.', 'You later learned he had been a teacher. You wondered what you missed.', {'life.happiness': -1}),
  ]),
  e('c_fear', 'The big dog', 'A dog barks behind a gate every time you pass. Today the gate is open.', 5, 10, [
    o('Stand still', 'Do not run.', 'The dog sniffed your hand and lost interest.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Run', 'Instinct.', 'You got away. The fear stayed longer than the dog.', {'life.health': -1, 'life.happiness': -2}),
    o('Call its owner', 'Use your voice.', 'The owner apologised and walked you home.', {'life.reputation': 1, 'life.happiness': 1}),
  ]),
  e('c_school_friend_group', 'The group', 'Three children let you sit with them at lunch. One of them is unkind to another.', 8, 12, [
    o('Join in', 'Belonging has a price.', 'You laughed at the joke. It was not funny.', {'life.happiness': 1, 'life.reputation': -2}),
    o('Defend the target', 'Costly.', 'The group went quiet. One of them later thanked you.', {'life.reputation': 3, 'life.happiness': 1}),
    o('Sit elsewhere', 'A quiet exit.', 'You ate alone for a week, then made a better friend.', {'life.happiness': 1, 'life.smarts': 1}),
  ]),
  e('c_rainy_day', 'A rainy afternoon', 'The television is broken and the internet is not a thing yet.', 5, 12, [
    o('Build something', 'Cardboard and tape.', 'You made a castle that took up half the room.', {'life.smarts': 3, 'life.happiness': 3}),
    o('Read', 'A quiet hour.', 'You finished a book in one sitting and wanted another.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Annoy your sibling', 'Entertainment.', 'It ended in a fight and a shared punishment.', {'life.happiness': 1, 'life.reputation': -1}),
  ], tags: ['sibling']),
  e('c_school_award', 'The award', 'Your name is called at assembly for something you did not think anyone noticed.', 8, 12, [
    o('Walk up and take it', 'Own it.', 'The applause was brief and real. You kept the certificate.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Look around', 'Who nominated you?', 'It was the teacher who read your essay. You thanked her after.', {'life.happiness': 2, 'life.smarts': 1}),
  ]),
  e('c_family_secret', 'A family secret', 'You overhear your parents talking about someone you have never heard of.', 9, 12, [
    o('Ask about it', 'Open the door.', 'They told you half the truth. The other half waited years.', {'life.smarts': 2, 'life.happiness': -1}),
    o('Keep listening', 'Knowledge is power.', 'You learned something you were not meant to know.', {'life.smarts': 2, 'life.happiness': -2}),
    o('Forget it', 'Not yours to carry.', 'You went back to your room and put it out of your mind.', {'life.happiness': 1}),
  ]),
  e('c_first_job', 'A first job', 'A neighbour needs help on Saturdays. It is boring, it pays, and it is yours.', 11, 12, [
    o('Take it', 'Money of your own.', 'You learned how long an hour can be and what it is worth.', {'life.money': 500, 'life.smarts': 2, 'life.health': -1}, emits: [{'type': 'LifeJob', 'title': 'Weekend helper', 'salary': 2500}]),
    o('Say no', 'Keep your Saturdays.', 'You spent them doing what you wanted. You wondered later.', {'life.happiness': 2}),
  ]),
  e('c_school_bully_teacher', 'The teacher who shouts', 'A teacher loses his temper at the class and picks on the quietest child.', 8, 12, [
    o('Speak up', 'Risky.', 'He turned on you. The class remembered that you tried.', {'life.reputation': 2, 'life.happiness': -2}),
    o('Say nothing', 'Survive the lesson.', 'The shouting stopped eventually. The quiet child did not forget.', {'life.happiness': -1}),
    o('Tell your parents', 'Use the system.', 'They wrote a letter. The teacher was careful after that.', {'life.reputation': 1, 'life.smarts': 1}),
  ]),
  e('c_bike', 'The bicycle', 'You have learned to ride. The hill outside your house is steep and the brakes are old.', 6, 11, [
    o('Go down fast', 'No fear.', 'You hit the bottom at speed and screamed with joy.', {'life.health': 1, 'life.happiness': 4}),
    o('Walk it down', 'Careful.', 'You walked beside it and felt a little foolish.', {'life.happiness': -1, 'life.smarts': 1}),
    o('Fix the brakes first', 'Do it properly.', 'Your father showed you how. You fixed it yourself next time.', {'life.smarts': 3, 'life.health': 1}),
  ]),
  e('c_school_lunch_money', 'The missing lunch money', 'You lost the money your mother gave you. She will notice tonight.', 7, 12, [
    o('Tell her', 'The truth early.', 'She was angry for a minute, then made you a sandwich.', {'life.reputation': 2, 'life.happiness': -1}),
    o('Say you were robbed', 'A bigger lie.', 'She believed you and called the school. It grew.', {'life.reputation': -3, 'life.happiness': -2}),
    o('Skip lunch and save face', 'Pride.', 'You were hungry and quiet all afternoon.', {'life.health': -2}),
  ]),
  e('c_grandparent', 'A grandparent', 'Your grandmother has started repeating the same story. You have heard it four times.', 7, 12, [
    o('Listen again', 'It matters to her.', 'You heard a detail you had missed every other time.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Change the subject', 'You are bored.', 'She stopped halfway and looked out of the window.', {'life.happiness': -1}),
    o('Ask a new question', 'Make it new.', 'She told you about the war and a boy she nearly married.', {'life.smarts': 2, 'life.happiness': 3}),
  ]),
  e('c_school_rule', 'The unfair rule', 'A new rule bans something everyone does. The teacher asks if anyone objects.', 9, 12, [
    o('Object', 'Say it in public.', 'You made a careful argument. Two children clapped.', {'life.reputation': 2, 'life.smarts': 2}),
    o('Stay quiet', 'Not your fight.', 'The rule stayed. Everyone grumbled in the corridor.', {'life.happiness': -1}),
    o('Break it quietly', 'Civil disobedience.', 'You got caught and got a detention. It felt worth it.', {'life.reputation': -1, 'life.happiness': 2}),
  ]),
  e('c_school_play_tech', 'Backstage', 'The play needs someone to work the lights. Nobody wants to.', 8, 12, [
    o('Volunteer', 'The invisible job.', 'You made the whole thing work and nobody clapped for you.', {'life.smarts': 3, 'life.reputation': 1}),
    o('Refuse', 'Not your problem.', 'The lights went out at the wrong moment. You were glad it was not you.', {'life.happiness': 1}),
  ]),
  e('c_baby_sitting', 'Babysitting', 'A neighbour asks you to watch a toddler for two hours. The toddler has other plans.', 10, 12, [
    o('Take it seriously', 'Be responsible.', 'You read three stories and the child slept. You felt grown up.', {'life.money': 300, 'life.reputation': 2}),
    o('Put on the television', 'Easy way.', 'The child watched and you relaxed. Nothing caught fire.', {'life.money': 300, 'life.happiness': 1}),
  ]),
  e('c_school_new_kid', 'The new child', 'A new pupil arrives mid-term with the wrong shoes and no friends.', 7, 12, [
    o('Sit with them', 'A small kindness.', 'You became friends. They remembered it for decades.', {'life.happiness': 3, 'life.reputation': 2}, emits: [{'type': 'LifeFriend', 'name': 'a new classmate'}]),
    o('Ignore them', 'Not your business.', 'They found someone else. You barely noticed.', {'life.happiness': 0}),
    o('Make fun of them', 'Cheap status.', 'The class laughed. The new child did not forget.', {'life.reputation': -2, 'life.happiness': 1}),
  ]),
  e('c_family_move_school', 'A new school', 'You are the new child now. Everyone already knows each other.', 6, 12, [
    o('Introduce yourself first', 'Brave.', 'You sat with a group and asked their names. It worked.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Wait to be noticed', 'Patient.', 'It took a month. You spent a lot of break times reading.', {'life.smarts': 2, 'life.happiness': -1}),
    o('Play the clown', 'Get attention any way.', 'You made them laugh and became briefly popular.', {'life.happiness': 2, 'life.reputation': -1}),
  ]),
  e('c_school_exam_first', 'The first big exam', 'Eleven years old and someone has decided this test matters.', 10, 12, [
    o('Revise properly', 'Do the work.', 'You did better than you expected and learned that effort works.', {'life.grades': 4, 'life.smarts': 2}),
    o('Wing it', 'Trust yourself.', 'You did fine and learned the wrong lesson.', {'life.grades': 1, 'life.happiness': 1}),
    o('Panic', 'The clock is loud.', 'You froze on the first page and rushed the rest.', {'life.grades': -3, 'life.happiness': -2}),
  ]),
  e('c_school_fight', 'A fight after school', 'Someone has been spreading a rumour about you. A crowd is waiting by the gates.', 10, 12, [
    o('Fight', 'End it.', 'It lasted thirty seconds. You both got suspended.', {'life.health': -2, 'life.reputation': 1, 'life.happiness': -1}),
    o('Walk away', 'Refuse the script.', 'The crowd called you a coward. You slept better.', {'life.reputation': -1, 'life.happiness': 2}),
    o('Talk to them alone', 'Defuse it.', 'You found out who started it and why. It was smaller than it looked.', {'life.smarts': 2, 'life.reputation': 2}),
  ]),
  e('c_school_money_rich', 'The party', 'A wealthy classmate invites everyone to a birthday party with a swimming pool.', 8, 12, [
    o('Go', 'A different world.', 'You saw how the other half lived and ate too much cake.', {'life.happiness': 3, 'life.smarts': 1}),
    o('Stay home', 'You do not fit.', 'You told yourself you did not want to go.', {'life.happiness': -2}),
    o('Ask what to bring', 'Good manners.', 'You brought a book as a present. They actually read it.', {'life.reputation': 2, 'life.happiness': 2}),
  ], tags: ['poor']),
  e('c_school_teacher_friend', 'A teacher who listens', 'You stay behind after class to ask a question that is not about the lesson.', 9, 12, [
    o('Ask it', 'Say the real thing.', 'She listened and told you something true about growing up.', {'life.happiness': 3, 'life.smarts': 2}),
    o('Make a joke', 'Deflect.', 'She laughed and let you go. The question stayed.', {'life.happiness': 1}),
  ]),
  e('c_school_report_good', 'A good report', 'For once the envelope contains something worth showing.', 8, 12, [
    o('Show your parents', 'Share it.', 'Your father put it on the fridge. It stayed there for years.', {'life.happiness': 4, 'life.reputation': 2}),
    o('Keep it quiet', 'Do not jinx it.', 'You put it in a drawer and read it when you felt low.', {'life.happiness': 2}),
  ]),
  e('c_school_bad_friend', 'A friend who takes', 'Your friend borrows things and never returns them. Today it is your favourite pen.', 8, 12, [
    o('Ask for it back', 'Set a boundary.', 'They gave it back and borrowed less after that.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Let it go', 'Not worth the fight.', 'They kept taking things. You kept letting them.', {'life.happiness': -2}),
    o('Take something of theirs', 'Even the score.', 'It escalated. You both lost something.', {'life.happiness': -1, 'life.reputation': -1}),
  ]),
  e('c_school_homework', 'The homework', 'You have left a project until the night before. It is meant to take a week.', 9, 12, [
    o('Stay up and do it', 'Coffee and panic.', 'You handed in something rushed but complete.', {'life.health': -2, 'life.grades': 1}),
    o('Copy from a friend', 'A shortcut.', 'You got a good mark and learned nothing.', {'life.grades': 2, 'life.reputation': -1}),
    o('Hand in nothing', 'Face the consequence.', 'The teacher was disappointed. You did better next time.', {'life.grades': -2, 'life.reputation': 1}),
  ]),
];
