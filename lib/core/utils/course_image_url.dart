/// `coverImg` values from the catalog API are sometimes a full URL and
/// sometimes a bare relative path (no scheme). Bare paths are resolved
/// against the static asset host.
String resolveCourseImageUrl(String path) {
  if (path.isEmpty) return '';
  if (path.startsWith('http://') || path.startsWith('https://')) return path;
  return 'https://static-skillsyard.b-cdn.net/$path';
}
