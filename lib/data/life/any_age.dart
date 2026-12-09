import 'life_event.dart';

/// Events that can happen at almost any adult age: money, health, friendship,
/// family, work and the small recurring decisions of a life.
final List<LifeEventDef> anyAgeEvents = [
  e('x_car_trouble', 'The car', 'The garage says it needs a new gearbox and the car is worth less than the repair.', 20, 80, [
    o('Pay for the repair', 'Keep it running.', 'It lasted another three years.', {'life.money': -1200, 'life.happiness': 1}),
    o('Sell it for scrap', 'Cut the loss.', 'You took the bus and saved money.', {'life.money': 300, 'life.happiness': -1}, emits: [{'type': 'LifeCar', 'name': 'none'}]),
    o('Buy a replacement', 'Start again.', 'You found something reliable and dull.', {'life.money': -6000, 'life.happiness': 2}, emits: [{'type': 'LifeCar', 'name': 'a small hatchback'}]),
  ], tags: ['working']),
  e('x_health_check', 'The check-up', 'You have not seen a doctor in years. A letter invites you for a check.', 35, 75, [
    o('Go', 'Be sensible.', 'They found something small and fixed it early.', {'life.health': 4, 'life.happiness': 1, 'life.money': -200}),
    o('Ignore it', 'You feel fine.', 'You kept feeling fine for a while.', {'life.health': -2}),
    o('Go and change your habits', 'Act on it.', 'You started walking and sleeping properly.', {'life.health': 5, 'life.happiness': 2}),
  ]),
  e('x_friend_needs_help', 'The call at midnight', 'A friend is on the phone and something is wrong.', 20, 80, [
    o('Go to them', 'Show up.', 'You drove across town and stayed until morning.', {'life.reputation': 4, 'life.happiness': 2, 'life.health': -1}),
    o('Talk on the phone', 'Stay close.', 'You listened for two hours.', {'life.reputation': 2, 'life.happiness': 2}),
    o('Say you will call tomorrow', 'Boundaries.', 'You called. They had needed you that night.', {'life.happiness': -2}),
  ]),
  e('x_money_offer', 'The easy money', 'Someone offers you money to do something slightly dishonest.', 25, 70, [
    o('Take it', 'It is only money.', 'You got paid and kept the secret.', {'life.money': 3000, 'life.notoriety': 5, 'life.reputation': -3}, emits: [{'type': 'LifeCrime', 'amount': 10}]),
    o('Refuse', 'Not worth it.', 'They found someone else.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Report it', 'Do the right thing.', 'It made you unpopular and it was right.', {'life.reputation': 4, 'life.happiness': 1}),
  ]),
  e('x_old_friend_wedding', 'The invitation', 'An old friend is getting married and you have not spoken in years.', 22, 70, [
    o('Go', 'Reconnect.', 'You danced badly and remembered why you liked them.', {'life.happiness': 4, 'life.money': -300}),
    o('Send a gift', 'Polite.', 'They thanked you and that was that.', {'life.money': -150, 'life.happiness': 1}),
    o('Ignore it', 'Let it go.', 'You saw the photos later.', {'life.happiness': -1}),
  ]),
  e('x_neighbour_dispute', 'The fence', 'A neighbour has built something that is technically on your land.', 28, 80, [
    o('Talk to them', 'Neighbourly.', 'You agreed to split the cost and stayed friendly.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Get the deed out', 'Legal.', 'You were right and the street went cold.', {'life.reputation': 1, 'life.happiness': -1, 'life.money': -500}),
    o('Let it go', 'Not worth it.', 'You lost a metre of garden and kept the peace.', {'life.happiness': 1}),
  ]),
  e('x_job_interview', 'The interview', 'You are qualified and nervous. The panel has your CV and a list of questions.', 20, 65, [
    o('Prepare properly', 'Do the work.', 'You answered well and got the job.', {'life.money': 3000, 'life.reputation': 2, 'life.smarts': 1}, emits: [{'type': 'LifeJob', 'title': 'New role', 'salary': 32000}]),
    o('Wing it', 'Charm them.', 'You were likable and vague. They chose someone else.', {'life.happiness': -1, 'life.smarts': 1}),
    o('Be honest about what you do not know', 'Integrity.', 'They appreciated it and offered you a junior role.', {'life.reputation': 2, 'life.money': 1000}, emits: [{'type': 'LifeJob', 'title': 'Junior role', 'salary': 24000}]),
  ], tags: ['working']),
  e('x_bank', 'The bank appointment', 'The bank wants to talk about your finances and has a chart with a line going down.', 25, 75, [
    o('Face it', 'Look at the numbers.', 'You made a plan and stuck to most of it.', {'life.smarts': 2, 'life.money': 500}),
    o('Borrow more', 'Buy time.', 'The payment fell and the debt grew.', {'life.debt': 4000, 'life.happiness': 1}),
    o('Ignore the letter', 'Not today.', 'The bank called again.', {'life.happiness': -1}),
  ], tags: ['debt']),
  e('x_family_dinner', 'The family dinner', 'Everyone is coming and everyone has an opinion about your life.', 25, 80, [
    o('Host it well', 'Be generous.', 'The food was good and the arguments were survivable.', {'life.happiness': 3, 'life.reputation': 1, 'life.money': -200}),
    o('Keep it short', 'Boundaries.', 'You ate and left early.', {'life.happiness': 1}),
    o('Skip it', 'Avoid the noise.', 'Someone was offended.', {'life.happiness': -1}),
  ]),
  e('x_health_back', 'The back', 'You bent down to pick something up and something in your back said no.', 30, 80, [
    o('See a physio', 'Fix it.', 'The exercises worked.', {'life.health': 3, 'life.money': -400}),
    o('Rest', 'Wait.', 'It improved slowly.', {'life.health': 1, 'life.happiness': -1}),
    o('Keep going', 'Ignore it.', 'It became a recurring problem.', {'life.health': -3}),
  ]),
  e('x_charity_request', 'The envelope', 'A charity has sent you a pen and a request for a monthly donation.', 25, 85, [
    o('Set up a small donation', 'Regular giving.', 'It came out every month and did some good.', {'life.money': -600, 'life.reputation': 2, 'life.happiness': 1}),
    o('Give once', 'One-off.', 'You gave what you could.', {'life.money': -100, 'life.reputation': 1}),
    o('Bin it', 'No.', 'The pen was useful.', {'life.happiness': 0}),
  ]),
  e('x_friend_marriage_trouble', 'A friend\'s marriage', 'A friend tells you something about their marriage that you wish you did not know.', 28, 80, [
    o('Keep the secret', 'Trust.', 'You carried it and said nothing.', {'life.reputation': 2, 'life.happiness': -1}),
    o('Encourage them to get help', 'Support.', 'They went to counselling.', {'life.reputation': 3, 'life.happiness': 1}),
    o('Tell their partner', 'Honesty.', 'It exploded and you were blamed.', {'life.reputation': -2, 'life.happiness': -2}),
  ]),
  e('x_house_guest', 'The guest', 'A friend or relative needs to stay for a few weeks. It has been three months.', 28, 80, [
    o('Ask them to leave', 'Boundaries.', 'It was awkward and they left.', {'life.happiness': 1, 'life.reputation': 1}),
    o('Let them stay', 'Generosity.', 'They stayed longer and you grew tired.', {'life.happiness': -2, 'life.money': -1000}),
    o('Help them find a place', 'Practical.', 'They moved out and thanked you.', {'life.reputation': 3, 'life.happiness': 2, 'life.money': -500}),
  ]),
  e('x_public_transport', 'The commute', 'The train is late again and the platform is full of people pretending not to be angry.', 22, 65, [
    o('Complain properly', 'Use the process.', 'You got a refund and a reply.', {'life.smarts': 1, 'life.happiness': 1}),
    o('Read a book', 'Use the time.', 'You finished a book a week.', {'life.smarts': 2, 'life.happiness': 2}),
    o('Get angry', 'Let it out.', 'You shouted at a stranger and felt worse.', {'life.happiness': -2, 'life.reputation': -1}),
  ]),
  e('x_health_dental', 'The tooth', 'A tooth has been aching for a week and the dentist is expensive.', 20, 85, [
    o('Go', 'Fix it.', 'It was expensive and the pain stopped.', {'life.health': 2, 'life.money': -800}),
    o('Wait', 'It might settle.', 'It got worse and cost more.', {'life.health': -2, 'life.money': -1200}),
    o('Take painkillers', 'Manage it.', 'The pain dulled and the tooth decayed.', {'life.health': -1, 'life.money': -100}),
  ]),
  e('x_friend_gift', 'The gift', 'A friend gives you something expensive for no reason.', 25, 80, [
    o('Accept it warmly', 'Let them.', 'It sat in your home and reminded you of them.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Ask why', 'Suspicious.', 'They were hurt.', {'life.happiness': -1}),
    o('Give something back', 'Reciprocate.', 'It became a small competition.', {'life.money': -300, 'life.happiness': 1}),
  ]),
  e('x_work_party', 'The office party', 'Everyone is drinking and your manager is making a speech.', 22, 65, [
    o('Stay sober and charming', 'Work the room.', 'You remembered everyone\'s name and made a good impression.', {'life.reputation': 2, 'life.happiness': 2}),
    o('Drink too much', 'Let go.', 'You said something you regretted.', {'life.reputation': -2, 'life.happiness': 1}),
    o('Leave early', 'Boundaries.', 'Nobody noticed and you slept well.', {'life.health': 1, 'life.happiness': 1}),
  ], tags: ['working']),
  e('x_money_emergency', 'The emergency', 'The boiler, the car and the dentist have all failed in the same month.', 25, 80, [
    o('Use your savings', 'That is what it is for.', 'You paid and felt exposed.', {'life.money': -2500, 'life.happiness': -1}),
    o('Borrow', 'Deal with it later.', 'You got through the month and the debt stayed.', {'life.debt': 2500, 'life.happiness': 1}),
    o('Ask family', 'Accept help.', 'They helped and you promised to repay it.', {'life.money': 2000, 'life.reputation': -1}),
  ]),
  e('x_health_alcohol', 'The question', 'Someone close asks how much you drink. You have never counted.', 30, 75, [
    o('Count it honestly', 'Look at it.', 'The number was higher than you thought.', {'life.smarts': 2, 'life.health': 1}),
    o('Cut down', 'Act.', 'You set rules and mostly kept them.', {'life.health': 3, 'life.happiness': 1}),
    o('Get defensive', 'Protect it.', 'The conversation ended badly.', {'life.happiness': -2}),
  ]),
  e('x_old_colleague', 'The reference', 'Someone you worked with years ago asks for a reference.', 30, 75, [
    o('Give a strong one', 'Support them.', 'They got the job and thanked you.', {'life.reputation': 2, 'life.happiness': 1}),
    o('Be honest about the weaknesses', 'Fair.', 'They did not get it and knew why.', {'life.reputation': 1}),
    o('Say you are too busy', 'Avoid.', 'They found someone else.', {'life.happiness': 0}),
  ], tags: ['working']),
  e('x_family_photo', 'The photograph', 'You find an old photograph of your family when everyone was younger and alive.', 35, 95, [
    o('Frame it', 'Keep it close.', 'It hung in the hall for years.', {'life.happiness': 3}),
    o('Send copies to everyone', 'Share it.', 'It started a long thread of memories.', {'life.happiness': 4, 'life.reputation': 1}),
    o('Put it away', 'Too much.', 'You kept it in a box.', {'life.happiness': -1}),
  ]),
  e('x_health_smoking', 'The cigarette', 'You have been smoking for years and a friend has just quit.', 30, 70, [
    o('Quit with them', 'Do it together.', 'It was hard and you did it.', {'life.health': 6, 'life.happiness': 1}),
    o('Cut down', 'Try.', 'You smoked less and felt better.', {'life.health': 2}),
    o('Keep smoking', 'Your choice.', 'The cough stayed.', {'life.health': -3}),
  ]),
  e('x_volunteer_local', 'The litter pick', 'A group is cleaning the park on Saturday morning.', 20, 85, [
    o('Join in', 'Show up.', 'You filled six bags and met your neighbours.', {'life.reputation': 3, 'life.happiness': 2, 'life.health': 1}),
    o('Donate gloves and bags', 'Support.', 'It helped and you stayed in bed.', {'life.money': -100, 'life.reputation': 1}),
    o('Ignore it', 'Not your park.', 'It stayed littered.', {'life.happiness': 0}),
  ]),
  e('x_debt_call', 'The call', 'A debt collector is on the phone and asks when you can pay.', 25, 80, [
    o('Make a plan', 'Face it.', 'You agreed a schedule and kept to it.', {'life.debt': -2000, 'life.money': -1000, 'life.happiness': -1}),
    o('Hang up', 'Not today.', 'They called again and the debt grew.', {'life.debt': 2000, 'life.happiness': -2}),
    o('Get advice', 'Use a service.', 'A free adviser helped you negotiate.', {'life.debt': -3000, 'life.smarts': 2}),
  ], tags: ['debt']),
  e('x_scandal_local', 'The rumour', 'A rumour about you is going around and it is not true.', 25, 85, [
    o('Confront it publicly', 'Set the record straight.', 'It died down and some people still wondered.', {'life.reputation': 1, 'life.happiness': -1}),
    o('Ignore it', 'It will pass.', 'It passed, eventually.', {'life.reputation': -1}),
    o('Find out who started it', 'Investigate.', 'You learned something useful and lost a friend.', {'life.smarts': 2, 'life.happiness': -2}),
  ]),
  e('x_health_mental_2', 'The low weeks', 'You have been low for a month and hiding it well.', 25, 85, [
    o('Tell someone', 'Let them in.', 'They helped you find a therapist.', {'life.happiness': 4, 'life.money': -800}),
    o('See a doctor', 'Medical help.', 'You got treatment and it helped.', {'life.happiness': 3, 'life.money': -500}),
    o('Keep hiding it', 'Carry it.', 'You got through it alone.', {'life.happiness': -3, 'life.health': -1}),
  ]),
  e('x_friend_success', 'A friend succeeds', 'A close friend has achieved something you wanted for yourself.', 25, 80, [
    o('Celebrate them', 'Be generous.', 'You meant it and it strengthened the friendship.', {'life.happiness': 3, 'life.reputation': 2}),
    o('Pretend to be happy', 'Hide the envy.', 'It ate at you.', {'life.happiness': -2}),
    o('Ask them how they did it', 'Learn.', 'They shared what they knew.', {'life.smarts': 2, 'life.happiness': 1}),
  ]),
  e('x_house_insurance', 'The insurance', 'The renewal quote has doubled and the comparison site is confusing.', 30, 80, [
    o('Shop around', 'Do the work.', 'You saved a lot for an hour of effort.', {'life.money': 600, 'life.smarts': 1}),
    o('Stay loyal', 'Simplicity.', 'You paid more and avoided the hassle.', {'life.money': -600}),
    o('Cancel it', 'Risk it.', 'You saved money and worried all year.', {'life.money': 900, 'life.happiness': -1}),
  ]),
  e('x_child_visit', 'The visit', 'Your child is coming home for the weekend and you have not cleaned the house.', 40, 85, [
    o('Clean and cook', 'Make it nice.', 'They noticed and appreciated it.', {'life.happiness': 4, 'life.money': -200}),
    o('Order food', 'Easier.', 'You spent the time talking instead.', {'life.happiness': 3, 'life.money': -100}),
    o('Do nothing special', 'Home is home.', 'It was fine.', {'life.happiness': 1}),
  ], tags: ['parent']),
  e('x_health_flu_2', 'The virus', 'Something has gone through the household and you are the last one standing.', 25, 85, [
    o('Rest and recover', 'Be sensible.', 'You slept and drank water.', {'life.health': 2, 'life.happiness': 0}),
    o('Keep working', 'Push through.', 'You were ill for twice as long.', {'life.health': -3, 'life.money': 500}),
    o('Look after everyone else', 'Care.', 'You nursed the household and caught it last.', {'life.health': -1, 'life.reputation': 2, 'life.happiness': 2}),
  ]),
  e('x_old_photo_friend', 'The message', 'An old friend has sent a photograph from twenty years ago.', 30, 90, [
    o('Reply with a story', 'Reconnect.', 'You talked for an hour and planned to meet.', {'life.happiness': 4}),
    o('Like it and move on', 'Polite.', 'The conversation ended there.', {'life.happiness': 1}),
    o('Ignore it', 'Not now.', 'You looked at it later and felt old.', {'life.happiness': -1}),
  ]),
  e('x_money_windfall_small', 'The refund', 'A tax refund or an old account has produced money you did not expect.', 25, 85, [
    o('Save it', 'Put it away.', 'It became part of something bigger.', {'life.money': 800}),
    o('Pay off debt', 'Reduce the weight.', 'A bill disappeared.', {'life.money': -800, 'life.debt': -800, 'life.happiness': 1}),
    o('Spend it on something you want', 'Enjoy it.', 'You bought something that made you smile.', {'life.money': 800, 'life.happiness': 3}),
  ]),
  e('x_health_medication', 'The repeat prescription', 'The pharmacy says the medication is out of stock and the substitute costs more.', 35, 85, [
    o('Pay for the substitute', 'Health first.', 'It worked and cost more.', {'life.money': -200, 'life.health': 1}),
    o('Wait for the usual', 'Save money.', 'You went without for a week.', {'life.health': -1}),
    o('Ask about a cheaper alternative', 'Advocate.', 'The pharmacist found one.', {'life.smarts': 2, 'life.money': -50}),
  ]),
  e('x_family_wedding', 'The family wedding', 'A relative is getting married and the family expects you there.', 25, 85, [
    o('Go and enjoy it', 'Be present.', 'You danced and ate and heard old stories.', {'life.happiness': 3, 'life.money': -300}),
    o('Go and leave early', 'Show face.', 'You did the duty and escaped.', {'life.happiness': 1, 'life.reputation': 1}),
    o('Skip it', 'Not close.', 'Someone mentioned it for years.', {'life.happiness': -1}),
  ]),
  e('x_neighbour_help', 'The neighbour', 'An elderly neighbour cannot get her shopping in and the delivery is on the step.', 30, 85, [
    o('Help her', 'Small kindness.', 'You carried it in and stayed for tea.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Tell someone', 'Get help.', 'A relative came round.', {'life.reputation': 1}),
    o('Leave it', 'Not your business.', 'Someone else helped.', {'life.happiness': 0}),
  ]),
  e('x_workplace_change', 'The reorganisation', 'A new manager has arrived and wants to change everything.', 30, 65, [
    o('Adapt quickly', 'Survive.', 'You became the person who made it work.', {'life.money': 2000, 'life.reputation': 2, 'life.happiness': -1}),
    o('Resist', 'Principle.', 'You were labelled difficult.', {'life.reputation': -2, 'life.happiness': 1}),
    o('Leave', 'Not your circus.', 'You found something better.', {'life.money': 1000, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'New role', 'salary': 38000}]),
  ], tags: ['working']),
  e('x_health_sun', 'The holiday', 'Two weeks in the sun and a decision about sunscreen.', 25, 80, [
    o('Be careful', 'Protect your skin.', 'You came back brown and healthy.', {'life.health': 3, 'life.happiness': 2}),
    o('Burn once', 'You are on holiday.', 'You peeled for a week and learned nothing.', {'life.health': -2, 'life.happiness': 1}),
    o('Stay in the shade', 'Read.', 'You finished three books.', {'life.smarts': 2, 'life.health': 1}),
  ]),
  e('x_old_debt', 'The old debt', 'A debt you thought was settled has reappeared on your credit file.', 30, 80, [
    o('Challenge it', 'Fight it.', 'It was an error and it was removed.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Pay it', 'Make it go away.', 'You paid and it disappeared.', {'life.money': -1200, 'life.debt': -1200}),
    o('Ignore it', 'Not yours.', 'It stayed and caused problems later.', {'life.debt': 1200, 'life.happiness': -2}),
  ]),
  e('x_friend_move', 'A friend moves away', 'A close friend is moving to another country.', 25, 80, [
    o('Throw them a party', 'Send them off.', 'The room was full of people who loved them.', {'life.happiness': 3, 'life.reputation': 2, 'life.money': -200}),
    o('Promise to visit', 'Keep it.', 'You visited twice in five years.', {'life.money': -1500, 'life.happiness': 3}),
    o('Let it fade', 'Distance.', 'The friendship became occasional messages.', {'life.happiness': -2}),
  ]),
  e('x_health_eyes', 'The screen', 'Your eyes ache by the end of every working day.', 25, 75, [
    o('Get your eyes tested', 'Fix it.', 'You needed glasses and got them.', {'life.health': 2, 'life.money': -200}),
    o('Take breaks', 'Adapt.', 'The ache eased.', {'life.health': 2}),
    o('Ignore it', 'It is normal.', 'The headaches got worse.', {'life.health': -2}),
  ]),
  e('x_local_politics', 'The parish council', 'A seat on the parish council is vacant and nobody else wants it.', 25, 85, [
    o('Take it', 'Start small.', 'You learned how meetings and budgets work.', {'life.reputation': 2, 'life.happiness': 1}, emits: [{'type': 'LifePolitics'}]),
    o('Suggest someone else', 'Encourage.', 'They took it and did well.', {'life.reputation': 1}),
    o('Stay out', 'No thanks.', 'It stayed vacant for months.', {'life.happiness': 0}),
  ], excludes: ['politics']),
  e('x_family_care', 'The caring', 'Someone in your family needs regular help and you are the nearest.', 35, 85, [
    o('Do it', 'Show up.', 'You became a carer and learned how hard it is.', {'life.health': -2, 'life.happiness': 1, 'life.reputation': 4}),
    o('Share the load', 'Organise.', 'You got the family to agree a rota.', {'life.reputation': 3, 'life.smarts': 2}),
    o('Pay for help', 'Buy time.', 'It cost money and protected your health.', {'life.money': -4000, 'life.health': 2}),
  ]),
  e('x_old_dream_job', 'The advert', 'A job you would have loved at twenty-five is advertised again.', 40, 70, [
    o('Apply', 'It is not too late.', 'You did not get it and enjoyed trying.', {'life.happiness': 3, 'life.smarts': 2}),
    o('Wonder', 'What if.', 'You read the advert three times and closed the tab.', {'life.happiness': -1}),
  ]),
  e('x_community_event', 'The street party', 'Someone is organising a street party and needs help.', 25, 85, [
    o('Help organise', 'Get involved.', 'It rained and everyone came anyway.', {'life.reputation': 3, 'life.happiness': 3}),
    o('Turn up and eat', 'Support.', 'You met the neighbours.', {'life.happiness': 2}),
    o('Stay inside', 'Not your thing.', 'You watched from the window.', {'life.happiness': -1}),
  ]),
  e('x_health_worry', 'The symptom', 'Something has changed and you have spent a week telling yourself it is nothing.', 30, 85, [
    o('Get it checked', 'Do not wait.', 'It was nothing. The relief was enormous.', {'life.health': 1, 'life.happiness': 2, 'life.money': -300}),
    o('Wait another month', 'Give it time.', 'It got worse and then you went.', {'life.health': -2, 'life.happiness': -2}),
    o('Ask a friend', 'Talk it through.', 'They told you to go. You went.', {'life.happiness': 2}),
  ]),
];
