/// One page of the "Course Features" card.
class CourseFeature {
  const CourseFeature({required this.title, required this.description, required this.points});

  final String title;
  final String description;
  final List<String> points;
}

/// The parts of a course page the API has no fields for. skillsyard.com keeps
/// them in its own code too: this is its wording, per course.
class CourseShowcase {
  const CourseShowcase({this.features = const [], this.projects = const []});

  final List<CourseFeature> features;
  final List<String> projects;

  /// Empty for a course not listed here; its page leaves those sections out.
  /// The sample course, which has no slug, borrows the full-stack one's.
  static CourseShowcase of(String? slug) =>
      _bySlug[slug ?? 'advance_program_in_fullstack_web_development'] ?? const CourseShowcase();
}

const _bySlug = {
  'advance_program_in_fullstack_web_development': CourseShowcase(
    features: _web,
    projects: [
      'E-commerce Website',
      'Social Media Platform',
      'Real-time Chat Application',
      'Online Learning Platform',
      'Task Management Tool',
      'Portfolio and Blog Site',
    ],
  ),
  'advance_certification_in_frontend_web_development': CourseShowcase(
    features: _web,
    projects: [
      'Portfolio Website',
      'E-commerce Website',
      'Music Streaming Platform',
      'Video Streaming Website',
      'Ride Booking Website',
      'Gaming Portal',
    ],
  ),
  'advance_certification_in_backend_web_development': CourseShowcase(
    features: _web,
    projects: [
      'URL Shortener',
      'File Upload Service',
      'User Authentication API',
      'Social Media API',
      'E-commerce Backend',
      'Chat Application Backend',
    ],
  ),
  'advance_certification_in_advance_excel': CourseShowcase(
    features: _data,
    projects: [
      'Advanced Formulas',
      'Data Analysis',
      'Power Query',
      'Advanced Charts',
      'VBA Automation',
      'Power Pivot',
    ],
  ),
  'advance_certification_in_power_bi': CourseShowcase(
    features: _data,
    projects: [
      'Data Transformation',
      'Data Modeling',
      'DAX Mastery',
      'Advanced Visualization',
      'Power BI Deployment',
      'SQL Integration',
    ],
  ),
  'advance_certification_in_python_for_data_science': CourseShowcase(
    features: _data,
    projects: [
      'Data Automation',
      'Data Integration',
      'NumPy Computing',
      'Statistical Computing',
      'Interactive Visuals',
      'Unsupervised Learning',
    ],
  ),
  'advance_certification_in_sql': CourseShowcase(
    features: _data,
    projects: [
      'Advanced Querying',
      'Window Functions',
      'Query Optimisation',
      'Triggers and Automation',
      'SQL Integration',
      'Analytical Functions',
    ],
  ),
  'advance_program_in_data_analytics': CourseShowcase(
    features: _data,
    projects: [
      'Cluster Analysis',
      'Diagnostic Analysis',
      'Exploratory Data Analysis',
      'Geospatial Analysis',
      'Prescriptive Analysis',
      'Generative Analysis',
    ],
  ),
  'advance_program_in_data_science': CourseShowcase(
    features: _data,
    projects: [
      'Statistical Modeling',
      'Machine Learning',
      'Deep Learning',
      'Natural Language Processing',
      'Big Data',
      'Time Series',
    ],
  ),
  'advance_program_in_machine_learning': CourseShowcase(
    features: _data,
    projects: [
      'MLOps',
      'Unsupervised Learning',
      'Deep Learning',
      'Computer Vision',
      'NLP',
      'Reinforcement Learning',
    ],
  ),
  'advance_certification_in_digital_marketing': CourseShowcase(
    features: _marketing,
    projects: [
      'Digital Marketing Campaign',
      'Affiliate Marketing',
      'WordPress Website',
      'Social Media Marketing',
      'Social Media Optimization',
    ],
  ),
  'advance_certification_in_ecommerce_marketing': CourseShowcase(
    features: _marketing,
    projects: ['E-commerce', 'Research', 'Store Setup', 'Listing', 'Payment', 'Marketplace'],
  ),
  'advance_certification_in_seo_specialist': CourseShowcase(
    features: _marketing,
    projects: [
      'SEO Fundamentals',
      'Keyword Research',
      'On-Page SEO',
      'Off-Page SEO',
      'Technical SEO',
      'SEO Audit & Reporting',
    ],
  ),
  'advance_certification_in_c': CourseShowcase(
    features: _programming,
    projects: [
      'Core C Syntax',
      'Pointers & Memory',
      'Advanced Functions',
      'Structures & Unions',
      'Data Structures',
      'File I/O & Streams',
    ],
  ),
  'advance_certification_in_c_plus_plus': CourseShowcase(
    features: _programming,
    projects: [
      'Core Syntax',
      'OOP & STL',
      'Memory Management',
      'Data Structures',
      'Real Projects',
      'System & Files',
    ],
  ),
  'advance_certification_in_java': CourseShowcase(
    features: _programming,
    projects: [
      'Java Basics',
      'Control Flow',
      'Methods',
      'OOP Concepts',
      'Exception Handling',
      'Collections',
    ],
  ),
  'advance_certification_in_python': CourseShowcase(
    features: _programming,
    projects: [
      'Python Data Types',
      'Type Conversion',
      'Lists & Tuples',
      'Dictionaries & Sets',
      'Strings',
      'Functions & Modular Code',
    ],
  ),
  'advance_certification_in_data_structures_algorithms': CourseShowcase(features: _dsa),
  'advance_certification_in_game_development': CourseShowcase(
    features: _game,
    projects: _gameProjects,
  ),
  'advance_program_in_game_development': CourseShowcase(features: _game, projects: _gameProjects),
  'diploma_in_full_stack_game_development': CourseShowcase(
    features: _game,
    projects: _gameProjects,
  ),
};

