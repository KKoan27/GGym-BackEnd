import 'package:mongo_dart/mongo_dart.dart';
import 'package:server/Services/UserService.dart';
import 'package:server/Utilitys/Exceptions.dart';
import 'package:server/data/DAO/UserDAO.dart';
import 'package:test/test.dart';

class _FakeUserDAO extends UserDAO {
  _FakeUserDAO(this.tokenMap, {this.error})
    : super(Db('mongodb://localhost/test'));

  final Map<String, dynamic> tokenMap;
  final Exception? error;
  String? requestedUserId;
  int? requestedToken;

  @override
  Future<Map<String, dynamic>> recuperarToken(String userId, int token) async {
    requestedUserId = userId;
    requestedToken = token;
    if (error != null) throw error!;
    return tokenMap;
  }
}

void main() {
  group('UserService.validarTokenRecoveryPass', () {
    test('aceita um token correspondente ainda dentro da validade', () async {
      final dao = _FakeUserDAO({
        'expiresAt': DateTime.now().toUtc().add(const Duration(minutes: 5)),
      });
      final service = UserService(dao);

      final result = await service.validarTokenRecoveryPass(123456, 'user-123');

      expect(result, isTrue);
      expect(dao.requestedUserId, 'user-123');
      expect(dao.requestedToken, 123456);
    });

    test('rejeita um token expirado', () async {
      final dao = _FakeUserDAO({
        'expiresAt': DateTime.now().toUtc().subtract(
          const Duration(seconds: 1),
        ),
      });
      final service = UserService(dao);

      await expectLater(
        service.validarTokenRecoveryPass(123456, 'user-123'),
        throwsA(isA<ExpiredTokenException>()),
      );
    });

    test('propaga token inválido quando o DAO não o encontra', () async {
      final dao = _FakeUserDAO({}, error: InvalidTokenException());
      final service = UserService(dao);

      await expectLater(
        service.validarTokenRecoveryPass(123456, 'user-123'),
        throwsA(isA<InvalidTokenException>()),
      );
    });
  });
}
