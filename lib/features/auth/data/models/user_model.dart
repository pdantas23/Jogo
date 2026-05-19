import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// DTO do usuário mapeado da tabela `profiles` no Supabase.
@JsonSerializable()
class UserModel {
  const UserModel({
    required this.id,
    required this.isAnonymous,
    required this.elo,
    required this.wins,
    required this.losses,
    required this.createdAt,
    this.username,
    this.email,
    this.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  final String id;

  @JsonKey(name: 'is_anonymous')
  final bool isAnonymous;

  final String? username;
  final String? email;

  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  final int elo;
  final int wins;
  final int losses;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
