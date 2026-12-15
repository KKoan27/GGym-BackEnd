import 'dart:io';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';
import 'package:brevo_api/brevo_api.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:server/Models/UserModel.dart';
import 'package:server/Utilitys/custom_env.dart';
import 'package:server/data/DAO/UserDAO.dart';
import 'package:server/Utilitys/Exceptions.dart';

class UserService {
  UserDAO userdao;

  UserService(this.userdao);

  Future<UserModel> Register(UserModel usuario) async {
    if (await userdao.findUser(usuario) != null) {
      throw UserAlreadyExistsException();
    }
    usuario.senha = BCrypt.hashpw(usuario.senha!, BCrypt.gensalt());

    WriteResult resultInsert = await userdao.InsertUser(usuario);

    if (resultInsert.hasWriteErrors) throw Exception(" ${resultInsert.errmsg}");

    return UserModel.registerReponse(
      id: resultInsert.id,
      nome: usuario.nome,
      email: usuario.email,
    );
  }

  Future<UserModel> Auth(UserModel userRequest) async {
    UserModel? userResponse = await userdao.findUser(userRequest);

    if (userResponse == null) throw UserNotFoundException();

    if (!BCrypt.checkpw(userRequest.senha!, userResponse.senha!)) {
      throw InvalidPasswordException();
    }

    return userResponse;
  }

  Future<void> UpdateSettings(UserModel settings) async {
    final user = await userdao.findByEmail(settings.email!);
    if (user == null) throw UserNotFoundException();

    final result = await userdao.UpdateUser(user, settings);
    if (result.hasWriteErrors) {
      throw DataBaseException(result.writeError?.errmsg);
    }
  }

  Future<void> gerarTokenRecoveryPass(String userEmail) async {
    String brevokey =
        Platform.environment['ApiBrevo'] ??
        await Customenv.get<String>(key: 'ApiBrevo');

    BrevoClient brevoClient = BrevoClient(apiKey: brevokey);
    UserModel user = await userdao.findByEmail(userEmail);
    Random random = Random.secure();
    int token = 100000 + random.nextInt(900000);

    await userdao.guardarToken(user, token);

    // Envio do email ao usuario
    await brevoClient.transactionalEmails.sendTransacEmail(
      SendTransacEmailRequest(
        templateId: 1,
        params: {"token": token},
        to: [SendTransacEmailRequestToItem(email: user.email!)],
      ),
    );
  }

  Future<bool> validarTokenRecoveryPass(
    int token,
    String userEmail,
    String newPass,
  ) async {
    final user = await userdao.findByEmail(userEmail);
    final userId = user.id!.oid;
    Map<String, dynamic> tokenMap = await userdao.recuperarToken(userId, token);

    DateTime expiresAt = tokenMap['expiresAt'] as DateTime;
    DateTime now = DateTime.now();
    if (!now.isBefore(expiresAt)) {
      throw ExpiredTokenException();
    }

    final hashedPassword = BCrypt.hashpw(newPass, BCrypt.gensalt());
    await userdao.consumirTokenRecovery(userId, token);
    await userdao.updatePassword(userId, hashedPassword);

    return true;
  }
}
