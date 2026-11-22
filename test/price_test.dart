import 'package:flutter_test/flutter_test.dart';
import 'package:ps_cafe/model/booking.dart';
import 'package:ps_cafe/model/console.dart';
import 'package:ps_cafe/model/prices.dart';

void main() {
  const prices = Prices(ps4: 40, ps5: 60, extraController: 10, vipExtra: 20);

  test('price formula from the project file', () {
    // PS5 = 60, extra controller = 10, VIP = 15 -> (60 + 20 + 15) x 2 = 190
    const idea = Prices(ps4: 40, ps5: 60, extraController: 10, vipExtra: 15);
    expect(
      idea.priceFor(type: ConsoleType.ps5, controllers: 3, vip: true, hours: 2),
      190,
    );
  });

  test('design example: PS5 + VIP + 2 controllers, 2 h = 180 EGP', () {
    expect(
      prices.priceFor(type: ConsoleType.ps5, controllers: 2, vip: true, hours: 2),
      180,
    );
  });

  test('a 2 hour booking locks 2 hour slots (double booking guard)', () {
    final start = DateTime(2030, 1, 1, 18);
    final b = Booking(
      id: 'B-TEST1',
      userId: 'u',
      userName: 'n',
      userPhone: 'p',
      consoleId: 'PS-01',
      start: start,
      hours: 2,
      controllers: 1,
      vip: false,
      price: 120,
      createdAt: start,
    );
    expect(b.slotIds, ['PS-01_2030010118', 'PS-01_2030010119']);
    expect(b.end, DateTime(2030, 1, 1, 20));
  });
}
