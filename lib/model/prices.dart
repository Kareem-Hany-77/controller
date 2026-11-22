import 'console.dart';

/// All prices are set by the admin (EGP).
class Prices {
  const Prices({
    required this.ps4,
    required this.ps5,
    required this.extraController,
    required this.vipExtra,
  });

  factory Prices.defaults() =>
      const Prices(ps4: 40, ps5: 60, extraController: 10, vipExtra: 20);

  final int ps4; // PS4 price per hour
  final int ps5; // PS5 price per hour
  final int extraController; // per extra controller (after the first), per hour
  final int vipExtra; // VIP (AC) extra, per hour

  Prices copyWith({int? ps4, int? ps5, int? extraController, int? vipExtra}) =>
      Prices(
        ps4: ps4 ?? this.ps4,
        ps5: ps5 ?? this.ps5,
        extraController: extraController ?? this.extraController,
        vipExtra: vipExtra ?? this.vipExtra,
      );

  /// Price per hour of a console with no extras (VIP extra included if [vip]).
  int hourlyRate(ConsoleType type, {bool vip = false}) =>
      (type == ConsoleType.ps5 ? ps5 : ps4) + (vip ? vipExtra : 0);

  /// Price = (PS price per hour
  ///          + extra controller price x (controllers - 1)
  ///          + VIP price if VIP) x hours
  int priceFor({
    required ConsoleType type,
    required int controllers,
    required bool vip,
    required int hours,
  }) {
    final perHour = hourlyRate(type, vip: vip) +
        extraController * (controllers - 1);
    return perHour * hours;
  }

  Map<String, dynamic> toJson() => {
        'ps4': ps4,
        'ps5': ps5,
        'extraController': extraController,
        'vipExtra': vipExtra,
      };

  factory Prices.fromJson(Map<String, dynamic> j) => Prices(
        ps4: (j['ps4'] as num).toInt(),
        ps5: (j['ps5'] as num).toInt(),
        extraController: (j['extraController'] as num).toInt(),
        vipExtra: (j['vipExtra'] as num).toInt(),
      );
}
