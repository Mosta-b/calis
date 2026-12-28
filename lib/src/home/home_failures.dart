/// Failure types for the home dashboard feature.
sealed class HomeFailure implements Exception {
  const HomeFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class HomeLoadFailure extends HomeFailure {
  const HomeLoadFailure([super.message = 'Could not load the Today page.']);
}
