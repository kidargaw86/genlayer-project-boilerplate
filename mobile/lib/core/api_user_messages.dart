/// Maps common API [message] values to user-facing copy.
String userFacingApiMessage(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) {
    return 'Something went wrong. Please try again.';
  }
  final lower = t.toLowerCase();
  if (lower == 'unauthenticated' ||
      lower.contains('unauthenticated')) {
    return 'Your session expired or you are not signed in. '
        'Please sign out and sign in again.';
  }
  return t;
}
