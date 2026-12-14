/// Built-in text content for Bukal: affirmations, daily tips, writing prompts
/// and the lessons shown on the Learn tab.

class PracticeItem {
  const PracticeItem(this.key, this.label);

  final String key;
  final String label;
}

/// The five items of the daily self-care checklist on the Home screen.
const List<PracticeItem> kPractices = <PracticeItem>[
  PracticeItem('water', 'Drink water and eat something nourishing'),
  PracticeItem('break', 'Take a real 10-minute break'),
  PracticeItem('kind', 'Say one kind thing to myself'),
  PracticeItem('move', 'Move my body or step outside'),
  PracticeItem('letgo', 'Let go of one small mistake'),
];

const List<String> kAffirmations = <String>[
  'I am worthy of love exactly as I am, even on my unfinished days.',
  'I forgive myself for what I did not know yet.',
  'My feelings are valid, and I can hold them gently.',
  'Rest is not laziness. Rest is how I take care of myself.',
  'I speak to myself the way I would speak to someone I love.',
  'I have come a long way, and I am still growing.',
  'My worth is not measured by my grades, my likes, or my mistakes.',
  'I deserve kindness from others and from myself.',
  'It is okay to ask for help. Needing people is part of being human.',
  'I am allowed to take up space and to dream big.',
  'Today I choose progress, not perfection.',
  'I honor my body by feeding it, resting it, and thanking it.',
  'I carry the love of the people who raised me, and I pass it on.',
  'Small steps still move me forward.',
];

const List<String> kElderTips = <String>[
  'Greet your elders first, use "po" and "opo", and offer mano when you meet.',
  'Put your phone away when a lolo or lola tells a story. Your full attention is a gift.',
  'Ask an elder, "What was life like when you were my age?" Then simply listen.',
  'Offer your seat, carry the bags, or hold the door without being asked.',
  'Call or visit a grandparent this week, even for ten minutes.',
  'Share a meal with an elder and let them be served first.',
  'Be patient when they repeat a story. Each retelling shows it matters to them.',
  'Help an elder learn a phone feature slowly and without sighing.',
  'Thank a teacher or mentor in person for something they taught you.',
  'Ask for their advice, and thank them even if you choose a different path.',
  'If you disagree, speak softly and choose a calm moment, never in anger.',
  'Learn one family recipe or tradition from an elder and write it down.',
];

const List<String> kLifePrompts = <String>[
  'Name three small things that made today easier.',
  'Who made you smile recently, and what did they do?',
  'What is something your body let you do today?',
  'Describe a sound, smell, or view you enjoyed this week.',
  'Which challenge taught you something this year?',
  'What simple thing at home are you glad to have?',
  'Who helped you without being asked? Say their name.',
  'What part of nature can you see from where you are?',
  'Which meal are you thankful for today?',
  'Which memory makes you feel lucky?',
  'What did you finish today, however small?',
  'What are you looking forward to?',
];

/// Short writing prompts for the journal editor (kept under 60 characters so
/// they can also be used as an entry title).
const List<String> kJournalPrompts = <String>[
  'What am I proud of myself for this week?',
  'A kind letter to my younger self.',
  'What do I need to forgive myself for?',
  'Three things I like about who I am.',
  'What would I tell a friend feeling like me?',
  'How did I take care of myself today?',
  'What drains me, and what refills me?',
  'A mistake that taught me something good.',
  'What does my heart need right now?',
  'The kindest thing someone said to me lately.',
];

class LearnItem {
  const LearnItem(this.title, this.summary, this.steps);

  final String title;
  final String summary;
  final List<String> steps;
}

