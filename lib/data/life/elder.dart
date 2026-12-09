import 'life_event.dart';

/// Ages 60 and beyond: retirement, grandchildren, the body, grief, memory and
/// the long view. Death can come at any age, but these years are where it
/// becomes a neighbour.
final List<LifeEventDef> elderEvents = [
  e('e_retirement_day', 'The last day', 'You hand back the keys and walk out of a building you have entered for decades.', 60, 70, [
    o('Celebrate with colleagues', 'A proper goodbye.', 'They gave a speech and a gift you did not need.', {'life.happiness': 4, 'life.reputation': 2}),
    o('Leave quietly', 'No fuss.', 'You walked out at five and went home.', {'life.happiness': 2}),
    o('Keep a small consultancy', 'Not quite done.', 'You stayed connected and earned a little.', {'life.money': 2000, 'life.happiness': 1}, emits: [{'type': 'LifeJob', 'title': 'Consultant', 'salary': 20000}]),
  ], tags: ['working']),
  e('e_first_year_retired', 'The first year', 'Every day is yours and that is not entirely a gift.', 60, 72, [
    o('Build a routine', 'Structure.', 'You found a shape for the week and kept it.', {'life.happiness': 4, 'life.health': 2}),
    o('Do nothing for a while', 'Rest.', 'You slept, read and recovered from forty years of work.', {'life.health': 3, 'life.happiness': 2}),
    o('Volunteer', 'Purpose.', 'You found a cause that needed you.', {'life.reputation': 3, 'life.happiness': 3}),
  ], tags: ['retired']),
  e('e_grandchild_school', 'The school run', 'Your grandchild starts school and you are the one who can do the morning run.', 62, 80, [
    o('Do it every day', 'Be there.', 'You became part of their routine and their memory.', {'life.happiness': 5, 'life.health': 1}),
    o('Help when needed', 'Flexible.', 'You were reliable without being a fixture.', {'life.happiness': 3}),
    o('Say no', 'Your time.', 'Your child found other arrangements.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('e_health_fall', 'The fall', 'A loose paving stone and a broken wrist. The hospital asks how you got there.', 65, 90, [
    o('Take physio seriously', 'Recover.', 'You did the exercises and got your strength back.', {'life.health': 3, 'life.money': -500}),
    o('Stay indoors', 'Avoid risk.', 'You became more careful and more isolated.', {'life.health': -3, 'life.happiness': -2}),
    o('Move to a ground-floor flat', 'Adapt.', 'You changed your home and kept your independence.', {'life.money': -4000, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'rented flat', 'debt': 0}]),
  ]),
  e('e_spouse_death', 'Your partner dies', 'The person you have shared a bed with for decades is gone and the house is very quiet.', 65, 95, [
    o('Grieve openly', 'Let it out.', 'You cried when you needed to and let people help.', {'life.happiness': -5, 'life.health': -1}),
    o('Keep busy', 'Do not stop.', 'You filled the days and the grief waited.', {'life.happiness': -3, 'life.health': -2}),
    o('Move in with family', 'Together.', 'You lost privacy and gained company.', {'life.happiness': 1, 'life.money': -1000}, emits: [{'type': 'LifeHome', 'home': 'family home', 'debt': 0}]),
  ], tags: ['married'], weight: 8),
  e('e_friend_death_2', 'Another funeral', 'The group is getting smaller. You are one of the last ones who remembers the beginning.', 65, 95, [
    o('Go and speak', 'Say the words.', 'You told a story that made people laugh through tears.', {'life.happiness': 2, 'life.reputation': 3}),
    o('Send a card', 'From a distance.', 'You wrote something true and stayed home.', {'life.happiness': 0}),
    o('Reconnect with the survivors', 'Do not wait.', 'You called everyone who was left.', {'life.happiness': 4, 'life.reputation': 1}),
  ]),
  e('e_travel_late', 'The trip you never took', 'You have the time and the money for the journey you postponed for forty years.', 62, 85, [
    o('Go', 'Do it now.', 'It was harder on your body and worth every mile.', {'life.money': -6000, 'life.happiness': 6, 'life.health': -1}),
    o('Go somewhere closer', 'Adapt.', 'You found a place that suited you and stayed a month.', {'life.money': -2500, 'life.happiness': 4}),
    o('Stay home', 'The garden is enough.', 'You tended your garden and read about elsewhere.', {'life.happiness': 2}),
  ]),
  e('e_memory', 'The name', 'You cannot remember the name of someone you have known for thirty years.', 65, 95, [
    o('Ask them', 'Honest.', 'They laughed and told you. It happened to them too.', {'life.happiness': 2}),
    o('Pretend you know', 'Bluff.', 'You got through the conversation and felt foolish.', {'life.happiness': -1}),
    o('See a doctor', 'Check it.', 'It was normal ageing. The check gave you peace of mind.', {'life.health': 2, 'life.money': -300}),
  ]),
  e('e_grandchild_trouble', 'A grandchild in trouble', 'Your grandchild is struggling and their parents are out of ideas.', 65, 90, [
    o('Listen to them', 'Be the safe place.', 'They told you things they would not tell their parents.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Offer money', 'Practical.', 'It helped with the immediate problem.', {'life.money': -3000, 'life.happiness': 1}),
    o('Stay out of it', 'Not your role.', 'You watched from a distance.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('e_health_hearing', 'The hearing', 'Everyone has started mumbling and the television is very loud.', 65, 90, [
    o('Get hearing aids', 'Hear again.', 'You were startled by birdsong.', {'life.health': 2, 'life.money': -1500, 'life.happiness': 3}),
    o('Ask people to speak up', 'Adapt.', 'Some did. Some stopped talking to you.', {'life.happiness': -2}),
    o('Ignore it', 'Nod and smile.', 'You missed more than you knew.', {'life.happiness': -2, 'life.health': -1}),
  ]),
  e('e_politics_elder', 'The elder statesman', 'A young politician asks for your advice and actually listens.', 65, 95, [
    o('Mentor them', 'Pass it on.', 'You shaped someone who might matter.', {'life.reputation': 4, 'life.happiness': 3, 'life.fame': 2}),
    o('Write your memoirs', 'Record it.', 'You told the story your way.', {'life.money': 3000, 'life.fame': 3, 'life.happiness': 2}),
    o('Decline', 'Let them learn.', 'They made their own mistakes.', {'life.happiness': 0}),
  ], tags: ['politics']),
  e('e_house_too_big', 'The stairs', 'The house you raised a family in has become a set of stairs you cannot manage.', 68, 90, [
    o('Move to a bungalow', 'Practical.', 'You kept your independence and lost the old rooms.', {'life.money': 5000, 'life.happiness': 1}, emits: [{'type': 'LifeHome', 'home': 'house', 'debt': 0}]),
    o('Install a stairlift', 'Stay.', 'It cost money and bought years.', {'life.money': -4000, 'life.happiness': 3}),
    o('Move in with family', 'Together.', 'It was crowded and warm.', {'life.happiness': 2, 'life.money': -1000}),
  ]),
  e('e_health_operation_2', 'The hip', 'The hip has gone and the waiting list is long.', 68, 90, [
    o('Go private', 'Pay to walk again.', 'You were back on your feet in weeks.', {'life.money': -9000, 'life.health': 5}),
    o('Wait', 'Patience.', 'You spent a year in pain and then it was fixed.', {'life.health': -2, 'life.happiness': -2}),
    o('Manage with aids', 'Adapt.', 'You kept moving, slowly.', {'life.health': 1, 'life.happiness': 1}),
  ]),
  e('e_anniversary_alone', 'The anniversary', 'It would have been your wedding anniversary. You are the only one who remembers now.', 68, 95, [
    o('Visit the grave', 'Go.', 'You talked to them for an hour.', {'life.happiness': -1, 'life.health': 1}),
    o('Look at photographs', 'Remember.', 'You spent the afternoon with the person you were.', {'life.happiness': 2}),
    o('Do something new', 'Live.', 'You did something they would have liked.', {'life.happiness': 3}),
  ], tags: ['single']),
  e('e_grandchild_wedding', 'A grandchild marries', 'You are asked to be there and to say a few words.', 70, 98, [
    o('Speak', 'Say it.', 'You told the room what family means and made people cry.', {'life.happiness': 5, 'life.reputation': 3}),
    o('Just be there', 'Presence.', 'You sat at the front and held everyone\'s hand.', {'life.happiness': 4}),
    o('Send a gift and stay home', 'Too much.', 'You missed a day you would have remembered.', {'life.happiness': -2}),
  ], tags: ['parent']),
  e('e_health_dementia', 'The diagnosis', 'A doctor says the word "dementia" and asks if you have someone with you.', 70, 95, [
    o('Tell your family', 'Share it.', 'They made a plan and you kept your dignity.', {'life.happiness': 1, 'life.reputation': 2}),
    o('Keep it secret', 'Carry it.', 'You managed alone for as long as you could.', {'life.happiness': -3, 'life.health': -2}),
    o('Write everything down', 'Prepare.', 'You made lists, letters and a will.', {'life.smarts': 2, 'life.happiness': 1, 'life.money': -500}),
  ], weight: 7),
  e('e_care_home', 'The move', 'The family thinks you should not be alone. You are not sure they are wrong.', 72, 98, [
    o('Choose the home yourself', 'Control.', 'You picked one with a garden and good food.', {'life.money': -8000, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'care home', 'debt': 0}]),
    o('Refuse', 'Stay.', 'You stayed home with help and kept your routines.', {'life.happiness': 2, 'life.health': -1}),
    o('Move in with a child', 'Family.', 'You lived with people who loved you and missed your own space.', {'life.happiness': 1, 'life.money': -1000}),
  ]),
  e('e_old_letter', 'The letter', 'You find a letter you never sent to someone who is now dead.', 65, 95, [
    o('Read it', 'Face the past.', 'You remembered exactly who you were when you wrote it.', {'life.happiness': 2}),
    o('Burn it', 'Let it go.', 'You watched it burn and felt lighter.', {'life.happiness': 1}),
    o('Give it to the family', 'Share it.', 'They learned something about you they had not known.', {'life.reputation': 2, 'life.happiness': 2}),
  ]),
  e('e_health_cancer_2', 'The second diagnosis', 'The cancer has come back. The doctor is careful with the word "manage".', 70, 95, [
    o('Treat it', 'Fight again.', 'It bought time and cost comfort.', {'life.health': -1, 'life.happiness': -1, 'life.money': -4000}),
    o('Focus on quality of life', 'Choose comfort.', 'You spent the time well.', {'life.happiness': 4, 'life.health': -3}),
    o('Get a second opinion', 'Be sure.', 'The plan changed and improved.', {'life.health': 1, 'life.money': -1500}),
  ], weight: 6),
  e('e_family_history', 'The story', 'A grandchild asks what the world was like when you were young.', 70, 98, [
    o('Tell them everything', 'Pass it on.', 'You talked for three hours and they recorded it.', {'life.reputation': 3, 'life.happiness': 4}),
    o('Tell the funny parts', 'Keep it light.', 'They laughed and asked for more.', {'life.happiness': 3}),
    o('Say you do not remember', 'Too much.', 'They stopped asking.', {'life.happiness': -1}),
  ]),
  e('e_health_mobility', 'The walker', 'A walker would make life easier and feel like a surrender.', 72, 98, [
    o('Use it', 'Practical.', 'You got out more and saw people.', {'life.health': 2, 'life.happiness': 2}),
    o('Refuse', 'Pride.', 'You stayed in more.', {'life.health': -2, 'life.happiness': -1}),
    o('Decorate it', 'Make it yours.', 'You painted it and made people laugh.', {'life.happiness': 3}),
  ]),
  e('e_estate', 'The will', 'You have put off writing a will for years. The family assumes everything is settled.', 65, 95, [
    o('Write it properly', 'Do it right.', 'You made it clear and fair and told everyone.', {'life.reputation': 2, 'life.happiness': 2, 'life.money': -500}),
    o('Leave it to one person', 'Trust one.', 'It caused a row after you were gone.', {'life.reputation': -2}),
    o('Give it away now', 'See it used.', 'You watched your money do something useful.', {'life.money': -10000, 'life.happiness': 4, 'life.reputation': 3}),
  ]),
  e('e_old_friend_contact', 'A voice from the past', 'Someone you knew at school has found your number and wants to talk.', 65, 95, [
    o('Call them', 'Reconnect.', 'You talked for two hours about people you had both loved.', {'life.happiness': 4}),
    o('Exchange letters', 'Slow.', 'You wrote properly and looked forward to the post.', {'life.happiness': 3, 'life.smarts': 1}),
    o('Let it go', 'Not now.', 'You wondered later what they had wanted.', {'life.happiness': -1}),
  ]),
  e('e_health_sight', 'The sight', 'You have stopped reading and started guessing.', 70, 95, [
    o('Have the operation', 'See again.', 'The cataract surgery was quick and astonishing.', {'life.health': 3, 'life.money': -2000, 'life.happiness': 4}),
    o('Use large print', 'Adapt.', 'You kept reading, more slowly.', {'life.happiness': 2}),
    o('Give up reading', 'Too hard.', 'You missed it more than you expected.', {'life.happiness': -3}),
  ]),
  e('e_legacy_project', 'The last project', 'You want to leave something behind that is not money.', 65, 95, [
    o('Plant a garden', 'Grow something.', 'You made a place people would sit in for decades.', {'life.happiness': 4, 'life.reputation': 3, 'life.money': -1000}),
    o('Write a book', 'Put it down.', 'It was published and read by more people than you expected.', {'life.fame': 3, 'life.happiness': 4, 'life.money': 2000}),
    o('Set up a fund', 'Give it away.', 'You helped people you would never meet.', {'life.money': -20000, 'life.reputation': 5, 'life.happiness': 4}),
  ]),
  e('e_health_flu', 'The winter', 'A chest infection has put you in hospital and the ward is full.', 70, 98, [
    o('Take the treatment', 'Fight.', 'You came home weaker and alive.', {'life.health': -2, 'life.happiness': 1, 'life.money': -1000}),
    o('Refuse the ventilator', 'Your choice.', 'You had a quiet conversation with your family.', {'life.health': -4, 'life.happiness': 2}),
    o('Ask to go home', 'Comfort.', 'You spent the last of it in your own bed.', {'life.health': -3, 'life.happiness': 3}),
  ], weight: 7),
  e('e_grandchild_born', 'A great-grandchild', 'Your grandchild has had a child and the family has another generation.', 70, 98, [
    o('Meet them', 'Hold the baby.', 'You held a person who would live into the next century.', {'life.happiness': 6}),
    o('Send a gift', 'From a distance.', 'It was appreciated.', {'life.money': -500, 'life.happiness': 2}),
  ], tags: ['parent']),
  e('e_health_pain', 'The pain', 'A pain that used to come and go has decided to stay.', 72, 98, [
    o('Get it managed', 'Ask for help.', 'The clinic found a combination that worked.', {'life.health': 2, 'life.happiness': 2, 'life.money': -800}),
    o('Live with it', 'Endure.', 'You got used to it and it limited you.', {'life.health': -2, 'life.happiness': -2}),
    o('Try something alternative', 'Experiment.', 'It helped a little and cost money.', {'life.money': -600, 'life.happiness': 1}),
  ]),
  e('e_politics_memoir', 'The memoir', 'A publisher wants your life story and has sent a ghostwriter.', 65, 95, [
    o('Cooperate fully', 'Tell it all.', 'The book was honest and caused trouble.', {'life.money': 8000, 'life.fame': 4, 'life.reputation': 1}),
    o('Control the story', 'Protect people.', 'It was polite and a little dull.', {'life.money': 5000, 'life.fame': 2}),
    o('Refuse', 'Private.', 'You kept your story.', {'life.happiness': 1}),
  ], tags: ['politics']),
  e('e_family_conflict', 'The inheritance row', 'Your children have started arguing about what happens after you.', 70, 98, [
    o('Call a family meeting', 'Face it.', 'You said what you wanted and made them listen.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Change the will', 'Decide.', 'You made it clear and stopped the argument.', {'life.happiness': 1, 'life.reputation': 1}),
    o('Ignore it', 'Not while you are alive.', 'The argument continued after you were gone.', {'life.reputation': -2}),
  ], tags: ['parent']),
  e('e_health_final', 'The conversation', 'A doctor asks what you want at the end. Nobody has ever asked you that.', 75, 100, [
    o('Decide and tell your family', 'Be clear.', 'They knew what you wanted and could honor it.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Avoid the question', 'Not yet.', 'They had to guess.', {'life.happiness': -2}),
    o('Write it down', 'Put it in writing.', 'You made it easy for them.', {'life.smarts': 1, 'life.happiness': 2}),
  ]),
  e('e_old_house', 'The old house', 'You drive past the house you grew up in. Someone has painted the door.', 65, 95, [
    o('Knock and ask to look', 'Bold.', 'They let you in and you stood in your old room.', {'life.happiness': 4}),
    o('Park and remember', 'From the car.', 'You sat for an hour and then drove home.', {'life.happiness': 2}),
    o('Keep driving', 'The past is past.', 'You did not look back.', {'life.happiness': 0}),
  ]),
  e('e_health_sleep_2', 'The long nights', 'You wake at three and cannot get back to sleep. The house makes noises.', 70, 95, [
    o('Read until tired', 'Make use of it.', 'You read more books in a year than in the previous ten.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Worry', 'Let the thoughts in.', 'The nights got longer.', {'life.happiness': -3, 'life.health': -2}),
    o('Get up and walk', 'Move.', 'You started walking at dawn and met the dog people.', {'life.health': 2, 'life.happiness': 3}),
  ]),
  e('e_grandchild_help', 'The school project', 'A grandchild needs help with a project and has asked you, not their parents.', 68, 98, [
    o('Do it together', 'Team up.', 'You learned something and they got an A.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Do it for them', 'Easier.', 'They got the grade and learned nothing.', {'life.happiness': 2}),
    o('Say you are too tired', 'Honest.', 'They asked their mother.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('e_health_heart_2', 'The pacemaker', 'Your heart has started missing beats and the fix is a small device.', 70, 95, [
    o('Get it fitted', 'Do it.', 'You felt steadier within a month.', {'life.health': 4, 'life.money': -2000}),
    o('Manage with medication', 'Try first.', 'It helped enough.', {'life.health': 2, 'life.money': -500}),
    o('Refuse', 'Enough intervention.', 'You took the risk.', {'life.health': -4}),
  ]),
  e('e_friend_care_elder', 'The last friend', 'The person who has known you longest is now in a home and does not always recognise you.', 72, 98, [
    o('Visit every week', 'Be there.', 'You held their hand and told them stories.', {'life.happiness': 2, 'life.reputation': 3}),
    o('Visit when you can', 'Balance.', 'You went monthly and felt guilty.', {'life.happiness': 0}),
    o('Stop visiting', 'Too painful.', 'You stayed away and missed them.', {'life.happiness': -3}),
  ]),
  e('e_health_diet_elder', 'The appetite', 'Food has stopped tasting of much and you have started losing weight.', 72, 98, [
    o('See a dietitian', 'Get help.', 'You found foods you could enjoy again.', {'life.health': 2, 'life.money': -400}),
    o('Eat with others', 'Company.', 'Meals became social and you ate more.', {'life.happiness': 3, 'life.health': 2}),
    o('Ignore it', 'Not hungry.', 'You got weaker.', {'life.health': -3}),
  ]),
  e('e_quiet_day', 'An ordinary day', 'Nothing is happening. The sun is out and the garden needs watering.', 65, 100, [
    o('Sit in the garden', 'Be here.', 'You watched the birds and felt content.', {'life.happiness': 4, 'life.health': 1}),
    o('Call someone', 'Reach out.', 'You talked for an hour about nothing.', {'life.happiness': 3}),
    o('Do a small job', 'Purpose.', 'You fixed something and felt useful.', {'life.happiness': 2, 'life.health': 1}),
  ]),
];
