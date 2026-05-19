import 'package:flutter_test/flutter_test.dart';

import '../fixtures.dart';

void main() {
  group('UserEntity', () {
    group('canPlayRanked', () {
      test('é false para usuário anônimo', () {
        expect(tUserEntity.canPlayRanked, false);
      });

      test('é true para usuário registrado', () {
        expect(tRegisteredUserEntity.canPlayRanked, true);
      });
    });

    group('canPlayCasual', () {
      test('é true para usuário anônimo', () {
        expect(tUserEntity.canPlayCasual, true);
      });

      test('é true para usuário registrado', () {
        expect(tRegisteredUserEntity.canPlayCasual, true);
      });
    });

    group('canPlayOffline', () {
      test('é true para qualquer usuário', () {
        expect(tUserEntity.canPlayOffline, true);
        expect(tRegisteredUserEntity.canPlayOffline, true);
      });
    });
  });
}
