// Pruebas del perfil: cambio de contraseña y datos de usuario guardados en la sesion.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:barbacoa_movil/providers/auth_provider.dart';
import 'package:barbacoa_movil/services/api_service.dart';

http.Response _json(Object cuerpo, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(cuerpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Future<T> _conServidor<T>(
  Future<http.Response> Function(http.Request) servidor,
  Future<T> Function() prueba,
) =>
    http.runWithClient(prueba, () => MockClient(servidor));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PER-01 cambiar contraseña', () {
    test('manda la contraseña actual y la nueva por PUT con el token', () async {
      late http.Request recibida;
      final api = ApiService()..token = 'abc';
      await _conServidor((req) async {
        recibida = req;
        return http.Response('', 200);
      }, () => api.cambiarPassword('vieja1234', 'nueva12345'));

      expect(recibida.method, 'PUT');
      expect(recibida.url.path, endsWith('/usuarios/password'));
      expect(recibida.headers['Authorization'], 'Bearer abc');
      expect(jsonDecode(recibida.body), {'passwordActual': 'vieja1234', 'passwordNueva': 'nueva12345'});
    });

    test('si la contraseña actual es incorrecta muestra el mensaje y no cierra la sesion', () async {
      var cerrada = false;
      final api = ApiService()
        ..token = 'abc'
        ..onUnauthorized = () => cerrada = true;
      await expectLater(
        _conServidor((req) async => _json({'error': 'La contraseña actual es incorrecta'}, 400),
            () => api.cambiarPassword('mala', 'nueva12345')),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'La contraseña actual es incorrecta')),
      );
      expect(cerrada, isFalse);
    });
  });

  group('PER-02 datos del usuario en la sesion', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('el login guarda el usuario y cerrar sesion lo borra', () async {
      final api = ApiService();
      final auth = AuthProvider(api);
      final error = await _conServidor(
        (req) async => _json({'token': 't1', 'username': 'mesero', 'nombre': 'Mesero Demo', 'rol': 'MESERO'}),
        () => auth.iniciarSesion('mesero', 'clave'),
      );
      expect(error, isNull);
      expect(auth.usuario, 'mesero');
      expect((await SharedPreferences.getInstance()).getString('usuario'), 'mesero');

      await auth.cerrarSesion();
      expect(auth.usuario, isNull);
      expect((await SharedPreferences.getInstance()).getString('usuario'), isNull);
    });
  });
}