const _gameProjects = [
  '2D Platformer Game',
  'Endless Runner',
  'FPS Shooter',
  'Multiplayer Game',
  'Puzzle Game',
  'Racing Game',
];

const _web = [
  CourseFeature(
    title: 'Build Real Products',
    description:
        "You won't just write practice code — you'll ship real projects. From personal portfolios to full-stack web apps, every project in this program is production-worthy.",
    points: [
      'Build and deploy full-stack applications used by real users.',
      'Work with modern stacks: React, Next.js, Node.js, and MongoDB.',
      'Add live projects to your GitHub and portfolio from day one.',
    ],
  ),
  CourseFeature(
    title: 'Frontend to Backend Mastery',
    description:
        "This isn't a frontend-only course. You'll master the complete stack — from pixel-perfect UIs to scalable REST APIs and database design.",
    points: [
      'Learn HTML, CSS, JavaScript, and React for the frontend.',
      'Build REST APIs with Node.js, Express, and NestJS.',
      'Design and query databases with MongoDB and SQL.',
    ],
  ),
  CourseFeature(
    title: 'Code Review Culture',
    description:
        'Every week, your code gets reviewed — just like in a real dev team. Learn to write clean, maintainable code that other developers can understand and build on.',
    points: [
      'Receive line-by-line feedback on your code quality.',
      'Learn Git workflows, PRs, and collaboration best practices.',
      'Develop the habit of writing readable, well-structured code.',
    ],
  ),
  CourseFeature(
    title: 'Job-Ready in 6 Months',
    description:
        "Our intensive placement prep ensures you're interview-ready with a strong portfolio, sharp DSA skills, and the confidence to crack technical rounds.",
    points: [
      'Solve 100+ DSA problems with guided walkthroughs.',
      'Practice system design fundamentals for senior roles.',
      'Mock interviews with ex-FAANG and top product company engineers.',
    ],
  ),
];

