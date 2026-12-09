import 'life_event.dart';

/// Ages 45-59: the last stretch of work, children becoming adults, parents
/// dying, the body sending invoices and the question of what comes next.
final List<LifeEventDef> middleAgeEvents = [
  e('m_parent_death_2', 'The second parent', 'Your remaining parent has died. The house where you grew up is now a set of rooms to empty.', 45, 59, [
    o('Clear the house yourself', 'Do it slowly.', 'You found photographs and letters and sat on the floor for hours.', {'life.happiness': -3, 'life.reputation': 2}),
    o('Pay someone to clear it', 'Too much.', 'It was gone in a day and you regretted the speed.', {'life.money': -2000, 'life.happiness': -3}),
    o('Keep the house', 'Hold on.', 'You kept it empty for a year before deciding.', {'life.money': -4000, 'life.happiness': -1}),
  ]),
  e('m_child_wedding', 'Your child marries', 'Your child is getting married and has asked you to make a speech.', 45, 59, [
    o('Write something true', 'Do the work.', 'You made the room laugh and cry and nobody forgot it.', {'life.happiness': 5, 'life.reputation': 3, 'life.money': -3000}),
    o('Keep it short', 'Brevity.', 'You said four sentences and sat down.', {'life.happiness': 3, 'life.money': -2000}),
    o('Decline to speak', 'Public speaking is not for you.', 'They were disappointed.', {'life.happiness': 1}),
  ], tags: ['parent']),
  e('m_grandchild', 'A grandchild', 'Your child has had a child. You are someone\'s grandparent now.', 48, 59, [
    o('Be there every week', 'Show up.', 'You became a fixture in their life.', {'life.happiness': 6, 'life.health': 1}),
    o('Help with money', 'Practical.', 'You paid for the pram and the first year of childcare.', {'life.money': -3000, 'life.happiness': 3}),
    o('Give them space', 'Respect the parents.', 'You visited when invited and were welcome.', {'life.happiness': 3}),
  ], tags: ['parent']),
  e('m_career_end', 'The last promotion', 'You are senior enough that the next job is the last one you will ever have.', 45, 55, [
    o('Take it', 'Finish at the top.', 'You got the title and the pressure.', {'life.money': 8000, 'life.happiness': 2, 'life.health': -1}, emits: [{'type': 'LifeJob', 'title': 'Executive director', 'salary': 110000}]),
    o('Step aside for someone younger', 'Legacy.', 'You mentored your successor and kept your health.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Leave the ladder', 'Enough.', 'You moved to a smaller role and a quieter life.', {'life.money': -3000, 'life.happiness': 4}, emits: [{'type': 'LifeJob', 'title': 'Consultant', 'salary': 50000}]),
  ], tags: ['working']),
  e('m_health_scare_3', 'The heart', 'Chest pain at your desk. The ambulance takes eleven minutes.', 45, 59, [
    o('Take recovery seriously', 'Change everything.', 'You survived and rebuilt your habits.', {'life.health': 4, 'life.happiness': 1, 'life.money': -3000}),
    o('Back to work in a week', 'You are needed.', 'You were needed and you were not ready.', {'life.health': -5, 'life.happiness': -1}),
    o('Retire early', 'Stop.', 'You left work and found you had a life.', {'life.money': -5000, 'life.health': 3, 'life.happiness': 4}, emits: [{'type': 'LifeRetire'}]),
  ]),
  e('m_affair_discovery', 'The discovery', 'Your partner has found messages on your phone. There is no good explanation.', 45, 59, [
    o('Tell the truth', 'Everything.', 'It was the worst night of your marriage and the start of something honest.', {'life.happiness': -3, 'life.reputation': 1}),
    o('Lie', 'Protect yourself.', 'They did not believe you. The trust never came back.', {'life.happiness': -4, 'life.reputation': -2}),
    o('Ask for a separation', 'End it cleanly.', 'You left and started again, older.', {'life.money': -10000, 'life.happiness': -2}, emits: [{'type': 'LifeDivorce'}]),
  ], tags: ['married']),
  e('m_child_trouble_adult', 'Your adult child', 'Your child has lost their job and needs somewhere to live.', 45, 59, [
    o('Take them in', 'Family.', 'The house filled up again and so did the worry.', {'life.money': -2000, 'life.happiness': 1, 'life.reputation': 2}),
    o('Help with money only', 'Boundaries.', 'You paid the rent for three months.', {'life.money': -3000, 'life.happiness': 0}),
    o('Let them sort it out', 'Tough love.', 'They resented you and eventually managed.', {'life.happiness': -2}),
  ], tags: ['parent']),
  e('m_friend_death', 'A friend dies', 'Someone your age has died suddenly. It is the first time mortality has felt personal.', 45, 59, [
    o('Go to the funeral', 'Say goodbye.', 'You stood with people who knew you when you were young.', {'life.happiness': -2, 'life.reputation': 2}),
    o('Reconnect with the old group', 'Do not wait.', 'You called three people you had not spoken to in years.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Withdraw', 'Sit with it.', 'You took a week to yourself.', {'life.happiness': -3, 'life.health': -1}),
  ]),
  e('m_career_change_late', 'The other life', 'You have twenty years left to work and no interest in doing the same thing.', 45, 57, [
    o('Retrain', 'Begin again.', 'You took a course and started a second career.', {'life.smarts': 3, 'life.money': -4000, 'life.happiness': 5}, emits: [{'type': 'LifeJob', 'title': 'Teacher', 'salary': 42000}]),
    o('Go part-time', 'Ease out.', 'You kept the income and got your time back.', {'life.money': -3000, 'life.happiness': 4, 'life.health': 2}, emits: [{'type': 'LifeJob', 'title': 'Part-time adviser', 'salary': 30000}]),
    o('Stay the course', 'Pension first.', 'You counted the years to retirement.', {'life.money': 3000, 'life.happiness': -1}),
  ], tags: ['working']),
  e('m_marriage_renewal', 'The second honeymoon', 'You have been married for decades. You barely recognise the person you were at the start.', 45, 59, [
    o('Renew your vows', 'Celebrate.', 'You invited the people who had been there from the beginning.', {'life.money': -3000, 'life.happiness': 5}),
    o('Take a long trip together', 'Time.', 'Six weeks in a place neither of you had been.', {'life.money': -6000, 'life.happiness': 5}),
    o('Accept the distance', 'Companionship.', 'You stayed together and separate.', {'life.happiness': 0}),
  ], tags: ['married']),
  e('m_body', 'The knee', 'Something that used to be easy now hurts for three days afterwards.', 45, 59, [
    o('See a specialist', 'Fix it.', 'A small operation and six weeks of physio.', {'life.money': -3000, 'life.health': 4}),
    o('Adapt', 'Work around it.', 'You changed how you moved and kept going.', {'life.health': 2, 'life.happiness': 1}),
    o('Ignore it', 'Pain is normal.', 'It got worse and limited you.', {'life.health': -3}),
  ]),
  e('m_money_review', 'The pension letter', 'The pension provider has sent a statement and the number is not what you hoped.', 45, 59, [
    o('Save more', 'Catch up.', 'You put more away and spent less.', {'life.money': -3000, 'life.smarts': 2, 'life.happiness': 1}),
    o('See an adviser', 'Get help.', 'They found money you did not know you had.', {'life.money': 3000, 'life.smarts': 1}),
    o('Ignore it', 'Later.', 'Later arrived faster than you expected.', {'life.happiness': -1}),
  ]),
  e('m_child_distance', 'The distance', 'Your child has moved abroad and calls less than you would like.', 48, 59, [
    o('Visit them', 'Go.', 'You saw their life and understood it better.', {'life.money': -2500, 'life.happiness': 4}),
    o('Say how you feel', 'Honest.', 'They called more often after that.', {'life.happiness': 3}),
    o('Pretend it is fine', 'Stoic.', 'You missed them quietly.', {'life.happiness': -2}),
  ], tags: ['parent']),
  e('m_politics_peak', 'The offer', 'Your party wants you to stand for a seat you could actually win.', 45, 59, [
    o('Stand', 'Go for it.', 'You entered the race with a real chance.', {'life.reputation': 3, 'life.fame': 3, 'life.happiness': 2}, emits: [{'type': 'LifePolitics'}]),
    o('Support the candidate', 'Kingmaker.', 'You chose the winner and gained influence.', {'life.reputation': 2}),
    o('Decline', 'Too late.', 'You kept your life and wondered.', {'life.happiness': -1}),
  ], excludes: ['politics']),
  e('m_house_downsize', 'Downsizing', 'The children have gone and the house is too big and too quiet.', 50, 59, [
    o('Sell and downsize', 'Simplify.', 'You moved to a smaller place and felt lighter.', {'life.money': 15000, 'life.happiness': 3}, emits: [{'type': 'LifeHome', 'home': 'house', 'debt': 0}]),
    o('Stay', 'It is home.', 'You kept the rooms and the memories.', {'life.happiness': 2, 'life.money': -2000}),
    o('Rent it out and travel', 'Freedom.', 'You became a landlord and a traveller.', {'life.money': 5000, 'life.happiness': 4}),
  ], tags: ['parent']),
  e('m_health_diet', 'The diagnosis', 'The doctor uses the word "pre-diabetic" and hands you a leaflet.', 45, 59, [
    o('Change your diet', 'Take it seriously.', 'You lost weight and the numbers improved.', {'life.health': 5, 'life.looks': 2, 'life.happiness': 1}),
    o('Take the medication', 'Manage it.', 'It worked and you kept your habits.', {'life.health': 2, 'life.money': -800}),
    o('Ignore the leaflet', 'You feel fine.', 'It became diabetes at fifty-five.', {'life.health': -5}),
  ]),
  e('m_old_dream', 'The unfinished thing', 'You find something you started twenty years ago and never finished.', 45, 59, [
    o('Finish it', 'Complete it.', 'It took a year and meant more than you expected.', {'life.smarts': 3, 'life.happiness': 4}),
    o('Throw it away', 'Let it go.', 'You put it in the bin and felt lighter.', {'life.happiness': 2}),
    o('Give it to someone younger', 'Pass it on.', 'They finished it and thanked you.', {'life.reputation': 2, 'life.happiness': 2}),
  ]),
  e('m_friend_care', 'A friend needs care', 'A close friend has had a stroke and their family is far away.', 45, 59, [
    o('Help daily', 'Show up.', 'You became part of their recovery.', {'life.health': -2, 'life.happiness': 2, 'life.reputation': 4}),
    o('Organise a rota', 'Practical.', 'You got the whole group involved.', {'life.reputation': 3, 'life.happiness': 1}),
    o('Send flowers and keep in touch', 'Do what you can.', 'It was not enough and it was something.', {'life.happiness': 0}),
  ]),
  e('m_career_legacy', 'The successor', 'You are training the person who will replace you.', 48, 59, [
    o('Teach them everything', 'Generosity.', 'They became good and grateful.', {'life.reputation': 3, 'life.happiness': 2}),
    o('Keep the important parts to yourself', 'Job security.', 'They struggled and you stayed needed.', {'life.reputation': -2, 'life.happiness': -1}),
    o('Let them fail safely', 'Trust.', 'They made mistakes and learned.', {'life.reputation': 1, 'life.smarts': 1}),
  ], tags: ['working']),
  e('m_affair_late', 'The last chance', 'Someone has made you feel young again, and you are old enough to know the cost.', 45, 59, [
    o('Walk away', 'Choose your life.', 'You went home and meant it.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Start something', 'Risk it.', 'It ended badly and changed everything.', {'life.happiness': 1, 'life.reputation': -4}, emits: [{'type': 'LifeAffair'}]),
    o('Tell your partner', 'Honest.', 'The conversation was brutal and saved the marriage.', {'life.happiness': 1, 'life.reputation': 2}),
  ], tags: ['married']),
  e('m_child_grandchild_help', 'The childcare question', 'Your child needs help with childcare and you are the obvious answer.', 48, 59, [
    o('Become the carer', 'Family.', 'You saw your grandchild every day and lost your freedom.', {'life.happiness': 3, 'life.health': -2, 'life.money': -1000}),
    o('Help two days a week', 'Balance.', 'You got both the joy and your life.', {'life.happiness': 4, 'life.health': -1}),
    o('Say no', 'Boundaries.', 'They found other arrangements and were hurt.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('m_health_mental', 'The flatness', 'You have stopped looking forward to things. Nothing is wrong and nothing is right.', 45, 59, [
    o('Talk to a doctor', 'Get help.', 'Therapy and a change of routine helped.', {'life.happiness': 4, 'life.health': 1, 'life.money': -1000}),
    o('Talk to a friend', 'Say it.', 'They had felt it too.', {'life.happiness': 3}),
    o('Keep going', 'It will pass.', 'It passed slowly and came back.', {'life.happiness': -3}),
  ]),
  e('m_money_gift', 'The gift', 'You have enough to help your child with a deposit.', 48, 59, [
    o('Give it', 'Family first.', 'They bought a home and you felt useful.', {'life.money': -15000, 'life.happiness': 4, 'life.reputation': 2}),
    o('Lend it', 'Keep it clear.', 'They repaid it over years.', {'life.money': -15000, 'life.happiness': 2}),
    o('Keep it for your retirement', 'Protect yourself.', 'You kept the money and the worry.', {'life.happiness': -1}),
  ], tags: ['parent', 'rich']),
  e('m_public_role', 'The board', 'A charity or company wants you on its board because of what you know.', 48, 59, [
    o('Accept', 'Give back.', 'You learned how another world works.', {'life.money': 3000, 'life.reputation': 3, 'life.fame': 1}),
    o('Accept pro bono', 'Serve.', 'You did it for free and it mattered.', {'life.reputation': 4, 'life.happiness': 2}),
    o('Decline', 'Time.', 'You kept your evenings.', {'life.happiness': 1}),
  ]),
  e('m_house_repair_big', 'The roof', 'The roof needs replacing and the quote has an extra zero.', 45, 59, [
    o('Do it properly', 'Fix it once.', 'You paid and the house stayed dry.', {'life.money': -12000, 'life.debt': 5000, 'life.happiness': 1}),
    o('Patch it', 'Delay.', 'It leaked again in two years.', {'life.money': -2000, 'life.happiness': -1}),
    o('Sell the house', 'Move instead.', 'You sold it with the fault declared.', {'life.money': 5000, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'rented flat', 'debt': 0}]),
  ]),
  e('m_sibling_death', 'A sibling dies', 'The person who knew your childhood has gone and taken part of your history with them.', 45, 59, [
    o('Organise the funeral', 'Be useful.', 'You stood up and said the words.', {'life.happiness': -3, 'life.reputation': 3}),
    o('Take time alone', 'Grieve.', 'You walked for a week and cried when you needed to.', {'life.happiness': -2, 'life.health': 1}),
    o('Reach out to the family', 'Together.', 'You became closer to nieces and nephews than you had been.', {'life.happiness': 2, 'life.reputation': 2}),
  ], tags: ['sibling']),
  e('m_career_recognition', 'The award', 'Your industry has decided to give you an award for a career\'s work.', 48, 59, [
    o('Accept it in person', 'Take the moment.', 'You thanked the people who helped and meant it.', {'life.fame': 3, 'life.reputation': 3, 'life.happiness': 4}),
    o('Send a video', 'Modest.', 'It was polite and forgettable.', {'life.reputation': 1}),
    o('Decline', 'Not your thing.', 'They gave it to someone else.', {'life.happiness': 0}),
  ]),
  e('m_health_eye', 'The eyes', 'You have started holding things further away and the print has got smaller.', 45, 59, [
    o('Get glasses', 'See.', 'You were startled by how much you had been missing.', {'life.health': 2, 'life.money': -300}),
    o('Pretend it is fine', 'Vanity.', 'You got headaches and missed things.', {'life.health': -2}),
  ]),
  e('m_family_reunion', 'The reunion', 'A relative has organised a family reunion and everyone is going.', 45, 59, [
    o('Go', 'Show up.', 'You heard stories about your parents you had never known.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Skip it', 'Old grudges.', 'You stayed home and wondered what was said.', {'life.happiness': -1}),
    o('Go and mend a bridge', 'Repair.', 'You spoke to someone you had avoided for twenty years.', {'life.happiness': 3, 'life.reputation': 3}),
  ]),
  e('m_work_burnout_2', 'The last reserve', 'You have been carrying the same load for years and your body has started refusing.', 45, 59, [
    o('Take a sabbatical', 'Stop.', 'Three months off changed your perspective.', {'life.money': -5000, 'life.health': 4, 'life.happiness': 4}),
    o('Reduce your role', 'Rebalance.', 'You handed things over and slept.', {'life.money': -2000, 'life.health': 3, 'life.happiness': 3}),
    o('Keep going', 'Almost there.', 'You got to retirement and were too tired to enjoy it.', {'life.health': -5, 'life.money': 3000}),
  ], tags: ['working']),
  e('m_politics_scandal', 'The story', 'A journalist is asking questions about something you did years ago.', 45, 59, [
    o('Get ahead of it', 'Tell your side.', 'The story ran and did less damage than feared.', {'life.reputation': 1, 'life.happiness': -2}),
    o('Deny everything', 'Hold the line.', 'It grew and took others with it.', {'life.reputation': -4}),
    o('Withdraw from public life', 'Step back.', 'You kept your family and lost your platform.', {'life.happiness': 1, 'life.fame': -3}, emits: [{'type': 'LifeRetire'}]),
  ], tags: ['politics']),
  e('m_child_divorce', 'Your child\'s marriage ends', 'Your child is going through a divorce and needs somewhere to land.', 45, 59, [
    o('Be there', 'Parent first.', 'You listened more than you advised.', {'life.happiness': 2, 'life.reputation': 2}),
    o('Take sides', 'Loyalty.', 'It cost you a relationship with a grandchild.', {'life.happiness': -2}),
    o('Offer practical help', 'Money and space.', 'You helped with the deposit on a new flat.', {'life.money': -5000, 'life.happiness': 2}),
  ], tags: ['parent']),
  e('m_health_cancer', 'The diagnosis', 'The word comes in a small room with a box of tissues on the desk.', 45, 59, [
    o('Fight it', 'Treatment.', 'It was brutal and it worked.', {'life.health': -2, 'life.happiness': -1, 'life.money': -5000}),
    o('Get a second opinion', 'Be sure.', 'The plan changed and improved.', {'life.health': 1, 'life.money': -2000, 'life.smarts': 1}),
    o('Refuse treatment', 'Your choice.', 'You had a year of good days and then a short decline.', {'life.health': -8, 'life.happiness': 2}),
  ], weight: 6),
  e('m_money_loss', 'The crash', 'An investment has lost a large part of its value in a week.', 45, 59, [
    o('Sell and stop the bleeding', 'Cut the loss.', 'You kept what was left.', {'life.money': -8000, 'life.happiness': -2}),
    o('Hold and wait', 'Patience.', 'It recovered, slowly.', {'life.money': -2000, 'life.smarts': 1}),
    o('Buy more', 'Double down.', 'It worked and you aged five years waiting.', {'life.money': 4000, 'life.health': -2}),
  ], tags: ['rich']),
  e('m_retirement_plan', 'The plan', 'You have started counting the years until you can stop working.', 50, 59, [
    o('Plan it properly', 'Make a life.', 'You wrote down what you wanted and started building it.', {'life.smarts': 2, 'life.happiness': 3}),
    o('Keep working as long as possible', 'Security.', 'You stayed for the money and the structure.', {'life.money': 4000, 'life.happiness': -1}),
    o('Retire early', 'Time first.', 'You left work and found a new rhythm.', {'life.money': -8000, 'life.happiness': 5, 'life.health': 2}, emits: [{'type': 'LifeRetire'}]),
  ]),
  e('m_old_parent_care', 'The care home', 'Your parent needs full-time care and the decision falls to you.', 45, 59, [
    o('Choose the best home', 'Quality.', 'It cost a fortune and they were safe.', {'life.money': -10000, 'life.happiness': -1, 'life.reputation': 2}),
    o('Care for them at home', 'Duty.', 'You gave up years and do not regret it entirely.', {'life.health': -4, 'life.happiness': 1, 'life.reputation': 4}),
    o('Let the state arrange it', 'Practical.', 'It was adequate and you felt guilty.', {'life.happiness': -3}),
  ]),
  e('m_friend_reunion', 'The old group', 'Someone has organised a reunion of people you knew at twenty.', 45, 59, [
    o('Go', 'See who you became.', 'Everyone had changed and nobody had.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Skip it', 'Not interested.', 'You saw the photographs online.', {'life.happiness': -1}),
    o('Go and apologise', 'Old business.', 'You said sorry to someone who had waited thirty years.', {'life.happiness': 3, 'life.reputation': 3}),
  ]),
  e('m_health_sleep', 'The nights', 'You have not slept properly in months and everything is harder.', 45, 59, [
    o('See a sleep clinic', 'Fix it.', 'You learned things about your body and started sleeping.', {'life.health': 4, 'life.happiness': 3, 'life.money': -800}),
    o('Cut the caffeine and screens', 'Small changes.', 'It helped more than you expected.', {'life.health': 3, 'life.happiness': 2}),
    o('Ignore it', 'You will catch up.', 'You did not catch up.', {'life.health': -3, 'life.happiness': -2}),
  ]),
  e('m_money_help_parent', 'The cost of care', 'Your parent\'s care is eating their savings and then yours.', 45, 59, [
    o('Pay what it takes', 'Family.', 'You spent money you had saved for yourself.', {'life.money': -12000, 'life.happiness': -1, 'life.reputation': 4}),
    o('Sell their house', 'Use the asset.', 'It paid for the care and closed a chapter.', {'life.money': 5000, 'life.happiness': -2}),
    o('Ask the state for help', 'Navigate the system.', 'You filled in forms for months and got some support.', {'life.money': -2000, 'life.smarts': 2}),
  ]),
  e('m_child_career', 'Your child\'s career', 'Your child wants to do something risky and asks for your advice.', 45, 59, [
    o('Support them', 'Back them.', 'They tried it and it worked, or it did not, and they knew you were there.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Tell them the risks', 'Honest.', 'They listened and made their own choice.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Talk them out of it', 'Protect them.', 'They did something safer and less alive.', {'life.happiness': -1}),
  ], tags: ['parent']),
  e('m_public_office', 'The council', 'You have been asked to stand for the council on a platform you believe in.', 45, 59, [
    o('Stand', 'Serve.', 'You won and started learning how local power works.', {'life.reputation': 3, 'life.happiness': 2}, emits: [{'type': 'LifePolitics'}]),
    o('Support the campaign', 'Help.', 'You knocked on doors and gave money.', {'life.reputation': 2, 'life.money': -500}),
    o('Decline', 'No.', 'You watched from the outside.', {'life.happiness': 0}),
  ], excludes: ['politics']),
  e('m_family_reconciliation', 'The call', 'A relative you have not spoken to in years calls out of the blue.', 45, 59, [
    o('Take the call', 'Listen.', 'They were ill and wanted to make peace.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Let it ring', 'Not yet.', 'They did not call again.', {'life.happiness': -3}),
    o('Call back later', 'On your terms.', 'You spoke a week later and cleared some of it.', {'life.happiness': 2}),
  ]),
  e('m_health_weight', 'The weight', 'Your knees and your blood pressure have both started complaining about the same thing.', 45, 59, [
    o('Join a programme', 'Do it with others.', 'You lost weight and kept most of it off.', {'life.health': 5, 'life.looks': 2, 'life.happiness': 2, 'life.money': -800}),
    o('Walk every day', 'Simple.', 'It helped and you kept it up.', {'life.health': 3, 'life.happiness': 2}),
    o('Accept it', 'Peace.', 'You stopped fighting your body.', {'life.happiness': 2, 'life.health': -1}),
  ]),
  e('m_marriage_care', 'Your partner is ill', 'Your partner has been diagnosed with something chronic and you are the carer now.', 45, 59, [
    o('Become the carer', 'In sickness and health.', 'You learned more about love than in the wedding vows.', {'life.health': -3, 'life.happiness': 1, 'life.reputation': 4}),
    o('Get professional help', 'Share the load.', 'It cost money and saved your back.', {'life.money': -6000, 'life.health': 1, 'life.happiness': 2}),
    o('Ask family to help', 'Teamwork.', 'They showed up more than you expected.', {'life.happiness': 3, 'life.reputation': 2}),
  ], tags: ['married']),
  e('m_politics_retire', 'The last term', 'You have been in public life for decades and the next election could be your last.', 45, 59, [
    o('Stand again', 'One more.', 'You fought and won, older and slower.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Stand down', 'Leave on your terms.', 'You made a farewell speech that was quoted for years.', {'life.reputation': 4, 'life.happiness': 3}, emits: [{'type': 'LifeRetire'}]),
    o('Write a book', 'Reflect.', 'You told your side of the story.', {'life.money': 4000, 'life.fame': 3, 'life.happiness': 2}),
  ], tags: ['politics']),
];
