const _staticHost = 'https://static-skillsyard.b-cdn.net/';

/// `coverImg` values from the catalog API are sometimes a full URL and
/// sometimes a bare relative path (no scheme). Bare paths are resolved
/// against the static asset host. Some carry the storage bucket's name as
/// their first folder, which the host answers with a 404, so that is dropped.
String resolveCourseImageUrl(String path) {
  if (path.isEmpty) return '';
  final isUrl = path.startsWith('http://') || path.startsWith('https://');
  if (isUrl && !path.startsWith(_staticHost)) return path;
  final file = isUrl ? path.substring(_staticHost.length) : path;
  const bucket = 'skills-yard-static/';
  return _staticHost + (file.startsWith(bucket) ? file.substring(bucket.length) : file);
}
