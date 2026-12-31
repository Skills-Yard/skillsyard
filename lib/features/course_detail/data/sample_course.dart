import '../../../core/utils/course_image_url.dart';
import '../../home/models/course.dart';
import '../../my_learning/models/course_lesson.dart';
import '../models/remote_course_detail.dart';
import '../widgets/design/course_assets.dart';
import 'reviews_api.dart';

// Dummy data, for cards that have no course in the catalog behind them: the
// home page's "Course Title" cards. Courses from the catalog never use it.

const _title = 'Advance Program in Full Stack Web Development';

/// What a card without a course opens. It has no id, so it can't be bought or
/// saved, and no slug, which is how the course page knows to use this file.
const sampleCourse = Course(
  title: _title,
  instructor: 'SkillsYard Instructor',
  rating: 4.7,
  reviewCount: 9400,
  price: '₹1,899.00',
  priceAmount: 1899,
  mrp: 2999,
  image: 'assets/images/learning/python.jpg',
);

/// The coupon its checkout page offers.
const sampleCoupon = (code: 'SKILLS10', percent: 10);

final sampleCourseDetail = RemoteCourseDetail(
  id: '',
  title: _title,
  slug: '',
  description:
      'Become a professional full-stack developer by mastering frontend and backend '
      'technologies, including HTML, CSS, JavaScript, React, Node.js, Express.js, and MongoDB.',
  coverImg: '',
  level: 'ADVANCED',
  duration: 12,
  priceAmount: 1899,
  learnings: const [
    'Responsive and accessible website development',
    'Building dynamic and interactive user interfaces with React',
    'Creating scalable RESTful APIs with Node.js and Express.js',
    'Database management with MongoDB and Mongoose',
    'Implementing secure user authentication and deployment strategies',
  ],
  instructorNames: const [],
  coverVideo: resolveCourseImageUrl(
    'public/course/advance_program_in_fullstack_web_development/header-video.mp4',
  ),
  tools: const [
    CourseTool(name: 'HTML5', image: CourseAssets.toolHtml),
    CourseTool(name: 'CSS3', image: CourseAssets.toolCss),
    CourseTool(name: 'JavaScript', image: CourseAssets.toolJavaScript),
    CourseTool(name: 'React', image: CourseAssets.toolReact),
    CourseTool(name: 'Node.js', image: CourseAssets.toolNode),
    CourseTool(name: 'Express.js', image: CourseAssets.toolExpress),
  ],
  milestones: [
    _milestone('Frontend Foundations (HTML, CSS, JavaScript)', {
      'HTML Fundamentals': [
        'Introduction to HTML',
        'Working with Tags and Attributes',
        'Multimedia and Forms',
        'Quiz: HTML Basics',
      ],
      'CSS for Styling': [
        'CSS Syntax and Selectors',
        'The CSS Box Model',
        'Flexbox and CSS Grid',
        'Responsive Design',
      ],
      'JavaScript Fundamentals': [
        'Variables, Data Types, and Operators',
        'Functions and Control Flow',
        'DOM Manipulation',
        'Asynchronous JavaScript',
      ],
    }),
    _milestone('Modern Frontend Development (React)', {
      'Introduction to React': [
        'What is React and JSX?',
        'Components and Props',
        'State and Events',
      ],
      'Advanced React Concepts': [
        'Hooks and Context API',
        'Routing with React Router',
        'Performance Optimization',
      ],
      'React Final Project': ['E-Commerce UI Project'],
    }),
    _milestone('Backend Fundamentals (Node.js & Express)', {
      'Node.js Essentials': [
        'Introduction to Node.js',
        'Package Management with npm',
        'Building a Simple Server',
      ],
      'Express.js & RESTful APIs': [
        'Introduction to Express.js',
        'Building RESTful APIs',
        'Testing APIs with Postman',
        'Quiz: REST APIs',
      ],
    }),
    _milestone('Databases, Authentication & Deployment', {
      'Database with MongoDB': [
        'Introduction to MongoDB',
        'Mongoose ORM and CRUD Operations',
        'Connecting to Express',
      ],
      'Authentication & Security': [
        'Authentication Methods',
        'Secure Password Storage',
        'Error Handling and Debugging',
      ],
      'Deployment': ['Deployment with Render', 'Environment Variables'],
    }),
    _milestone('Advanced Topics & Final Project', {
      'Introduction to TypeScript': ['What is TypeScript?', 'Core Concepts'],
      'Full Stack Final Project': ['Social Media Platform'],
    }),
  ],
);

/// Module titles to their lessons. A lesson called "Quiz: …" is a quiz, any
/// other a video.
CourseMilestone _milestone(String title, Map<String, List<String>> modules) => CourseMilestone(
  id: title,
  title: title,
  description: '',
  modules: [
    for (final MapEntry(key: module, value: lessons) in modules.entries)
      CourseModule(
        id: module,
        title: module,
        description: '',
        lessons: [
          for (final lesson in lessons)
            CourseLesson(
              id: lesson,
              title: lesson,
              description: '',
              type: lesson.startsWith('Quiz: ') ? LessonType.quiz : LessonType.video,
              isLocked: true,
              isCompleted: false,
              isFree: false,
              estimatedTime: 0,
            ),
        ],
      ),
  ],
);

/// Made-up students. Never shown on a real course's page.
const sampleReviews = [
  StudentReview(
    name: 'Aarav Mehta',
    text: 'The course was structured and practical. I built my first portfolio site in weeks!',
    courseTitle: _title,
  ),
  StudentReview(
    name: 'Diya Kapoor',
    text: 'The best part was the live projects. I always had support when I needed it.',
    courseTitle: _title,
  ),
  StudentReview(
    name: 'Kabir Nair',
    text: 'Clear lessons and quick doubt solving. React finally made sense to me.',
    courseTitle: _title,
  ),
  StudentReview(
    name: 'Meera Joshi',
    text: 'Going from HTML to a full app step by step gave me a lot of confidence.',
    courseTitle: _title,
  ),
  StudentReview(
    name: 'Rohan Das',
    text: 'The code reviews taught me how to write cleaner code, just like in a real team.',
    courseTitle: _title,
  ),
  StudentReview(
    name: 'Sara Khan',
    text: 'Mock interviews and resume help made me feel ready to apply for jobs.',
    courseTitle: _title,
  ),
];