const _data = [
  CourseFeature(
    title: 'Hands-on Data Projects',
    description:
        'Work on real-world datasets using industry tools like Power BI, Python, SQL, and Excel. Build end-to-end data pipelines and dashboards that solve actual business problems.',
    points: [
      'Analyze real datasets from domains like finance, healthcare, and e-commerce.',
      'Build interactive dashboards and visual reports for decision-making.',
      'Present your findings to simulated stakeholder scenarios.',
    ],
  ),
  CourseFeature(
    title: 'Tool-First Curriculum',
    description:
        'We teach you the exact tools data analysts and scientists use every day — not just theory. From Power BI to Python Pandas, you graduate job-ready.',
    points: [
      'Master Power BI, SQL, Python, and Excel in one program.',
      'Learn DAX formulas, pivot tables, and advanced data modeling.',
      'Get certified in the tools employers actively look for.',
    ],
  ),
  CourseFeature(
    title: 'Industry Mentorship',
    description:
        'Learn directly from data professionals who work in top analytics firms, startups, and MNCs. Get personalized guidance on your projects and career path.',
    points: [
      'Access 1-on-1 mentorship sessions with working data professionals.',
      'Get code reviews and project feedback from industry experts.',
      'Receive career advice tailored to the data science job market.',
    ],
  ),
  CourseFeature(
    title: 'Placement Acceleration',
    description:
        'Our placement support program is built specifically for data roles — covering resume building, LinkedIn optimization, and mock interviews for analytics positions.',
    points: [
      'Data-analyst-specific resume templates reviewed by hiring managers.',
      'Mock technical interviews covering SQL, Python, and case studies.',
      'Direct referrals to companies actively hiring data analysts.',
    ],
  ),
];

const _marketing = [
  CourseFeature(
    title: 'Cohort-Based Learning',
    description:
        "Our digital marketing course follows a cohort-based learning model, so you're never alone. Join a dynamic group that grows and learns together. Collaborate on hands-on projects and solve real challenges.",
    points: [
      'Participate in interactive projects with your cohort, building real-world expertise.',
      'Leverage insights from diverse experiences and backgrounds within the group.',
      'Inspire and support each other to reach your career goals faster.',
    ],
  ),
  CourseFeature(
    title: 'On-the-go Data Capsules',
    description:
        "If you're busy, our digital marketing training includes on-the-go learning capsules—short, impactful video lessons and resources you can access anytime, anywhere.",
    points: [
      'Learn flexibly at your own pace with practical, bite-sized lessons.',
      'Apply your skills immediately to your own projects or work.',
      'Keep up with the latest marketing trends wherever you are.',
    ],
  ),
  CourseFeature(
    title: 'Peer-to-Peer Learning',
    description:
        "Be part of a truly collaborative environment. You'll engage with like-minded learners who are as passionate as you are about mastering digital marketing.",
    points: [
      'Share ideas, experiences, and unique perspectives that expand your understanding.',
      "Challenge each other's viewpoints, leading to richer insights and new strategies.",
      'Build lasting connections and networks that help you in your career journey.',
    ],
  ),
  CourseFeature(
    title: 'Last Mile Prep',
    description:
        'Get ready for success with our intensive 7-day Last Mile Prep. This final step is designed to help you transition seamlessly into the workforce.',
    points: [
      'Gain practical tips and feedback to ace interviews and secure roles.',
      'Connect with hiring managers and get valuable referrals and job leads.',
      'Boost your confidence and presentation skills with focused coaching.',
    ],
  ),
];

const _programming = [
  CourseFeature(
    title: 'Language Fundamentals First',
    description:
        'We build your programming foundation the right way — starting with core concepts like variables, loops, functions, and OOP before moving to advanced topics.',
    points: [
      'Understand data types, control flow, and memory management.',
      'Write clean, modular code using object-oriented principles.',
      'Transition from beginner to confident programmer systematically.',
    ],
  ),
  CourseFeature(
    title: 'Problem-Solving Mindset',
    description:
        "Programming isn't about memorizing syntax — it's about thinking logically. We train you to break down any problem into code step by step.",
    points: [
      'Solve 200+ problems across easy, medium, and hard difficulty.',
      'Learn structured approaches: brute force → optimize → refactor.',
      'Build the mental models that experienced programmers use daily.',
    ],
  ),
  CourseFeature(
    title: 'Applied Mini Projects',
    description:
        "Every concept you learn gets applied in a mini project immediately. By the end, you'll have a portfolio of 15+ small programs demonstrating your skills.",
    points: [
      'Build CLI tools, calculators, games, and automation scripts.',
      'Apply OOP concepts in real, working applications.',
      'Showcase your learning journey on GitHub with commit history.',
    ],
  ),
  CourseFeature(
    title: 'Interview Preparation',
    description:
        'Land your first tech job with our focused programming interview prep — covering everything from whiteboard challenges to take-home assignments.',
    points: [
      'Practice coding challenges on platforms like LeetCode and HackerRank.',
      'Simulate real technical interview conditions with timed rounds.',
      'Get resume help tailored to junior programmer and SDE-1 roles.',
    ],
  ),
];

