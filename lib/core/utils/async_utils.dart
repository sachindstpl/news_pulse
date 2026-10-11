import 'dart:async';

class AsyncUtils {
  const AsyncUtils._();

  static Future<T> withTimeout<T>(
    Future<T> future, {
    Duration timeout = const Duration(seconds: 10),
  }) {
    return future.timeout(
      timeout,
      onTimeout: () {
        throw TimeoutException('The Operation took too long');
      },
    );
  }
}
