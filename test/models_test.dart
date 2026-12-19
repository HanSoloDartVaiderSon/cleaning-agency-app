import 'package:flutter_test/flutter_test.dart';

import 'package:cleaning_app/domain/models/order.dart';
import 'package:cleaning_app/domain/models/client.dart';
import 'package:cleaning_app/domain/models/staff_member.dart';
import 'package:cleaning_app/domain/models/user.dart';

void main() {
  group('Order.fromJson', () {
    test('корректно разбирает заказ', () {
      final order = Order.fromJson({
        'id': '1',
        'clientId': 'c1',
        'clientName': 'Иван',
        'serviceType': 'Генеральная уборка',
        'address': 'Москва',
        'status': 'DONE',
        'price': 2500.5,
        'scheduledAt': '2026-12-21T10:00:00',
      });

      expect(order.id, '1');
      expect(order.status, 'DONE');
      expect(order.price, 2500.5);
      expect(order.clientName, 'Иван');
    });

    test('обрабатывает отсутствующие поля', () {
      final order = Order.fromJson({'id': 'x'});
      expect(order.price, 0);
      expect(order.staffName, 'Не назначен');
      expect(order.status, 'NEW');
    });
  });

  group('Client.fromJson / toJson', () {
    test('круговая сериализация', () {
      final client = Client(
        id: '1',
        name: 'Петров',
        phone: '+79990001122',
        address: 'ул. Ленина 1',
        createdAt: 'now',
      );
      final json = client.toJson();
      expect(json['name'], 'Петров');
      final restored = Client.fromJson(json);
      expect(restored.name, 'Петров');
      expect(restored.phone, '+79990001122');
    });
  });

  group('StaffMember.fromJson', () {
    test('читает доступность и рейтинг', () {
      final m = StaffMember.fromJson({
        'id': 's1',
        'name': 'Анна',
        'role': 'Клинер',
        'isAvailable': true,
        'rating': 4.7,
      });
      expect(m.isAvailable, isTrue);
      expect(m.rating, 4.7);
    });
  });

  group('User.fromJson', () {
    test('формирует пользователя', () {
      final u = User.fromJson({
        'id': 'u1',
        'name': 'Алекс',
        'login': 'alex',
        'email': 'a@b.ru',
        'age': 28,
        'description': 'desc',
        'role': 'ADMIN',
      });
      expect(u.login, 'alex');
      expect(u.role, 'ADMIN');
    });
  });
}