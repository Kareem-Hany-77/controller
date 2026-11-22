enum ConsoleType { ps4, ps5 }

extension ConsoleTypeLabel on ConsoleType {
  String get label => this == ConsoleType.ps5 ? 'PS5' : 'PS4';
}

/// active = customers can book it, hidden = hidden from customers.
enum ConsoleStatus { active, hidden }

/// One PlayStation in the cafe (the "Console (PS)" class).
/// Whether it is free is decided by CafeService from the booked hour slots.
class Console {
  Console({
    required this.id,
    required this.type,
    this.isVip = false,
    this.status = ConsoleStatus.active,
  });

  final String id; // e.g. PS-01
  ConsoleType type;
  bool isVip; // VIP room with AC
  ConsoleStatus status;

  bool get isActive => status == ConsoleStatus.active;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'isVip': isVip,
        'status': status.name,
      };

  factory Console.fromJson(String id, Map<String, dynamic> j) => Console(
        id: id,
        type: ConsoleType.values.byName(j['type'] as String),
        isVip: j['isVip'] as bool? ?? false,
        status: ConsoleStatus.values.byName(
          (j['status'] as String?) ?? 'active',
        ),
      );
}