const List<LearnItem> kSelfLoveLessons = <LearnItem>[
  LearnItem(
    'Kind self-talk',
    'The voice in your head shapes your mood. You can train it to sound like a caring friend.',
    <String>[
      'Notice a harsh thought, like "I am so stupid."',
      'Ask: would I say this to someone I love?',
      'Rewrite it kindly: "I made a mistake, and I can fix it."',
      'Repeat the new sentence once, slowly.',
    ],
  ),
  LearnItem(
    'Healthy boundaries',
    'Saying no politely protects your energy and your relationships.',
    <String>[
      'Pause before you answer a request.',
      'Use one short, clear sentence: "I cannot this time, but thank you for asking."',
      'You do not owe anyone a long explanation.',
      'Notice how you feel afterwards and be proud that you listened to yourself.',
    ],
  ),
  LearnItem(
    'Rest without guilt',
    'Rest is part of doing well, not the opposite of it.',
    <String>[
      'Schedule short breaks the way you schedule classes.',
      'Sleep at a regular time whenever you can.',
      'Do one slow thing: a walk, tea, stretching, or a quiet prayer.',
      'Put the phone down for ten minutes.',
    ],
  ),
  LearnItem(
    'Celebrate small wins',
    'Progress counts even when it is quiet.',
    <String>[
      'End the day by naming one thing you finished.',
      'Write it in your journal.',
      'Say "well done" out loud.',
      'Compare yourself with yesterday\'s you, not with other people.',
    ],
  ),
  LearnItem(
    'Forgive yourself',
    'A mistake is a lesson, not proof that you are not enough.',
    <String>[
      'Name what happened without making it bigger than it is.',
      'Ask what it taught you.',
      'Make amends if someone was hurt.',
      'Tell yourself: "I did my best with what I knew then."',
    ],
  ),
];

const List<LearnItem> kElderLessons = <LearnItem>[
  LearnItem(
    'Mano po and "po / opo"',
    'Small courtesies show that you recognise the years someone has lived.',
    <String>[
      'Greet elders when you arrive and when you leave.',
      'Take their hand to your forehead for mano when it is your family custom.',
      'Use "po" and "opo" when you speak with them.',
      'Say thank you for the little things they do for you.',
    ],
  ),
  LearnItem(
    'Listen to their stories',
    'Elders carry history, advice and family memories that no book has.',
    <String>[
      'Choose a quiet time without phone or TV.',
      'Ask open questions such as "How did you and Lolo meet?"',
      'Let silence happen and do not rush them.',
      'With permission, write down or record one story to keep.',
    ],
  ),
  LearnItem(
    'Be present and patient',
    'Time is the most valuable thing you can give.',
    <String>[
      'Pick one day each week to visit or call.',
      'Do not interrupt or correct them harshly.',
      'When they repeat themselves, answer warmly.',
      'Ask how their health and mood are today.',
    ],
  ),
  LearnItem(
    'Help without being asked',
    'Practical help can lift a heavy day.',
    <String>[
      'Carry bags, fetch water, or cook a simple meal.',
      'Help with phones, forms or online errands, slowly.',
      'Go with them to the clinic when you can.',
      'Ask: "What can I do for you today?"',
    ],
  ),
  LearnItem(
    'Honor their advice',
    'You may choose a different path and still respect the care behind their words.',
    <String>[
      'Thank them for caring enough to guide you.',
      'Ask why they believe what they believe.',
      'Disagree calmly and in private.',
      'Share later how their advice helped you.',
    ],
  ),
];

const List<LearnItem> kLifeLessons = <LearnItem>[
  LearnItem(
    'Three good things',
    'Looking for what went well trains your attention toward the good.',
    <String>[
      'Each night write three things that went well.',
      'Add one line on why each one happened.',
      'Include tiny things: warm rice, a message from a friend, a cool breeze.',
      'Read your list on a hard day.',
    ],
  ),
  LearnItem(
    'Notice with your senses (5-4-3-2-1)',
    'A grounding exercise that brings you back to the present moment.',
    <String>[
      'Name 5 things you can see.',
      'Name 4 things you can touch.',
      'Name 3 things you can hear.',
      'Name 2 things you can smell, then 1 thing you can taste.',
    ],
  ),
  LearnItem(
    'Say thank you out loud',
    'Gratitude grows when you share it.',
    <String>[
      'Pick one person today.',
      'Tell them exactly what you appreciate about them.',
      'Send a message if they are far away.',
      'Notice how it feels to say it.',
    ],
  ),
  LearnItem(
    'Step into nature',
    'Even five minutes outside can change your day.',
    <String>[
      'Step outside for five minutes.',
      'Look at the sky, the trees or the plants around you.',
      'Walk once without headphones.',
      'Take one slow, deep breath of fresh air.',
    ],
  ),
  LearnItem(
    'Live in the present',
    'Worry lives in the future and regret lives in the past. Today is where you can act.',
    <String>[
      'Do one thing at a time.',
      'Eat one meal without screens.',
      'Take three slow breaths before you start a task.',
      'Ask yourself: what is one thing I can do right now?',
    ],
  ),
];
