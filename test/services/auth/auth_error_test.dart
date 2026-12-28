import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:organista/services/auth/auth_error.dart';

void main() {
  test('network-request-failed maps to AuthErrorNetworkRequestFailed instead of an unknown error', () {
    final error = AuthError.from(FirebaseAuthException(code: 'network-request-failed'));

    expect(error, isA<AuthErrorNetworkRequestFailed>());
  });

  // ORGANISTA-7R: a sign-in on Wi-Fi at the edge of its range.
  test('a connection aborted mid-request, which Android reports as unknown, maps to a network error', () {
    final error = AuthError.from(
      FirebaseAuthException(
        code: 'unknown',
        message: 'An internal error has occurred. [ Software caused connection abort',
      ),
    );

    expect(error, isA<AuthErrorNetworkRequestFailed>());
  });

  test('any other unknown failure stays an unknown error', () {
    final error = AuthError.from(
      FirebaseAuthException(code: 'unknown', message: 'An internal error has occurred. [ CONFIGURATION_NOT_FOUND ]'),
    );

    expect(error, isA<AuthErrorUnknown>());
  });
}
