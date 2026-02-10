import 'package:practae/shared/domain/models/personalize_data_model.dart';
import 'package:practae/shared/domain/models/suggested_question_model.dart';
import 'package:practae/shared/domain/models/suggested_topic_model.dart';

/// Data class for recommended agent template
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

/// Local list of recommended agents
const List<RecommendedAgentData> recommendedAgents = [
  // 1. Productivity Coach
  RecommendedAgentData(
    title: 'Productivity Coach',
    agentName: '@productivity_pro',
    summaryText:
        'Your personal productivity and time management coach. Helps you build better habits, manage tasks effectively, and achieve your goals.',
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
  ),
  // 2. Green Living & Sustainability
  RecommendedAgentData(
    title: 'Eco Living Guide',
    agentName: '@green_living',
    summaryText:
        'Your companion for sustainable living. Get tips on reducing your carbon footprint, eco-friendly products, and green lifestyle choices.',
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
  ),
  // 3. Fitness Buddy
  RecommendedAgentData(
    title: 'Fitness Buddy',
    agentName: '@fit_buddy',
    summaryText:
        'Your supportive fitness companion providing workout tips, nutrition advice, and motivation to stay active and healthy.',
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
  ),
  // 4. Tech News Digest
  RecommendedAgentData(
    title: 'Tech News Digest',
    agentName: '@tech_digest',
    summaryText:
        'Stay updated with the latest technology news, trends, and innovations. Get curated content on AI, gadgets, and software.',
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
  ),
  // 5. Mindfulness Guide
  RecommendedAgentData(
    title: 'Mindfulness Guide',
    agentName: '@mindful_moments',
    summaryText:
        'Your guide to mental wellness through mindfulness, meditation, and stress management techniques for a calmer life.',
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
  ),
  // 6. Personal Finance
  RecommendedAgentData(
    title: 'Money Mentor',
    agentName: '@money_mentor',
    summaryText:
        'Take control of your finances with budgeting tips, investing basics, and smart money management strategies.',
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
  ),
  // 7. Cooking & Recipes
  RecommendedAgentData(
    title: 'Home Chef',
    agentName: '@home_chef',
    summaryText:
        'Discover delicious recipes, cooking techniques, and meal prep ideas to become a confident home cook.',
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
  ),
  // 8. Travel Explorer
  RecommendedAgentData(
    title: 'Travel Explorer',
    agentName: '@travel_explorer',
    summaryText:
        'Get inspired for your next adventure with destination guides, travel tips, and budget-friendly trip ideas.',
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
  ),
  // 9. Career Growth
  RecommendedAgentData(
    title: 'Career Coach',
    agentName: '@career_growth',
    summaryText:
        'Advance your career with job search strategies, interview tips, and professional development guidance.',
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
  ),
  RecommendedAgentData(
    title: 'Startup Mentor',
    agentName: '@startup_mentor',
    summaryText:
        'Build your business with startup advice, marketing strategies, and entrepreneurial inspiration.',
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
  ),
  // 10. Parenting Tips
  RecommendedAgentData(
    title: 'Parenting Partner',
    agentName: '@parent_tips',
    summaryText:
        'Navigate parenthood with confidence. Get practical advice on child development, education, and family life.',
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
  ),
  // 11. Book Club
  RecommendedAgentData(
    title: 'Book Worm',
    agentName: '@book_club',
    summaryText:
        'Discover your next great read with book recommendations, reviews, and reading challenges across all genres.',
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
  ),
  // 12. Music Discovery
  RecommendedAgentData(
    title: 'Music Scout',
    agentName: '@music_scout',
    summaryText:
        'Expand your musical horizons with new artist discoveries, playlist ideas, and the latest music news.',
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
  ),
  // 13. Movie & TV Guide
  RecommendedAgentData(
    title: 'Screen Time',
    agentName: '@screen_time',
    summaryText:
        'Never miss a great show with movie recommendations, TV reviews, and streaming picks tailored to your taste.',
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
  ),
  // 14. Gaming Hub
  RecommendedAgentData(
    title: 'Gaming Hub',
    agentName: '@gaming_hub',
    summaryText:
        'Level up your gaming with reviews, tips, and news about the latest games across all platforms.',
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
  ),
  // 15. DIY & Crafts
  RecommendedAgentData(
    title: 'DIY Creator',
    agentName: '@diy_creator',
    summaryText:
        'Get creative with DIY projects, craft ideas, and home improvement tips for makers of all skill levels.',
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
  ),
  // 16. Pet Care
  RecommendedAgentData(
    title: 'Pet Parent',
    agentName: '@pet_parent',
    summaryText:
        'Everything you need for happy, healthy pets. Get care tips, training advice, and product recommendations.',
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
  ),
  // 17. Fashion & Style
  RecommendedAgentData(
    title: 'Style Guide',
    agentName: '@style_guide',
    summaryText:
        'Elevate your wardrobe with fashion tips, trend updates, and styling advice for every occasion.',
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
  ),
  // 18. Beauty & Skincare
  RecommendedAgentData(
    title: 'Beauty Insider',
    agentName: '@beauty_insider',
    summaryText:
        'Glow up with skincare routines, makeup tutorials, and beauty product reviews tailored to you.',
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
  ),
  // 19. Sports Fan
  RecommendedAgentData(
    title: 'Sports Central',
    agentName: '@sports_central',
    summaryText:
        'Stay on top of the game with scores, news, and analysis from your favorite sports and teams.',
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
  ),
  // 20. Photography
  RecommendedAgentData(
    title: 'Photo Pro',
    agentName: '@photo_pro',
    summaryText:
        'Capture better photos with tips on composition, editing, and gear for photographers of all levels.',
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
  ),
  // 21. Home & Interior
  RecommendedAgentData(
    title: 'Home Stylist',
    agentName: '@home_stylist',
    summaryText:
        'Transform your living space with interior design ideas, organization tips, and home decor inspiration.',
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
  ),
  // 22. Relationship Advice
  RecommendedAgentData(
    title: 'Heart Talk',
    agentName: '@heart_talk',
    summaryText:
        'Navigate relationships with thoughtful advice on communication, dating, and building meaningful connections.',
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
  ),
  // 23. Science & Discovery
  RecommendedAgentData(
    title: 'Science Daily',
    agentName: '@science_daily',
    summaryText:
        'Explore the wonders of science with fascinating discoveries, research news, and explanations of our world.',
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
  ),
  // 24. Language Learning
  RecommendedAgentData(
    title: 'Language Buddy',
    agentName: '@language_buddy',
    summaryText:
        'Learn new languages with tips, vocabulary, and cultural insights to help you communicate worldwide.',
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
  ),

  // 25. Entrepreneurship
];
