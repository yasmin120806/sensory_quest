enum NpcType { boy, woman, man }

class DialogueStep {
  final String npcPrompt;
  final String objective;
  final List<String> targetWords;

  DialogueStep({
    required this.npcPrompt,
    required this.objective,
    required this.targetWords,
  });
}

class Situation {
  final String id;
  final String title;
  final String npcName;
  final NpcType npcType;
  final String characterAsset;
  final String imagePath;
  final List<DialogueStep> steps;

  Situation({
    required this.id,
    required this.title,
    required this.npcName,
    required this.npcType,
    required this.characterAsset,
    required this.imagePath,
    required this.steps,
  });
}

final List<Situation> fullGameSituations = [
  // 1. DENTIST / MEDICAL CHECKUP
  Situation(
    id: 'dentist',
    title: 'Dentist Checkup',
    npcName: 'Dr. Smile',
    npcType: NpcType.woman,
    characterAsset: 'assets/images/drsmile.png',
    imagePath: 'assets/images/dentist.png',
    steps: [
      DialogueStep(
        npcPrompt: 'Hello there! Welcome to the clinic. Please take a seat.',
        objective: 'Greet the doctor:',
        targetWords: ['Hello', 'doctor'],
      ),
      DialogueStep(
        npcPrompt: 'Can you tell me what brings you in today?',
        objective: 'Explain the issue:',
        targetWords: ['My', 'teeth', 'hurt'],
      ),
      DialogueStep(
        npcPrompt: 'I understand. Which side is bothering you the most?',
        objective: 'Show where it hurts:',
        targetWords: ['On', 'the', 'left', 'side'],
      ),
      DialogueStep(
        npcPrompt: 'Let me see. Could you please open your mouth wide?',
        objective: 'Agree and open up:',
        targetWords: ['Okay', 'I', 'will', 'open', 'wide'],
      ),
      DialogueStep(
        npcPrompt: 'You have a small cavity, but I will clean it gently now.',
        objective: 'Thank the dentist:',
        targetWords: ['Thank', 'you', 'doctor'],
      ),
    ],
  ),

  // 2. GROCERY STORE
  Situation(
    id: 'grocery',
    title: 'Supermarket',
    npcName: 'Cashier Dan',
    npcType: NpcType.man,
    characterAsset: 'assets/images/cashierdan.png',
    imagePath: 'assets/images/grocer.png',
    steps: [
      DialogueStep(
        npcPrompt: 'Good morning! How can I help you find things today?',
        objective: 'Ask for fruit:',
        targetWords: ['Where', 'are', 'the', 'apples'],
      ),
      DialogueStep(
        npcPrompt: 'They are in aisle two. Would you like green or red ones?',
        objective: 'Choose your preference:',
        targetWords: ['I', 'want', 'red', 'apples'],
      ),
      DialogueStep(
        npcPrompt: 'Here they are! Do you need a basket to carry them?',
        objective: 'Politely accept:',
        targetWords: ['Yes', 'please', 'give', 'me', 'one'],
      ),
      DialogueStep(
        npcPrompt: 'That will be three dollars, please.',
        objective: 'Hand over the payment:',
        targetWords: ['Here', 'is', 'the', 'money'],
      ),
      DialogueStep(
        npcPrompt: 'Here is your receipt. Have a wonderful day!',
        objective: 'Say goodbye:',
        targetWords: ['Have', 'a', 'nice', 'day', 'too'],
      ),
    ],
  ),

  // 3. SCHOOL PLAYGROUND
  Situation(
    id: 'playground',
    title: 'Playground',
    npcName: 'Leo the Friend',
    npcType: NpcType.boy,
    characterAsset: 'assets/images/leo.png',
    imagePath: 'assets/images/playground.png',
    steps: [
      DialogueStep(
        npcPrompt: 'Hey! I am setting up the cones for a game.',
        objective: 'Ask to participate:',
        targetWords: ['Can', 'I', 'play', 'with', 'you'],
      ),
      DialogueStep(
        npcPrompt: 'Sure! Do you want to kick the ball or pass it?',
        objective: 'State your choice:',
        targetWords: ['I', 'want', 'to', 'kick', 'it'],
      ),
      DialogueStep(
        npcPrompt: 'Nice kick! Can you pass it back over here?',
        objective: 'Confirm the action:',
        targetWords: ['Yes!', 'I', 'will', 'pass', 'it'],
      ),
      DialogueStep(
        npcPrompt: 'Great pass! The bell is ringing, time to head in.',
        objective: 'Acknowledge recess is over:',
        targetWords: ['Lets', 'go', 'to', 'class'],
      ),
      DialogueStep(
        npcPrompt: 'See you at lunchtime on the benches!',
        objective: 'Say goodbye to Leo:',
        targetWords: ['See', 'you', 'later', 'Leo'],
      ),
    ],
  ),

  // 4. CAFETERIA / RESTAURANT
  Situation(
    id: 'cafeteria',
    title: 'Lunchroom',
    npcName: 'Chef Maria',
    npcType: NpcType.woman,
    characterAsset: 'assets/images/maria.png',
    imagePath: 'assets/images/lunch.png',
    steps: [
      DialogueStep(
        npcPrompt: 'Welcome! What would you like on your plate today?',
        objective: 'Order food:',
        targetWords: ['I', 'want', 'a', 'warm', 'sandwich'],
      ),
      DialogueStep(
        npcPrompt: 'Coming up! Would you like cheese or tomatoes on it?',
        objective: 'Pick your topping:',
        targetWords: ['Please', 'add', 'some', 'cheese'],
      ),
      DialogueStep(
        npcPrompt: 'Got it. What beverage would you like to drink?',
        objective: 'Order a drink:',
        targetWords: ['I', 'would', 'like', 'cold', 'milk'],
      ),
      DialogueStep(
        npcPrompt: 'Here is your tray. Be careful, the plate is warm!',
        objective: 'Acknowledge and thank:',
        targetWords: ['Thank', 'you'],
      ),
      DialogueStep(
        npcPrompt: 'Enjoy your meal! Clean up your tray when finished.',
        objective: 'Assure the chef:',
        targetWords: ['I', 'will', 'put', 'it', 'away'],
      ),
    ],
  ),

  // 5. ASKING FOR HELP / LOST
  Situation(
    id: 'help',
    title: 'Finding Help',
    npcName: 'Officer Ben',
    npcType: NpcType.man,
    characterAsset: 'assets/images/officerben.png',
    imagePath: 'assets/images/police.png',
    steps: [
      DialogueStep(
        npcPrompt: 'Hello there, little one. You look a bit lost. Are you okay?',
        objective: 'Explain the situation:',
        targetWords: ['I', 'cannot', 'find', 'my', 'mom'],
      ),
      DialogueStep(
        npcPrompt: 'Do not worry, I will help you. Where did you see her last?',
        objective: 'Recall the place:',
        targetWords: ['We', 'were', 'by', 'the', 'toy', 'store'],
      ),
      DialogueStep(
        npcPrompt: 'Understood. Do you know her name or phone number?',
        objective: 'Provide details:',
        targetWords: ['Her', 'name', 'is', 'Sarah'],
      ),
      DialogueStep(
        npcPrompt: 'Stay right here with me while I make an announcement.',
        objective: 'Agree to stay calm:',
        targetWords: ['I', 'will', 'stay', 'right', 'here'],
      ),
      DialogueStep(
        npcPrompt: 'Look! Here she comes running toward us!',
        objective: 'Express relief and gratitude:',
        targetWords: ['Thank', 'you', 'for', 'helping', 'me'],
      ),
    ],
  ),
];