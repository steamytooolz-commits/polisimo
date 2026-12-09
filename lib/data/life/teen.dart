import 'life_event.dart';

/// Ages 13-19: exams, first love, rebellion, part-time work, friendship and the
/// first real decisions about who you will become.
final List<LifeEventDef> teenEvents = [
  e('t_first_day_secondary', 'The first day of secondary school', 'A new building, a new uniform and a timetable you cannot read.', 13, 13, [
    o('Find the loudest group', 'Safety in numbers.', 'You attached yourself to a group and learned their rules.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Find the library', 'A quiet base.', 'You spent lunchtimes reading and became known as the clever one.', {'life.smarts': 3, 'life.happiness': 1}),
    o('Sit alone and watch', 'Observe first.', 'By Friday you knew who mattered and who was dangerous.', {'life.smarts': 2, 'life.happiness': -1}),
  ]),
  e('t_growth_spurt', 'The growth spurt', 'Your body has changed shape overnight and your clothes no longer fit.', 13, 15, [
    o('Own it', 'This is you now.', 'You stopped slouching and people noticed.', {'life.looks': 3, 'life.happiness': 2}),
    o('Hide in hoodies', 'Cover up.', 'You spent a year trying to be smaller.', {'life.happiness': -2, 'life.looks': -1}),
    o('Take up running', 'Use the energy.', 'You got fit and slept better.', {'life.health': 4, 'life.happiness': 2}),
  ]),
  e('t_exam_choice', 'Choosing subjects', 'The school wants decisions that will shape the next ten years. You are fourteen.', 14, 15, [
    o('Sciences', 'Keep the door open.', 'You worked hard and found you were good at it.', {'life.smarts': 4, 'life.grades': 2}, emits: [{'type': 'LifeEducation', 'level': 'secondary'}]),
    o('Arts and languages', 'Follow what you love.', 'You read more and argued better.', {'life.smarts': 3, 'life.happiness': 2}, emits: [{'type': 'LifeEducation', 'level': 'secondary'}]),
    o('Whatever is easiest', 'Avoid the pain.', 'You got through it and learned little.', {'life.grades': -1, 'life.happiness': 1}, emits: [{'type': 'LifeEducation', 'level': 'secondary'}]),
  ], weight: 12),
  e('t_first_love', 'The first real love', 'Someone looks at you across the common room and the whole world narrows.', 14, 18, [
    o('Tell them', 'Say it.', 'They felt the same. For three months the world was better.', {'life.happiness': 6, 'life.looks': 1}, emits: [{'type': 'LifePartner', 'relation': 'first love'}]),
    o('Wait for them to speak', 'Let them risk it.', 'They did, eventually. You lost a month of possibility.', {'life.happiness': 3}),
    o('Keep it secret', 'Protect yourself.', 'You watched from a distance and wrote bad poetry.', {'life.happiness': -1, 'life.smarts': 1}),
  ]),
  e('t_heartbreak', 'The break-up', 'It ended by text on a Tuesday. The world is very loud and very empty.', 15, 19, [
    o('Let yourself feel it', 'Grieve properly.', 'You listened to sad music for a week and came out the other side.', {'life.happiness': -4, 'life.smarts': 1}),
    o('Pretend you do not care', 'Cool exterior.', 'You told everyone it was fine. It was not.', {'life.happiness': -3, 'life.reputation': 1}),
    o('Throw yourself into something', 'Channel it.', 'You trained, studied or made something. The pain became fuel.', {'life.smarts': 2, 'life.health': 2, 'life.happiness': -1}),
  ]),
  e('t_friend_betrayal', 'The secret', 'You told a friend something private. By Monday it is everyone\'s business.', 13, 19, [
    o('Confront them', 'Say it to their face.', 'They cried and apologised. The friendship never fully recovered.', {'life.happiness': -2, 'life.reputation': 1}),
    o('Cut them off', 'No second chance.', 'You lost a friend and gained a reputation for being cold.', {'life.happiness': -1, 'life.reputation': 2}),
    o('Forgive and move on', 'People are weak.', 'You stayed friends, more carefully than before.', {'life.happiness': 1, 'life.smarts': 1}),
  ]),
  e('t_smoking', 'The offer', 'Someone passes you a cigarette behind the sports hall and waits.', 13, 17, [
    o('Take it', 'Belong.', 'You coughed and pretended to like it. It became a habit for a while.', {'life.health': -3, 'life.happiness': 2, 'life.reputation': 1}),
    o('Refuse', 'No thanks.', 'They shrugged. Nothing happened. You felt oddly strong.', {'life.health': 1, 'life.reputation': 1}),
    o('Take it and throw it away later', 'A social lie.', 'You kept the peace without the smoke.', {'life.smarts': 1, 'life.happiness': 1}),
  ]),
  e('t_alcohol', 'The party', 'Someone has brought bottles to a house party and the parents are away.', 14, 18, [
    o('Drink too much', 'You are invincible.', 'You spent the night being sick in a garden. Someone held your hair.', {'life.health': -4, 'life.happiness': 1, 'life.reputation': -1}),
    o('Drink a little', 'Join in, stay in control.', 'You had one drink and remembered the whole night.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Stay sober', 'Watch the room.', 'You saw things others missed and got everyone home.', {'life.smarts': 2, 'life.reputation': 2}),
  ]),
  e('t_part_time_job', 'The Saturday job', 'A cafe needs someone to wash up and take orders. The pay is small and real.', 15, 19, [
    o('Take it', 'Your own money.', 'You learned to talk to strangers and to stand for six hours.', {'life.money': 1200, 'life.smarts': 2, 'life.health': -1}, emits: [{'type': 'LifeJob', 'title': 'Cafe assistant', 'salary': 6000}]),
    o('Focus on school', 'Exams first.', 'You studied instead. Your grades thanked you.', {'life.grades': 2, 'life.smarts': 1}),
  ]),
  e('t_exam_results', 'Exam results', 'The envelope is in your hand. Your future is inside it, apparently.', 16, 18, [
    o('Open it alone', 'Privacy.', 'You read it three times. The numbers were better than you feared.', {'life.grades': 3, 'life.happiness': 2}),
    o('Open it with your parents', 'Share the moment.', 'Your mother screamed. Your father shook your hand.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Put it in a drawer', 'Not yet.', 'You waited two days. The waiting was worse than the result.', {'life.happiness': -1}),
  ]),
  e('t_university_choice', 'The application', 'Everyone is asking what you want to do with your life. You are seventeen.', 17, 19, [
    o('Apply to university', 'Three more years of study.', 'You chose a course that sounded like the person you wanted to be.', {'life.smarts': 3, 'life.money': -2000}, emits: [{'type': 'LifeEducation', 'level': 'university'}]),
    o('Apply for a trade', 'Learn with your hands.', 'You found an apprenticeship and a mentor who did not waste words.', {'life.smarts': 2, 'life.money': 500}, emits: [{'type': 'LifeEducation', 'level': 'trade'}]),
    o('Find a job now', 'Earn immediately.', 'You started working and learned in a different way.', {'life.money': 1500, 'life.smarts': 1}, emits: [{'type': 'LifeJob', 'title': 'Junior clerk', 'salary': 14000}]),
  ]),
  e('t_driving_lesson', 'The driving lesson', 'The instructor says you are ready for the main road. Your hands disagree.', 17, 19, [
    o('Drive', 'Do it scared.', 'You stalled twice and drove home grinning.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Ask for more practice', 'Build confidence.', 'You took six more lessons and passed first time.', {'life.smarts': 1, 'life.money': -600}),
    o('Give up', 'Not for you.', 'You took the bus for another decade.', {'life.happiness': -1}),
  ]),
  e('t_rebellion', 'The argument', 'Your parents have rules you did not agree to. Tonight you say so.', 14, 18, [
    o('Argue your case calmly', 'Reason.', 'They listened more than you expected and changed one rule.', {'life.reputation': 2, 'life.smarts': 2}),
    o('Slam the door', 'Classic.', 'You felt better for an hour and worse for a week.', {'life.happiness': -2, 'life.reputation': -1}),
    o('Break the rule quietly', 'Do what you want.', 'You got away with it and learned that rules can be negotiated.', {'life.happiness': 2, 'life.reputation': -1}),
  ]),
  e('t_first_concert', 'The concert', 'Your favourite band is playing two towns over. The tickets cost a week of wages.', 15, 19, [
    o('Buy the ticket', 'Worth it.', 'You stood at the front and lost your voice. You remember it at eighty.', {'life.happiness': 6, 'life.money': -800}, requires: {'cash': 800}),
    o('Save the money', 'Responsible.', 'You listened to the album instead and felt sensible and flat.', {'life.money': 800, 'life.happiness': -1}),
  ]),
  e('t_school_bully_older', 'The older boy', 'Someone two years above you has decided you are a target.', 13, 17, [
    o('Stand up to him', 'One time.', 'He backed off, surprised. You shook afterwards.', {'life.reputation': 3, 'life.health': -2}),
    o('Tell someone', 'Use the adults.', 'The school intervened. It got better, slowly.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Keep your head down', 'Survive.', 'He got bored eventually. You changed how you walked.', {'life.happiness': -3}),
  ]),
  e('t_body_image', 'The mirror', 'You have started to notice everything wrong with your reflection.', 13, 19, [
    o('Talk to someone', 'Say it out loud.', 'A friend admitted the same thing. It helped.', {'life.happiness': 3, 'life.smarts': 1}),
    o('Exercise and eat better', 'Take control.', 'You got healthier without hating yourself too much.', {'life.health': 4, 'life.looks': 2}),
    o('Avoid mirrors', 'Ignore it.', 'It faded, then came back at thirty.', {'life.happiness': -2}),
  ]),
  e('t_teacher_mentor', 'The teacher who pushes', 'A teacher says you are wasting your ability and will not soften it.', 14, 18, [
    o('Listen', 'Take it seriously.', 'You worked harder and surprised yourself.', {'life.smarts': 3, 'life.grades': 3}),
    o('Resent it', 'Who is she to say?', 'You ignored her and proved her right for a while.', {'life.grades': -2, 'life.happiness': -1}),
    o('Ask her why', 'Make her explain.', 'She told you exactly what she saw. It was uncomfortable and useful.', {'life.smarts': 2, 'life.reputation': 1}),
  ]),
  e('t_friend_moves', 'A friend leaves', 'Your closest friend is moving away. The goodbye is at the bus station.', 13, 19, [
    o('Stay in touch', 'Promise it.', 'You wrote for two years, then less, then occasionally.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Let it end cleanly', 'Some things do.', 'You hugged and said nothing you would regret.', {'life.happiness': -1, 'life.smarts': 1}),
    o('Ask them to stay', 'Selfish and honest.', 'They could not. The asking changed nothing and meant something.', {'life.happiness': 1}),
  ]),
  e('t_money_first', 'The first wage', 'Your first proper pay packet. It is smaller than you imagined and entirely yours.', 15, 19, [
    o('Save half', 'A habit.', 'You opened an account and watched it grow.', {'life.money': 800, 'life.smarts': 2}),
    o('Spend it on clothes', 'Look the part.', 'You bought something you had wanted for months.', {'life.looks': 3, 'life.happiness': 3, 'life.money': -400}),
    o('Take your family out', 'A gesture.', 'Your mother told the story for years.', {'life.happiness': 4, 'life.reputation': 2, 'life.money': -300}),
  ]),
  e('t_politics_interest', 'The debate club', 'A teacher is starting a debate club and needs people who can think on their feet.', 14, 19, [
    o('Join', 'Find your voice.', 'You discovered you liked the sound of your own argument.', {'life.smarts': 3, 'life.reputation': 2, 'life.fame': 1}),
    o('Watch from the back', 'Learn first.', 'You took notes and spoke once, at the end, and it landed.', {'life.smarts': 2}),
    o('Skip it', 'Not your thing.', 'You spent the hour outside. Politics found you later anyway.', {'life.happiness': 1}),
  ]),
  e('t_volunteering', 'The volunteering form', 'A charity needs help at weekends. It will not pay and nobody will notice.', 15, 19, [
    o('Sign up', 'Do something useful.', 'You met people from outside your world and liked them.', {'life.reputation': 4, 'life.happiness': 3, 'life.smarts': 1}),
    o('Donate instead', 'Money is easier.', 'You gave what you could and felt briefly good.', {'life.money': -200, 'life.reputation': 1}),
    o('Ignore it', 'You are busy.', 'The form went in the bin.', {'life.happiness': 0}),
  ]),
  e('t_shop_lifting', 'The dare', 'A friend dares you to take something from the corner shop.', 13, 17, [
    o('Do it', 'Prove you are fun.', 'You got caught. The owner called your mother.', {'life.reputation': -4, 'life.happiness': -2}, emits: [{'type': 'LifeCrime', 'amount': 8}]),
    o('Refuse', 'Not worth it.', 'Your friend called you boring. You kept your record clean.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Talk them out of it', 'Lead.', 'You both left with nothing and a better story.', {'life.reputation': 2, 'life.smarts': 2}),
  ]),
  e('t_school_sports_team', 'The team', 'The coach needs one more player and you are standing there.', 13, 18, [
    o('Try out', 'Put yourself forward.', 'You made the bench and trained harder than you had ever trained.', {'life.health': 4, 'life.happiness': 3, 'life.reputation': 1}),
    o('Say no', 'Not your crowd.', 'You watched from the sideline and felt a small regret.', {'life.happiness': -1}),
  ]),
  e('t_holiday_job', 'Summer work', 'A farm, a warehouse or a hotel needs staff for six weeks.', 16, 19, [
    o('Take the hardest job', 'Test yourself.', 'You came home exhausted and stronger.', {'life.money': 1800, 'life.health': 2, 'life.smarts': 1}, emits: [{'type': 'LifeJob', 'title': 'Summer labourer', 'salary': 9000}]),
    o('Take the easiest', 'Money is money.', 'You earned less and enjoyed the summer.', {'life.money': 1000, 'life.happiness': 2}),
    o('Do nothing', 'One last free summer.', 'You slept, read and saw friends. It was enough.', {'life.happiness': 4}),
  ]),
  e('t_family_expectations', 'The family plan', 'Your parents have a future in mind for you. It is not the one you have been imagining.', 15, 19, [
    o('Follow their plan', 'Keep the peace.', 'You did what was expected and wondered whose life you were living.', {'life.happiness': -2, 'life.reputation': 2}),
    o('Tell them your plan', 'Risk the argument.', 'It was a hard dinner. They came around, mostly.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Say nothing and apply anyway', 'Quiet rebellion.', 'You sent the form and told them later.', {'life.smarts': 2, 'life.happiness': 1}),
  ]),
  e('t_mental_health', 'The dark weeks', 'You have stopped enjoying things you used to love. You do not know how to say it.', 14, 19, [
    o('Tell a friend', 'Break the silence.', 'They said they had felt it too. You were less alone.', {'life.happiness': 4, 'life.health': 1}),
    o('Tell a parent', 'Ask for help.', 'Your mother found a counsellor. It took time.', {'life.happiness': 3, 'life.health': 2, 'life.money': -300}),
    o('Keep it inside', 'Carry it.', 'You got through the year and carried it further than you should have.', {'life.happiness': -4, 'life.health': -2}),
  ]),
  e('t_first_car', 'The first car', 'A rusting hatchback is for sale for less than a month\'s wages.', 17, 19, [
    o('Buy it', 'Freedom.', 'It broke down twice a month and you loved it.', {'life.money': -1500, 'life.happiness': 4}, emits: [{'type': 'LifeCar', 'name': 'a rusting hatchback'}]),
    o('Save for something better', 'Patience.', 'You kept taking the bus and saved the difference.', {'life.money': 500, 'life.smarts': 1}),
  ]),
  e('t_peer_pressure', 'The group decision', 'Your friends are going somewhere you know is a bad idea. They are waiting for you.', 14, 18, [
    o('Go with them', 'Belong.', 'It went wrong in a small way. You were glad it was not worse.', {'life.happiness': 1, 'life.reputation': -2}),
    o('Say no', 'Stand alone.', 'You went home. They were angry for a day.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Suggest something else', 'Redirect.', 'You talked them into a better plan. Everyone had fun.', {'life.reputation': 3, 'life.smarts': 2}),
  ]),
  e('t_school_play_lead', 'The lead role', 'The drama teacher wants you for the main part. Rehearsals are every night for six weeks.', 14, 18, [
    o('Take it', 'Be seen.', 'You were good. The applause was a drug.', {'life.fame': 3, 'life.happiness': 4, 'life.reputation': 2}),
    o('Take a smaller part', 'Less pressure.', 'You enjoyed it and slept.', {'life.happiness': 2}),
    o('Decline', 'Exams matter more.', 'You studied and got the grades. The play was fine without you.', {'life.grades': 2}),
  ]),
  e('t_online', 'The internet', 'You have found a forum where strangers argue about everything. You have opinions.', 13, 19, [
    o('Join the argument', 'Find your people.', 'You made friends you never met and learned to write fast.', {'life.smarts': 2, 'life.happiness': 2, 'life.fame': 1}),
    o('Read and learn', 'Lurk.', 'You absorbed a lot and said little.', {'life.smarts': 3}),
    o('Log off', 'Real life is outside.', 'You closed the tab and went to the park.', {'life.health': 2, 'life.happiness': 1}),
  ]),
  e('t_teacher_conflict', 'The unfair grade', 'You worked hard on the essay and got a mark you do not believe.', 14, 19, [
    o('Appeal it', 'Make your case.', 'The teacher re-read it and raised the mark. You learned to advocate.', {'life.grades': 2, 'life.reputation': 2}),
    o('Accept it', 'Not worth it.', 'You resented it quietly.', {'life.happiness': -1}),
    o('Stop trying in that class', 'Withdraw.', 'Your grade slipped further.', {'life.grades': -3, 'life.happiness': -1}),
  ]),
  e('t_first_apartment', 'Moving out', 'A friend has a room going in a shared flat. Your parents think you are too young.', 17, 19, [
    o('Take the room', 'Independence.', 'You learned to cook badly and pay bills on time.', {'life.happiness': 3, 'life.money': -1200, 'life.smarts': 2}, emits: [{'type': 'LifeHome', 'home': 'shared house', 'debt': 0}]),
    o('Stay home and save', 'Sensible.', 'You saved money and lost some privacy.', {'life.money': 800, 'life.happiness': -1}),
  ]),
  e('t_relationship_pressure', 'The next step', 'Your partner wants to make the relationship official. You are not sure.', 16, 19, [
    o('Commit', 'Try it.', 'You became a couple in public and learned what that costs.', {'life.happiness': 3}, emits: [{'type': 'LifePartner', 'relation': 'partner'}]),
    o('Ask for time', 'Honest.', 'They gave you a month. You used it to think.', {'life.smarts': 1, 'life.happiness': 1}),
    o('End it', 'Clean break.', 'It hurt and it was right.', {'life.happiness': -2, 'life.reputation': 1}),
  ]),
  e('t_school_prize', 'The prize', 'You have won something the whole school will hear about.', 15, 18, [
    o('Accept it graciously', 'Class.', 'You thanked the teacher who helped and meant it.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Act like it was easy', 'Cool.', 'People found you insufferable for a term.', {'life.reputation': -1, 'life.happiness': 1}),
  ]),
  e('t_family_illness', 'A parent is ill', 'Your father has been in hospital for a week and nobody will tell you how bad it is.', 13, 19, [
    o('Ask the doctor', 'Get the truth.', 'You understood more than they wanted you to. It made you older.', {'life.smarts': 2, 'life.happiness': -3}),
    o('Help at home', 'Do what you can.', 'You cooked, cleaned and kept the house running.', {'life.reputation': 3, 'life.happiness': -1, 'life.health': -1}),
    o('Stay out of the house', 'It is too much.', 'You spent the week at a friend\'s. You felt guilty for years.', {'life.happiness': -2}),
  ]),
  e('t_risk', 'The shortcut', 'A group is planning something that could go very wrong. They want you there.', 15, 19, [
    o('Go along', 'You are young.', 'It went wrong. Nobody was hurt, but the police were called.', {'life.reputation': -3, 'life.happiness': -2}, emits: [{'type': 'LifeCrime', 'amount': 12}]),
    o('Walk away', 'Not this time.', 'You left. They did it without you.', {'life.reputation': 1, 'life.happiness': 1}),
    o('Talk them out of it', 'Use your head.', 'You found a safer way to do the same thing.', {'life.smarts': 3, 'life.reputation': 2}),
  ]),
  e('t_school_leaving', 'The last day', 'Uniforms in the bin, signatures on shirts, and a building you will not enter again.', 16, 19, [
    o('Celebrate properly', 'One last night.', 'You stayed out until sunrise with people you may never see again.', {'life.happiness': 5, 'life.health': -1}),
    o('Leave quietly', 'No fuss.', 'You walked out at the bell and felt the door close behind you.', {'life.happiness': 1, 'life.smarts': 1}),
    o('Thank the teachers who mattered', 'Say it.', 'Two of them remembered you for the rest of their careers.', {'life.reputation': 3, 'life.happiness': 3}),
  ]),
  e('t_first_vote', 'The first vote', 'An election is on. You are old enough, just, and nobody has explained what any of it means.', 18, 19, [
    o('Vote for the party your parents support', 'Family tradition.', 'You put the paper in the box and felt part of something.', {'life.reputation': 1, 'life.happiness': 1}),
    o('Vote for the opposite', 'Make your own mark.', 'It felt good and slightly petty.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Do not vote', 'None of them.', 'You stayed home. Someone else decided for you.', {'life.happiness': -1}),
  ]),
  e('t_mentor', 'Someone takes an interest', 'An adult outside your family thinks you have something and offers to help.', 15, 19, [
    o('Accept the help', 'Let them in.', 'They opened a door you did not know existed.', {'life.smarts': 3, 'life.reputation': 2, 'life.happiness': 2}),
    o('Be suspicious', 'Why you?', 'You kept your distance. The offer expired.', {'life.happiness': -1}),
  ]),
  e('t_identity', 'Who are you', 'You have started to notice that the person you are at home is not the person you are with friends.', 14, 19, [
    o('Be the same everywhere', 'Integrity.', 'It cost you some friends and gained you a reputation for being real.', {'life.reputation': 3, 'life.happiness': 2}),
    o('Keep the masks', 'Adapt.', 'You got good at reading rooms and bad at being known.', {'life.smarts': 2, 'life.happiness': -1}),
    o('Try on new selves', 'Experiment.', 'You changed your clothes, music and opinions twice in a year.', {'life.happiness': 2, 'life.looks': 1}),
  ]),
  e('t_school_work_experience', 'Work experience', 'A week in an office where nobody has time for you.', 15, 18, [
    o('Make yourself useful', 'Find the work.', 'You did the jobs nobody wanted and got a reference.', {'life.smarts': 2, 'life.reputation': 2, 'life.money': 200}),
    o('Watch and learn', 'Observe.', 'You saw how an office really works and decided what you did not want.', {'life.smarts': 2}),
    o('Coast', 'It is one week.', 'You drank tea and left early. Nobody remembered you.', {'life.happiness': 1}),
  ]),
  e('t_family_argument', 'The big argument', 'Something has been building for years and tonight it comes out at the dinner table.', 14, 19, [
    o('Say everything', 'No filter.', 'It was brutal and honest. Something shifted.', {'life.happiness': -2, 'life.reputation': 1}),
    o('Leave the table', 'Remove yourself.', 'You walked out and stayed with a friend for two nights.', {'life.happiness': -3}),
    o('Apologise first', 'De-escalate.', 'You took the blame you did not entirely own. The house went quiet.', {'life.happiness': 1, 'life.reputation': 2}),
  ]),
  e('t_school_trip_abroad', 'The school trip abroad', 'A coach, a ferry and three days in a city where you do not speak the language.', 14, 18, [
    o('Explore', 'Get lost on purpose.', 'You found a square, a bakery and a story you told for years.', {'life.happiness': 4, 'life.smarts': 2, 'life.money': -500}, requires: {'cash': 500}),
    o('Stay with the group', 'Safe.', 'You saw the sights and remembered the bus.', {'life.happiness': 1}),
    o('Skip the museum', 'Find the real city.', 'You met locals and missed the roll call.', {'life.happiness': 3, 'life.reputation': -1}),
  ]),
  e('t_health_scare', 'A scare', 'A lump, a fainting spell or a test result nobody will explain over the phone.', 15, 19, [
    o('Get it checked', 'Do not wait.', 'It was nothing serious. The wait changed how you saw your body.', {'life.health': 2, 'life.happiness': -1, 'life.money': -300}),
    o('Ignore it', 'It will pass.', 'It did, eventually. You worried in private for months.', {'life.health': -2, 'life.happiness': -2}),
  ]),
  e('t_ambition', 'The plan', 'You have started to want something specific and large. It frightens you a little.', 16, 19, [
    o('Write it down', 'Make it real.', 'You kept the note. It shaped the next twenty years.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Tell someone', 'Say it out loud.', 'They did not laugh. That mattered.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Keep it secret', 'Protect it.', 'You worked on it quietly and told nobody until it was true.', {'life.smarts': 2}),
  ]),
  e('t_school_friend_money', 'The loan', 'A friend needs money urgently and promises to pay you back on Friday.', 15, 19, [
    o('Lend it', 'Trust.', 'Friday came and went. So did the friendship, slowly.', {'life.money': -300, 'life.happiness': -1, 'life.reputation': 1}),
    o('Say no', 'Boundaries.', 'They were angry. You kept your money and your peace.', {'life.money': 0, 'life.happiness': 1}),
    o('Give it as a gift', 'No debt between friends.', 'You told them not to pay it back. They never forgot.', {'life.money': -300, 'life.reputation': 3, 'life.happiness': 2}),
  ]),
];
