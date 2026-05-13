import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  const AuthState({this.unlocked = false, this.error});

  final bool unlocked;
  final String? error;

  AuthState copyWith({bool? unlocked, String? error, bool clearError = false}) {
    return AuthState(
      unlocked: unlocked ?? this.unlocked,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [unlocked, error];
}
