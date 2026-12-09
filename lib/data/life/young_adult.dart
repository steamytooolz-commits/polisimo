import 'life_event.dart';

/// Ages 20-29: first careers, first homes, love, marriage, children, debt and
/// the moment politics becomes possible.
final List<LifeEventDef> youngAdultEvents = [
  e('y_first_job', 'The first real job', 'A salary, a desk and a manager who expects you at nine.', 20, 26, [
    o('Work hard and keep your head down', 'Build a reputation.', 'You were reliable. It was noticed.', {'life.money': 2000, 'life.smarts': 2, 'life.reputation': 2}, emits: [{'type': 'LifeJob', 'title': 'Junior analyst', 'salary': 26000}]),
    o('Make friends with everyone', 'Network first.', 'You learned more from lunch than from the work.', {'life.happiness': 3, 'life.reputation': 1}, emits: [{'type': 'LifeJob', 'title': 'Junior analyst', 'salary': 26000}]),
    o('Question everything', 'Be difficult.', 'Your manager found you exhausting and useful.', {'life.smarts': 3, 'life.reputation': -1}, emits: [{'type': 'LifeJob', 'title': 'Junior analyst', 'salary': 26000}]),
  ]),
  e('y_politics_offer', 'The invitation', 'A local party official asks if you have ever thought about standing for something.', 20, 29, [
    o('Join the party', 'Step in.', 'You signed the form and became a party member. It felt larger than it was.', {'life.happiness': 2, 'life.reputation': 2}, emits: [{'type': 'LifePolitics'}]),
    o('Think about it', 'Not yet.', 'You took their card and called them a year later.', {'life.smarts': 1}),
    o('Say no', 'Not your life.', 'You watched politics from the outside and kept your evenings.', {'life.happiness': 1}),
  ], excludes: ['politics'], weight: 14),
  e('y_rent', 'The rent', 'Your landlord has raised the rent again. The flat has damp and a view of a wall.', 20, 29, [
    o('Pay and stay', 'Avoid the hassle.', 'You cut back on food and stayed warm enough.', {'life.money': -1200, 'life.happiness': -2}),
    o('Move somewhere cheaper', 'Trade comfort for money.', 'The new place was smaller and further out. You saved.', {'life.money': 800, 'life.happiness': -1}, emits: [{'type': 'LifeHome', 'home': 'rented flat', 'debt': 0}]),
    o('Complain to the landlord', 'Push back.', 'He fixed the damp and raised the rent again next year.', {'life.reputation': 1, 'life.happiness': 1}),
  ]),
  e('y_relationship_move_in', 'Moving in together', 'Your partner\'s lease is ending. Yours has a spare room and a difficult conversation attached.', 22, 29, [
    o('Ask them to move in', 'Take the step.', 'You learned each other\'s worst habits within a month.', {'life.happiness': 4, 'life.money': -500}, emits: [{'type': 'LifePartner', 'relation': 'partner'}]),
    o('Wait another year', 'Not yet.', 'They were disappointed and did not say so.', {'life.happiness': -1}),
    o('Keep separate places', 'Independence.', 'You stayed close and separate. It worked for a while.', {'life.happiness': 1}),
  ]),
  e('y_marriage', 'The proposal', 'You have been together long enough that people have started asking. So has your partner.', 23, 29, [
    o('Propose', 'Commit.', 'They said yes before you finished the sentence.', {'life.happiness': 6, 'life.money': -3000}, emits: [{'type': 'LifeMarriage'}]),
    o('Talk about the future instead', 'Slow down.', 'The conversation was honest and a little frightening.', {'life.happiness': 1, 'life.smarts': 1}),
    o('End it', 'This is not it.', 'You broke up and felt lighter and worse.', {'life.happiness': -3}),
  ], tags: ['single'], excludes: ['married']),
  e('y_child', 'A child', 'The test is positive. Neither of you has slept properly since.', 24, 29, [
    o('Keep it', 'Become a parent.', 'You were terrified and certain.', {'life.happiness': 5, 'life.money': -2000}, emits: [{'type': 'LifeChild'}]),
    o('Talk it through', 'Take time.', 'You made a decision together, slowly.', {'life.happiness': 1, 'life.smarts': 1}),
  ], tags: ['married'], excludes: ['parent']),
  e('y_career_change', 'The other path', 'You have been doing the same job for three years and it fits like a borrowed coat.', 24, 29, [
    o('Retrain', 'Start again.', 'You took a course and a pay cut. It was the right move.', {'life.smarts': 3, 'life.money': -1500, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'Trainee', 'salary': 22000}]),
    o('Stay and get promoted', 'Play the long game.', 'You got the title and the stress.', {'life.money': 3000, 'life.happiness': -1}, emits: [{'type': 'LifeJob', 'title': 'Senior analyst', 'salary': 34000}]),
    o('Quit and travel', 'Escape.', 'You spent a year abroad and came back different.', {'life.happiness': 5, 'life.money': -4000, 'life.smarts': 2}),
  ]),
  e('y_city_move', 'The big city', 'A job offer in the capital pays more and costs everything else.', 21, 29, [
    o('Take it', 'Go.', 'You moved into a small flat and a larger life.', {'life.money': 2000, 'life.happiness': 2, 'life.smarts': 2}, emits: [{'type': 'LifeMove', 'region': 'Capital District'}]),
    o('Stay near family', 'Roots matter.', 'You kept your network and your weekends.', {'life.happiness': 3, 'life.reputation': 1}),
  ]),
  e('y_debt', 'The credit card', 'You have been paying for groceries with a card and the balance has become a number you avoid.', 22, 29, [
    o('Pay it off properly', 'Face the number.', 'You cut spending for a year and cleared it.', {'life.money': -1500, 'life.smarts': 2, 'life.happiness': -1}, emits: [{'type': 'LifeDebt', 'amount': -3000}]),
    o('Consolidate the debt', 'A longer rope.', 'The monthly payment fell and the total grew.', {'life.debt': 2000, 'life.happiness': 1}),
    o('Ignore it', 'It is only money.', 'The calls started six months later.', {'life.debt': 3000, 'life.happiness': -3}),
  ]),
  e('y_friend_wedding', 'The wedding', 'A close friend is getting married and asks you to give a speech.', 22, 29, [
    o('Write something real', 'Do the work.', 'You made the room laugh and cry. They kept the notes.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Wing it', 'Trust the moment.', 'You forgot their partner\'s name and recovered badly.', {'life.reputation': -1, 'life.happiness': 1}),
    o('Decline', 'Public speaking is not for you.', 'They were hurt and said it was fine.', {'life.happiness': -1}),
  ]),
  e('y_flat_purchase', 'The deposit', 'You have saved enough for a deposit on a small flat. The mortgage is for thirty years.', 25, 29, [
    o('Buy it', 'Own something.', 'You signed more papers than you had ever seen and got the keys.', {'life.money': -8000, 'life.debt': 90000, 'life.happiness': 4}, emits: [{'type': 'LifeHome', 'home': 'mortgage', 'debt': 90000}]),
    o('Keep renting', 'Stay flexible.', 'You kept the deposit and the freedom.', {'life.money': 2000, 'life.happiness': 1}),
  ], tags: ['working']),
  e('y_promotion', 'The promotion', 'Your manager is leaving and the job could be yours if you ask for it.', 23, 29, [
    o('Ask for it', 'Make the case.', 'You got the job and the pay rise.', {'life.money': 4000, 'life.smarts': 2, 'life.reputation': 2}, emits: [{'type': 'LifeJob', 'title': 'Team lead', 'salary': 42000}]),
    o('Wait to be offered', 'Modest.', 'They gave it to someone louder.', {'life.happiness': -2}),
    o('Recommend a colleague', 'Generous.', 'They got it and remembered your support.', {'life.reputation': 3, 'life.happiness': 1}),
  ], tags: ['working']),
  e('y_breakup', 'The end of something', 'You have been unhappy for months. Tonight you say it out loud.', 21, 29, [
    o('End it', 'Be honest.', 'It was awful and then it was better.', {'life.happiness': -2, 'life.smarts': 1}, emits: [{'type': 'LifeDivorce'}]),
    o('Try counselling', 'One more attempt.', 'You learned things about each other that helped and hurt.', {'life.money': -800, 'life.happiness': 1}),
    o('Stay for the comfort', 'Avoid the pain.', 'You stayed another two years and grew quieter.', {'life.happiness': -3}),
  ], tags: ['married']),
  e('y_travel', 'The trip', 'You have three weeks of leave and enough money for one good journey.', 21, 29, [
    o('Go somewhere unfamiliar', 'Stretch.', 'You came back with a different sense of what mattered.', {'life.happiness': 5, 'life.smarts': 2, 'life.money': -2500}),
    o('Visit family', 'Reconnect.', 'You heard stories you had never been told.', {'life.happiness': 4, 'life.reputation': 1, 'life.money': -600}),
    o('Stay home and rest', 'Save the money.', 'You slept, read and fixed the flat.', {'life.health': 2, 'life.money': 500}),
  ]),
  e('y_side_project', 'The side project', 'You have an idea you cannot stop thinking about. It would take evenings and weekends.', 22, 29, [
    o('Build it', 'Try.', 'It failed, and taught you more than the job did.', {'life.smarts': 3, 'life.happiness': 2, 'life.money': -1000}),
    o('Keep it as a hobby', 'Low stakes.', 'It stayed fun and small.', {'life.happiness': 2}),
    o('Drop it', 'Focus.', 'You let it go and thought about it for years.', {'life.happiness': -1}),
  ]),
  e('y_family_pressure_marriage', 'The question', 'Every family dinner ends with a question about when you will settle down.', 24, 29, [
    o('Say it is your life', 'Set a boundary.', 'The table went quiet. It got easier after that.', {'life.reputation': 1, 'life.happiness': 2}),
    o('Deflect with a joke', 'Keep the peace.', 'Everyone laughed and the question returned next month.', {'life.happiness': 1}),
    o('Admit you are lonely', 'Honest.', 'Your mother softened. Your aunt started matchmaking.', {'life.happiness': 2, 'life.smarts': 1}),
  ], tags: ['single']),
  e('y_health', 'The first health scare', 'You wake with a pain that does not go away and a sudden awareness of your own body.', 24, 29, [
    o('See a doctor', 'Take it seriously.', 'It was treatable. You changed a few habits.', {'life.health': 3, 'life.money': -500, 'life.happiness': -1}),
    o('Wait and see', 'It will pass.', 'It did, after three weeks of worry.', {'life.health': -2, 'life.happiness': -2}),
    o('Change everything', 'Overhaul your life.', 'You started running, sleeping and eating properly.', {'life.health': 5, 'life.happiness': 2}),
  ]),
  e('y_friend_drift', 'A friendship fades', 'You realise you have not called your oldest friend in six months.', 23, 29, [
    o('Call them', 'Make the effort.', 'You talked for two hours and promised to do it more often.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Let it go', 'People grow apart.', 'You saw their wedding photos online and felt a small ache.', {'life.happiness': -1}),
  ]),
  e('y_workplace_bully', 'The manager', 'Your manager takes credit for your work and criticises you in front of others.', 22, 29, [
    o('Document everything', 'Build a case.', 'You kept a record and took it to HR. It worked, slowly.', {'life.smarts': 2, 'life.reputation': 2, 'life.happiness': -1}),
    o('Confront them privately', 'Direct.', 'They backed off and never forgave you.', {'life.reputation': 1, 'life.happiness': 1}),
    o('Leave', 'Not worth it.', 'You found a better job and a better manager.', {'life.money': 1000, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'Analyst', 'salary': 30000}]),
  ], tags: ['working']),
  e('y_volunteer_politics', 'The campaign', 'A local candidate needs volunteers. It is unpaid, cold and strangely exciting.', 20, 29, [
    o('Volunteer', 'Get involved.', 'You knocked on doors and learned how politics actually feels.', {'life.reputation': 3, 'life.smarts': 2, 'life.happiness': 2}),
    o('Donate instead', 'Money, not time.', 'You gave what you could and watched from a distance.', {'life.money': -300, 'life.reputation': 1}),
    o('Ignore it', 'Not your thing.', 'The candidate lost. You barely noticed.', {'life.happiness': 0}),
  ]),
  e('y_flatmate', 'The flatmate', 'Your flatmate has stopped paying their share and started avoiding you.', 21, 29, [
    o('Have the conversation', 'Adulting.', 'It was awkward and effective. They paid.', {'life.money': 600, 'life.reputation': 1}),
    o('Cover it and resent them', 'Keep the peace.', 'You paid for months and grew bitter.', {'life.money': -1200, 'life.happiness': -2}),
    o('Ask them to leave', 'Hard line.', 'They left and you had the place to yourself.', {'life.money': -300, 'life.happiness': 2}),
  ]),
  e('y_first_loss', 'A death in the family', 'A grandparent has died. It is the first death that has really touched you.', 20, 29, [
    o('Go to the funeral', 'Say goodbye.', 'You cried in the car park and felt something settle.', {'life.happiness': -3, 'life.reputation': 2}),
    o('Give the eulogy', 'Speak for them.', 'You wrote it the night before and delivered it without breaking.', {'life.reputation': 3, 'life.happiness': -2}),
    o('Stay away', 'You cannot.', 'You regretted it for years.', {'life.happiness': -4}),
  ]),
  e('y_saving', 'The first savings', 'You have a little money left at the end of the month for the first time.', 22, 29, [
    o('Open a savings account', 'Start the habit.', 'It grew slowly and gave you options.', {'life.money': 1500, 'life.smarts': 2}),
    o('Invest it', 'Risk it.', 'You read, worried and made a small return.', {'life.money': 2000, 'life.smarts': 2}),
    o('Spend it on something you want', 'You are young.', 'You bought something that made the flat feel like yours.', {'life.happiness': 3, 'life.money': -800}),
  ]),
  e('y_career_politics', 'The party job', 'The party needs a press officer. The pay is poor and the access is real.', 22, 29, [
    o('Take it', 'Enter the machine.', 'You learned how the party really works.', {'life.reputation': 2, 'life.smarts': 2, 'life.money': 1000}, emits: [{'type': 'LifePolitics'}, {'type': 'LifeJob', 'title': 'Party press officer', 'salary': 24000}]),
    o('Stay in your career', 'Keep your distance.', 'You stayed a member and a donor.', {'life.money': 1000}),
  ], excludes: ['politics']),
  e('y_house_share', 'The house share', 'Four people, one bathroom, a rota nobody follows.', 20, 27, [
    o('Make it work', 'Community.', 'You became a small, strange family.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Set rules', 'Order.', 'The house got cleaner and colder.', {'life.happiness': 1, 'life.smarts': 1}),
    o('Move out', 'Peace.', 'You found a small studio and loved the silence.', {'life.money': -800, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'rented flat', 'debt': 0}]),
  ]),
  e('y_relationship_affair', 'The temptation', 'Someone at work makes you feel seen in a way your partner has stopped doing.', 24, 29, [
    o('Resist', 'Choose your partner.', 'You went home and talked about what was missing.', {'life.happiness': 2, 'life.reputation': 1}),
    o('Give in', 'Risk it.', 'It was exciting for a month and corrosive for a year.', {'life.happiness': 1, 'life.reputation': -3}, emits: [{'type': 'LifeAffair'}]),
    o('End your relationship first', 'Honest, at least.', 'You broke up before anything happened. It still hurt.', {'life.happiness': -2, 'life.reputation': 2}, emits: [{'type': 'LifeDivorce'}]),
  ], tags: ['married']),
  e('y_public_speaking', 'The room', 'You are asked to speak at a community meeting about something you care about.', 21, 29, [
    o('Prepare and speak', 'Do it well.', 'You held the room and someone asked for your number.', {'life.reputation': 3, 'life.fame': 2, 'life.happiness': 3}),
    o('Speak from the heart', 'No notes.', 'You rambled and said one true thing that landed.', {'life.reputation': 2, 'life.happiness': 2}),
    o('Decline', 'Not yet.', 'Someone else spoke. You wished you had.', {'life.happiness': -1}),
  ]),
  e('y_credit', 'The loan', 'A bank offers you a loan you do not need for things you do not want.', 23, 29, [
    o('Take it and spend', 'Live now.', 'You bought furniture and a holiday. The repayments started.', {'life.money': 2000, 'life.debt': 6000, 'life.happiness': 2}),
    o('Take it and invest', 'Leverage.', 'You put it into something that grew, slowly.', {'life.debt': 6000, 'life.money': 1000, 'life.smarts': 2}),
    o('Decline', 'No thanks.', 'You kept your finances simple.', {'life.smarts': 1}),
  ]),
  e('y_old_friend', 'An old friend returns', 'Someone from school gets in touch out of nowhere and wants to meet.', 22, 29, [
    o('Meet them', 'Curiosity.', 'They had changed and so had you. It was good.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Ask what they want', 'Suspicious.', 'They wanted to sell you something. You declined politely.', {'life.smarts': 2}),
    o('Ignore the message', 'Leave the past.', 'You saw them once more, years later, and said hello.', {'life.happiness': -1}),
  ]),
  e('y_work_life_balance', 'The hours', 'You are working late every night and your partner has started eating alone.', 24, 29, [
    o('Set a boundary at work', 'Protect the relationship.', 'Your boss was annoyed. Your partner was relieved.', {'life.happiness': 3, 'life.reputation': -1}),
    o('Keep pushing', 'Career first.', 'You got noticed and burned out.', {'life.money': 2000, 'life.health': -3, 'life.happiness': -2}),
    o('Quit', 'Enough.', 'You found something with fewer hours and less money.', {'life.money': -1000, 'life.happiness': 4, 'life.health': 2}),
  ], tags: ['working']),
  e('y_marriage_pressure', 'The wedding plan', 'The families have opinions about the wedding. So does your bank account.', 24, 29, [
    o('Small wedding', 'Keep it yours.', 'Thirty people, a good meal and no debt.', {'life.money': -2000, 'life.happiness': 5}, emits: [{'type': 'LifeMarriage'}]),
    o('Big wedding', 'Give them the day.', 'It was beautiful and you paid for it for years.', {'life.money': -8000, 'life.debt': 5000, 'life.happiness': 4}, emits: [{'type': 'LifeMarriage'}]),
    o('Elope', 'Just the two of you.', 'You told everyone afterwards. Some were hurt.', {'life.money': -500, 'life.happiness': 5, 'life.reputation': -1}, emits: [{'type': 'LifeMarriage'}]),
  ], tags: ['single']),
  e('y_rent_strike', 'The building meeting', 'The tenants meet to discuss the landlord. Everyone is angry and nobody wants to speak first.', 22, 29, [
    o('Speak first', 'Lead.', 'You became the person the landlord had to deal with.', {'life.reputation': 3, 'life.smarts': 2, 'life.happiness': 1}),
    o('Support quietly', 'Back the group.', 'You signed the letter and helped with the door knocking.', {'life.reputation': 1, 'life.happiness': 1}),
    o('Stay out of it', 'Not your fight.', 'The meeting ended without a plan.', {'life.happiness': 0}),
  ]),
  e('y_health_habit', 'The habit', 'You have started drinking most nights to take the edge off the day.', 24, 29, [
    o('Stop', 'Face it early.', 'It was hard for a month and better after.', {'life.health': 3, 'life.happiness': 1}),
    o('Cut down', 'Moderate.', 'You kept it to weekends and felt more in control.', {'life.health': 1, 'life.happiness': 1}),
    o('Ignore it', 'It is normal.', 'It became a bigger problem later.', {'life.health': -3, 'life.happiness': -1}),
  ]),
  e('y_family_business', 'The family business', 'Your parents want you to take over. It is stable, small and not what you planned.', 22, 29, [
    o('Take it', 'Duty.', 'You learned the business and gave up something else.', {'life.money': 3000, 'life.reputation': 2, 'life.happiness': -1}, emits: [{'type': 'LifeJob', 'title': 'Family business owner', 'salary': 32000}]),
    o('Decline', 'Your own path.', 'They were disappointed and proud, in that order.', {'life.happiness': 2, 'life.reputation': -1}),
    o('Modernise it', 'Both.', 'You joined and changed how it worked.', {'life.smarts': 3, 'life.money': 2000, 'life.happiness': 1}, emits: [{'type': 'LifeJob', 'title': 'Family business owner', 'salary': 36000}]),
  ]),
  e('y_public_scandal', 'The photograph', 'A photo of you at a party is circulating. It is not flattering and it is not private.', 22, 29, [
    o('Ignore it', 'It will pass.', 'It passed. A few people mentioned it for years.', {'life.reputation': -1, 'life.happiness': -1}),
    o('Make a joke of it', 'Own it.', 'The joke landed and the story died.', {'life.reputation': 2, 'life.fame': 1, 'life.happiness': 1}),
    o('Threaten legal action', 'Escalate.', 'The story got bigger.', {'life.money': -1000, 'life.reputation': -2}),
  ]),
  e('y_flat_repair', 'The boiler', 'The boiler has died in December and the landlord says it is your problem.', 21, 29, [
    o('Pay for the repair', 'Warmth first.', 'You paid and kept the receipt.', {'life.money': -800, 'life.happiness': -1}),
    o('Withhold rent', 'Fight.', 'It got fixed after three cold weeks and a legal letter.', {'life.money': -200, 'life.reputation': 1, 'life.happiness': -2}),
    o('Buy a heater', 'Improvise.', 'You lived in one room for a month.', {'life.money': -100, 'life.health': -1}),
  ]),
  e('y_mentor_work', 'A mentor at work', 'Someone senior has decided to teach you the parts of the job nobody writes down.', 23, 29, [
    o('Listen and learn', 'Absorb it.', 'You learned more in six months than in three years.', {'life.smarts': 3, 'life.reputation': 2}),
    o('Ask for a sponsor', 'Be direct.', 'They put your name forward for something visible.', {'life.reputation': 3, 'life.money': 1000}),
    o('Keep your distance', 'Independence.', 'You figured it out yourself, slower.', {'life.smarts': 2}),
  ], tags: ['working']),
  e('y_relationship_children', 'The question of children', 'Your partner wants to know if you do. You have been avoiding the answer.', 25, 29, [
    o('Say yes', 'Commit to it.', 'You started trying and talking about names.', {'life.happiness': 4}, emits: [{'type': 'LifeChild'}]),
    o('Say no', 'Honest.', 'It was a hard conversation. The relationship survived, changed.', {'life.happiness': 1, 'life.reputation': 1}),
    o('Say you do not know', 'Truth.', 'You kept talking. The uncertainty was allowed.', {'life.happiness': 2}),
  ], tags: ['married'], excludes: ['parent']),
  e('y_volunteer_fire', 'The flood', 'A river has burst its banks and the community centre is asking for help.', 20, 29, [
    o('Help with the sandbags', 'Show up.', 'You worked until your back ached and slept well.', {'life.reputation': 4, 'life.health': -1, 'life.happiness': 3}),
    o('Donate supplies', 'Practical.', 'You bought blankets and water and dropped them off.', {'life.money': -300, 'life.reputation': 2, 'life.happiness': 2}),
    o('Stay home', 'Not your problem.', 'You watched it on the news.', {'life.happiness': -1}),
  ]),
  e('y_first_flat', 'The first flat', 'A small place of your own. The walls are thin and the kitchen is a corner.', 20, 27, [
    o('Make it home', 'Nest.', 'You painted, hung things and invited people over.', {'life.happiness': 4, 'life.money': -600}, emits: [{'type': 'LifeHome', 'home': 'rented flat', 'debt': 0}]),
    o('Keep it minimal', 'Save money.', 'You slept there and lived elsewhere.', {'life.money': 500, 'life.happiness': 1}),
  ]),
  e('y_career_risk', 'The offer', 'A rival firm offers you more money and less security.', 24, 29, [
    o('Take it', 'Bet on yourself.', 'The money was real. So was the pressure.', {'life.money': 4000, 'life.happiness': 1, 'life.health': -1}, emits: [{'type': 'LifeJob', 'title': 'Senior associate', 'salary': 48000}]),
    o('Use it to negotiate', 'Leverage.', 'Your current employer matched it and asked for loyalty.', {'life.money': 3000, 'life.reputation': 1}, emits: [{'type': 'LifeJob', 'title': 'Senior analyst', 'salary': 40000}]),
    o('Stay put', 'Loyalty.', 'You kept the security and wondered what if.', {'life.happiness': -1}),
  ], tags: ['working']),
  e('y_friend_addiction', 'A friend in trouble', 'A friend has started missing work and lying about where they are.', 22, 29, [
    o('Confront them', 'Say it plainly.', 'They were angry, then grateful, then angry again.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Tell their family', 'Break the confidence.', 'It saved them and cost you the friendship for a year.', {'life.reputation': 1, 'life.happiness': -1}),
    o('Wait for them to ask', 'Respect their autonomy.', 'They hit bottom before they asked.', {'life.happiness': -2}),
  ]),
  e('y_civic', 'The council consultation', 'The council is closing a library and asking for comments. Nobody expects you to speak.', 21, 29, [
    o('Speak at the meeting', 'Use your voice.', 'You made a case that was quoted in the local paper.', {'life.reputation': 3, 'life.fame': 1, 'life.happiness': 2}),
    o('Submit a written objection', 'Quiet effort.', 'It went into a folder with two hundred others.', {'life.reputation': 1, 'life.smarts': 1}),
    o('Do nothing', 'It will close anyway.', 'It closed. You missed the library more than you expected.', {'life.happiness': -1}),
  ]),
  e('y_marriage_trouble', 'The silence', 'You and your partner have stopped arguing, which is worse.', 25, 29, [
    o('Talk honestly', 'Open the door.', 'You said the frightening things and listened.', {'life.happiness': 3, 'life.smarts': 1}),
    o('Suggest counselling', 'Get help.', 'It was expensive and useful.', {'life.money': -1200, 'life.happiness': 2}),
    o('Throw yourself into work', 'Avoid it.', 'The silence grew a floor and a wall.', {'life.happiness': -3, 'life.money': 1000}),
  ], tags: ['married']),
  e('y_house_deposit', 'The savings target', 'You have a number in your head for a deposit and it keeps moving away.', 24, 29, [
    o('Save harder', 'Discipline.', 'You cut holidays and subscriptions and got there.', {'life.money': 3000, 'life.happiness': -2}),
    o('Ask family for help', 'Accept help.', 'They gave what they could and you promised to repay it.', {'life.money': 5000, 'life.debt': 5000, 'life.reputation': 1}),
    o('Give up on buying', 'Rent forever.', 'You stopped measuring your life in deposits.', {'life.happiness': 2}),
  ]),
  e('y_public_office', 'The local seat', 'A council seat is open and the party needs a candidate. You are on the list.', 22, 29, [
    o('Put your name forward', 'Stand.', 'You were selected and started learning the ward.', {'life.reputation': 3, 'life.happiness': 2}, emits: [{'type': 'LifePolitics'}]),
    o('Back someone else', 'Wait your turn.', 'They won and owed you a favour.', {'life.reputation': 1}),
    o('Withdraw', 'Not yet.', 'You watched from the public gallery.', {'life.happiness': -1}),
  ], excludes: ['politics']),
  e('y_health_fitness', 'The gym', 'A gym has opened at the end of the street and the first month is free.', 20, 29, [
    o('Go regularly', 'Build the habit.', 'You got stronger and slept better.', {'life.health': 5, 'life.looks': 2, 'life.happiness': 2}),
    o('Go twice and stop', 'Good intentions.', 'The membership renewed anyway.', {'life.money': -400, 'life.happiness': 0}),
    o('Walk instead', 'Free and simple.', 'You walked an hour a day and felt better.', {'life.health': 3, 'life.happiness': 2}),
  ]),
  e('y_family_reconciliation', 'The estrangement', 'You have not spoken to a parent in a year. A birthday is coming up.', 22, 29, [
    o('Call them', 'Make the first move.', 'It was awkward and necessary.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Send a card', 'Small step.', 'They called you the day it arrived.', {'life.happiness': 2}),
    o('Do nothing', 'Hold the line.', 'Another year passed.', {'life.happiness': -2}),
  ]),
  e('y_work_travel', 'The business trip', 'A week away with colleagues, a hotel bar and a client who wants to be entertained.', 23, 29, [
    o('Be professional', 'Keep it clean.', 'You closed the deal and kept your reputation.', {'life.money': 1000, 'life.reputation': 2}),
    o('Join the late night', 'Bond with the team.', 'You learned things about your colleagues you did not need to know.', {'life.happiness': 2, 'life.reputation': -1}),
    o('Skip the bar', 'Rest.', 'You were the only fresh person at the morning meeting.', {'life.health': 1, 'life.smarts': 1}),
  ]),
  e('y_rent_buy', 'The offer accepted', 'Your offer on a small house has been accepted. The survey has found damp.', 25, 29, [
    o('Proceed and fix it', 'Take the risk.', 'You bought it and spent a year drying out walls.', {'life.money': -10000, 'life.debt': 120000, 'life.happiness': 2}, emits: [{'type': 'LifeHome', 'home': 'mortgage', 'debt': 120000}]),
    o('Renegotiate', 'Use the survey.', 'The seller dropped the price. You felt competent.', {'life.money': -6000, 'life.debt': 110000, 'life.smarts': 2}, emits: [{'type': 'LifeHome', 'home': 'mortgage', 'debt': 110000}]),
    o('Walk away', 'Too much.', 'You kept renting and kept looking.', {'life.happiness': -1}),
  ], tags: ['working']),
  e('y_relationship_break', 'The pause', 'Your partner wants a break. You are not sure what that means.', 22, 29, [
    o('Agree to space', 'Give it.', 'You spent a month apart and learned what you missed.', {'life.happiness': -1, 'life.smarts': 1}),
    o('Fight for it', 'Say what you want.', 'They stayed. It was better for a while.', {'life.happiness': 2}),
    o('End it', 'Clear.', 'You ended it and grieved properly.', {'life.happiness': -3}, emits: [{'type': 'LifeDivorce'}]),
  ], tags: ['married']),
  e('y_community', 'The neighbours', 'A new family has moved in next door and nobody has welcomed them.', 21, 29, [
    o('Knock with a cake', 'Small kindness.', 'You became friends and shared a fence for years.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Wait for them to settle', 'Space.', 'You nodded in the street for a year before talking.', {'life.happiness': 0}),
    o('Complain about the noise', 'Boundaries.', 'You started badly and never recovered.', {'life.reputation': -1, 'life.happiness': -1}),
  ]),
  e('y_ambition_job', 'The big application', 'A job you are not quite qualified for has been advertised.', 24, 29, [
    o('Apply anyway', 'Reach.', 'You got an interview and learned what you lacked.', {'life.smarts': 2, 'life.reputation': 1, 'life.happiness': 1}),
    o('Apply after more training', 'Prepare.', 'You waited a year and got it then.', {'life.smarts': 3, 'life.money': 1000}),
    o('Do not apply', 'Realistic.', 'Someone else got it and did fine.', {'life.happiness': -1}),
  ]),
  e('y_money_family', 'Lending to family', 'A sibling needs money and promises to repay it when things improve.', 22, 29, [
    o('Lend it', 'Family first.', 'They repaid some of it and avoided you for a while.', {'life.money': -1500, 'life.reputation': 1, 'life.happiness': -1}),
    o('Give what you can afford to lose', 'Clear terms.', 'You gave less and called it a gift. It kept the peace.', {'life.money': -500, 'life.happiness': 2}),
    o('Refuse', 'Protect yourself.', 'They were hurt. You kept your savings.', {'life.money': 0, 'life.happiness': -1}),
  ], tags: ['sibling']),
];
