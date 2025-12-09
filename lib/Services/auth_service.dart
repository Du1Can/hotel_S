import 'package:amazon_cognito_identity_dart_2/cognito.dart';

class AuthService {
  final userPool = CognitoUserPool(
    'us-east-1_TGRJY9BLu',
    '2boj1kgqlv20kds1lm1ct1hi44',
  );

  // ------- REGISTER -------
  Future<String?> register(String email, String password, String name) async {
    try {
      final userAttributes = [
        AttributeArg(name: 'email', value: email),
        AttributeArg(name: 'name', value: name),
      ];

      final result = await userPool.signUp(email, password,
          userAttributes: userAttributes);

      if (result.userConfirmed == false) {
        return "NEEDS_CONFIRMATION"; // Cognito envió email
      }

      return "SUCCESS";
    } catch (e) {
      return e.toString();
    }
  }

  // ------- CONFIRM -------
  Future<bool> confirmUser(String email, String code) async {
    final user = CognitoUser(email, userPool);

    try {
      return await user.confirmRegistration(code);
    } catch (e) {
      return false;
    }
  }

  // ------- LOGIN -------
  Future<String?> login(String email, String password) async {
    final user = CognitoUser(email, userPool);
    final authDetails =
    AuthenticationDetails(username: email, password: password);

    try {
      final session = await user.authenticateUser(authDetails);
      if (session!.isValid()) return "SUCCESS";

      return "INVALID_SESSION";
    } catch (e) {
      return e.toString();
    }
  }
}

