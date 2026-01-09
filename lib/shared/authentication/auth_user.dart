import 'package:equatable/equatable.dart';

class AuthUser with EquatableMixin {
  const AuthUser({
    required this.id,
    required this.email,
    required this.imageUrl,
    required this.isAnonymous,
  });

  final String id;
  final String? email;
  final String? imageUrl;
  final bool isAnonymous;

  @override
  List<Object?> get props => [
        id,
        email,
        imageUrl,
        isAnonymous,
      ];
}
