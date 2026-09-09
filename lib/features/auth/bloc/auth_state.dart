import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  const AuthState({this.unlocked = false, this.busy = false, this.error});

  final bool unlocked;

  /// A sign-in / password change is in flight.
  final bool busy;
  final String? error;

  AuthState copyWith({
    bool? unlocked,
    bool? busy,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      unlocked: unlocked ?? this.unlocked,
      busy: busy ?? this.busy,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [unlocked, busy, error];
}
