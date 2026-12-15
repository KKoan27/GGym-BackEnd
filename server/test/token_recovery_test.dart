import 'package:mongo_dart/mongo_dart.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:server/Models/UserModel.dart';
import 'package:server/Services/UserService.dart';
import 'package:server/Utilitys/Exceptions.dart';
import 'package:server/data/DAO/UserDAO.dart';
import 'package:test/test.dart';

class _FakeUserDAO extends UserDAO {
  _FakeUserDAO(this.tokenMap, {this.error})
    : super(Db('mongodb://localhost/test'));

  final Map<String, dynamic> tokenMap;
  final Exception? error;
  final String userId = ObjectId().oid;
  String? requestedUserEmail;
  String? requestedUserId;
  int? requestedToken;
  String? passwordHash;
  bool tokenConsumed = false;

  @override
  Future<UserModel> findByEmail(String email) async {
    requestedUserEmail = email;
    return UserModel(
      id: ObjectId.parse(userId),
      nome: 'Ana',
      email: email,
      senha: 'senha-hash',
    );
  }

  @override
  Future<Map<String, dynamic>> recuperarToken(String userId, int token) async {
    requestedUserId = userId;
    requestedToken = token;
    if (error != null) throw error!;
    return tokenMap;
  }

  @override
  Future<void> consumirTokenRecovery(String userId, int token) async {
    tokenConsumed = true;
  }

  @override
  Future<void> updatePassword(String userId, String hashedPassword) async {
    passwordHash = hashedPassword;
  }
}

void main() {
  group('UserService.validarTokenRecoveryPass', () {
    test('aceita um token correspondente ainda dentro da validade', () async {
      final dao = _FakeUserDAO({
        'expiresAt': DateTime.now().toUtc().add(const Duration(minutes: 5)),
      });
      final service = UserService(dao);

      final result = await service.validarTokenRecoveryPass(
        123456,
        'ana@example.com',
        'nova-senha-segura',
      );

      expect(result, isTrue);
      expect(dao.requestedUserEmail, 'ana@example.com');
      expect(dao.requestedUserId, dao.userId);
      expect(dao.requestedToken, 123456);
      expect(dao.tokenConsumed, isTrue);
      expect(BCrypt.checkpw('nova-senha-segura', dao.passwordHash!), isTrue);
    });

    test('rejeita um token expirado', () async {
      final dao = _FakeUserDAO({
        'expiresAt': DateTime.now().toUtc().subtract(
          const Duration(seconds: 1),
        ),
      });
      final service = UserService(dao);

      await expectLater(
        service.validarTokenRecoveryPass(
          123456,
          'ana@example.com',
          'nova-senha-segura',
        ),
        throwsA(isA<ExpiredTokenException>()),
      );
      expect(dao.tokenConsumed, isFalse);
      expect(dao.passwordHash, isNull);
    });

    test('propaga token inválido quando o DAO não o encontra', () async {
      final dao = _FakeUserDAO({}, error: InvalidTokenException());
      final service = UserService(dao);

      await expectLater(
        service.validarTokenRecoveryPass(
          123456,
          'ana@example.com',
          'nova-senha-segura',
        ),
        throwsA(isA<InvalidTokenException>()),
      );
      expect(dao.tokenConsumed, isFalse);
      expect(dao.passwordHash, isNull);
    });
  });
}
