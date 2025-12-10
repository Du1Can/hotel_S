import 'package:amazon_cognito_identity_dart_2/cognito.dart';

class AuthService {
  final userPool = CognitoUserPool(
    'us-east-1_TGRJY9BLu',
    '2boj1kgqlv20kds1lm1ct1hi44',
  );

  CognitoUser? _currentUser;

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
      if (session!.isValid()) {
        _currentUser = user; // Guardar el usuario actual
        return "SUCCESS";
      }

      return "INVALID_SESSION";
    } catch (e) {
      return e.toString();
    }
  }

  // ------- GET ACCESS TOKEN -------
  Future<String?> getAccessToken() async {
    if (_currentUser == null) {
      // Intentar recuperar la sesión guardada
      final email = await _getCurrentUserEmail();
      if (email != null) {
        _currentUser = CognitoUser(email, userPool);
      }
    }

    if (_currentUser == null) return null;

    try {
      final session = await _currentUser!.getSession();
      if (session != null && session.isValid()) {
        return session.getAccessToken().getJwtToken();
      }
      return null;
    } catch (e) {
      print('Error getting access token: $e');
      return null;
    }
  }

  // ------- GET ID TOKEN ------- ✅ CORREGIDO
  Future<String?> getIdToken() async {
    // ✅ Intentar recuperar el usuario si es null
    if (_currentUser == null) {
      final email = await _getCurrentUserEmail();
      if (email != null) {
        _currentUser = CognitoUser(email, userPool);
      }
    }

    if (_currentUser == null) return null;

    try {
      final session = await _currentUser!.getSession();
      if (session != null && session.isValid()) {
        return session.getIdToken().getJwtToken();
      }
      return null;
    } catch (e) {
      print('Error getting id token: $e');
      return null;
    }
  }

  // ------- GET USER INFO -------
  Future<Map<String, String>> getUserInfo() async {
    if (_currentUser == null) return {'email': '', 'name': 'Usuario'};

    try {
      final attributes = await _currentUser!.getUserAttributes();
      String email = '';
      String name = 'Usuario';

      if (attributes != null) {
        for (var attr in attributes) {
          if (attr.getName() == 'email') {
            email = attr.getValue() ?? '';
          }
          if (attr.getName() == 'name') {
            name = attr.getValue() ?? 'Usuario';
          }
        }
      }

      return {'email': email, 'name': name};
    } catch (e) {
      print('Error getting user info: $e');
      return {'email': '', 'name': 'Usuario'};
    }
  }

  // ------- IS LOGGED IN -------
  Future<bool> isLoggedIn() async {
    final email = await _getCurrentUserEmail();
    if (email == null) return false;

    final user = CognitoUser(email, userPool);
    try {
      final session = await user.getSession();
      if (session != null && session.isValid()) {
        _currentUser = user;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ------- LOGOUT -------
  Future<void> signOut() async {
    if (_currentUser != null) {
      await _currentUser!.signOut();
      _currentUser = null;
    }
  }

  // ------- HELPER: GET CURRENT USER EMAIL -------
  Future<String?> _getCurrentUserEmail() async {
    try {
      final user = await userPool.getCurrentUser();
      return user?.username;
    } catch (e) {
      return null;
    }
  }
}