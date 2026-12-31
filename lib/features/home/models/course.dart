import '../../../core/utils/course_image_url.dart';
import '../../../core/utils/number_format.dart';
import '../../search/models/search_course_result.dart';
import 'remote_course_summary.dart';

class Course {
  const Course({
    required this.title,
    required this.instructor,
    required this.rating,
    required this.reviewCount,
    this.price = '',
    this.priceAmount,
    this.mrp,
    this.image = '',
    this.bestseller = false,
    this.slug,
    this.id,
  });

  /// Builds a card-displayable [Course] from a catalog summary — the
  /// summary API returns title/image/slug/category/price, so only the
  /// fields it doesn't provide (instructor, rating, reviews) fall back to
  /// static placeholders.
  factory Course.fromRemoteSummary(RemoteCourseSummary summary) {
    return Course(
      title: summary.title,
      instructor: 'SkillsYard Instructor',
      rating: 4.7,
      reviewCount: 1200,
      price: summary.priceAmount != null ? '₹${formatThousands(summary.priceAmount!)}.00' : '',
      priceAmount: summary.priceAmount,
      image: resolveCourseImageUrl(summary.coverImg),
      slug: summary.slug,
      id: summary.id,
    );
  }

  /// Builds a card-displayable [Course] from a search result — unlike the
  /// catalog summary, search results carry real rating/price/instructor
  /// data, so only fields still genuinely absent fall back to placeholders.
  factory Course.fromSearchResult(SearchCourseResult result) {
    return Course(
      title: result.title,
      instructor: result.instructorNames.isNotEmpty
          ? result.instructorNames.first
          : 'SkillsYard Instructor',
      rating: result.rating,
      reviewCount: result.reviewCount,
      price: result.priceAmount != null ? '₹${formatThousands(result.priceAmount!)}.00' : '',
      priceAmount: result.priceAmount,
      image: resolveCourseImageUrl(result.coverImg),
      slug: result.slug,
      id: result.id,
    );
  }

  final String title;
  final String instructor;
  final double rating;
  final int reviewCount;

  /// Empty when no real price is known yet — display code should skip the
  /// price row rather than show a placeholder amount.
  final String price;

  /// The raw pre-tax price in rupees, when known — lets display code
  /// compute a GST breakdown exactly instead of parsing [price] back out
  /// of its formatted string.
  final int? priceAmount;

  /// The price before a reduction, shown struck through. The API has none, so
  /// only the sample course sets it.
  final int? mrp;
  final String image;
  final bool bestseller;

  /// Present only for courses backed by the real catalog — [CourseDetailScreen]
  /// uses it to fetch full details via `getCourseBySlug`. Null for the still
  /// fully-static "Students also bought" / instructor course-list filler.
  final String? slug;

  /// The catalog `_id` — required to buy the course. Null for the same
  /// fully-static filler courses that also lack a [slug].
  final String? id;
}

const List<Course> designCourses = [
  Course(
    title: 'UI/UX Design Essentials',
    instructor: 'Ava Bennett',
    rating: 4.7,
    reviewCount: 4837,
    price: '₹3,999.00',
    bestseller: true,
  ),
  Course(
    title: '3D Modeling for Beginners',
    instructor: 'Leo Martins',
    rating: 4.7,
    reviewCount: 2665,
    price: '₹799.00',
    bestseller: true,
  ),
  Course(
    title: 'Design Systems in Figma',
    instructor: 'Nora Fields',
    rating: 4.8,
    reviewCount: 5312,
    price: '₹2,499.00',
    bestseller: true,
  ),
  Course(
    title: 'Typography Fundamentals',
    instructor: 'Marcus Lee',
    rating: 4.5,
    reviewCount: 1890,
    price: '₹1,299.00',
  ),
  Course(
    title: 'Motion Graphics Bootcamp',
    instructor: 'Ines Okafor',
    rating: 4.6,
    reviewCount: 3021,
    price: '₹2,999.00',
  ),
];

const List<Course> businessCourses = [
  Course(
    title: 'Career Growth Foundations',
    instructor: 'Priya Nair',
    rating: 4.6,
    reviewCount: 1204,
    price: '₹499.00',
  ),
  Course(
    title: 'Agentic Coding with AI',
    instructor: 'Sam Carter',
    rating: 4.9,
    reviewCount: 3210,
    price: '₹1,999.00',
    bestseller: true,
  ),
  Course(
    title: 'Negotiation Skills for Managers',
    instructor: 'Elena Ruiz',
    rating: 4.5,
    reviewCount: 987,
    price: '₹899.00',
  ),
  Course(
    title: 'Financial Modeling Basics',
    instructor: 'Rohan Kapoor',
    rating: 4.7,
    reviewCount: 2245,
    price: '₹1,499.00',
    bestseller: true,
  ),
  Course(
    title: 'Public Speaking Mastery',
    instructor: 'Grace Oduya',
    rating: 4.8,
    reviewCount: 4102,
    price: '₹999.00',
  ),
];
