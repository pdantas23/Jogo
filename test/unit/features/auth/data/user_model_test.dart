import 'package:flutter_test/flutter_test.dart';
import 'package:quoridor/features/auth/data/models/user_model.dart';

import '../fixtures.dart';

void main() {
  group('UserModel', () {
    group('fromJson', () {
      test('desserializa JSON com snake_case corretamente', () {
        final json = <String, dynamic>{
          'id': 'user-123',
          'is_anonymous': true,
          'elo': 1000,
          'wins': 0,
          'losses': 0,
          'created_at': '2024-01-01T00:00:00.000',
          'username': null,
          'email': null,
          'avatar_url': null,
        };

        final model = UserModel.fromJson(json);

        expect(model.id, 'user-123');
        expect(model.isAnonymous, true);
        expect(model.elo, 1000);
        expect(model.wins, 0);
        expect(model.losses, 0);
        expect(model.username, isNull);
        expect(model.email, isNull);
        expect(model.avatarUrl, isNull);
      });

      test('desserializa campos opcionais quando presentes', () {
        final json = <String, dynamic>{
          'id': 'user-456',
          'is_anonymous': false,
          'elo': 1200,
          'wins': 5,
          'losses': 3,
          'created_at': '2024-01-01T00:00:00.000',
          'username': 'testuser',
          'email': 'test@example.com',
          'avatar_url': 'https://example.com/avatar.jpg',
        };

        final model = UserModel.fromJson(json);

        expect(model.username, 'testuser');
        expect(model.email, 'test@example.com');
        expect(model.avatarUrl, 'https://example.com/avatar.jpg');
        expect(model.isAnonymous, false);
      });
    });

    group('toJson', () {
      test('serializa para snake_case corretamente', () {
        final json = tUserModel.toJson();

        expect(json['id'], tUserModel.id);
        expect(json['is_anonymous'], tUserModel.isAnonymous);
        expect(json['elo'], tUserModel.elo);
        expect(json.containsKey('avatar_url'), true);
        expect(json.containsKey('created_at'), true);
      });

      test('fromJson(toJson(model)) preserva todos os campos', () {
        final json = tRegisteredUserModel.toJson();
        final decoded = UserModel.fromJson(json);

        expect(decoded.id, tRegisteredUserModel.id);
        expect(decoded.isAnonymous, tRegisteredUserModel.isAnonymous);
        expect(decoded.username, tRegisteredUserModel.username);
        expect(decoded.email, tRegisteredUserModel.email);
        expect(decoded.elo, tRegisteredUserModel.elo);
      });
    });
  });
}
