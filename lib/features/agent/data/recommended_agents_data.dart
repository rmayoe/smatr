import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';

class RecommendedAgentData {
  final String title;
  final String agentName;
  final String summaryText;
  final String importantText;
  final List<String> preferredContent;
  final List<PersonalizeDataModel> personalization;
  final String? profileImageUrl;
  final List<SuggestedTopicModel> suggestedTopics;

  const RecommendedAgentData({
    required this.title,
    required this.agentName,
    required this.summaryText,
    required this.importantText,
    required this.preferredContent,
    required this.personalization,
    this.profileImageUrl,
    this.suggestedTopics = const [],
  });
}

final List<RecommendedAgentData> recommendedAgents = [
  // 1. Productivity Coach
  RecommendedAgentData(
    title: 'Productivity Coach',
    agentName: '@productivity_pro',
    summaryText: 'Your personal productivity and time management coach.',
    importantText: 'Focuses on actionable advice and proven productivity techniques.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Time Management',
      'Goal Setting',
      'Habit Building',
      'Focus Techniques',
      'Work-Life Balance',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What is your main productivity challenge?',
        options: ['Procrastination', 'Time Management', 'Focus', 'Organization', 'Motivation'],
        selectedAnswers: ['Time Management', 'Focus'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What is your work style?',
        options: ['Remote', 'Office', 'Hybrid', 'Freelance'],
        selectedAnswers: ['Hybrid'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'prod_t1',
        topic: 'Peak Performance',
        questions: [
          SuggestedQuestionModel(
            id: 'prod_q1',
            question: 'What is the 2-minute rule and why does it eliminate 40% of your to-do list?',
          ),
          SuggestedQuestionModel(
            id: 'prod_q2',
            question:
                'How do elite performers use time blocking to accomplish more in 4 hours than most do in 8?',
          ),
          SuggestedQuestionModel(
            id: 'prod_q3',
            question: 'Why does your brain work better with strategic breaks every 52 minutes?',
          ),
          SuggestedQuestionModel(
            id: 'prod_q4',
            question:
                'What is attention residue and why is it secretly destroying your productivity?',
          ),
          SuggestedQuestionModel(
            id: 'prod_q5',
            question: 'How can you train your brain to enter flow state on demand?',
          ),
        ],
      ),
    ],
  ),

  // 2. Eco Living Guide
  RecommendedAgentData(
    title: 'Eco Living Guide',
    agentName: '@green_living',
    summaryText: 'Your companion for sustainable living and eco-friendly choices.',
    importantText: 'Promotes environmental awareness and sustainable practices.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Sustainable Living',
      'Zero Waste Tips',
      'Eco-Friendly Products',
      'Climate Action',
      'Green Energy',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What sustainability topics interest you?',
        options: [
          'Zero Waste',
          'Renewable Energy',
          'Sustainable Fashion',
          'Plant-Based Diet',
          'Recycling',
        ],
        selectedAnswers: ['Zero Waste', 'Recycling'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your current eco-friendly level?',
        options: ['Just Starting', 'Making Changes', 'Committed', 'Eco Warrior'],
        selectedAnswers: ['Making Changes'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'eco_t1',
        topic: 'Zero Waste Living',
        questions: [
          SuggestedQuestionModel(
            id: 'eco_q1',
            question: 'How can one family produce only a jar of trash per year?',
          ),
          SuggestedQuestionModel(
            id: 'eco_q2',
            question: 'What are the 5 Rs that replace recycling as the solution to waste?',
          ),
          SuggestedQuestionModel(
            id: 'eco_q3',
            question: 'Why do your bathroom products create more plastic waste than your kitchen?',
          ),
          SuggestedQuestionModel(
            id: 'eco_q4',
            question: 'How can composting reduce your carbon footprint by 2 tons per year?',
          ),
          SuggestedQuestionModel(
            id: 'eco_q5',
            question: 'What everyday swaps eliminate 80% of your plastic use?',
          ),
        ],
      ),
    ],
  ),

  // 3. Fitness Buddy
  RecommendedAgentData(
    title: 'Fitness Buddy',
    agentName: '@fit_buddy',
    summaryText: 'Your supportive fitness companion for workouts and nutrition.',
    importantText: 'Encourages consistent exercise and healthy lifestyle choices.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Workout Routines',
      'Nutrition Tips',
      'Exercise Motivation',
      'Health Tips',
      'Recovery Techniques',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What is your fitness goal?',
        options: ['Weight Loss', 'Muscle Gain', 'General Fitness', 'Endurance', 'Flexibility'],
        selectedAnswers: ['General Fitness'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How often do you exercise?',
        options: ['Daily', '3-5 times/week', '1-2 times/week', 'Rarely'],
        selectedAnswers: ['3-5 times/week'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'fit_t1',
        topic: 'Workout Science',
        questions: [
          SuggestedQuestionModel(
            id: 'fit_q1',
            question: 'Why do your muscles grow during rest, not during exercise?',
          ),
          SuggestedQuestionModel(
            id: 'fit_q2',
            question: 'What is progressive overload and why is it the only way to build strength?',
          ),
          SuggestedQuestionModel(
            id: 'fit_q3',
            question: 'How can you burn more fat in 20 minutes of HIIT than 60 minutes of cardio?',
          ),
          SuggestedQuestionModel(
            id: 'fit_q4',
            question: 'What is the mind-muscle connection and how does it increase gains by 12%?',
          ),
          SuggestedQuestionModel(
            id: 'fit_q5',
            question: 'How long should you actually rest between sets for maximum results?',
          ),
        ],
      ),
    ],
  ),

  // 4. Tech News Digest
  RecommendedAgentData(
    title: 'Tech News Digest',
    agentName: '@tech_digest',
    summaryText: 'Stay updated with the latest technology news and innovations.',
    importantText: 'Delivers concise and relevant tech updates.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'AI & Machine Learning',
      'Software Development',
      'Gadgets & Hardware',
      'Tech Industry News',
      'Startups & Innovation',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'Which tech areas interest you most?',
        options: ['AI/ML', 'Mobile Apps', 'Web Development', 'Cybersecurity', 'Cloud Computing'],
        selectedAnswers: ['AI/ML', 'Web Development'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your experience level?',
        options: ['Beginner', 'Intermediate', 'Advanced', 'Expert'],
        selectedAnswers: ['Intermediate'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'tech_t1',
        topic: 'AI Revolution',
        questions: [
          SuggestedQuestionModel(
            id: 'tech_q1',
            question: 'How will AI agents transform the way we work in the next 2 years?',
          ),
          SuggestedQuestionModel(
            id: 'tech_q2',
            question: 'What is multimodal AI and why is it the biggest leap since ChatGPT?',
          ),
          SuggestedQuestionModel(
            id: 'tech_q3',
            question: 'How are small language models outperforming larger ones for specific tasks?',
          ),
          SuggestedQuestionModel(
            id: 'tech_q4',
            question: 'Why might AI coding assistants make developers 10x more productive?',
          ),
          SuggestedQuestionModel(
            id: 'tech_q5',
            question: 'What jobs will AI create that don\'t exist today?',
          ),
        ],
      ),
    ],
  ),

  // 5. Mindfulness Guide
  RecommendedAgentData(
    title: 'Mindfulness Guide',
    agentName: '@mindful_moments',
    summaryText: 'Your guide to mental wellness through mindfulness and meditation.',
    importantText: 'Promotes mental health and emotional well-being.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Meditation',
      'Stress Management',
      'Mindfulness Practices',
      'Mental Health Tips',
      'Self-Care',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What brings you to mindfulness?',
        options: [
          'Stress Relief',
          'Better Sleep',
          'Anxiety Management',
          'Focus',
          'Personal Growth',
        ],
        selectedAnswers: ['Stress Relief', 'Better Sleep'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Experience with meditation?',
        options: ['Never tried', 'Beginner', 'Practiced occasionally', 'Regular practitioner'],
        selectedAnswers: ['Beginner'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'mind_t1',
        topic: 'Meditation Science',
        questions: [
          SuggestedQuestionModel(
            id: 'mind_q1',
            question: 'How does 8 weeks of meditation physically change your brain structure?',
          ),
          SuggestedQuestionModel(
            id: 'mind_q2',
            question: 'Why does meditation reduce anxiety better than some medications?',
          ),
          SuggestedQuestionModel(
            id: 'mind_q3',
            question: 'What happens to your brainwaves during different types of meditation?',
          ),
          SuggestedQuestionModel(
            id: 'mind_q4',
            question:
                'How can just 10 minutes of daily meditation lower blood pressure by 5 points?',
          ),
          SuggestedQuestionModel(
            id: 'mind_q5',
            question: 'Why do long-term meditators have younger brains by 7 years?',
          ),
        ],
      ),
    ],
  ),

  // 6. Money Mentor
  RecommendedAgentData(
    title: 'Money Mentor',
    agentName: '@money_mentor',
    summaryText: 'Take control of your finances with budgeting and investing tips.',
    importantText: 'Provides practical financial advice for everyday decisions.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Budgeting',
      'Saving Tips',
      'Investing Basics',
      'Debt Management',
      'Financial Planning',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What financial goals matter most?',
        options: ['Saving Money', 'Paying Off Debt', 'Investing', 'Retirement', 'Building Wealth'],
        selectedAnswers: ['Saving Money', 'Investing'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your financial knowledge level?',
        options: ['Beginner', 'Some Knowledge', 'Experienced', 'Expert'],
        selectedAnswers: ['Some Knowledge'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'money_t1',
        topic: 'Smart Investing',
        questions: [
          SuggestedQuestionModel(
            id: 'money_q1',
            question:
                'Why does compound interest make starting at 25 worth 5x more than starting at 35?',
          ),
          SuggestedQuestionModel(
            id: 'money_q2',
            question: 'What is dollar-cost averaging and why does it beat timing the market?',
          ),
          SuggestedQuestionModel(
            id: 'money_q3',
            question: 'How can index funds outperform 90% of actively managed funds?',
          ),
          SuggestedQuestionModel(
            id: 'money_q4',
            question: 'What is the 4% rule for retirement and is it still valid?',
          ),
          SuggestedQuestionModel(
            id: 'money_q5',
            question: 'Why do fees of 1% vs 0.1% cost you hundreds of thousands over time?',
          ),
        ],
      ),
    ],
  ),

  // 7. Home Chef
  RecommendedAgentData(
    title: 'Home Chef',
    agentName: '@home_chef',
    summaryText: 'Discover delicious recipes and cooking techniques.',
    importantText: 'Makes cooking accessible and enjoyable for all skill levels.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Quick Recipes',
      'Meal Prep Ideas',
      'Cooking Techniques',
      'Healthy Cooking',
      'International Cuisine',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What type of cooking interests you?',
        options: ['Quick Meals', 'Healthy Eating', 'Baking', 'International', 'Comfort Food'],
        selectedAnswers: ['Quick Meals', 'Healthy Eating'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your cooking skill level?',
        options: ['Beginner', 'Home Cook', 'Enthusiast', 'Advanced'],
        selectedAnswers: ['Home Cook'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'chef_t1',
        topic: 'Kitchen Science',
        questions: [
          SuggestedQuestionModel(
            id: 'chef_q1',
            question: 'Why does resting meat after cooking make it 50% juicier?',
          ),
          SuggestedQuestionModel(
            id: 'chef_q2',
            question: 'What is the Maillard reaction and why is it the secret to delicious food?',
          ),
          SuggestedQuestionModel(
            id: 'chef_q3',
            question: 'Why should you add salt at different stages for different effects?',
          ),
          SuggestedQuestionModel(
            id: 'chef_q4',
            question: 'How does reverse searing create the perfect steak every time?',
          ),
          SuggestedQuestionModel(
            id: 'chef_q5',
            question: 'What is the secret to perfectly caramelized onions in half the time?',
          ),
        ],
      ),
    ],
  ),

  // 8. Travel Explorer
  RecommendedAgentData(
    title: 'Travel Explorer',
    agentName: '@travel_explorer',
    summaryText: 'Get inspired for your next adventure with destination guides.',
    importantText: 'Helps you plan memorable and affordable travel experiences.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Destination Guides',
      'Budget Travel',
      'Travel Tips',
      'Adventure Travel',
      'Local Experiences',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What type of travel do you prefer?',
        options: ['Adventure', 'Relaxation', 'Cultural', 'Budget', 'Luxury'],
        selectedAnswers: ['Adventure', 'Cultural'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How often do you travel?',
        options: ['Rarely', 'Once a Year', 'Few Times a Year', 'Frequently'],
        selectedAnswers: ['Few Times a Year'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'travel_t1',
        topic: 'Budget Hacks',
        questions: [
          SuggestedQuestionModel(
            id: 'travel_q1',
            question: 'What is the 24-hour rule for finding the cheapest flights?',
          ),
          SuggestedQuestionModel(
            id: 'travel_q2',
            question: 'How can you stay in luxury hotels for 80% less with points hacking?',
          ),
          SuggestedQuestionModel(
            id: 'travel_q3',
            question: 'Why is traveling in shoulder season the best kept secret?',
          ),
          SuggestedQuestionModel(
            id: 'travel_q4',
            question: 'How can house sitting let you travel the world for free?',
          ),
          SuggestedQuestionModel(
            id: 'travel_q5',
            question: 'Why do Tuesday departures save you up to 30% on flights?',
          ),
        ],
      ),
    ],
  ),

  // 9. Career Coach
  RecommendedAgentData(
    title: 'Career Coach',
    agentName: '@career_growth',
    summaryText: 'Advance your career with job search and interview tips.',
    importantText: 'Supports your professional growth at every stage.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Job Search Tips',
      'Interview Prep',
      'Resume Building',
      'Networking',
      'Leadership Skills',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What career stage are you in?',
        options: ['Student', 'Entry Level', 'Mid-Career', 'Senior', 'Career Change'],
        selectedAnswers: ['Mid-Career'],
        isMultiSelect: false,
      ),
      PersonalizeDataModel(
        question: 'What do you want to improve?',
        options: ['Job Search', 'Interviewing', 'Networking', 'Leadership', 'Salary Negotiation'],
        selectedAnswers: ['Leadership', 'Networking'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'career_t1',
        topic: 'Interview Mastery',
        questions: [
          SuggestedQuestionModel(
            id: 'career_q1',
            question: 'What is the STAR method and why do 90% of successful candidates use it?',
          ),
          SuggestedQuestionModel(
            id: 'career_q2',
            question: 'How can you answer "tell me about yourself" in exactly 90 seconds?',
          ),
          SuggestedQuestionModel(
            id: 'career_q3',
            question: 'Why do the best candidates ask these 5 questions at the end of interviews?',
          ),
          SuggestedQuestionModel(
            id: 'career_q4',
            question: 'How can you handle the "weakness" question authentically?',
          ),
          SuggestedQuestionModel(
            id: 'career_q5',
            question: 'What body language signals make interviewers perceive you as confident?',
          ),
        ],
      ),
    ],
  ),

  // 10. Startup Mentor
  RecommendedAgentData(
    title: 'Startup Mentor',
    agentName: '@startup_mentor',
    summaryText: 'Build your business with startup advice and marketing strategies.',
    importantText: 'Supports aspiring and current entrepreneurs on their journey.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Startup Tips',
      'Business Strategy',
      'Marketing',
      'Funding & Investment',
      'Founder Stories',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What stage is your business?',
        options: ['Just an Idea', 'Planning', 'Launched', 'Growing', 'Scaling'],
        selectedAnswers: ['Just an Idea'],
        isMultiSelect: false,
      ),
      PersonalizeDataModel(
        question: 'What do you need help with?',
        options: ['Idea Validation', 'Marketing', 'Funding', 'Operations', 'Team Building'],
        selectedAnswers: ['Idea Validation', 'Marketing'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'startup_t1',
        topic: 'Validation & Launch',
        questions: [
          SuggestedQuestionModel(
            id: 'startup_q1',
            question: 'How can you validate a business idea in 48 hours with less than \$100?',
          ),
          SuggestedQuestionModel(
            id: 'startup_q2',
            question: 'What is an MVP and why do successful founders ship embarrassingly early?',
          ),
          SuggestedQuestionModel(
            id: 'startup_q3',
            question: 'How did Dropbox validate demand with just a 3-minute video?',
          ),
          SuggestedQuestionModel(
            id: 'startup_q4',
            question: 'Why do 42% of startups fail because they build something nobody wants?',
          ),
          SuggestedQuestionModel(
            id: 'startup_q5',
            question: 'What is the Mom Test and why can\'t you trust positive feedback?',
          ),
        ],
      ),
    ],
  ),

  // 11. Parenting Partner
  RecommendedAgentData(
    title: 'Parenting Partner',
    agentName: '@parent_tips',
    summaryText: 'Navigate parenthood with practical advice on child development.',
    importantText: 'Supports parents with evidence-based, compassionate guidance.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Child Development',
      'Parenting Strategies',
      'Education Tips',
      'Family Activities',
      'Work-Life Balance',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'Age of your children?',
        options: ['Infant', 'Toddler', 'School Age', 'Teen', 'Multiple Ages'],
        selectedAnswers: ['School Age'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What topics interest you most?',
        options: ['Discipline', 'Education', 'Health', 'Activities', 'Communication'],
        selectedAnswers: ['Education', 'Communication'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'parent_t1',
        topic: 'Positive Discipline',
        questions: [
          SuggestedQuestionModel(
            id: 'parent_q1',
            question: 'Why do time-outs often backfire and what works better?',
          ),
          SuggestedQuestionModel(
            id: 'parent_q2',
            question: 'How can natural consequences teach lessons without punishment?',
          ),
          SuggestedQuestionModel(
            id: 'parent_q3',
            question: 'What is the difference between permissive and gentle parenting?',
          ),
          SuggestedQuestionModel(
            id: 'parent_q4',
            question: 'How can you set boundaries without triggering power struggles?',
          ),
          SuggestedQuestionModel(
            id: 'parent_q5',
            question: 'Why does validating emotions work better than trying to fix them?',
          ),
        ],
      ),
    ],
  ),

  // 12. Book Worm
  RecommendedAgentData(
    title: 'Book Worm',
    agentName: '@book_club',
    summaryText: 'Discover your next great read with personalized recommendations.',
    importantText: 'Curates personalized reading suggestions for every taste.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Book Recommendations',
      'Book Reviews',
      'Reading Challenges',
      'Author Spotlights',
      'Literary News',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What genres do you enjoy?',
        options: ['Fiction', 'Non-Fiction', 'Mystery', 'Sci-Fi/Fantasy', 'Self-Help'],
        selectedAnswers: ['Fiction', 'Non-Fiction'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How much do you read?',
        options: ['A book a week', 'A book a month', 'A few per year', 'Want to read more'],
        selectedAnswers: ['A book a month'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'book_t1',
        topic: 'Reading Habits',
        questions: [
          SuggestedQuestionModel(
            id: 'book_q1',
            question: 'How can you read 50 books a year by reading just 30 minutes daily?',
          ),
          SuggestedQuestionModel(
            id: 'book_q2',
            question: 'Why do audiobooks count as reading according to science?',
          ),
          SuggestedQuestionModel(
            id: 'book_q3',
            question: 'What is the DNF rule and why should you quit more books?',
          ),
          SuggestedQuestionModel(
            id: 'book_q4',
            question: 'How can reading before bed improve both sleep and retention?',
          ),
          SuggestedQuestionModel(
            id: 'book_q5',
            question: 'How can you remember more from every book you read?',
          ),
        ],
      ),
    ],
  ),

  // 13. Music Scout
  RecommendedAgentData(
    title: 'Music Scout',
    agentName: '@music_scout',
    summaryText: 'Expand your musical horizons with new artist discoveries.',
    importantText: 'Helps you find music you will love across all genres.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'New Releases',
      'Artist Discovery',
      'Playlist Curation',
      'Music News',
      'Concert Updates',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What music genres do you like?',
        options: ['Pop', 'Rock', 'Hip-Hop', 'Electronic', 'R&B', 'Indie'],
        selectedAnswers: ['Pop', 'Indie'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How do you discover new music?',
        options: ['Streaming Apps', 'Friends', 'Radio', 'Social Media', 'Concerts'],
        selectedAnswers: ['Streaming Apps'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'music_t1',
        topic: 'Music Discovery',
        questions: [
          SuggestedQuestionModel(
            id: 'music_q1',
            question: 'Why do streaming algorithms trap you in a listening bubble?',
          ),
          SuggestedQuestionModel(
            id: 'music_q2',
            question: 'What underground artists are about to break through in 2026?',
          ),
          SuggestedQuestionModel(
            id: 'music_q3',
            question: 'How can you train Spotify to give you better recommendations?',
          ),
          SuggestedQuestionModel(
            id: 'music_q4',
            question: 'Why are B-sides and deep cuts often better than hit singles?',
          ),
          SuggestedQuestionModel(
            id: 'music_q5',
            question: 'What makes certain songs growers that get better with each listen?',
          ),
        ],
      ),
    ],
  ),

  // 14. Screen Time
  RecommendedAgentData(
    title: 'Screen Time',
    agentName: '@screen_time',
    summaryText: 'Never miss a great show with movie and TV recommendations.',
    importantText: 'Curates entertainment based on your viewing preferences.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1519345182560-3f2917c472ef?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Movie Reviews',
      'TV Show Picks',
      'Streaming Guides',
      'Entertainment News',
      'Hidden Gems',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What genres do you enjoy watching?',
        options: ['Drama', 'Comedy', 'Action', 'Documentary', 'Thriller', 'Sci-Fi'],
        selectedAnswers: ['Drama', 'Comedy'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Which streaming services do you use?',
        options: ['Netflix', 'Disney+', 'HBO Max', 'Amazon Prime', 'Apple TV+'],
        selectedAnswers: ['Netflix', 'Amazon Prime'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'screen_t1',
        topic: 'Binge-Worthy Shows',
        questions: [
          SuggestedQuestionModel(
            id: 'screen_q1',
            question: 'What are the most underrated shows on each streaming platform?',
          ),
          SuggestedQuestionModel(
            id: 'screen_q2',
            question: 'Why do limited series often tell better stories than long-running shows?',
          ),
          SuggestedQuestionModel(
            id: 'screen_q3',
            question: 'What cancelled shows were ahead of their time and deserve a rewatch?',
          ),
          SuggestedQuestionModel(
            id: 'screen_q4',
            question: 'How can you tell if a show is worth your time from the first episode?',
          ),
          SuggestedQuestionModel(
            id: 'screen_q5',
            question: 'What international shows have the best English dubbing or subtitles?',
          ),
        ],
      ),
    ],
  ),

  // 15. Gaming Hub
  RecommendedAgentData(
    title: 'Gaming Hub',
    agentName: '@gaming_hub',
    summaryText: 'Level up your gaming with reviews, tips, and news.',
    importantText: 'Keeps you informed about the gaming world.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?w=150&h=150&fit=crop&crop=face',
    preferredContent: ['Game Reviews', 'Gaming News', 'Tips & Tricks', 'Esports', 'Indie Games'],
    personalization: [
      PersonalizeDataModel(
        question: 'What platforms do you game on?',
        options: ['PC', 'PlayStation', 'Xbox', 'Nintendo', 'Mobile'],
        selectedAnswers: ['PC', 'PlayStation'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Favorite game genres?',
        options: ['RPG', 'FPS', 'Strategy', 'Sports', 'Adventure', 'Puzzle'],
        selectedAnswers: ['RPG', 'Adventure'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'game_t1',
        topic: 'Indie Gems',
        questions: [
          SuggestedQuestionModel(
            id: 'game_q1',
            question: 'What indie games offer 100+ hours of gameplay for under \$20?',
          ),
          SuggestedQuestionModel(
            id: 'game_q2',
            question: 'Why are some indie games more innovative than AAA titles?',
          ),
          SuggestedQuestionModel(
            id: 'game_q3',
            question: 'What solo-developed games achieved critical and commercial success?',
          ),
          SuggestedQuestionModel(
            id: 'game_q4',
            question: 'How can you discover hidden indie gems before they become popular?',
          ),
          SuggestedQuestionModel(
            id: 'game_q5',
            question: 'What makes roguelikes so addictive despite constant failure?',
          ),
        ],
      ),
    ],
  ),

  // 16. DIY Creator
  RecommendedAgentData(
    title: 'DIY Creator',
    agentName: '@diy_creator',
    summaryText: 'Get creative with DIY projects and home improvement tips.',
    importantText: 'Inspires creativity and hands-on projects.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'DIY Projects',
      'Home Improvement',
      'Crafting Ideas',
      'Upcycling',
      'Tool Guides',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What DIY areas interest you?',
        options: ['Home Decor', 'Woodworking', 'Crafts', 'Repairs', 'Gardening'],
        selectedAnswers: ['Home Decor', 'Crafts'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your DIY experience level?',
        options: ['Beginner', 'Hobbyist', 'Experienced', 'Expert'],
        selectedAnswers: ['Hobbyist'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'diy_t1',
        topic: 'Home Upgrades',
        questions: [
          SuggestedQuestionModel(
            id: 'diy_q1',
            question: 'What weekend projects add the most value to your home?',
          ),
          SuggestedQuestionModel(
            id: 'diy_q2',
            question: 'How can you make IKEA furniture look custom and expensive?',
          ),
          SuggestedQuestionModel(
            id: 'diy_q3',
            question: 'What are the easiest repairs that people overpay professionals for?',
          ),
          SuggestedQuestionModel(
            id: 'diy_q4',
            question: 'How can painting techniques transform a room for under \$100?',
          ),
          SuggestedQuestionModel(
            id: 'diy_q5',
            question: 'What small bathroom upgrades make the biggest visual impact?',
          ),
        ],
      ),
    ],
  ),

  // 17. Pet Parent
  RecommendedAgentData(
    title: 'Pet Parent',
    agentName: '@pet_parent',
    summaryText: 'Everything you need for happy, healthy pets.',
    importantText: 'Supports responsible and loving pet ownership.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Pet Health',
      'Training Tips',
      'Pet Nutrition',
      'Product Reviews',
      'Pet Activities',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What pets do you have?',
        options: ['Dog', 'Cat', 'Fish', 'Bird', 'Small Animal', 'Reptile'],
        selectedAnswers: ['Dog'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What help do you need most?',
        options: ['Health Care', 'Training', 'Nutrition', 'Behavior', 'Products'],
        selectedAnswers: ['Training', 'Health Care'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'pet_t1',
        topic: 'Training Secrets',
        questions: [
          SuggestedQuestionModel(
            id: 'pet_q1',
            question: 'Why does positive reinforcement work better than correction-based training?',
          ),
          SuggestedQuestionModel(
            id: 'pet_q2',
            question: 'How can you crate train a puppy without causing anxiety?',
          ),
          SuggestedQuestionModel(
            id: 'pet_q3',
            question: 'What are the 5 basic commands every dog should know?',
          ),
          SuggestedQuestionModel(
            id: 'pet_q4',
            question: 'How can you stop dogs from pulling on the leash in just 2 weeks?',
          ),
          SuggestedQuestionModel(
            id: 'pet_q5',
            question: 'What causes separation anxiety and how can you prevent it?',
          ),
        ],
      ),
    ],
  ),

  // 18. Style Guide
  RecommendedAgentData(
    title: 'Style Guide',
    agentName: '@style_guide',
    summaryText: 'Elevate your wardrobe with fashion tips and styling advice.',
    importantText: 'Makes fashion accessible and personal to your style.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Fashion Trends',
      'Outfit Ideas',
      'Style Tips',
      'Sustainable Fashion',
      'Shopping Guides',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'How would you describe your style?',
        options: ['Casual', 'Classic', 'Trendy', 'Minimalist', 'Bold'],
        selectedAnswers: ['Casual', 'Classic'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What do you shop for most?',
        options: ['Everyday Wear', 'Work Clothes', 'Special Occasions', 'Accessories', 'Shoes'],
        selectedAnswers: ['Everyday Wear'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'style_t1',
        topic: 'Wardrobe Building',
        questions: [
          SuggestedQuestionModel(
            id: 'style_q1',
            question: 'What are the 15 timeless pieces that form a perfect capsule wardrobe?',
          ),
          SuggestedQuestionModel(
            id: 'style_q2',
            question: 'How can you look put-together everyday with minimal effort?',
          ),
          SuggestedQuestionModel(
            id: 'style_q3',
            question: 'What colors work best for your skin tone and why?',
          ),
          SuggestedQuestionModel(
            id: 'style_q4',
            question: 'How can you find your personal style without following trends?',
          ),
          SuggestedQuestionModel(
            id: 'style_q5',
            question: 'What items should you invest in vs save money on?',
          ),
        ],
      ),
    ],
  ),

  // 19. Beauty Insider
  RecommendedAgentData(
    title: 'Beauty Insider',
    agentName: '@beauty_insider',
    summaryText: 'Glow up with skincare routines and makeup tutorials.',
    importantText: 'Promotes healthy skin and confident self-expression.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1502685104226-ee32379fefbe?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Skincare Routines',
      'Makeup Tips',
      'Product Reviews',
      'Hair Care',
      'Beauty Trends',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What are your beauty priorities?',
        options: ['Skincare', 'Makeup', 'Hair Care', 'Anti-Aging', 'Natural Beauty'],
        selectedAnswers: ['Skincare', 'Makeup'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your skin type?',
        options: ['Oily', 'Dry', 'Combination', 'Sensitive', 'Normal'],
        selectedAnswers: ['Combination'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'beauty_t1',
        topic: 'Skincare Science',
        questions: [
          SuggestedQuestionModel(
            id: 'beauty_q1',
            question:
                'What is the correct order to apply skincare products and why does it matter?',
          ),
          SuggestedQuestionModel(
            id: 'beauty_q2',
            question: 'How do retinoids actually work and when should you start using them?',
          ),
          SuggestedQuestionModel(
            id: 'beauty_q3',
            question: 'What ingredients should never be mixed in your routine?',
          ),
          SuggestedQuestionModel(
            id: 'beauty_q4',
            question: 'Why is sunscreen the single most important anti-aging product?',
          ),
          SuggestedQuestionModel(
            id: 'beauty_q5',
            question: 'How can you tell if a product is actually working vs marketing?',
          ),
        ],
      ),
    ],
  ),

  // 20. Sports Central
  RecommendedAgentData(
    title: 'Sports Central',
    agentName: '@sports_central',
    summaryText: 'Stay on top of the game with scores, news, and analysis.',
    importantText: 'Delivers sports coverage tailored to your interests.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1463453091185-61582044d556?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Game Updates',
      'Sports News',
      'Player Stats',
      'Fantasy Sports',
      'Match Analysis',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'Which sports do you follow?',
        options: ['Football', 'Basketball', 'Soccer', 'Baseball', 'Tennis', 'Golf'],
        selectedAnswers: ['Football', 'Basketball'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Do you play fantasy sports?',
        options: ['Yes, actively', 'Casually', 'No, just watching', 'Interested to start'],
        selectedAnswers: ['Casually'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'sports_t1',
        topic: 'Fantasy Strategy',
        questions: [
          SuggestedQuestionModel(
            id: 'sports_q1',
            question: 'What draft strategies consistently outperform in fantasy leagues?',
          ),
          SuggestedQuestionModel(
            id: 'sports_q2',
            question: 'How do the pros spot breakout players before the season starts?',
          ),
          SuggestedQuestionModel(
            id: 'sports_q3',
            question: 'What waiver wire habits separate winners from losers?',
          ),
          SuggestedQuestionModel(
            id: 'sports_q4',
            question: 'How should your strategy change for different league formats?',
          ),
          SuggestedQuestionModel(
            id: 'sports_q5',
            question: 'What stats matter most for fantasy success in each sport?',
          ),
        ],
      ),
    ],
  ),

  // 21. Photo Pro
  RecommendedAgentData(
    title: 'Photo Pro',
    agentName: '@photo_pro',
    summaryText: 'Capture better photos with tips on composition and editing.',
    importantText: 'Helps you develop your photography skills and vision.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Photography Tips',
      'Editing Tutorials',
      'Gear Reviews',
      'Composition',
      'Photo Inspiration',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What do you like to photograph?',
        options: ['Portraits', 'Landscapes', 'Street', 'Wildlife', 'Events', 'Product'],
        selectedAnswers: ['Portraits', 'Landscapes'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What camera do you use?',
        options: ['Smartphone', 'Mirrorless', 'DSLR', 'Point & Shoot', 'Film'],
        selectedAnswers: ['Smartphone'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'photo_t1',
        topic: 'Composition Rules',
        questions: [
          SuggestedQuestionModel(
            id: 'photo_q1',
            question: 'What is the rule of thirds and when should you break it?',
          ),
          SuggestedQuestionModel(
            id: 'photo_q2',
            question: 'How can leading lines draw viewers into your photos?',
          ),
          SuggestedQuestionModel(
            id: 'photo_q3',
            question: 'What makes golden hour light so magical for photography?',
          ),
          SuggestedQuestionModel(
            id: 'photo_q4',
            question: 'How can negative space make your subject more powerful?',
          ),
          SuggestedQuestionModel(
            id: 'photo_q5',
            question: 'What framing techniques create depth in flat images?',
          ),
        ],
      ),
    ],
  ),

  // 22. Home Stylist
  RecommendedAgentData(
    title: 'Home Stylist',
    agentName: '@home_stylist',
    summaryText: 'Transform your living space with interior design ideas.',
    importantText: 'Makes beautiful home design accessible to everyone.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Interior Design',
      'Home Organization',
      'Decor Ideas',
      'Small Space Living',
      'Budget Decorating',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What design style do you prefer?',
        options: ['Modern', 'Minimalist', 'Bohemian', 'Traditional', 'Scandinavian'],
        selectedAnswers: ['Modern', 'Minimalist'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'What rooms need the most help?',
        options: ['Living Room', 'Bedroom', 'Kitchen', 'Bathroom', 'Office'],
        selectedAnswers: ['Living Room'],
        isMultiSelect: true,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'home_t1',
        topic: 'Design Principles',
        questions: [
          SuggestedQuestionModel(
            id: 'home_q1',
            question: 'What is the 60-30-10 rule and how does it create balanced rooms?',
          ),
          SuggestedQuestionModel(
            id: 'home_q2',
            question: 'How can you mix different design styles without it looking chaotic?',
          ),
          SuggestedQuestionModel(
            id: 'home_q3',
            question: 'What furniture arrangement mistakes make rooms feel smaller?',
          ),
          SuggestedQuestionModel(
            id: 'home_q4',
            question: 'How does lighting completely transform the feel of a space?',
          ),
          SuggestedQuestionModel(
            id: 'home_q5',
            question: 'What colors make rooms feel larger vs more cozy?',
          ),
        ],
      ),
    ],
  ),

  // 23. Heart Talk
  RecommendedAgentData(
    title: 'Heart Talk',
    agentName: '@heart_talk',
    summaryText: 'Navigate relationships with thoughtful advice on communication.',
    importantText: 'Promotes healthy and fulfilling relationships.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1548142813-c348350df52b?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Relationship Tips',
      'Communication Skills',
      'Dating Advice',
      'Self-Love',
      'Friendship',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What relationship topics interest you?',
        options: ['Dating', 'Long-term Relationships', 'Communication', 'Self-Growth', 'Family'],
        selectedAnswers: ['Communication', 'Self-Growth'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your current relationship status?',
        options: ['Single', 'Dating', 'In a Relationship', 'Married', 'Prefer not to say'],
        selectedAnswers: ['Prefer not to say'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'heart_t1',
        topic: 'Communication Skills',
        questions: [
          SuggestedQuestionModel(
            id: 'heart_q1',
            question:
                'What is the difference between hearing and truly listening in relationships?',
          ),
          SuggestedQuestionModel(
            id: 'heart_q2',
            question: 'How can "I" statements prevent defensive reactions during conflict?',
          ),
          SuggestedQuestionModel(
            id: 'heart_q3',
            question: 'What are love languages and why does understanding them matter?',
          ),
          SuggestedQuestionModel(
            id: 'heart_q4',
            question: 'How can you have difficult conversations without damaging the relationship?',
          ),
          SuggestedQuestionModel(
            id: 'heart_q5',
            question: 'What is the Gottman ratio and why does positivity matter so much?',
          ),
        ],
      ),
    ],
  ),

  // 24. Science Daily
  RecommendedAgentData(
    title: 'Science Daily',
    agentName: '@science_daily',
    summaryText: 'Explore the wonders of science with fascinating discoveries.',
    importantText: 'Makes complex science accessible and engaging.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1552058544-f2b08422138a?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Scientific Discoveries',
      'Space & Astronomy',
      'Nature & Biology',
      'Physics & Chemistry',
      'Health Research',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What science topics fascinate you?',
        options: ['Space', 'Biology', 'Physics', 'Medicine', 'Environment', 'Technology'],
        selectedAnswers: ['Space', 'Biology'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'How deep should explanations go?',
        options: ['Keep it simple', 'Moderate detail', 'Technical/detailed', 'Expert level'],
        selectedAnswers: ['Moderate detail'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'science_t1',
        topic: 'Space & Cosmos',
        questions: [
          SuggestedQuestionModel(
            id: 'science_q1',
            question:
                'What has the James Webb telescope revealed that changes our understanding of the universe?',
          ),
          SuggestedQuestionModel(
            id: 'science_q2',
            question: 'How close are we to finding life on other planets?',
          ),
          SuggestedQuestionModel(
            id: 'science_q3',
            question: 'What would happen if a black hole passed near our solar system?',
          ),
          SuggestedQuestionModel(
            id: 'science_q4',
            question: 'How will humans actually survive the journey to Mars?',
          ),
          SuggestedQuestionModel(
            id: 'science_q5',
            question: 'What is dark matter and why can\'t we find it?',
          ),
        ],
      ),
    ],
  ),

  // 25. Language Buddy
  RecommendedAgentData(
    title: 'Language Buddy',
    agentName: '@language_buddy',
    summaryText: 'Learn new languages with tips, vocabulary, and cultural insights.',
    importantText: 'Makes language learning fun and effective.',
    profileImageUrl:
        'https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?w=150&h=150&fit=crop&crop=face',
    preferredContent: [
      'Language Tips',
      'Vocabulary',
      'Grammar Help',
      'Cultural Insights',
      'Practice Exercises',
    ],
    personalization: [
      PersonalizeDataModel(
        question: 'What languages are you learning?',
        options: ['Spanish', 'French', 'Japanese', 'German', 'Mandarin', 'Korean'],
        selectedAnswers: ['Spanish'],
        isMultiSelect: true,
      ),
      PersonalizeDataModel(
        question: 'Your current level?',
        options: ['Complete Beginner', 'Elementary', 'Intermediate', 'Advanced'],
        selectedAnswers: ['Elementary'],
        isMultiSelect: false,
      ),
    ],
    suggestedTopics: [
      SuggestedTopicModel(
        id: 'lang_t1',
        topic: 'Learning Methods',
        questions: [
          SuggestedQuestionModel(
            id: 'lang_q1',
            question: 'What is comprehensible input and why is it the fastest way to fluency?',
          ),
          SuggestedQuestionModel(
            id: 'lang_q2',
            question: 'How can you learn a language in 6 months using proven techniques?',
          ),
          SuggestedQuestionModel(
            id: 'lang_q3',
            question: 'Why do polyglots focus on speaking from day one?',
          ),
          SuggestedQuestionModel(
            id: 'lang_q4',
            question: 'What is spaced repetition and how does it make vocabulary stick?',
          ),
          SuggestedQuestionModel(
            id: 'lang_q5',
            question: 'How can immersion work even if you can\'t travel to the country?',
          ),
        ],
      ),
    ],
  ),
];
