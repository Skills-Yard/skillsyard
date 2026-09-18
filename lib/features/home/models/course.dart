class Course {
  const Course({
    required this.title,
    required this.instructor,
    required this.rating,
    required this.reviewCount,
    required this.price,
    this.image = '',
    this.bestseller = false,
  });

  final String title;
  final String instructor;
  final double rating;
  final int reviewCount;
  final String price;
  final String image;
  final bool bestseller;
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
];
