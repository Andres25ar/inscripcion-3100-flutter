import 'package:flutter_test/flutter_test.dart';
import 'package:inscripcion_eet31k00/data/models/auth/auth_response_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/forgot_password_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/login_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/register_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/resend_code_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/reset_password_request_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/user_model.dart';
import 'package:inscripcion_eet31k00/data/models/auth/verify_email_request_model.dart';

void main() {
  group('UserModel', () {
    test('parsea role singular a lista', () {
      final user = UserModel.fromJson({
        'id': 'uuid-1',
        'name': 'Ana',
        'lastname': 'Perez',
        'email': 'ana@example.com',
        'role': 'TUTOR',
        'user_phone': '3871234567',
        'birthdate': '1990-01-15',
      });
      expect(user.id, 'uuid-1');
      expect(user.name, 'Ana');
      expect(user.lastname, 'Perez');
      expect(user.email, 'ana@example.com');
      expect(user.roles, ['TUTOR']);
      expect(user.userPhone, '3871234567');
      expect(user.birthdate, '1990-01-15');
    });

    test('parsea roles como array', () {
      final user = UserModel.fromJson({
        'id': 'uuid-2',
        'name': 'Ana',
        'lastname': 'Perez',
        'email': 'ana@example.com',
        'roles': ['TUTOR', 'ADMINISTRATIVO'],
      });
      expect(user.roles, ['TUTOR', 'ADMINISTRATIVO']);
    });

    test('rol ausente devuelve lista vacía', () {
      final user = UserModel.fromJson({
        'id': 'x',
        'name': 'a',
        'lastname': 'b',
        'email': 'e',
      });
      expect(user.roles, isEmpty);
    });

    test('expone el rol efectivo', () {
      final user = UserModel.fromJson({
        'id': 'uuid-3',
        'name': 'Ana',
        'lastname': 'Perez',
        'email': 'ana@example.com',
        'role': 'TUTOR',
      });
      expect(user.effectiveRole, 'TUTOR');
    });
  });

  group('AuthResponseModel', () {
    test('mapea { data: { token, user } }', () {
      final auth = AuthResponseModel.fromJson({
        'data': {
          'token': 'jwt-token',
          'user': {
            'id': 'uuid-1',
            'name': 'Ana',
            'lastname': 'Perez',
            'email': 'ana@example.com',
            'role': 'TUTOR',
          },
        },
        'message': 'Inicio de sesión exitoso.',
      });
      expect(auth.token, 'jwt-token');
      expect(auth.user.name, 'Ana');
      expect(auth.user.roles, ['TUTOR']);
    });
  });

  group('LoginRequestModel', () {
    test('toJson produce { email, password }', () {
      final model = LoginRequestModel(email: 'a@b.com', password: 'pass');
      expect(model.toJson(), {'email': 'a@b.com', 'password': 'pass'});
    });
  });

  group('RegisterRequestModel', () {
    test('toJson produce campos Laravel sin teléfono', () {
      final model = RegisterRequestModel(
        dni: '12345678',
        cuil: '20-12345678-9',
        name: 'Ana',
        lastname: 'Perez',
        email: 'ana@example.com',
        password: 'Abcdef1!',
        birthdate: '1990-01-15',
      );
      expect(model.toJson(), {
        'dni': '12345678',
        'cuil': '20-12345678-9',
        'name': 'Ana',
        'lastname': 'Perez',
        'email': 'ana@example.com',
        'password': 'Abcdef1!',
        'birthdate': '1990-01-15',
      });
    });

    test('toJson incluye user_phone solo si se informa', () {
      final model = RegisterRequestModel(
        dni: '12345678',
        cuil: '20-12345678-9',
        name: 'Ana',
        lastname: 'Perez',
        email: 'ana@example.com',
        password: 'Abcdef1!',
        userPhone: '3871234567',
        birthdate: '1990-01-15',
      );
      expect(model.toJson()['user_phone'], '3871234567');
    });
  });

  group('Request models de verificación/recuperación', () {
    test('VerifyEmailRequestModel', () {
      final m = VerifyEmailRequestModel(userId: 'u1', code: '12345');
      expect(m.toJson(), {'user_id': 'u1', 'code': '12345'});
    });

    test('ResendCodeRequestModel', () {
      final m = ResendCodeRequestModel(email: 'a@b.com');
      expect(m.toJson(), {'email': 'a@b.com', 'type': 'REGISTER'});
    });

    test('ForgotPasswordRequestModel', () {
      final m = ForgotPasswordRequestModel(email: 'a@b.com');
      expect(m.toJson(), {'email': 'a@b.com'});
    });

    test('ResetPasswordRequestModel', () {
      final m = ResetPasswordRequestModel(
        email: 'a@b.com',
        code: '12345',
        password: 'Abcdef1!',
        passwordConfirmation: 'Abcdef1!',
      );
      expect(m.toJson(), {
        'email': 'a@b.com',
        'code': '12345',
        'password': 'Abcdef1!',
        'password_confirmation': 'Abcdef1!',
      });
    });
  });
}
