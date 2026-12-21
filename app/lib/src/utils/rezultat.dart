import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/exceptions/reservation_exception.dart';

export 'package:zaigraj/src/services/auth_service.dart';

sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(Object error, StackTrace stackTrace) onFailure,
    required R Function(T value) onSuccess,
  }) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      Failure(:final error, :final stackTrace) => onFailure(error, stackTrace),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

extension SuccessUiMessage on Success<Object?> {
  String toUserMessage() {
    debugPrint('Value $value');
    return "Uspeh.";
  }
}

final class Failure<T> extends Result<T> {
  const Failure(this.error, this.stackTrace);
  final Object error;
  final StackTrace stackTrace;
}

extension FailureUiMessage on Failure<Object?> {
  String toUserMessage() {
    final currentError = error;
    if (currentError is FirebaseAuthException) {
      return switch (currentError.code) {
        'email-already-in-use' => 'Račun s tem e-poštnim naslovom že obstaja',
        'invalid-email' => 'Neveljaven e-poštni naslov',
        'weak-password' => 'Geslo je prešibko',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Napačen e-poštni naslov ali geslo',
        'network-request-failed' => 'Napaka omrežne povezave',
        'permission-denied' => 'Dostop do podatkovne baze je zavrnjen',
        'incomplete-registration' =>
          'Registracija ni dokončana. Račun morda že obstaja.',
        _ => 'Prišlo je do napake (${currentError.code})',
      };
    }
    if (currentError is FirebaseException) {
      return switch (currentError.code) {
        'unavailable' =>
        'Ni povezave. Rezervacija ni bila oddana.',
        'deadline-exceeded' =>
        'Čas za izvedbo zahteve je potekel.',
        'permission-denied' =>
        'Za to dejanje nimate dovoljenja.',
        _ => 'Prišlo je do napake (${currentError.code}).',
      };
    }
    if (currentError is ReservationException) {
      return currentError.message;
    }

    return 'Prišlo je do nepričakovane napake.';
  }
}
