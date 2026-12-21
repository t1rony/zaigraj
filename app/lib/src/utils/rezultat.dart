import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zaigraj/src/exceptions/reservation_exception.dart';

export 'package:zaigraj/src/services/storitev_prijave.dart';

sealed class Rezultat<T> {
  const Rezultat();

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

final class Success<T> extends Rezultat<T> {
  const Success(this.value);
  final T value;
}

extension SporociloUspeha on Success<Object?> {
  String sporociloZaUporabnika() {
    debugPrint('Value $value');
    return "Uspeh.";
  }
}

final class Failure<T> extends Rezultat<T> {
  const Failure(this.error, this.stackTrace);
  final Object error;
  final StackTrace stackTrace;
}

extension SporociloNeuspeha on Failure<Object?> {
  String sporociloZaUporabnika() {
    final trenutnaNapaka = error;
    if (trenutnaNapaka is FirebaseAuthException) {
      return switch (trenutnaNapaka.code) {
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
        _ => 'Prišlo je do napake (${trenutnaNapaka.code})',
      };
    }
    if (trenutnaNapaka is FirebaseException) {
      return switch (trenutnaNapaka.code) {
        'unavailable' => 'Ni povezave. Rezervacija ni bila oddana.',
        'deadline-exceeded' => 'Čas za izvedbo zahteve je potekel.',
        'permission-denied' => 'Za to dejanje nimate dovoljenja.',
        _ => 'Prišlo je do napake (${trenutnaNapaka.code}).',
      };
    }
    if (trenutnaNapaka is ReservationException) {
      return trenutnaNapaka.message;
    }

    return 'Prišlo je do nepričakovane napake.';
  }
}