const _dsa = [
  CourseFeature(
    title: 'Structured Problem Solving',
    description:
        'Our DSA curriculum follows a topic-by-topic structure — Arrays → LinkedLists → Trees → Graphs — ensuring you never skip a foundational concept.',
    points: [
      'Cover 15+ data structures with visual explanations and code.',
      'Solve 300+ curated problems mapped to real interview patterns.',
      'Track your progress with a structured weekly roadmap.',
    ],
  ),
  CourseFeature(
    title: 'Pattern Recognition Training',
    description:
        'Stop memorizing solutions. We teach you the 20 core problem patterns that cover 80% of all interview questions — sliding window, two-pointer, BFS/DFS, DP, and more.',
    points: [
      'Identify which pattern applies to any new problem in seconds.',
      'Practice 15+ problems per pattern until recognition becomes instinct.',
      "Build a mental library that helps you in any company's interview.",
    ],
  ),
  CourseFeature(
    title: 'Live Contest Practice',
    description:
        'Weekly competitive programming contests keep you sharp. Compete with peers, get ranked, and simulate real interview pressure in a safe environment.',
    points: [
      'Participate in timed weekly contests with leaderboard rankings.',
      'Review editorial solutions after each contest to fill gaps.',
      'Build the speed and accuracy needed for OA rounds at top companies.',
    ],
  ),
  CourseFeature(
    title: 'FAANG-Focused Interview Prep',
    description:
        'Our final phase is entirely dedicated to cracking top tech companies — covering system design basics, behavioral rounds, and mock interviews with real engineers.',
    points: [
      'Simulate Google, Amazon, and Microsoft-style technical interviews.',
      "Get personalized feedback from mentors who've been through FAANG hiring.",
      'Review your weakest topics with targeted revision sessions.',
    ],
  ),
];

const _game = [
  CourseFeature(
    title: 'Unity from Zero to Hero',
    description:
        "Start with zero game dev experience and end with shipped games. We cover Unity's full ecosystem — scripting, physics, UI, animation, lighting, and deployment.",
    points: [
      'Learn C# scripting from scratch within a game development context.',
      "Build 2D and 3D games using Unity's core systems.",
      'Deploy your games to PC, Android, and WebGL platforms.',
    ],
  ),
  CourseFeature(
    title: 'Game Design Thinking',
    description:
        "Code alone doesn't make a great game — design does. We teach you game design principles: player psychology, level design, feedback loops, and fun mechanics.",
    points: [
      'Design core game loops that keep players engaged.',
      'Prototype and playtest your game ideas rapidly.',
      'Learn from breakdowns of successful indie and AAA games.',
    ],
  ),
  CourseFeature(
    title: 'Art & Asset Pipeline',
    description:
        "You'll learn to source, create, and integrate game assets — from free asset store packs to basic Blender models — so your games look polished and professional.",
    points: [
      'Import and configure 2D sprites, 3D models, and animations.',
      "Work with Unity's URP for stunning visuals on any device.",
      'Understand the asset pipeline from Blender to Unity.',
    ],
  ),
  CourseFeature(
    title: 'Ship & Monetize',
    description:
        'A game in your head earns nothing. We guide you through the full release process — publishing on itch.io, Google Play, and Steam — plus basic monetization strategies.',
    points: [
      'Build and publish your final capstone game to a real platform.',
      'Implement ads, in-app purchases, or one-time payment models.',
      'Create a game developer portfolio that attracts studios and clients.',
    ],
  ),
];
