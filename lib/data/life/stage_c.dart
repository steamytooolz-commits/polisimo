import 'life_event.dart';

/// Stage C content: the cast, the districts and the conditions, seen from the
/// inside of one life. Every event names a person, a street or a date.
final List<LifeEventDef> stageCEvents = [
  // ------------------------------------------------------------- childhood
  e('sc_c_ash_row_fire', 'The chip pan on Ash Row', 'The flat below yours on Ash Row catches fire on the night of 3 February. Marta Voss bangs on your door with her coat over her nightdress.', 6, 12, [
    o('Carry Marta out first', 'She is slower than you.', 'You got her to the stairwell before the smoke. Your mother lost the kitchen and kept the neighbours.', {'life.reputation': 3, 'life.health': -2, 'life.happiness': 1}),
    o('Grab the photograph album', 'One thing saved.', 'You took the album and nothing else. The picture of your grandmother survived. The kitchen did not.', {'life.happiness': 2, 'life.smarts': 1}),
  ], tags: ['child', 'urban']),
  e('sc_c_milk_money', 'The milk money', 'Your mother leaves exactly enough for milk on the table by the door on Monday. By Wednesday, 40p is missing and she is asking you in the hallway.', 7, 12, [
    o('Tell the truth', 'It was you.', 'You took it for a comic. She made you return it and the walk to Pellham Street took an hour.', {'life.reputation': -1, 'life.happiness': -2, 'life.smarts': 1}),
    o('Blame your brother', 'Let him carry it.', 'He took the punishment and did not speak to you until the summer of 1998.', {'life.happiness': 1, 'life.reputation': -2}),
  ], tags: ['child', 'poor']),
  e('sc_c_bell_alley_race', 'The race through Bell Alley', 'Tomas bets you can reach the end of Bell Alley before the church clock strikes four. The alley is narrow and the bins have not been moved.', 8, 12, [
    o('Run', 'Beat him.', 'You won by a step and cut your knee on a bin. Tomas bought you a bottle of lemonade with the money.', {'life.health': -2, 'life.happiness': 3, 'life.reputation': 1}),
    o('Refuse', 'A stupid bet.', 'Tomas called you careful for a week. You were the only one who did not need stitches.', {'life.smarts': 2, 'life.reputation': -1}),
  ], tags: ['child', 'urban']),
  e('sc_c_school_bus', 'The bus seat', 'On the 7.40 bus to Varden Primary, Priya is left standing while three older boys spread their bags across the seats.', 9, 12, [
    o('Move a bag and sit with her', 'Take the risk.', 'One of the boys pushed your shoulder. Priya sat down and shared her sweets.', {'life.reputation': 2, 'life.happiness': 2, 'life.health': -1}),
    o('Say nothing', 'Not your seat.', 'She stood the whole way. You remembered her face at the school gate for years.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: ['child', 'school']),
  e('sc_c_colonel_garden', 'The Colonel garden', 'The old man at number 14 on Harrowgate Lane leaves his gate open on Sundays. His apples fall onto the pavement and he watches from the window.', 8, 12, [
    o('Knock and ask', 'Do it properly.', 'He gave you a paper bag and told you which tree was older than the street.', {'life.reputation': 2, 'life.smarts': 1, 'life.happiness': 1}),
    o('Take one and run', 'A small theft.', 'He saw you. The next Sunday the gate was locked and the apples stayed on the ground.', {'life.notoriety': 1, 'life.happiness': 1}),
  ], tags: ['child', 'urban']),
  e('sc_c_library_card', 'The library card', 'The librarian on Pellham Street will not issue a card without a parent signature. Your mother is on the late shift until Friday.', 9, 12, [
    o('Wait until Friday', 'Follow the rule.', 'You came back with your mother. She signed it and you took out four books that lasted a month.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Sign it yourself', 'A small forgery.', 'The librarian looked at the signature for a long time and then stamped the card.', {'life.smarts': 2, 'life.notoriety': 1, 'life.happiness': 1}),
  ], tags: ['child', 'school']),
  e('sc_c_football_window', 'The window on Mill Street', 'Your football goes through the window of the empty lock-up on Mill Street on a Saturday in April. The owner is standing in the yard.', 8, 12, [
    o('Apologise and offer to work', 'Pay it off.', 'You swept the yard for three Saturdays. He gave you a bike with a broken chain at the end.', {'life.reputation': 3, 'life.health': -1, 'life.smarts': 1}),
    o('Say it was already broken', 'A lie.', 'He knew. He told your father at the market and the story followed you to school.', {'life.reputation': -2, 'life.happiness': -1}),
  ], tags: ['child', 'urban']),
  e('sc_c_winter_illness', 'The winter of the cough', 'In December, the heating on Ash Row fails for nine days. Your mother puts coats on the bed and Kofi next door brings soup.', 6, 12, [
    o('Stay in bed and read', 'Conserve yourself.', 'You missed two weeks of school and read everything on the shelf. The cough stayed until March.', {'life.smarts': 2, 'life.health': -2}),
    o('Help Kofi carry coal', 'Be useful.', 'You earned a pound and a cough that lasted longer. Your mother was proud and angry at the same time.', {'life.money': 20, 'life.health': -3, 'life.reputation': 2}),
  ], tags: ['child', 'poor']),
  e('sc_c_school_report', 'The report in the hall', 'Miss Adeyemi writes that you are bright but careless. The report is on the hall table on 12 June and your father has already read it.', 9, 12, [
    o('Ask her for extra work', 'Prove her wrong.', 'She gave you a maths book two years ahead. You finished it in the summer holidays.', {'life.smarts': 3, 'life.grades': 5, 'life.happiness': -1}),
    o('Say the teacher dislikes you', 'Defend yourself.', 'Your father believed you for a day. The marks did not change and neither did the report.', {'life.happiness': 1, 'life.smarts': -1}),
  ], tags: ['child', 'school']),

  // ------------------------------------------------------------------ teen
  e('sc_t_kestrel_lane', 'The Kestrel Lane fight', 'Bram and two boys from the estate are waiting at the end of Kestrel Lane on a Friday in October. They want your phone and they are not hiding it.', 14, 18, [
    o('Hand it over', 'Keep your teeth.', 'They took the phone and left. You walked home and told nobody for three days.', {'life.happiness': -3, 'life.notoriety': -1, 'life.smarts': 1}),
    o('Run', 'Do not be cornered.', 'You got through the gap by the chippy and lost them. Your coat tore on the fence.', {'life.health': -1, 'life.happiness': -1, 'life.smarts': 2}),
    o('Fight', 'Make it cost them.', 'You broke a knuckle and Bram lost a tooth. The estate talked about it for a month.', {'life.health': -4, 'life.reputation': 3, 'life.notoriety': 3}),
  ], tags: ['teen', 'urban']),
  e('sc_t_priya_exam', 'Priya copy', 'Priya has the maths paper two days before the exam on 19 May. She leaves it on your desk and says nothing.', 15, 18, [
    o('Read it', 'Take the advantage.', 'You scored 92 and could not answer a single question in class afterwards.', {'life.grades': 12, 'life.smarts': 1, 'life.notoriety': 2}),
    o('Give it back', 'Refuse the shortcut.', 'She called you a coward and then thanked you in June when the real paper was different.', {'life.grades': 2, 'life.smarts': 3, 'life.happiness': 1}),
  ], tags: ['teen', 'school']),
  e('sc_t_mill_party', 'The mill party', 'Someone has opened the old mill on Mill Street for a party on 30 November. Tomas is going. The police have already been once.', 15, 18, [
    o('Go with Tomas', 'One night.', 'The police came at one in the morning. You got out through the loading bay and Tomas did not.', {'life.happiness': 3, 'life.notoriety': 3, 'life.health': -1}),
    o('Stay home', 'Miss it.', 'Tomas was arrested for trespass. You visited him and he was strangely cheerful about it.', {'life.happiness': -1, 'life.smarts': 2, 'life.reputation': 1}),
  ], tags: ['teen']),
  e('sc_t_garage_offer', 'The garage on Dock Road', 'The owner of the garage on Dock Road offers you Saturday work. He pays cash and asks no questions about your age.', 15, 18, [
    o('Take it', 'Your own money.', 'You learned to change a tyre and kept the money in a tin under the bed.', {'life.money': 400, 'life.smarts': 1, 'life.health': -1}),
    o('Tell your mother', 'Be honest.', 'She went to the garage and negotiated a proper apprenticeship for the summer.', {'life.money': 200, 'life.reputation': 2, 'life.smarts': 2}),
  ], tags: ['teen']),
  e('sc_t_police_caution', 'The caution at Varden station', 'A constable finds a knife in your bag outside Varden station on 8 March. It is not yours. Tomas put it there and is already walking away.', 15, 18, [
    o('Take the caution', 'Protect Tomas.', 'You signed. Your name went on a list and Tomas owed you in a way that curdled.', {'life.notoriety': 5, 'life.reputation': 1, 'life.happiness': -2}),
    o('Tell them it is Tomas', 'Save yourself.', 'Tomas was arrested. His mother stood outside your house for a week.', {'life.notoriety': 2, 'life.reputation': -2, 'life.happiness': -1}),
  ], tags: ['teen', 'urban']),
  e('sc_t_leave_bus', 'The 6.10 to the capital', 'The 6.10 bus from Varden leaves on a Monday in September. You have a bag, 80 pounds and a cousin who says there is work.', 17, 19, [
    o('Get on', 'Go.', 'You arrived after dark and slept on your cousin floor for six weeks. The city was loud and indifferent.', {'life.money': -80, 'life.happiness': 2, 'life.smarts': 2}, emits: [{'type': 'LifeMove', 'region': 'Capital District'}]),
    o('Stay and finish school', 'One more year.', 'You stayed. The cousin stopped calling and your mother relaxed by December.', {'life.grades': 6, 'life.smarts': 2, 'life.happiness': -1}),
  ], tags: ['teen']),
  e('sc_t_green_van', 'The green van', 'A man in a green van offers you 50 pounds to carry a box from Pellham Street to the market. He does not say what is in it.', 16, 18, [
    o('Carry it', 'Easy money.', 'The box was heavy and the buyer paid without looking at you. You felt watched for a week.', {'life.money': 50, 'life.notoriety': 3, 'life.smarts': 1}),
    o('Ask what is inside', 'A reasonable question.', 'The van left. The man found someone else by the afternoon.', {'life.money': 0, 'life.smarts': 1, 'life.happiness': 1}),
  ], tags: ['teen', 'poor']),
  e('sc_t_first_love', 'The rain on Harrowgate Lane', 'You and Marta are caught in the rain on Harrowgate Lane in April. She takes your hand under the shop awning and neither of you says anything.', 15, 18, [
    o('Kiss her', 'Say it without saying it.', 'She kissed you back and then laughed at the thunder. You walked home soaked.', {'life.happiness': 5, 'life.reputation': 1}),
    o('Make a joke', 'Protect the moment.', 'She laughed and let go of your hand. You thought about it for years.', {'life.happiness': 2, 'life.smarts': 1}),
  ], tags: ['teen']),
  e('sc_t_maths_tutor', 'The tutor from the college', 'A tutor at Varden College offers free maths lessons on Thursday evenings to anyone who turns up. Only three people do.', 16, 19, [
    o('Go every week', 'Take the gift.', 'You passed the exam and he wrote you a reference without being asked.', {'life.smarts': 4, 'life.grades': 10, 'life.happiness': 1}),
    o('Go once and stop', 'No time.', 'He stopped waiting by November. You kept the textbook and lost the habit.', {'life.smarts': 1, 'life.grades': 2}),
  ], tags: ['teen', 'school']),
  e('sc_t_mothers_debt', 'The man at the door', 'A man from a loan office on Mill Street comes to the door on 4 December asking for your mother. She is not home and he will not leave a number.', 15, 18, [
    o('Take the number and tell her', 'Do not hide it.', 'She cried and then made a payment plan. The man stopped coming to the door.', {'life.reputation': 2, 'life.happiness': -2, 'life.smarts': 1}),
    o('Say she moved away', 'Buy a week.', 'He came back with a letter addressed to her. The debt had grown by 30 pounds.', {'life.happiness': -3, 'life.notoriety': 1}),
  ], tags: ['teen', 'debt']),

  // ------------------------------------------------------------ young adult
  e('sc_y_flat_dario', 'Dario and the rent', 'Dario has not paid rent for two months. He sleeps at Nia place and leaves his dishes in the sink at Pellham Street.', 20, 27, [
    o('Cover him and talk', 'Keep the flat.', 'He paid you back in small amounts for a year and stopped leaving dishes.', {'life.money': -600, 'life.happiness': 1, 'life.reputation': 1}),
    o('Change the lock', 'End it.', 'He came back for his things with a policeman and a story about his rights.', {'life.money': -200, 'life.happiness': -2, 'life.smarts': 1}),
  ], tags: ['youngAdult', 'urban']),
  e('sc_y_call_centre', 'The call centre on Dock Road', 'A call centre on Dock Road offers you 19,000 a year and a script. The interview is on a Tuesday and the manager is 26.', 19, 27, [
    o('Take the job', 'A wage.', 'You learned the script in three days and hated the headset by Friday.', {'life.money': 19000, 'life.happiness': -2, 'life.smarts': 1}, emits: [{'type': 'LifeJob', 'title': 'Call centre agent', 'salary': 19000}]),
    o('Hold out for something better', 'Risk the gap.', 'You spent four months on applications and found work in a warehouse in June.', {'life.money': 800, 'life.happiness': -1, 'life.smarts': 2}),
  ], tags: ['youngAdult']),
  e('sc_y_council_flat', 'The council flat on Ash Row', 'The council offers you a flat on Ash Row, third floor, no lift. Nia says the street has gone downhill since the mill closed.', 20, 29, [
    o('Take the flat', 'A roof of your own.', 'You painted the kitchen yellow and could hear the neighbours through the wall.', {'life.money': -400, 'life.happiness': 3, 'life.reputation': 1}),
    o('Stay in the shared house', 'Wait for better.', 'You waited two years. The next offer was on the ninth floor of a tower in Outer Estates.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['youngAdult', 'poor']),
  e('sc_y_priya_wedding', 'Priya wedding', 'Priya is marrying Sami at the church on Bell Alley in August. She asks you to give a speech and your ex will be in the third row.', 22, 29, [
    o('Give the speech', 'Be generous.', 'You told the story about the bus seat. Priya cried and her mother hugged you.', {'life.reputation': 4, 'life.happiness': 4}),
    o('Keep it short', 'Avoid the room.', 'You said four sentences and left before the dancing. Priya noticed.', {'life.happiness': 1, 'life.reputation': -1}),
  ], tags: ['youngAdult']),
  e('sc_y_van_job', 'The van outside the market', 'Tomas has a van outside Pellham market and needs a driver for one night. He says the load is legal and his hands say otherwise.', 20, 29, [
    o('Drive', 'The money is real.', 'You drove to Harrowgate and back. The load was not legal and nobody stopped you.', {'life.money': 900, 'life.notoriety': 6, 'life.happiness': -1}),
    o('Walk away', 'Keep clean.', 'Tomas called you soft and found another driver by midnight. The van was stopped in March.', {'life.reputation': 1, 'life.smarts': 2}),
  ], tags: ['youngAdult', 'criminal']),
  e('sc_y_mill_job', 'The mill reopens', 'A developer reopens the old mill on Mill Street in 2004 and advertises 40 jobs. The queue on Monday starts before six.', 19, 29, [
    o('Queue early', 'Take the chance.', 'You were twelfth in line and got a shift on the packing floor.', {'life.money': 15000, 'life.health': -1, 'life.happiness': 2}, emits: [{'type': 'LifeJob', 'title': 'Mill packer', 'salary': 15000}]),
    o('Apply by post', 'Trust the process.', 'The jobs went to people who queued. Your letter was acknowledged in July.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: ['youngAdult', 'working']),
  e('sc_y_nia_offer', 'Nia proposition', 'Nia wants to open a cafe on the corner of Kestrel Lane. She has 4,000 pounds and needs the same from you.', 23, 29, [
    o('Put in the money', 'Build something.', 'The cafe opened in October and broke even in the second year. You learned what a margin is.', {'life.money': -4000, 'life.smarts': 3, 'life.reputation': 3}),
    o('Say no', 'Keep the savings.', 'The cafe opened without you and closed in eighteen months. Nia did not mention it again.', {'life.money': 0, 'life.smarts': 2, 'life.happiness': -1}),
  ], tags: ['youngAdult']),
  e('sc_y_court_summons', 'The summons', 'A summons arrives on 14 January for a fight outside the Crown on Harrowgate Lane. You were there. You did not throw the first punch.', 20, 29, [
    o('Plead guilty and pay', 'Close it.', 'The fine was 300 pounds and the record followed you into every job interview.', {'life.money': -300, 'life.notoriety': 5, 'life.happiness': -2}),
    o('Fight it in court', 'Tell the truth.', 'The landlord had seen everything. The case was dropped and the landlord made an enemy of Bram.', {'life.money': -150, 'life.reputation': 2, 'life.notoriety': 2}),
  ], tags: ['youngAdult', 'criminal']),
  e('sc_y_funeral', 'The funeral on Bell Alley', 'Kofi from next door dies in February. His family asks you to carry the coffin because you helped him with coal when you were nine.', 21, 29, [
    o('Carry it', 'Do the thing.', 'You carried him the length of Bell Alley and your hands shook for an hour afterwards.', {'life.reputation': 4, 'life.happiness': -2, 'life.smarts': 1}),
    o('Send flowers instead', 'Avoid the weight.', 'The flowers were expensive and nobody remembered them by March.', {'life.money': -80, 'life.happiness': -1}),
  ], tags: ['youngAdult']),
  e('sc_y_evening_class', 'The evening class', 'Varden College runs an evening economics class on Tuesdays. It costs 400 pounds and the tutor says half the room will quit.', 20, 29, [
    o('Enrol', 'Pay and turn up.', 'You finished the course and understood your own payslip for the first time.', {'life.money': -400, 'life.smarts': 4, 'life.happiness': 2}),
    o('Buy the book instead', 'Cheaper.', 'You read three chapters and used it to argue with a bank clerk in June.', {'life.money': -30, 'life.smarts': 2}),
  ], tags: ['youngAdult']),
  e('sc_y_landlord_repair', 'The damp in the bedroom', 'The landlord on Pellham Street promises to fix the damp before winter. It is 2 November and the wall is black.', 20, 29, [
    o('Withhold the rent', 'Force the repair.', 'He fixed it in nine days and gave you a notice in December.', {'life.money': -300, 'life.happiness': -2, 'life.smarts': 2}),
    o('Fix it yourself', 'Stop waiting.', 'You spent 120 pounds on paint and a dehumidifier. The damp came back in February.', {'life.money': -120, 'life.health': -1, 'life.happiness': 1}),
  ], tags: ['youngAdult', 'poor']),
  e('sc_y_referral', 'The reference from Miss Adeyemi', 'Miss Adeyemi, now retired, writes you a reference for a council traineeship. She posts it on 6 September and asks for nothing.', 21, 29, [
    o('Apply', 'Use it.', 'You got the interview and the job. She sent a card that said she was not surprised.', {'life.money': 21000, 'life.reputation': 3, 'life.happiness': 3}, emits: [{'type': 'LifeJob', 'title': 'Council trainee', 'salary': 21000}]),
    o('Let it sit', 'Not yet.', 'The deadline passed. She asked about it at Christmas and you changed the subject.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['youngAdult']),
  e('sc_y_street_market', 'The stall on Pellham Street', 'The market manager offers you a Saturday stall for 30 pounds a week. You would sell the furniture you fix in the yard.', 22, 29, [
    o('Take the stall', 'Try it.', 'You sold two chairs and a lamp on the first Saturday. The third Saturday it rained.', {'life.money': 300, 'life.smarts': 2, 'life.happiness': 2}),
    o('Keep it word of mouth', 'Avoid the cost.', 'You sold one table in a month and kept the 30 pounds.', {'life.money': 80, 'life.smarts': 1}),
  ], tags: ['youngAdult']),
  e('sc_y_bank_letter', 'The letter from the bank', 'A letter from the bank on 3 March says your account is overdrawn by 740 pounds. The charges are 35 pounds a month.', 20, 29, [
    o('Go in and talk', 'Negotiate.', 'The clerk froze the charges and gave you a payment plan. You paid it off in eleven months.', {'life.money': -740, 'life.smarts': 2, 'life.happiness': -1}),
    o('Ignore it', 'It will wait.', 'It did not wait. The debt went to a collection office and grew by 300 pounds.', {'life.money': -1040, 'life.notoriety': 2, 'life.happiness': -2}),
  ], tags: ['youngAdult', 'debt']),
  e('sc_y_first_flat', 'The flat above the chippy', 'A flat above the chippy on Dock Road is empty. It is small, loud and 500 pounds a month. Nia says the smell never leaves.', 20, 29, [
    o('Take it', 'Move out.', 'You moved in on a Sunday and learned to sleep through the fryers by Wednesday.', {'life.money': -500, 'life.happiness': 3, 'life.health': -1}),
    o('Stay home', 'Save the money.', 'You saved 3,000 pounds and your mother still made your tea.', {'life.money': 3000, 'life.happiness': 1, 'life.reputation': -1}),
  ], tags: ['youngAdult']),
  e('sc_y_cafe_robbery', 'The till at Nia cafe', 'Someone takes the till from Nia cafe on Kestrel Lane on a Sunday night. Nia calls you before the police.', 23, 29, [
    o('Help her check the cameras', 'Be useful.', 'The camera showed a man in a green coat. The police found him in April and Nia got half the money back.', {'life.reputation': 3, 'life.smarts': 2, 'life.happiness': 1}),
    o('Tell her to claim insurance', 'Practical.', 'The insurer paid after six weeks. Nia said you sounded like her accountant.', {'life.reputation': 1, 'life.smarts': 1}),
  ], tags: ['youngAdult']),
  e('sc_y_bus_strike', 'The bus strike', 'The buses stop for nine days in October. Your job on Dock Road is five miles away and the taxi is 12 pounds each way.', 20, 29, [
    o('Walk both ways', 'Save the money.', 'You walked ten miles a day and your knees hurt by Friday. You kept the 200 pounds.', {'life.money': 200, 'life.health': -3}),
    o('Pay for taxis', 'Protect the job.', 'You spent 216 pounds and kept the job. The manager noticed you were the only one on time.', {'life.money': -216, 'life.reputation': 2, 'life.happiness': 1}),
  ], tags: ['youngAdult', 'working']),

  // ------------------------------------------------------------------ adult
  e('sc_a_rent_rise', 'The rent rise on Ash Row', 'The landlord raises the rent on Ash Row by 18 percent in January. The letter is dated 5 January and gives fourteen days.', 30, 44, [
    o('Organise the neighbours', 'Fight it together.', 'Eleven flats signed a letter. The rise was cut to six percent and the landlord learned your name.', {'life.reputation': 4, 'life.happiness': 2, 'life.smarts': 2}),
    o('Pay and stay quiet', 'Keep the flat.', 'You paid and cut back on everything else. The flat stayed warm.', {'life.money': -1200, 'life.happiness': -2}),
  ], tags: ['adult', 'urban']),
  e('sc_a_blackout', 'The blackout on Pellham Street', 'The power fails across Pellham Street on 9 December. The shops close and someone is selling candles at four times the price.', 30, 44, [
    o('Share your candles', 'Help the street.', 'You gave candles to the two flats with children. By morning everyone knew your door.', {'life.reputation': 4, 'life.happiness': 2, 'life.money': -40}),
    o('Sell the spare ones', 'Make a margin.', 'You made 60 pounds and lost two neighbours who had seen the receipt.', {'life.money': 60, 'life.reputation': -2}),
  ], tags: ['adult', 'urban']),
  e('sc_a_funeral_costs', 'The funeral bill', 'Your uncle dies in March and the funeral director on Harrowgate Lane wants 4,200 pounds before the burial.', 30, 44, [
    o('Pay it', 'Do it properly.', 'You paid and ate badly for four months. The service was full.', {'life.money': -4200, 'life.reputation': 3, 'life.happiness': -2}),
    o('Ask the family to split it', 'Share the weight.', 'Two cousins argued and one paid nothing. The bill was covered in the end.', {'life.money': -1400, 'life.reputation': 1, 'life.happiness': -2}),
  ], tags: ['adult']),
  e('sc_a_bribe_car_park', 'The car park on Mill Street', 'A developer offers you 2,000 pounds in an envelope in the car park on Mill Street. He wants your vote on the planning committee.', 30, 44, [
    o('Refuse and report it', 'Keep the line.', 'You reported it. The developer withdrew the application and told people you were difficult.', {'life.reputation': 4, 'life.happiness': 1, 'life.notoriety': -1}),
    o('Take the envelope', 'Money now.', 'You voted for the development. The car park is still there and so is the favour.', {'life.money': 2000, 'life.notoriety': 5, 'life.happiness': -2}),
  ], tags: ['adult', 'politics']),
  e('sc_a_school_place', 'The school place', 'The good school on Varden Hill has one place left. The head asks whether you live in the catchment and already knows the answer.', 30, 44, [
    o('Use your mother address', 'A small lie.', 'The place was offered. Another family appealed and lost.', {'life.reputation': -2, 'life.smarts': 2, 'life.happiness': 1}),
    o('Tell the truth', 'Take the other school.', 'The other school was further and worse funded. Your child made two friends who lasted.', {'life.happiness': 1, 'life.reputation': 2}),
  ], tags: ['adult', 'parent']),
  e('sc_a_work_injury', 'The injury on Dock Road', 'A pallet falls on your foot at the warehouse on Dock Road on 18 July. The supervisor says it was your fault.', 30, 44, [
    o('Report it', 'Make it official.', 'The claim took eight months. You got 2,000 pounds and a reputation for trouble.', {'life.money': 2000, 'life.health': -3, 'life.reputation': -1}),
    o('Take the sick pay', 'Avoid the fight.', 'You limped for a year and the foot never set right.', {'life.money': 300, 'life.health': -5, 'life.happiness': -2}),
  ], tags: ['adult', 'working']),
  e('sc_a_affair', 'The hotel on Harrowgate Lane', 'Someone you work with books a room at the hotel on Harrowgate Lane and asks you to come up for one drink. You are married.', 30, 44, [
    o('Go up', 'One hour.', 'You went up and left after twenty minutes. The marriage survived and the memory did not fade.', {'life.happiness': 2, 'life.reputation': -1}),
    o('Say no and go home', 'Choose the door.', 'You went home and told your partner the truth about the invitation. It took a year to rebuild the trust.', {'life.happiness': 1, 'life.reputation': 2}),
  ], tags: ['adult', 'married']),
  e('sc_a_council_meeting', 'The meeting on Pellham Street', 'The council proposes closing the Pellham Street library. The meeting is on a Thursday and the room holds sixty people.', 30, 44, [
    o('Speak for two minutes', 'Say the thing.', 'You named the librarian and the four children who used the reading room. The closure was delayed.', {'life.reputation': 4, 'life.happiness': 2, 'life.smarts': 1}),
    o('Sign the petition', 'Add your name.', 'The petition had 900 names. The library closed in April anyway.', {'life.happiness': -1, 'life.reputation': 1}),
  ], tags: ['adult', 'politics']),
  e('sc_a_debt_letter', 'The letter from the loan office', 'A loan office on Mill Street writes on 22 February about a debt you thought was settled in 2001. They want 3,800 pounds.', 30, 44, [
    o('Ask for the paperwork', 'Make them prove it.', 'They could not find the original agreement. The letters stopped in June.', {'life.smarts': 3, 'life.reputation': 1}),
    o('Pay it', 'Make it go away.', 'You paid in instalments and the file closed. The money was gone and so was the argument.', {'life.money': -3800, 'life.happiness': -2}),
  ], tags: ['adult', 'debt']),
  e('sc_a_dario_return', 'Dario comes back', 'Dario, who once failed to pay rent on Pellham Street, turns up eleven years later with a business card and a proposition.', 30, 44, [
    o('Hear him out', 'Old debts.', 'He wanted you to guarantee a loan. You said no and he took it well.', {'life.smarts': 2, 'life.happiness': 1}),
    o('Lend him the money', 'Give him a chance.', 'He paid back half and then moved to the coast. You kept the card.', {'life.money': -1500, 'life.happiness': -1, 'life.reputation': 1}),
  ], tags: ['adult']),
  e('sc_a_child_illness', 'The hospital on Varden Hill', 'Your child has a fever that will not break. The hospital on Varden Hill keeps you waiting five hours on a Sunday.', 30, 44, [
    o('Stay and push', 'Do not leave.', 'You asked three times and the third doctor found the infection. You slept in the chair for two nights.', {'life.health': -2, 'life.happiness': -3, 'life.reputation': 2}),
    o('Take them home', 'Trust the waiting room.', 'The fever broke at home on Tuesday. You never knew whether you had done the right thing.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['adult', 'parent']),
  e('sc_a_promotion', 'The office on Dock Road', 'The manager at the office on Dock Road offers you a promotion and a move to the capital. Your partner has just started a job.', 30, 44, [
    o('Take it and commute', 'Try to have both.', 'You commuted three hours a day for a year and saw your family on Sundays.', {'life.money': 8000, 'life.health': -3, 'life.happiness': -2}),
    o('Turn it down', 'Stay.', 'Someone else took the job and the office forgot your name by the summer.', {'life.money': 0, 'life.reputation': -1, 'life.happiness': 2}),
  ], tags: ['adult', 'working']),
  e('sc_a_fire_insurance', 'The shop on Kestrel Lane', 'A fire damages the shop next to Nia cafe on Kestrel Lane. The insurer offers 6,000 pounds and a form that asks what you lost.', 30, 44, [
    o('Claim only what you lost', 'Be exact.', 'The claim was small and paid in three weeks. The insurer sent a surveyor who remembered you.', {'life.money': 1200, 'life.reputation': 3}),
    o('Inflate the claim', 'Take the margin.', 'The claim was paid and investigated six months later. Nothing was proved and something was known.', {'life.money': 6000, 'life.notoriety': 3, 'life.happiness': -1}),
  ], tags: ['adult']),
  e('sc_a_mother_move', 'Your mother falls', 'Your mother falls on the stairs at Ash Row in November. The hospital says she cannot go home alone.', 30, 44, [
    o('Move her in', 'Make the room.', 'She took the spare room and the house became smaller and warmer.', {'life.money': -600, 'life.happiness': 1, 'life.health': -1}),
    o('Find a care home', 'Get her proper help.', 'The home on Harrowgate Lane cost 900 pounds a month. She hated it and was safe.', {'life.money': -900, 'life.happiness': -2, 'life.reputation': 1}),
  ], tags: ['adult']),
  e('sc_a_union_vote', 'The union vote', 'The warehouse on Dock Road votes on strike action on 1 May. The union needs a majority and your shift is split.', 30, 44, [
    o('Vote yes', 'Stand with the shift.', 'The strike lasted eleven days and won a 4 percent rise. You lost two weeks pay.', {'life.money': -700, 'life.reputation': 3, 'life.happiness': 2}),
    o('Vote no', 'Protect your pay.', 'The strike passed without your vote. The shift remembered in the canteen.', {'life.money': 0, 'life.reputation': -1, 'life.smarts': 1}),
  ], tags: ['adult', 'working']),
  e('sc_a_old_friend', 'Tomas at the station', 'You see Tomas at Varden station on a Tuesday morning. He is thinner and sober and asks whether you have time for a coffee.', 30, 44, [
    o('Have the coffee', 'Old history.', 'He told you he had been clean for two years. You paid and he let you.', {'life.happiness': 3, 'life.reputation': 1, 'life.money': -10}),
    o('Say you are late', 'Keep walking.', 'He nodded and said he understood. You thought about it on the train.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['adult']),
  e('sc_a_school_gate', 'The fight at the school gate', 'Two fathers are shouting at the school gate on Varden Hill on 15 September. One of them is your neighbour and the other is holding a phone.', 30, 44, [
    o('Step between them', 'Stop it.', 'You took a punch meant for someone else. The school sent a letter home praising your restraint.', {'life.health': -3, 'life.reputation': 3, 'life.happiness': 1}),
    o('Call the police', 'Make it official.', 'The police came and the argument ended. Neither family spoke to you again.', {'life.reputation': 1, 'life.happiness': -1}),
  ], tags: ['adult', 'parent']),
  e('sc_a_second_job', 'The second job', 'The rent on Pellham Street goes up in April and the only way to cover it is a weekend job at the garage on Dock Road.', 30, 44, [
    o('Take it', 'Work the weekends.', 'You worked six days a week for a year and paid the rent. Your child learned your car by the sound.', {'life.money': 5000, 'life.health': -4, 'life.happiness': -2}),
    o('Cut the spending', 'Live smaller.', 'You sold the car and walked everywhere. The rent was paid and the year was quiet.', {'life.money': 1200, 'life.health': 1, 'life.happiness': -1}),
  ], tags: ['adult', 'poor']),
  e('sc_a_press_call', 'The reporter on the phone', 'A reporter from the Varden Post calls on 7 June about a story involving your employer and a contract on Mill Street.', 30, 44, [
    o('Speak on the record', 'Tell what you know.', 'The story ran on page two. Your employer called you in and asked what you had said.', {'life.reputation': 3, 'life.notoriety': 3, 'life.happiness': -1}),
    o('Say no comment', 'Protect the job.', 'The story ran without you. The reporter called twice more and then stopped.', {'life.reputation': -1, 'life.smarts': 2}),
  ], tags: ['adult', 'working']),

  // ----------------------------------------------------------------- middle
  e('sc_m_mill_closure', 'The mill closes', 'The mill on Mill Street announces 120 redundancies on 14 January. Your shift is called into the yard at ten in the morning.', 45, 59, [
    o('Take the redundancy and retrain', 'Start again.', 'You took 9,000 pounds and a college place in September. The maths was harder than you expected.', {'life.money': 9000, 'life.smarts': 3, 'life.happiness': 1}),
    o('Fight for the remaining jobs', 'Stay.', 'You kept a job on reduced hours and watched the yard empty around you.', {'life.money': 3000, 'life.happiness': -2, 'life.health': -1}),
  ], tags: ['middle', 'working']),
  e('sc_m_funeral_marta', 'Marta funeral', 'Marta Voss dies in April at 51. Her daughter asks you to say something at the church on Bell Alley because you knew her before the illness.', 45, 59, [
    o('Speak', 'Say the true thing.', 'You told the story about the chip pan and the alley. Her daughter held your hand afterwards.', {'life.reputation': 4, 'life.happiness': -1, 'life.smarts': 1}),
    o('Stand at the back', 'Pay respects quietly.', 'You left before the tea. Her daughter noticed and did not hold it against you.', {'life.happiness': -2, 'life.reputation': 1}),
  ], tags: ['middle']),
  e('sc_m_health_scare', 'The letter from Varden Hill', 'The hospital on Varden Hill writes on 2 March about a scan. The appointment is three weeks away and the letter does not say what they found.', 45, 59, [
    o('Go private for the scan', 'Buy certainty.', 'You paid 900 pounds and knew by Friday. It was benign and the three weeks were the worst part.', {'life.money': -900, 'life.happiness': 2, 'life.health': 1}),
    o('Wait for the NHS', 'Do not jump the queue.', 'The scan was clear. You spent three weeks imagining the funeral and then went back to work.', {'life.happiness': -3, 'life.health': 1}),
  ], tags: ['middle']),
  e('sc_m_child_university', 'The university letter', 'Your child gets a place at a university in the capital. The maintenance loan covers the rent and not the train fare home.', 45, 59, [
    o('Pay the train fares', 'Keep them close.', 'You sent 80 pounds a month and they came home for every birthday.', {'life.money': -960, 'life.happiness': 3, 'life.reputation': 2}),
    o('Tell them to budget', 'Let them learn.', 'They stayed in the capital for Christmas and found a job. You missed them and were proud.', {'life.money': 0, 'life.happiness': 1, 'life.smarts': 1}),
  ], tags: ['middle', 'parent']),
  e('sc_m_care_home', 'The care home on Harrowgate Lane', 'Your mother needs a care home. The one on Harrowgate Lane has a room and a waiting list of eleven people.', 45, 59, [
    o('Take the room and pay', 'Do it now.', 'She moved in on a Friday and called it a hotel for the first month.', {'life.money': -1200, 'life.happiness': -1, 'life.reputation': 2}),
    o('Care for her at home', 'Keep her close.', 'You bathed her and cooked and lost a stone. She died at home two years later.', {'life.money': -300, 'life.health': -4, 'life.happiness': 1}),
  ], tags: ['middle']),
  e('sc_m_politics_offer', 'The offer from the party', 'The local party asks you to stand for the council in Varden ward. The selection meeting is on 12 February and the sitting member is 71.', 45, 59, [
    o('Stand', 'Put your name on it.', 'You won by 300 votes and spent the first month learning what a scrutiny committee is.', {'life.reputation': 5, 'life.money': -500, 'life.happiness': 2}, emits: [{'type': 'PoliticsStarted', 'office': 'councillor'}]),
    o('Decline', 'Not now.', 'The sitting member stood again and lost. People asked why you had not run.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['middle', 'politics']),
  e('sc_m_bank_investment', 'The investment on Mill Street', 'A man from a firm on Mill Street offers a guaranteed 12 percent return on a warehouse conversion. He has a folder and a firm handshake.', 45, 59, [
    o('Invest 5,000', 'Take the chance.', 'The first payment came in June. The second never came and the firm dissolved in November.', {'life.money': -5000, 'life.smarts': 2, 'life.happiness': -3}),
    o('Ask for the accounts', 'Do the work.', 'The accounts showed a hole. He left the meeting quickly and the scheme collapsed in the spring.', {'life.smarts': 4, 'life.reputation': 1}),
  ], tags: ['middle']),
  e('sc_m_street_robbery', 'The robbery outside the Crown', 'Two men take your bag outside the Crown on Harrowgate Lane on a Friday night. Your keys, your phone and your mother rings are in it.', 45, 59, [
    o('Chase them', 'Do not let it go.', 'You caught one at the corner and got the bag back without the rings. Your wrist was broken.', {'life.health': -3, 'life.reputation': 2, 'life.happiness': -1}),
    o('Let them go', 'Stay safe.', 'The police found the bag in a bin three days later. The rings were gone.', {'life.happiness': -3, 'life.smarts': 1}),
  ], tags: ['middle', 'urban']),
  e('sc_m_marriage', 'The anniversary', 'It is your twentieth anniversary on 18 August. You have both forgotten and the restaurant on Pellham Street has one table left.', 45, 59, [
    o('Take the table', 'Make the evening.', 'You ate late and talked about the year you met. It was not perfect and it was enough.', {'life.happiness': 4, 'life.money': -120, 'life.reputation': 1}),
    o('Stay in', 'Save the money.', 'You ate toast and watched television. Neither of you mentioned the date.', {'life.happiness': -1, 'life.money': 0}),
  ], tags: ['middle', 'married']),
  e('sc_m_old_photo', 'The photograph', 'You find a photograph of the old mill on Mill Street from before the closure. The man in the front row is Kofi, who died in 2004.', 45, 59, [
    o('Frame it and hang it', 'Keep the record.', 'You hung it in the hall. Visitors asked about the mill and you told them.', {'life.happiness': 2, 'life.reputation': 2}),
    o('Give it to Kofi family', 'Send it home.', 'His daughter cried on the phone and asked you to come for dinner.', {'life.happiness': 3, 'life.reputation': 3}),
  ], tags: ['middle']),
  e('sc_m_redundancy_pay', 'The offer from the company', 'The company on Dock Road offers you 18,000 pounds to leave quietly. You are 54 and the pension is not enough.', 45, 59, [
    o('Take the money', 'Buy time.', 'You took it and spent a year looking for work. The money lasted longer than the confidence.', {'life.money': 18000, 'life.happiness': -1, 'life.smarts': 2}),
    o('Stay and fight', 'Keep the wage.', 'You stayed and were managed out in eighteen months with a smaller offer.', {'life.money': 6000, 'life.happiness': -2, 'life.health': -1}),
  ], tags: ['middle', 'working']),
  e('sc_m_neighbour_dispute', 'The fence on Ash Row', 'Your neighbour moves the fence on Ash Row by two feet while you are away. He says the deed shows the line is his.', 45, 59, [
    o('Get the deed and a solicitor', 'Do it properly.', 'The deed proved you right. The solicitor cost 700 pounds and the neighbour never spoke again.', {'life.money': -700, 'life.reputation': 1, 'life.happiness': -1}),
    o('Let him have the two feet', 'Keep the peace.', 'You lost the strip of garden and kept the street. He mowed your lawn in August.', {'life.happiness': 1, 'life.reputation': -1}),
  ], tags: ['middle', 'urban']),
  e('sc_m_kid_return', 'Your child comes home', 'Your child returns from the capital in September with a bag and no plan. They ask to stay in the spare room for a month.', 45, 59, [
    o('Take them in', 'Make the room.', 'They stayed seven months and found work at the hospital. You learned to knock before entering.', {'life.money': -900, 'life.happiness': 3, 'life.reputation': 1}),
    o('Set a date', 'Be clear.', 'They left after six weeks and did not call for a month. The boundary held and it hurt.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['middle', 'parent']),
  e('sc_m_diabetes', 'The diagnosis', 'The doctor on Varden Hill says the word diabetes on 9 October. She gives you a leaflet and a appointment with a nurse.', 45, 59, [
    o('Change everything', 'Take it seriously.', 'You walked daily and cut the sugar. Your numbers improved by March.', {'life.health': 3, 'life.happiness': -1, 'life.money': -100}),
    o('Take the tablets and carry on', 'A small adjustment.', 'You took the tablets and did not change the rest. The nurse was not surprised in June.', {'life.health': -2, 'life.happiness': 0}),
  ], tags: ['middle']),
  e('sc_m_war_memorial', 'The memorial on Pellham Street', 'The council wants to move the war memorial on Pellham Street to make room for a cycle lane. The consultation closes on 30 April.', 45, 59, [
    o('Speak at the consultation', 'Defend the stone.', 'You read the names of the dead into the record. The memorial stayed and the cycle lane went around it.', {'life.reputation': 3, 'life.happiness': 2}),
    o('Sign the online form', 'Do the minimum.', 'The form was ignored. The memorial was moved in August and nobody protested.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['middle', 'politics']),

  // ------------------------------------------------------------------ elder
  e('sc_e_retirement', 'The last shift on Dock Road', 'Your last shift at the warehouse on Dock Road ends at six on 31 March. The supervisor gives you a card and a bottle of wine.', 60, 75, [
    o('Take the card and go', 'Leave cleanly.', 'You walked out at six and stood in the car park for ten minutes before driving home.', {'life.happiness': 2, 'life.reputation': 1, 'life.health': 1}),
    o('Ask to stay part time', 'Keep the structure.', 'They offered two days a week. You took it and the pension was smaller.', {'life.money': 4000, 'life.happiness': 1, 'life.health': -1}),
  ], tags: ['elder', 'retired']),
  e('sc_e_club', 'The club on Pellham Street', 'The pensioners club on Pellham Street meets on Wednesdays. The secretary is 82 and has run it since 1989.', 60, 90, [
    o('Join', 'Go once.', 'You went and played dominoes with a man who had known your father. You went back the next week.', {'life.happiness': 4, 'life.reputation': 2, 'life.health': 1}),
    o('Stay home', 'Quiet.', 'You watched the street from the window. The secretary stopped asking in March.', {'life.happiness': -1, 'life.health': -1}),
  ], tags: ['elder', 'retired']),
  e('sc_e_grandchild', 'The grandchild on Ash Row', 'Your grandchild asks why the street is called Ash Row when there are no ash trees. They are seven and expect an answer.', 60, 90, [
    o('Tell them the real history', 'Give them the street.', 'You told them about the mill and the fire and the trees that were cut down in 1953. They remembered it.', {'life.happiness': 4, 'life.reputation': 2, 'life.smarts': 1}),
    o('Say nobody remembers', 'Be honest.', 'They asked someone else and came back with a better story.', {'life.happiness': 1, 'life.smarts': 1}),
  ], tags: ['elder']),
  e('sc_e_heating', 'The heating bill', 'The heating bill for the flat on Ash Row arrives on 5 January at 340 pounds. The pension rose by 11 pounds.', 65, 90, [
    o('Turn the heating down', 'Wear a coat.', 'You kept the flat at 15 degrees and slept in a jumper. The bill was paid.', {'life.money': -340, 'life.health': -2, 'life.happiness': -1}),
    o('Ask the council for help', 'Use the scheme.', 'The winter payment covered 200 pounds. The form took three visits to the office.', {'life.money': -140, 'life.smarts': 1, 'life.reputation': 1}),
  ], tags: ['elder', 'poor']),
  e('sc_e_old_colleague', 'The visit to Varden Hill', 'Tomas is in the hospital on Varden Hill with pneumonia. His family says he has been asking for you.', 60, 85, [
    o('Visit', 'Go.', 'He was asleep for most of the visit. You held his hand and told him about the mill.', {'life.happiness': 2, 'life.reputation': 2, 'life.health': -1}),
    o('Send a card', 'Keep your distance.', 'He died in March. The card was still on the ward locker.', {'life.happiness': -2, 'life.reputation': 0}),
  ], tags: ['elder']),
  e('sc_e_bus_pass', 'The bus pass', 'Your bus pass arrives on 2 February. The driver on the 7.40 to Varden looks at it for a long time and then nods.', 65, 90, [
    o('Use it every day', 'Get out.', 'You took the bus to the market twice a week and learned the drivers names.', {'life.happiness': 3, 'life.health': 1, 'life.reputation': 1}),
    o('Keep walking', 'Do not need it.', 'You walked to the market and back. The hill got steeper every year.', {'life.health': 2, 'life.happiness': 1}),
  ], tags: ['elder', 'retired']),
  e('sc_e_will', 'The will', 'A solicitor on Harrowgate Lane asks you to make a will. Your two children have not spoken since the funeral in 2019.', 65, 90, [
    o('Split it equally', 'Keep it simple.', 'You split everything equally and told them both. One of them called the solicitor to check.', {'life.happiness': -1, 'life.reputation': 2, 'life.money': -300}),
    o('Leave it to the grandchild', 'Skip a generation.', 'The grandchild was surprised and the children were not. The argument lasted two years.', {'life.happiness': -2, 'life.reputation': -1, 'life.money': -300}),
  ], tags: ['elder']),
  e('sc_e_church_roof', 'The roof on Bell Alley', 'The church on Bell Alley needs 40,000 pounds for a new roof. Father Anselm asks the congregation for pledges on 11 November.', 60, 90, [
    o('Pledge 500', 'Give what you have.', 'You paid in monthly instalments. The roof was finished in 2027 and your name was on the list.', {'life.money': -500, 'life.reputation': 3, 'life.happiness': 2}),
    o('Give 20 and your time', 'Give what you can.', 'You helped with the coffee mornings and the roof fund reached half its target.', {'life.money': -20, 'life.reputation': 2, 'life.happiness': 1}),
  ], tags: ['elder', 'faith']),
  e('sc_e_fall', 'The fall in the bathroom', 'You fall in the bathroom on Ash Row on 14 December. You lie on the floor for two hours before the neighbour hears you.', 70, 95, [
    o('Take the alarm pendant', 'Accept help.', 'The council fitted an alarm and a key safe. You hated it for a month and then used it twice.', {'life.health': -2, 'life.happiness': 1, 'life.money': -60}),
    o('Say you are fine', 'Keep independence.', 'You were fine. The next fall in March broke your hip.', {'life.health': -6, 'life.happiness': -2}),
  ], tags: ['elder']),
  e('sc_e_loneliness', 'The Sunday', 'It is Sunday and the flat on Pellham Street is very quiet. The radio has been on the same station since 1997.', 65, 90, [
    o('Call your daughter', 'Reach out.', 'She was busy and called back in the evening. You talked for forty minutes.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Go to the pub', 'Find a room.', 'The Crown on Harrowgate Lane had three regulars and a fire. You stayed until closing.', {'life.happiness': 3, 'life.health': -1, 'life.money': -20}),
  ], tags: ['elder']),
  e('sc_e_pension_error', 'The letter from the pension office', 'The pension office writes on 8 April to say you were underpaid by 1,900 pounds between 2019 and 2022. They ask you to prove it.', 65, 90, [
    o('Gather the papers', 'Do the work.', 'You found the payslips in a shoebox. They paid in July and added 40 pounds.', {'life.money': 1940, 'life.smarts': 2, 'life.reputation': 1}),
    o('Ask the council for help', 'Let someone else do it.', 'A volunteer at the advice centre wrote the letter. The payment came in September.', {'life.money': 1900, 'life.happiness': 1, 'life.reputation': 1}),
  ], tags: ['elder', 'poor']),
  e('sc_e_memorial', 'The bench on Varden Hill', 'The council offers to put a bench on Varden Hill in memory of your partner for 600 pounds. The view is of the old mill.', 65, 90, [
    o('Pay for it', 'Put their name there.', 'The bench was installed in June. You sat on it every Thursday until the weather turned.', {'life.money': -600, 'life.happiness': 3, 'life.reputation': 2}),
    o('Plant a tree instead', 'Something alive.', 'You planted an ash sapling in the garden. It died in the second summer and you planted another.', {'life.money': -60, 'life.happiness': 2, 'life.health': -1}),
  ], tags: ['elder']),
  e('sc_e_old_case', 'The detective at the door', 'A detective called Soren knocks on 3 October about a case from 1998. He has a photograph of the green van on Pellham Street.', 60, 90, [
    o('Tell him what you saw', 'Close the file.', 'You told him about Tomas and the van. He thanked you and the case was reopened.', {'life.reputation': 3, 'life.notoriety': 1, 'life.happiness': 1}),
    o('Say you do not remember', 'Protect the past.', 'He left a card. You kept it in the drawer and thought about the van for weeks.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: ['elder', 'criminal']),
  e('sc_e_house_sale', 'The offer on Ash Row', 'A developer offers 210,000 pounds for the flat on Ash Row. The market value is 180,000 and the block is being sold flat by flat.', 60, 90, [
    o('Sell and move to the coast', 'Take the money.', 'You bought a flat in a quieter town and missed the street within a month.', {'life.money': 210000, 'life.happiness': 1, 'life.reputation': -1}, emits: [{'type': 'LifeMove', 'region': 'Coastal South'}]),
    o('Stay', 'Keep the home.', 'The block was sold anyway. The new owner raised the service charge and kept the lift broken.', {'life.happiness': 1, 'life.money': -800}),
  ], tags: ['elder']),
  e('sc_e_grandchild_wedding', 'The wedding in Varden', 'Your grandchild is marrying at the church on Varden Hill on 21 June. They ask you to read a poem and the poem is four minutes long.', 65, 95, [
    o('Read it', 'Do the thing.', 'You read it slowly and did not stumble. The church was full and your voice carried.', {'life.happiness': 5, 'life.reputation': 3}),
    o('Ask someone younger', 'Pass the microphone.', 'Your niece read it. The wedding was lovely and you were relieved.', {'life.happiness': 2, 'life.reputation': 0}),
  ], tags: ['elder']),
  e('sc_e_medication', 'The pharmacist on Pellham Street', 'The pharmacist on Pellham Street says the new tablets can make you dizzy. She writes it on the box in capital letters.', 70, 95, [
    o('Take them and sit down after', 'Follow the advice.', 'You took them after breakfast and stayed in the chair until noon. The dizziness passed.', {'life.health': 2, 'life.happiness': 0}),
    o('Stop taking them', 'Trust your body.', 'Your blood pressure rose by August. The doctor was direct with you.', {'life.health': -3, 'life.happiness': -1}),
  ], tags: ['elder']),
  e('sc_e_friend_death', 'Nia dies', 'Nia, who once ran the cafe on Kestrel Lane, dies in her sleep in February. She was 79 and had outlived two husbands.', 65, 95, [
    o('Go to the funeral', 'Say goodbye.', 'The cafe was closed for the day. Her granddaughter gave you a cup from the first year.', {'life.happiness': -1, 'life.reputation': 2, 'life.smarts': 1}),
    o('Stay away', 'Too many funerals.', 'You sent a card and stayed home. The street felt emptier for a month.', {'life.happiness': -3}),
  ], tags: ['elder']),
  e('sc_e_letter_grandchild', 'The letter to your grandchild', 'Your grandchild is eighteen and leaving for the capital on 1 September. You want to give them something that fits in a pocket.', 65, 95, [
    o('Write the letter', 'Say it now.', 'You wrote four pages and they read it on the train. They called from the station.', {'life.happiness': 4, 'life.reputation': 2}),
    o('Give them 200 pounds', 'Practical help.', 'They bought a railcard and a coat. The letter was never written.', {'life.money': -200, 'life.happiness': 1}),
  ], tags: ['elder']),
  e('sc_e_last_christmas', 'The last Christmas on Ash Row', 'The family comes to Ash Row on 25 December. There are nine people and one bathroom and the heating is making a noise.', 70, 100, [
    o('Cook the whole meal', 'Do it yourself.', 'You cooked for nine and sat down last. It was the best Christmas in years.', {'life.health': -2, 'life.happiness': 5, 'life.reputation': 3}),
    o('Let them bring the food', 'Accept the help.', 'They brought everything and washed up. You felt useless and loved.', {'life.happiness': 4, 'life.reputation': 1}),
  ], tags: ['elder']),

  // ---------------------------------------------------------------- any age
  e('sc_x_neighbour_trouble', 'The neighbour on Ash Row', 'Marta next door has not opened her curtains for four days. Her milk is still on the step on the morning of 6 May.', 18, 90, [
    o('Knock and check', 'Make sure she is alive.', 'She had fallen in the kitchen and could not reach the phone. You called an ambulance and sat with her.', {'life.reputation': 4, 'life.happiness': 2, 'life.health': -1}),
    o('Tell the warden', 'Pass it on.', 'The warden found her that afternoon. Marta thanked the warden and not you.', {'life.reputation': 1, 'life.happiness': -1}),
  ], tags: ['urban']),
  e('sc_x_rent_rise_district', 'The letter about the rent', 'A letter dated 12 April raises the rent on your street by 14 percent. Three neighbours have already had the same letter.', 18, 90, [
    o('Call a meeting in the hallway', 'Organise.', 'Nine households came. The landlord agreed to 7 percent and a two-year agreement.', {'life.reputation': 4, 'life.smarts': 2, 'life.happiness': 1}),
    o('Pay and look for somewhere else', 'Leave quietly.', 'You moved in September to a smaller flat with a longer commute.', {'life.money': -900, 'life.happiness': -2}),
  ], tags: ['urban', 'poor']),
  e('sc_x_blackout', 'The blackout', 'The power fails across the district at 8.40 on a Tuesday in January. The street is dark and the corner shop is selling candles for 3 pounds.', 18, 90, [
    o('Check on the older neighbours', 'Use the dark.', 'You took a torch to three flats. The woman on the top floor had no heat and came down to yours.', {'life.reputation': 4, 'life.happiness': 2, 'life.health': -1}),
    o('Stay in and wait', 'It will come back.', 'The power returned at two in the morning. The flat was cold and the fridge had to be emptied.', {'life.money': -60, 'life.happiness': -1}),
  ], tags: ['urban']),
  e('sc_x_funeral_street', 'The funeral on Pellham Street', 'The hearse stops outside the chippy on Pellham Street on 9 February. The man who died ran the market stall for thirty years and has no family left.', 18, 90, [
    o('Go to the service', 'Fill a seat.', 'You were one of eleven people in the church. The vicar read the names of the stallholders who had died before him.', {'life.reputation': 3, 'life.happiness': 1, 'life.smarts': 1}),
    o('Watch from the shop', 'Keep your distance.', 'The hearse moved on and the street went back to normal in ten minutes.', {'life.happiness': -1}),
  ], tags: ['urban']),
  e('sc_x_bribe_car_park', 'The envelope in the car park', 'A man in a grey coat stops you in the car park on Mill Street on 17 March. He wants you to sign a planning letter and the envelope is thick.', 25, 85, [
    o('Refuse and report it', 'Keep the line.', 'You reported it to the council. The application was withdrawn and the man avoided your street.', {'life.reputation': 4, 'life.notoriety': -1, 'life.happiness': 1}),
    o('Take the envelope', 'Money now.', 'You signed. The development went through and the envelope was spent by June.', {'life.money': 2000, 'life.notoriety': 6, 'life.happiness': -2}),
  ], tags: ['politics']),
  e('sc_x_press', 'The reporter from the Varden Post', 'A reporter called Lena from the Varden Post wants to know what you saw on Pellham Street in 2019. She has a photographer and a deadline.', 25, 85, [
    o('Tell her everything', 'Put it on the record.', 'The story ran on the front page. Two people stopped speaking to you and one thanked you.', {'life.reputation': 4, 'life.notoriety': 4, 'life.happiness': -1}),
    o('Give her a name and nothing else', 'Protect yourself.', 'She found the rest from someone else. Your name was in the third paragraph.', {'life.reputation': 1, 'life.notoriety': 2, 'life.smarts': 1}),
  ], tags: []),
  e('sc_x_police_raid', 'The raid on Kestrel Lane', 'Police vans block Kestrel Lane at six in the morning on 4 October. They are looking for a man from the flat above the launderette.', 18, 90, [
    o('Tell them what you know', 'Help the case.', 'You told them about the van and the man who came on Thursdays. The arrest was made in November.', {'life.reputation': 3, 'life.notoriety': -2, 'life.happiness': -1}),
    o('Close the curtains', 'Not your business.', 'They took him away at eight. The flat stayed empty and the street went quiet.', {'life.happiness': -1, 'life.smarts': 1}),
  ], tags: ['urban']),
  e('sc_x_fire', 'The fire on Harrowgate Lane', 'A fire starts in the flat above the charity shop on Harrowgate Lane on a Sunday night. The family on the top floor is still inside.', 18, 90, [
    o('Run in and bang on the doors', 'Get them out.', 'You got the mother and two children out before the stairs went. The smoke hurt your chest for a fortnight.', {'life.health': -4, 'life.reputation': 5, 'life.happiness': 2}),
    o('Call the fire service and wait', 'Do not make it worse.', 'The fire service arrived in nine minutes and got everyone out. You watched from the corner.', {'life.reputation': 2, 'life.happiness': 1}),
  ], tags: ['urban']),
  e('sc_x_water_leak', 'The leak from upstairs', 'Water comes through the ceiling of your flat on Ash Row on 23 November. The flat above is empty and the managing agent is closed.', 18, 90, [
    o('Find the stopcock yourself', 'Stop the damage.', 'You got into the empty flat with the caretaker and stopped the leak. The ceiling was ruined and the floor was saved.', {'life.money': -400, 'life.smarts': 2, 'life.reputation': 2}),
    o('Wait for the agent', 'It is their problem.', 'The agent came on Monday. The ceiling collapsed on Sunday night and the carpet was lost.', {'life.money': -1200, 'life.happiness': -2}),
  ], tags: ['urban']),
  e('sc_x_council_tax', 'The council tax bill', 'The council tax bill arrives on 1 April at 1,940 pounds. The direct debit is set for the same week as the rent.', 18, 90, [
    o('Call and ask for a plan', 'Spread it out.', 'The council agreed to twelve payments and a single person discount you did not know you had.', {'life.money': -1940, 'life.smarts': 2, 'life.happiness': 1}),
    o('Pay it in one go', 'Get it done.', 'You paid and ate badly for a month. The bill was off the table.', {'life.money': -1940, 'life.happiness': -2}),
  ], tags: []),
  e('sc_x_old_friend', 'The friend from the mill', 'Oskar, who worked the packing floor at the mill, turns up at your door on 16 July. He has been sleeping in his car for a week.', 25, 90, [
    o('Give him the sofa', 'One week.', 'He stayed nine days and found a room in Outer Estates. He still calls at Christmas.', {'life.money': -200, 'life.happiness': 3, 'life.reputation': 3}),
    o('Give him money for a hostel', 'Help without the door.', 'He took the money and cried in the car. You watched him drive away.', {'life.money': -100, 'life.happiness': 1, 'life.reputation': 1}),
  ], tags: []),
  e('sc_x_street_festival', 'The festival on Pellham Street', 'The street festival on Pellham Street is on 15 August. The organiser needs someone to run the stall for the church roof and nobody has volunteered.', 18, 90, [
    o('Run the stall', 'Give the day.', 'You sold cakes and raffle tickets and raised 640 pounds. The vicar mentioned your name from the steps.', {'life.reputation': 4, 'life.happiness': 3, 'life.health': -1}),
    o('Donate 50 pounds', 'Give money instead.', 'The stall ran without you. The roof fund reached its target in October.', {'life.money': -50, 'life.reputation': 1}),
  ], tags: []),
  e('sc_x_hospital_wait', 'The wait on Varden Hill', 'The hospital on Varden Hill is full on a Friday night. A woman in the corridor has been waiting six hours with a child asleep on her coat.', 18, 90, [
    o('Give up your seat and wait', 'Be useful.', 'You stood for two hours and gave the child your coat. The mother thanked you and the doctor called her at midnight.', {'life.reputation': 3, 'life.happiness': 2, 'life.health': -1}),
    o('Keep your place', 'You are also ill.', 'You were seen at ten and went home. The woman was still there when you left.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: []),
  e('sc_x_burglary', 'The break-in on Ash Row', 'Someone breaks into your flat on Ash Row on 2 September. They take a laptop, a watch and the tin where you keep the rent.', 18, 90, [
    o('Report it and change the locks', 'Do the practical thing.', 'The police came in four hours. The insurance paid for the laptop and not the watch.', {'life.money': -300, 'life.happiness': -2, 'life.smarts': 1}),
    o('Ask around the street', 'Find out who.', 'A boy on Kestrel Lane told you who had been seen. You got the watch back and owed a favour.', {'life.notoriety': 2, 'life.money': 0, 'life.reputation': 1}),
  ], tags: ['urban']),
  e('sc_x_dog', 'The dog on Pellham Street', 'A dog is tied to the rail outside the chippy on Pellham Street for three days. The owner says he is coming back and does not.', 18, 90, [
    o('Take the dog home', 'Feed it.', 'You kept it for a week and found the owner through the vet. The dog remembered you for years.', {'life.money': -80, 'life.happiness': 3, 'life.reputation': 2}),
    o('Call the warden', 'Let them handle it.', 'The warden took the dog on Friday. The owner shouted at the chippy and nobody answered.', {'life.happiness': -1, 'life.reputation': 1}),
  ], tags: ['urban']),
  e('sc_x_letter_tax', 'The letter from the tax office', 'The tax office writes on 19 June about an error in your return from three years ago. They want 1,100 pounds in thirty days.', 25, 90, [
    o('Check the return', 'Fight the number.', 'You found the mistake was theirs and the bill was cancelled in August.', {'life.smarts': 3, 'life.reputation': 1, 'life.happiness': 1}),
    o('Pay it', 'Avoid the interest.', 'You paid and the file closed. The money was gone and the argument with it.', {'life.money': -1100, 'life.happiness': -1}),
  ], tags: ['debt']),
  e('sc_x_car_park', 'The car park at night', 'The car park on Mill Street is dark on 8 December. Two men are standing by your car and one of them is holding a phone.', 20, 85, [
    o('Walk to the exit and call a taxi', 'Do not engage.', 'You left the car and came back in the morning. Nothing was taken and you felt foolish.', {'life.money': -25, 'life.smarts': 2, 'life.happiness': -1}),
    o('Confront them', 'Do not be moved.', 'They were waiting for someone else and apologised. You drove home with your hands shaking.', {'life.health': -1, 'life.reputation': 1, 'life.notoriety': 1}),
  ], tags: ['urban']),
  e('sc_x_old_letter', 'The letter in the drawer', 'You find a letter in a drawer, dated 1998, addressed to you and never opened. The handwriting is your father.', 25, 90, [
    o('Open it', 'Read it now.', 'He wrote about the debt and the job and how proud he was. You read it twice and put it in your wallet.', {'life.happiness': 3, 'life.smarts': 2, 'life.reputation': 1}),
    o('Put it back', 'Not today.', 'You closed the drawer. The letter was still there when you moved house.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: []),
  e('sc_x_market_closure', 'The market closes', 'The market on Pellham Street closes on 31 October after forty years. The traders are packing up and the council has not found a new site.', 20, 90, [
    o('Help the traders pack', 'One last day.', 'You carried crates until dark. The fishmonger gave you a box of haddock and a story about your mother.', {'life.reputation': 3, 'life.happiness': 3, 'life.health': -1}),
    o('Buy what you can', 'Keep them going.', 'You spent 60 pounds on things you did not need. The market still closed.', {'life.money': -60, 'life.happiness': 1, 'life.reputation': 1}),
  ], tags: ['urban']),
  e('sc_x_bus_fight', 'The fight on the 7.40', 'Two men start fighting on the 7.40 bus to Varden on a Monday. One of them is holding a bottle and the driver is shouting.', 18, 90, [
    o('Pull the bell and get people off', 'Get the bus stopped.', 'The driver stopped and most of the bus got off. The fight ended in the road and the police came.', {'life.reputation': 2, 'life.health': -1, 'life.smarts': 2}),
    o('Stay in your seat', 'Keep out of it.', 'The fight ended at the next stop. A woman was cut by the bottle and nobody had helped.', {'life.happiness': -2, 'life.smarts': 1}),
  ], tags: ['urban']),
  e('sc_x_eviction', 'The notice on the door', 'A notice on the door of the flat opposite on Ash Row says the tenant has fourteen days to leave. The tenant has two children at Varden Primary.', 18, 90, [
    o('Help them appeal', 'Use the law.', 'You found the council housing officer and the notice was suspended. The family stayed until June.', {'life.reputation': 4, 'life.happiness': 2, 'life.smarts': 2}),
    o('Offer them your spare room', 'Make space.', 'They stayed three weeks and found a flat in Outer Estates. The children still wave.', {'life.happiness': 3, 'life.reputation': 3, 'life.money': -200}),
  ], tags: ['urban', 'poor']),
  e('sc_x_street_light', 'The broken street light', 'The street light outside number 8 on Pellham Street has been out since 3 November. The council says it is on a list.', 18, 90, [
    o('Report it every week', 'Be a nuisance.', 'It was fixed on 19 December. The neighbour who walked into a bin at night thanked you.', {'life.reputation': 2, 'life.smarts': 2, 'life.happiness': 1}),
    o('Buy a motion light for your door', 'Solve your own problem.', 'You paid 40 pounds and the pavement outside your door was lit. The rest of the street stayed dark.', {'life.money': -40, 'life.happiness': 1}),
  ], tags: ['urban']),
  e('sc_x_food_bank', 'The food bank on Ash Row', 'The food bank on Ash Row runs out of pasta on 12 February. The queue is already around the corner and the volunteer is close to tears.', 18, 90, [
    o('Go and buy what you can', 'Fill the gap.', 'You spent 45 pounds at the Cash and Carry and carried it back in two trips.', {'life.money': -45, 'life.reputation': 4, 'life.happiness': 2, 'life.health': -1}),
    o('Help sort what is left', 'Give time.', 'You sorted tins for three hours and the queue got through. The volunteer cried anyway.', {'life.reputation': 3, 'life.happiness': 2, 'life.health': -1}),
  ], tags: ['urban', 'poor']),
  e('sc_x_press_archive', 'The archive on Mill Street', 'The Varden Post archive on Mill Street is being cleared. A box of photographs from the 1980s is in the skip and the caretaker says it is going to landfill.', 25, 90, [
    o('Take the box', 'Save the record.', 'You found a photograph of your street in 1984 and gave the rest to the library.', {'life.reputation': 3, 'life.happiness': 2, 'life.smarts': 2}),
    o('Tell the library', 'Let them decide.', 'The librarian arrived with a van and took the box. She thanked you in the newsletter.', {'life.reputation': 2, 'life.smarts': 1}),
  ], tags: ['urban']),
  e('sc_x_court_witness', 'The witness summons', 'A summons arrives on 7 January. You saw a fight outside the Crown on Harrowgate Lane and the court wants you to say so.', 18, 90, [
    o('Go and tell the truth', 'Do the duty.', 'You gave evidence for forty minutes. The defendant was convicted and his brother looked at you on the steps.', {'life.reputation': 3, 'life.notoriety': 3, 'life.happiness': -1}),
    o('Say you saw nothing', 'Protect the street.', 'The case collapsed. The defendant shook your hand in the pub and the police closed the file.', {'life.notoriety': 2, 'life.reputation': -1, 'life.happiness': 1}),
  ], tags: ['urban']),
  e('sc_x_power_bill', 'The bill after the cold', 'The power bill after the cold snap is 410 pounds. The meter was read on 2 March and the direct debit was set at 90.', 20, 90, [
    o('Call and renegotiate', 'Talk to them.', 'They spread the arrears over a year and lowered the monthly amount. The heat stayed on.', {'life.money': -410, 'life.smarts': 2, 'life.happiness': 1}),
    o('Pay it and cut elsewhere', 'Absorb it.', 'You paid and cancelled the television and the paper. The flat was quieter.', {'life.money': -410, 'life.happiness': -2}),
  ], tags: ['poor']),
  e('sc_x_street_party', 'The party after the funeral', 'After the funeral on Pellham Street, the family invites the whole street back to the community hall. There is more food than anyone can eat.', 18, 90, [
    o('Go and stay', 'Be part of the street.', 'You stayed until the hall was cleaned. Someone played the dead man favourite song and everyone sang badly.', {'life.happiness': 4, 'life.reputation': 3}),
    o('Drop off a plate and leave', 'Pay respects.', 'You left before the speeches. The family noticed and appreciated the plate.', {'life.money': -15, 'life.reputation': 2, 'life.happiness': 1}),
  ], tags: ['urban']),
  e('sc_x_letter_from_school', 'The letter from Varden Primary', 'Varden Primary writes on 4 September to say the after-school club is closing because the funding has gone. Thirty families use it.', 25, 90, [
    o('Volunteer to run it', 'Keep it open.', 'You gave two afternoons a week and the club survived on a rota of six parents.', {'life.reputation': 4, 'life.happiness': 2, 'life.health': -1}),
    o('Write to the council', 'Make it their problem.', 'The council found emergency funding for a term. The club closed in April.', {'life.reputation': 2, 'life.smarts': 1, 'life.happiness': -1}),
  ], tags: ['urban']),
  e('sc_x_old_debt', 'The man from 1998', 'A man with a file turns up on Ash Row on 20 June about a debt from 1998. He says the debt was sold and now belongs to him.', 30, 90, [
    o('Ask for the deed of assignment', 'Make him prove it.', 'He could not produce it. The letters stopped after the second one.', {'life.smarts': 3, 'life.reputation': 1, 'life.happiness': 1}),
    o('Pay 400 to make him go', 'Buy peace.', 'He took the money and came back in November for the rest.', {'life.money': -400, 'life.happiness': -2, 'life.notoriety': 1}),
  ], tags: ['debt']),
  e('sc_x_clock_tower', 'The clock on Varden Hill', 'The clock on the church at Varden Hill stops at 3.15 on a Tuesday in June. The parish cannot afford the repair and the town notices.', 20, 90, [
    o('Start a fund', 'Make it move again.', 'You raised 3,200 pounds in six weeks. The clock was fixed in September and kept good time.', {'life.reputation': 4, 'life.happiness': 2, 'life.smarts': 2}),
    o('Leave it stopped', 'Some things end.', 'The clock stayed at 3.15 for a year. People used it as a meeting point without irony.', {'life.happiness': 1, 'life.reputation': 0}),
  ], tags: ['urban']),
  e('sc_x_last_bus', 'The last bus from Varden', 'The last bus from Varden leaves at 11.10 on a Saturday. You are on Kestrel Lane and the next one is at six in the morning.', 18, 90, [
    o('Run for it', 'Do not miss it.', 'You caught it at the lights and the driver waited. You got home at midnight.', {'life.health': -2, 'life.happiness': 2, 'life.money': -3}),
    o('Walk home', 'Save the fare.', 'You walked four miles and got in at one. The street was quiet and the sky was clear.', {'life.health': -3, 'life.happiness': 1}),
  ], tags: ['urban']),

  // ------------------------------------------------------------ first years
  e('sc_b_nursery_door', 'The nursery door', 'Your mother leaves you at the nursery on Pellham Street on a Monday in September. The door is green and the room is loud.', 3, 4, [
    o('Hold her hand and go in', 'Do not let go yet.', 'She stayed for ten minutes and then you let go first. The green door was not so bad.', {'life.happiness': 2, 'life.smarts': 1}),
    o('Cry until she stays', 'Make her stay.', 'She stayed the morning and the staff remembered you as the child who cried.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Walk in alone', 'Show them.', 'You found a box of bricks and did not look back. Your mother cried in the corridor.', {'life.happiness': 2, 'life.reputation': 2, 'life.smarts': 1}),
  ], tags: ['child']),
  e('sc_b_lost_coat', 'The lost coat', 'Your coat goes missing at the nursery on Ash Row on 14 November. The other child is wearing it and says it is theirs.', 4, 5, [
    o('Tell the teacher', 'Let an adult decide.', 'The teacher found your name in the collar. The other child had to give it back.', {'life.reputation': 1, 'life.smarts': 1}),
    o('Take it back', 'Do it yourself.', 'You pulled it off the hook and the other child pushed you. Both of you sat out the afternoon.', {'life.reputation': -1, 'life.health': -1, 'life.happiness': 1}),
    o('Let them keep it', 'Avoid the fight.', 'You walked home cold. Your mother bought a new coat and asked why you had not said.', {'life.happiness': -1, 'life.health': -1}),
  ], tags: ['child', 'poor']),
  e('sc_b_first_school', 'The first day at Varden Primary', 'The first day at Varden Primary is 3 September. Your mother walks you to the gate and the bell rings before you are ready.', 5, 6, [
    o('Wave and go in', 'Start the day.', 'You found a desk by the window and a boy called Tomas who shared his pencil.', {'life.happiness': 3, 'life.smarts': 1, 'life.reputation': 1}),
    o('Ask her to come in', 'One more minute.', 'She came to the classroom door. The teacher was kind and the other children watched.', {'life.happiness': 1, 'life.reputation': -1}),
    o('Run to the playground', 'Be first.', 'You were first on the slide and last to the classroom. The teacher wrote your name on the board.', {'life.happiness': 2, 'life.health': -1, 'life.reputation': 1}),
  ], tags: ['child', 'school']),
  e('sc_b_birthday_cake', 'The birthday cake', 'Your birthday is on 8 February. The cake is small and there are four candles and one chair for a neighbour who has not come.', 4, 6, [
    o('Wait for the neighbour', 'Leave the chair.', 'They came late with a wrapped book. You remembered the book longer than the cake.', {'life.happiness': 3, 'life.reputation': 1}),
    o('Blow out the candles now', 'Do not wait.', 'You had the cake and the neighbour arrived after the plates were cleared.', {'life.happiness': 2, 'life.reputation': -1}),
    o('Save them a slice', 'Think of them.', 'They ate it standing in the hall and told you about the street before you were born.', {'life.happiness': 2, 'life.smarts': 1, 'life.reputation': 1}),
  ], tags: ['child']),
];
