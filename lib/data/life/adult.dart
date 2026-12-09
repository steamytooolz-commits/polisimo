import 'life_event.dart';

/// Ages 30-44: the load-bearing years. Career, marriage, children, mortgages,
/// parents who need care and the first real consequences.
final List<LifeEventDef> adultEvents = [
  e('a_career_peak', 'The next rung', 'There is a job above yours and two people who want it. One of them is you.', 30, 40, [
    o('Campaign for it openly', 'Play to win.', 'You made your case to everyone who mattered.', {'life.money': 5000, 'life.reputation': 2, 'life.happiness': 1}, emits: [{'type': 'LifeJob', 'title': 'Head of department', 'salary': 58000}]),
    o('Undermine the rival', 'Win dirty.', 'You got the job and a reputation you did not want.', {'life.money': 5000, 'life.reputation': -3, 'life.happiness': 1}, emits: [{'type': 'LifeJob', 'title': 'Head of department', 'salary': 58000}]),
    o('Step back', 'Let them have it.', 'You kept your evenings and your integrity.', {'life.happiness': 3, 'life.reputation': 1}),
  ], tags: ['working']),
  e('a_child_school', 'The school choice', 'Your child is old enough for school and the good one has a waiting list.', 30, 40, [
    o('Move house for the catchment', 'Prioritise education.', 'You moved, paid more and got in.', {'life.money': -8000, 'life.debt': 10000, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'mortgage', 'debt': 10000}]),
    o('Take the local school', 'Community.', 'Your child made friends on the street and walked to school.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Pay for private school', 'Buy advantage.', 'It cost a fortune and your child was fine.', {'life.money': -12000, 'life.happiness': 1}),
  ], tags: ['parent']),
  e('a_marriage_rut', 'The routine', 'You and your partner have become very good at running a household and very bad at talking.', 30, 44, [
    o('Plan something together', 'Make time.', 'A weekend away reminded you why you chose each other.', {'life.money': -800, 'life.happiness': 4}),
    o('Go to counselling', 'Do the work.', 'It was hard and it helped.', {'life.money': -1500, 'life.happiness': 3}),
    o('Accept the silence', 'It is fine.', 'You lived alongside each other for years.', {'life.happiness': -2}),
  ], tags: ['married']),
  e('a_affair_offer', 'The offer', 'Someone has made it clear they are interested. You are married and flattered.', 30, 44, [
    o('Walk away', 'Choose your life.', 'You went home and held your partner a little tighter.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Start an affair', 'Risk everything.', 'It was thrilling and exhausting and it ended badly.', {'life.happiness': 1, 'life.reputation': -4}, emits: [{'type': 'LifeAffair'}]),
    o('Tell your partner', 'Honesty.', 'The conversation was awful and saved something.', {'life.happiness': 1, 'life.reputation': 2}),
  ], tags: ['married']),
  e('a_parent_ill', 'A parent declines', 'Your mother has stopped recognising the street she has lived on for forty years.', 35, 44, [
    o('Move her in', 'Care for her.', 'Your life got smaller and your children learned something.', {'life.money': -3000, 'life.happiness': -1, 'life.reputation': 3}),
    o('Find a care home', 'Professional care.', 'It was the right decision and it felt like a betrayal.', {'life.money': -6000, 'life.happiness': -2}),
    o('Share the load with siblings', 'Teamwork.', 'You argued about money and did it anyway.', {'life.money': -2000, 'life.happiness': 1, 'life.reputation': 2}),
  ]),
  e('a_job_loss', 'The redundancy', 'The company is restructuring and your name is on the list.', 30, 44, [
    o('Take the package and retrain', 'Start again.', 'You used the money to learn something new.', {'life.money': 3000, 'life.smarts': 3, 'life.happiness': -1}, emits: [{'type': 'LifeJob', 'title': 'Unemployed', 'salary': 0}]),
    o('Fight it', 'Push back.', 'You kept your job and lost your trust in the company.', {'life.money': 1000, 'life.reputation': 1, 'life.happiness': -2}),
    o('Start your own thing', 'Bet on yourself.', 'It was harder than you expected and yours.', {'life.money': -2000, 'life.debt': 5000, 'life.happiness': 2, 'life.smarts': 2}, emits: [{'type': 'LifeJob', 'title': 'Self-employed', 'salary': 28000}]),
  ], tags: ['working']),
  e('a_health_warning', 'The doctor is serious', 'Your blood pressure is high enough that the doctor uses the word "now".', 35, 44, [
    o('Change your life', 'Take it seriously.', 'You lost weight, walked daily and felt ten years younger.', {'life.health': 6, 'life.looks': 2, 'life.happiness': 2}),
    o('Take the tablets and carry on', 'Manage it.', 'The numbers improved and the habits stayed.', {'life.health': 2, 'life.happiness': 0}),
    o('Ignore it', 'You feel fine.', 'It caught up with you at fifty.', {'life.health': -5}),
  ]),
  e('a_child_trouble', 'The school call', 'Your child has been in a fight and the school wants you there today.', 32, 44, [
    o('Listen to your child first', 'Find out why.', 'The story was not the one the school told.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Back the school', 'Discipline.', 'Your child stopped telling you things.', {'life.happiness': -2}),
    o('Take time off work', 'Show up.', 'You lost a day and your child remembered.', {'life.money': -300, 'life.happiness': 3}),
  ], tags: ['parent']),
  e('a_promotion_trade', 'The relocation', 'A promotion comes with a move to another city. Your family has roots here.', 32, 44, [
    o('Take it and move', 'Career.', 'The family followed and struggled to settle.', {'life.money': 6000, 'life.happiness': -2, 'life.reputation': 1}, emits: [{'type': 'LifeJob', 'title': 'Regional director', 'salary': 72000}, {'type': 'LifeMove', 'region': 'Coastal Cities'}]),
    o('Decline and stay', 'Family.', 'You kept the life you had built.', {'life.happiness': 3, 'life.reputation': -1}),
    o('Negotiate remote work', 'Try for both.', 'They agreed for six months and then changed their minds.', {'life.smarts': 2, 'life.money': 2000, 'life.happiness': 1}),
  ], tags: ['working']),
  e('a_money_windfall', 'The inheritance', 'A relative has died and left you more money than you have ever seen at once.', 30, 44, [
    o('Invest it', 'Build security.', 'You put it away and let it grow.', {'life.money': 15000, 'life.smarts': 2}),
    o('Pay off the mortgage', 'Breathe.', 'The monthly weight lifted.', {'life.money': -5000, 'life.debt': -30000, 'life.happiness': 4}),
    o('Spend it on a year you will remember', 'Live.', 'You travelled and came back with stories.', {'life.money': -8000, 'life.happiness': 6}),
  ]),
  e('a_friend_divorce', 'A friend\'s divorce', 'Your closest friend is going through a divorce and needs somewhere to stay.', 30, 44, [
    o('Take them in', 'Open the door.', 'It was crowded and good.', {'life.happiness': 2, 'life.reputation': 3, 'life.money': -500}),
    o('Help with money', 'Practical support.', 'You paid for a lawyer\'s letter.', {'life.money': -2000, 'life.reputation': 2}),
    o('Stay out of it', 'Not your marriage.', 'The friendship cooled.', {'life.happiness': -1}),
  ]),
  e('a_parent_death', 'A parent dies', 'The phone rings at six in the morning and you know before you answer.', 35, 44, [
    o('Take time to grieve', 'Stop.', 'You took two weeks and let yourself feel it.', {'life.happiness': -4, 'life.health': 1}),
    o('Organise everything', 'Be useful.', 'You planned the funeral and cried in the car afterwards.', {'life.reputation': 3, 'life.happiness': -3}),
    o('Throw yourself into work', 'Avoid it.', 'The grief waited and arrived later.', {'life.money': 1000, 'life.happiness': -4}),
  ]),
  e('a_child_talent', 'Your child is good at something', 'A teacher says your child has real ability and needs support.', 32, 44, [
    o('Pay for lessons', 'Invest.', 'You found the money and watched them bloom.', {'life.money': -3000, 'life.happiness': 4, 'life.reputation': 2}),
    o('Encourage without pressure', 'Let them choose.', 'They kept it as a joy rather than a career.', {'life.happiness': 3}),
    o('Push hard', 'Ambition by proxy.', 'They got very good and stopped enjoying it.', {'life.happiness': -1, 'life.reputation': 1}),
  ], tags: ['parent']),
  e('a_burnout', 'The wall', 'You cannot get out of bed on Monday and it is not the flu.', 32, 44, [
    o('Take medical leave', 'Stop.', 'You rested for six weeks and came back human.', {'life.health': 4, 'life.happiness': 3, 'life.money': -1500}),
    o('Cut your hours', 'Rebalance.', 'You earned less and slept more.', {'life.money': -2000, 'life.health': 3, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'Part-time consultant', 'salary': 30000}]),
    o('Push through', 'You cannot stop.', 'You got through the year and paid for it later.', {'life.health': -4, 'life.happiness': -3, 'life.money': 2000}),
  ], tags: ['working']),
  e('a_investment', 'The opportunity', 'A friend has a business idea and needs investors. It could double your money or lose it.', 30, 44, [
    o('Invest', 'Take the bet.', 'It worked, mostly.', {'life.money': 6000, 'life.smarts': 2, 'life.happiness': 1}),
    o('Invest a little', 'Hedge.', 'You put in what you could afford and stayed friends.', {'life.money': 1500, 'life.happiness': 1}),
    o('Say no', 'Keep it simple.', 'The business failed a year later.', {'life.smarts': 1}),
  ], tags: ['rich']),
  e('a_house_move', 'The bigger house', 'You have outgrown the flat. The mortgage would stretch you.', 32, 44, [
    o('Buy the house', 'Space.', 'You moved and spent weekends fixing things.', {'life.money': -12000, 'life.debt': 70000, 'life.happiness': 3}, emits: [{'type': 'LifeHome', 'home': 'house', 'debt': 70000}]),
    o('Extend the flat', 'Stay put.', 'You built a small room and stayed in the neighbourhood.', {'life.money': -6000, 'life.debt': 10000, 'life.happiness': 2}),
    o('Wait', 'Not yet.', 'Prices rose. You stayed.', {'life.happiness': -1}),
  ], tags: ['working']),
  e('a_marriage_child_tension', 'Different ideas', 'You and your partner disagree about how to raise your child and neither of you is backing down.', 32, 44, [
    o('Find a compromise', 'Both.', 'You wrote rules you could both live with.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Let them win', 'Peace.', 'You resented it quietly.', {'life.happiness': -2}),
    o('Go to a mediator', 'Outside help.', 'It cost money and saved the argument.', {'life.money': -800, 'life.happiness': 3}),
  ], tags: ['parent']),
  e('a_old_friend_debt', 'The request', 'A friend from university needs a large loan and is embarrassed to ask.', 30, 44, [
    o('Lend it', 'Trust.', 'They paid back half and disappeared.', {'life.money': -4000, 'life.happiness': -2, 'life.reputation': 1}),
    o('Lend what you can lose', 'Clear limit.', 'It was enough and the friendship survived.', {'life.money': -1000, 'life.happiness': 2}),
    o('Refuse', 'Protect your family.', 'You said no and felt awful.', {'life.happiness': -1}),
  ]),
  e('a_career_crisis', 'The mistake', 'A decision you made has cost the company a lot of money. Your name is on it.', 32, 44, [
    o('Own it', 'Take responsibility.', 'You apologised, fixed it and kept your job.', {'life.reputation': 2, 'life.happiness': -2}),
    o('Blame the team', 'Survive.', 'You survived and lost the room.', {'life.reputation': -3, 'life.happiness': 1}),
    o('Resign', 'Leave first.', 'You left before they could push you.', {'life.money': -2000, 'life.reputation': 1, 'life.happiness': -1}, emits: [{'type': 'LifeJob', 'title': 'Unemployed', 'salary': 0}]),
  ], tags: ['working']),
  e('a_child_born', 'Another child', 'Your family is growing again, and so is the cost of everything.', 30, 42, [
    o('Have another', 'Full house.', 'The house got louder and warmer.', {'life.money': -3000, 'life.happiness': 5}, emits: [{'type': 'LifeChild'}]),
    o('Decide this is enough', 'Complete.', 'You stopped and felt settled.', {'life.happiness': 2}),
  ], tags: ['married']),
  e('a_body_change', 'The mirror at forty', 'Your body has changed in ways you did not agree to.', 38, 44, [
    o('Train and eat well', 'Fight it.', 'You got fitter than you were at thirty.', {'life.health': 5, 'life.looks': 3}),
    o('Accept it', 'Peace.', 'You stopped comparing yourself to a photograph.', {'life.happiness': 3}),
    o('Spend on treatments', 'Buy time.', 'It cost money and helped a little.', {'life.money': -3000, 'life.looks': 2}),
  ]),
  e('a_family_secret', 'The letter', 'A letter arrives from someone claiming to be a relative you have never heard of.', 34, 44, [
    o('Meet them', 'Open the door.', 'The story was true and complicated.', {'life.happiness': 2, 'life.smarts': 2}),
    o('Ask your parents', 'Get the facts.', 'Your mother told you something she had carried for forty years.', {'life.happiness': -1, 'life.smarts': 2}),
    o('Ignore it', 'Not now.', 'The letter went in a drawer.', {'life.happiness': -1}),
  ]),
  e('a_community_lead', 'The residents\' group', 'Your street is fighting a development and needs someone to lead the campaign.', 30, 44, [
    o('Lead it', 'Stand up.', 'You learned how planning works and made enemies.', {'life.reputation': 3, 'life.fame': 2, 'life.happiness': 1}),
    o('Help behind the scenes', 'Support.', 'You did the paperwork and kept the group together.', {'life.smarts': 2, 'life.reputation': 2}),
    o('Stay out', 'Let others.', 'The development went ahead.', {'life.happiness': -1}),
  ]),
  e('a_job_offer_rival', 'The rival', 'Someone you trained has been promoted above you.', 30, 44, [
    o('Congratulate them', 'Grace.', 'It cost you something and earned respect.', {'life.reputation': 2, 'life.happiness': -1}),
    o('Ask for a review of your pay', 'Self-advocate.', 'You got a raise and a clearer path.', {'life.money': 3000, 'life.smarts': 2}),
    o('Start looking elsewhere', 'Move.', 'You found a better job within a year.', {'life.money': 4000, 'life.happiness': 2}, emits: [{'type': 'LifeJob', 'title': 'Senior manager', 'salary': 62000}]),
  ], tags: ['working']),
  e('a_marriage_end', 'The end', 'You have both known for a while. Tonight one of you says it.', 35, 44, [
    o('Separate amicably', 'Keep it civil.', 'You divided the furniture and the years.', {'life.money': -8000, 'life.happiness': -3, 'life.reputation': 1}, emits: [{'type': 'LifeDivorce'}]),
    o('Fight over everything', 'Let it out.', 'The lawyers got the house.', {'life.money': -15000, 'life.happiness': -4, 'life.reputation': -1}, emits: [{'type': 'LifeDivorce'}]),
    o('Try again', 'One more time.', 'You stayed and worked at it.', {'life.money': -2000, 'life.happiness': 1}),
  ], tags: ['married']),
  e('a_child_teen', 'Your teenager', 'Your child has become a person with opinions and a locked door.', 38, 44, [
    o('Give them space', 'Respect it.', 'They came back when they were ready.', {'life.happiness': 2}),
    o('Ask questions', 'Stay close.', 'They rolled their eyes and answered anyway.', {'life.happiness': 3}),
    o('Enforce the rules', 'Structure.', 'It was a loud year.', {'life.happiness': -1, 'life.reputation': 1}),
  ], tags: ['parent']),
  e('a_dream_job', 'The call', 'Someone you admire offers you the job you have wanted since you were twenty.', 34, 44, [
    o('Take it', 'Say yes.', 'It was everything you hoped and harder than you imagined.', {'life.money': 6000, 'life.happiness': 5, 'life.health': -2}, emits: [{'type': 'LifeJob', 'title': 'Director', 'salary': 85000}]),
    o('Negotiate first', 'Do it properly.', 'You got the terms you needed.', {'life.money': 8000, 'life.smarts': 2, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'Director', 'salary': 88000}]),
    o('Turn it down', 'Life first.', 'You stayed where you were and wondered.', {'life.happiness': -1}),
  ], tags: ['working']),
  e('a_health_scare_2', 'The lump', 'You found something while showering and have an appointment on Thursday.', 34, 44, [
    o('Go and tell your partner', 'Do not carry it alone.', 'It was benign. The week changed you.', {'life.health': 2, 'life.happiness': 2}),
    o('Go alone', 'Handle it.', 'You sat in the waiting room and read the same poster forty times.', {'life.health': 2, 'life.happiness': -1}),
    o('Cancel the appointment', 'It is probably nothing.', 'You found it again six months later, larger.', {'life.health': -6}),
  ]),
  e('a_money_trouble', 'The letter', 'A final demand has arrived and the account is empty before payday.', 30, 44, [
    o('Call the lender', 'Negotiate.', 'They gave you three months and you paid it.', {'life.money': -1000, 'life.debt': -2000, 'life.happiness': -1}),
    o('Borrow from family', 'Ask for help.', 'They helped and you felt twelve years old.', {'life.money': 2000, 'life.debt': 2000, 'life.reputation': -1}),
    o('Ignore it', 'Not today.', 'The debt grew and the calls started.', {'life.debt': 4000, 'life.happiness': -3}),
  ], tags: ['debt']),
  e('a_friend_wedding_2', 'A second wedding', 'A friend is marrying again and invites everyone from the old crowd.', 32, 44, [
    o('Go and celebrate', 'Show up.', 'You saw people you had not seen in years and liked them.', {'life.happiness': 4, 'life.money': -300}),
    o('Send a gift and stay home', 'Polite.', 'You saved the evening and missed the stories.', {'life.money': -100, 'life.happiness': 1}),
  ]),
  e('a_career_public', 'The interview', 'A newspaper wants to profile you as a local success story.', 32, 44, [
    o('Do it', 'Be seen.', 'The piece was flattering and brought attention.', {'life.fame': 4, 'life.reputation': 2, 'life.happiness': 2}),
    o('Decline', 'Private life.', 'You kept your name out of it.', {'life.happiness': 1}),
    o('Control the questions', 'Prepare.', 'You gave a good interview and revealed less.', {'life.fame': 2, 'life.smarts': 2}),
  ], tags: ['working']),
  e('a_child_health', 'Your child is ill', 'A fever that will not break and a night in a hospital chair.', 30, 44, [
    o('Stay at the hospital', 'Be there.', 'You slept in a plastic chair and held their hand.', {'life.health': -2, 'life.happiness': 2, 'life.reputation': 2}),
    o('Share shifts with your partner', 'Teamwork.', 'You both got some sleep and neither of you was alone.', {'life.happiness': 2}),
    o('Keep working', 'You cannot stop.', 'You answered emails in the corridor and felt guilty.', {'life.money': 300, 'life.happiness': -2}),
  ], tags: ['parent']),
  e('a_moving_parent', 'A parent moves in', 'Your father cannot manage the stairs any more. There is a spare room.', 38, 44, [
    o('Move him in', 'Family duty.', 'The house got quieter and more complicated.', {'life.money': -2000, 'life.happiness': -1, 'life.reputation': 3}),
    o('Find sheltered housing', 'Independence.', 'He hated it for a month and then made friends.', {'life.money': -3000, 'life.happiness': 1}),
    o('Ask siblings to share', 'Fairness.', 'It caused an argument and a rota.', {'life.money': -1000, 'life.happiness': 1}),
  ]),
  e('a_dream_deferred', 'The thing you did not do', 'You meet someone who did the thing you always said you would do.', 34, 44, [
    o('Start now', 'It is not too late.', 'You signed up for the course and felt alive.', {'life.smarts': 3, 'life.happiness': 4, 'life.money': -1500}),
    o('Be happy for them', 'Let it go.', 'You accepted the path you chose.', {'life.happiness': 1}),
    o('Feel the regret', 'Sit with it.', 'It ached for a week and then softened.', {'life.happiness': -2}),
  ]),
  e('a_public_gaffe', 'The hot mic', 'You said something at a private event that has been recorded and shared.', 32, 44, [
    o('Apologise immediately', 'Get ahead of it.', 'The apology was accepted and the clip faded.', {'life.reputation': -1, 'life.happiness': -1}),
    o('Double down', 'Stand by it.', 'It became a bigger story.', {'life.reputation': -3, 'life.fame': 2}),
    o('Blame the recording', 'Deny the context.', 'Nobody believed you.', {'life.reputation': -2}),
  ]),
  e('a_charity', 'The cause', 'A charity asks you to chair their fundraising dinner.', 32, 44, [
    o('Accept', 'Give your name.', 'You raised more than they expected and met useful people.', {'life.reputation': 4, 'life.fame': 2, 'life.happiness': 2}),
    o('Donate instead', 'Money not time.', 'It helped and nobody noticed.', {'life.money': -1000, 'life.reputation': 1}),
    o('Decline', 'No time.', 'Someone else chaired it.', {'life.happiness': 0}),
  ]),
  e('a_family_holiday', 'The family holiday', 'Two weeks, four people and a small caravan. Everyone has an opinion.', 30, 44, [
    o('Make it an adventure', 'Lean in.', 'It rained for ten days and the children loved it.', {'life.happiness': 5, 'life.money': -1500}),
    o('Book something easier', 'Comfort.', 'It was restful and forgettable.', {'life.happiness': 2, 'life.money': -2500}),
    o('Stay home and do jobs', 'Practical.', 'The house got fixed and nobody felt rested.', {'life.money': 500, 'life.happiness': -2}),
  ], tags: ['parent']),
  e('a_colleague_betrayal', 'The credit', 'A colleague presented your work as their own in front of the whole company.', 30, 44, [
    o('Correct it publicly', 'Do not let it stand.', 'You were direct and it worked.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Speak to them privately', 'Give them a chance.', 'They apologised and did it again six months later.', {'life.reputation': 1, 'life.happiness': 0}),
    o('Let it go', 'Not worth it.', 'You grew bitter and they got promoted.', {'life.happiness': -3}),
  ], tags: ['working']),
  e('a_second_chance', 'The apology', 'Someone who hurt you years ago wants to meet and say sorry.', 30, 44, [
    o('Meet them', 'Hear it.', 'It did not fix anything and it helped.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Refuse', 'Protect your peace.', 'You said no and felt lighter.', {'life.happiness': 2}),
    o('Ask for more than words', 'Make it real.', 'They did something concrete. You respected it.', {'life.reputation': 2, 'life.smarts': 1}),
  ]),
  e('a_house_debt', 'The remortgage', 'The rates have moved and the monthly payment has jumped.', 32, 44, [
    o('Fix the rate', 'Certainty.', 'You paid a little more and slept better.', {'life.money': -500, 'life.happiness': 2}),
    o('Shop around', 'Do the work.', 'You found a better deal and saved.', {'life.money': 1000, 'life.smarts': 2}),
    o('Borrow more', 'Consolidate.', 'The debt grew and the pressure eased for a year.', {'life.debt': 8000, 'life.happiness': 1}),
  ], tags: ['debt']),
  e('a_child_friend', 'Your child\'s friend', 'Your child\'s friend is being neglected at home and has started staying for dinner.', 34, 44, [
    o('Feed them and listen', 'Open the door.', 'You became a safe place for a child who needed one.', {'life.reputation': 4, 'life.happiness': 3, 'life.money': -500}),
    o('Tell the school', 'Get help.', 'It started a process that helped.', {'life.reputation': 2, 'life.smarts': 1}),
    o('Keep your distance', 'Not your family.', 'Your child stopped inviting them.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('a_midlife_idea', 'The idea', 'You have an idea for something that could change your work and your life.', 36, 44, [
    o('Pursue it', 'Try.', 'You built it in the evenings and it went somewhere.', {'life.smarts': 3, 'life.happiness': 4, 'life.money': -2000}),
    o('Share it with your boss', 'Team player.', 'They took it and ran with it. You got a bonus.', {'life.money': 2000, 'life.reputation': 1, 'life.happiness': -1}),
    o('Write it down and wait', 'Not yet.', 'The notebook stayed in a drawer.', {'life.happiness': -1}),
  ]),
  e('a_sibling_fallout', 'The argument', 'An argument about your parents\' care has turned into something bigger.', 34, 44, [
    o('Apologise for your part', 'Repair.', 'It took a year and the relationship survived.', {'life.happiness': 2, 'life.reputation': 2}),
    o('Hold your ground', 'Principle.', 'You did not speak for two years.', {'life.happiness': -3}),
    o('Suggest a mediator', 'Outside help.', 'It was awkward and fair.', {'life.money': -500, 'life.happiness': 2}),
  ], tags: ['sibling']),
  e('a_health_family', 'The family history', 'A relative has been diagnosed with something that runs in families.', 34, 44, [
    o('Get tested', 'Know.', 'The result was clear and you changed your habits.', {'life.health': 3, 'life.happiness': 1, 'life.money': -500}),
    o('Change your lifestyle anyway', 'Act without knowing.', 'You ate better and moved more.', {'life.health': 4}),
    o('Avoid it', 'Not yet.', 'The worry stayed in the background.', {'life.health': -3, 'life.happiness': -1}),
  ]),
  e('a_job_meaning', 'The pointless job', 'You are paid well to do something that no longer seems to matter.', 34, 44, [
    o('Find meaning outside work', 'Balance.', 'You volunteered and felt useful again.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Change careers', 'Start again.', 'You took a pay cut for purpose.', {'life.money': -4000, 'life.happiness': 5}, emits: [{'type': 'LifeJob', 'title': 'Community worker', 'salary': 30000}]),
    o('Keep going', 'The money is real.', 'You stayed and bought things.', {'life.money': 4000, 'life.happiness': -1}),
  ], tags: ['working']),
  e('a_teen_rebellion', 'The trouble', 'Your teenager has been caught doing something that could follow them for years.', 38, 44, [
    o('Get them a lawyer', 'Protect them.', 'It cost money and kept it off the record.', {'life.money': -3000, 'life.reputation': 1, 'life.happiness': 1}),
    o('Let them face it', 'Consequences.', 'They were angry and learned something.', {'life.happiness': -1, 'life.reputation': 1}),
    o('Blame the school', 'Denial.', 'Your child learned that nothing was their fault.', {'life.happiness': -2}),
  ], tags: ['parent']),
  e('a_house_fire', 'The flood', 'A pipe burst while you were away and the ground floor is ruined.', 32, 44, [
    o('Claim on insurance', 'Use the system.', 'It took months and the house came back.', {'life.money': -2000, 'life.happiness': -2}),
    o('Fix it yourself', 'Save money.', 'You learned plumbing and lost a summer.', {'life.money': 1000, 'life.health': -2, 'life.smarts': 2}),
    o('Move out while it is fixed', 'Sanity.', 'You spent six weeks in a rental.', {'life.money': -3000, 'life.happiness': 1}),
  ]),
  e('a_political_opportunity', 'The selection', 'A safe seat is open and the party is looking for a candidate with a real career behind them.', 34, 44, [
    o('Apply', 'Step forward.', 'You were shortlisted and started learning the game.', {'life.reputation': 3, 'life.fame': 2, 'life.happiness': 2}, emits: [{'type': 'LifePolitics'}]),
    o('Support a friend', 'Stay local.', 'They won and remembered.', {'life.reputation': 2}),
    o('Decline', 'Not your life.', 'You kept your weekends.', {'life.happiness': 1}),
  ], excludes: ['politics']),
  e('a_marriage_anniversary', 'The anniversary', 'Twenty years, or ten, and neither of you has planned anything.', 34, 44, [
    o('Plan something', 'Make the effort.', 'You recreated your first date badly and laughed all night.', {'life.money': -500, 'life.happiness': 4}),
    o('Talk about the years', 'Reflect.', 'You said things you had not said in a decade.', {'life.happiness': 3}),
    o('Let it pass', 'It is only a date.', 'Your partner noticed.', {'life.happiness': -2}),
  ], tags: ['married']),
  e('a_child_move_out', 'The first move out', 'Your eldest is leaving for university or a job and the house is suddenly bigger.', 42, 44, [
    o('Help them pack', 'Let go.', 'You drove them there and cried on the way home.', {'life.happiness': 2, 'life.money': -1000}),
    o('Ask them to stay local', 'Keep them close.', 'They stayed and resented it a little.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Turn their room into something', 'Move on.', 'You made a study and felt guilty about enjoying it.', {'life.happiness': 2}),
  ], tags: ['parent']),
  e('a_scandal_work', 'The investigation', 'An audit has found irregularities in your department. You did not cause them and you may be blamed.', 34, 44, [
    o('Cooperate fully', 'Tell the truth.', 'You were cleared and exhausted.', {'life.reputation': 2, 'life.happiness': -2}),
    o('Get a lawyer', 'Protect yourself.', 'It cost money and kept you employed.', {'life.money': -4000, 'life.reputation': 1, 'life.happiness': -1}),
    o('Point at others', 'Deflect.', 'It worked and you lost the room.', {'life.reputation': -3, 'life.happiness': 1}),
  ], tags: ['working']),
  e('a_second_home', 'The buy-to-let', 'You have enough for a deposit on a small flat to rent out.', 34, 44, [
    o('Buy it', 'Build an asset.', 'The tenants paid the mortgage and the boiler broke.', {'life.money': -10000, 'life.debt': 60000, 'life.happiness': 1}),
    o('Invest in funds instead', 'Simplicity.', 'The returns were smaller and the hassle was zero.', {'life.money': 4000, 'life.smarts': 2}),
    o('Do nothing', 'Keep the cash.', 'You kept the security and lost the growth.', {'life.money': 0}),
  ], tags: ['rich']),
  e('a_health_operation', 'The operation', 'Something needs fixing and the waiting list is eight months.', 36, 44, [
    o('Go private', 'Pay to move faster.', 'It worked and cost a lot.', {'life.money': -8000, 'life.health': 5, 'life.happiness': 2}),
    o('Wait on the list', 'Be patient.', 'It got worse before it got better.', {'life.health': -2, 'life.happiness': -2}),
    o('Manage it with physio', 'Try the slow route.', 'It improved enough to live with.', {'life.health': 2, 'life.money': -800}),
  ]),
];
