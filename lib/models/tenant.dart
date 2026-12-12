String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

class Payment {
  final String id;
  final String month; // e.g. 2026-12
  final double amount;
  final DateTime paidOn;
  final String method; // Cash, GCash, Maya, Bank Transfer
  final String referenceNo;

  Payment({
    required this.id,
    required this.month,
    required this.amount,
    required this.paidOn,
    this.method = 'Cash',
    this.referenceNo = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'month': month,
        'amount': amount,
        'paidOn': paidOn.toIso8601String(),
        'method': method,
        'referenceNo': referenceNo,
      };

  factory Payment.fromMap(Map<String, dynamic> m) => Payment(
        id: m['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        month: m['month'] ?? monthKey(DateTime.now()),
        amount: (m['amount'] as num).toDouble(),
        paidOn: DateTime.parse(m['paidOn']),
        method: m['method'] ?? 'Cash',
        referenceNo: m['referenceNo'] ?? '',
      );
}

class Tenant {
  final String id;
  final String name;
  final String room;
  final String roomType; // Solo Room, Bedspace, Twin Sharing
  final String contact;
  final String emergencyContact;
  final String notes;
  final double rent;
  final double deposit;
  final int dueDay;
  final DateTime moveIn;
  final List<Payment> payments;

  Tenant({
    required this.id,
    required this.name,
    required this.room,
    required this.rent,
    required this.dueDay,
    required this.moveIn,
    this.roomType = 'Solo Room',
    this.contact = '',
    this.emergencyContact = '',
    this.notes = '',
    this.deposit = 0,
    List<Payment>? payments,
  }) : payments = payments ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'room': room,
        'roomType': roomType,
        'contact': contact,
        'emergencyContact': emergencyContact,
        'notes': notes,
        'rent': rent,
        'deposit': deposit,
        'dueDay': dueDay,
        'moveIn': moveIn.toIso8601String(),
        'payments': payments.map((p) => p.toMap()).toList(),
      };

  factory Tenant.fromMap(Map<String, dynamic> m) => Tenant(
        id: m['id'],
        name: m['name'],
        room: m['room'],
        roomType: m['roomType'] ?? 'Solo Room',
        contact: m['contact'] ?? '',
        emergencyContact: m['emergencyContact'] ?? '',
        notes: m['notes'] ?? '',
        rent: (m['rent'] as num).toDouble(),
        deposit: (m['deposit'] as num? ?? 0).toDouble(),
        dueDay: m['dueDay'],
        moveIn: DateTime.parse(m['moveIn']),
        payments: (m['payments'] as List? ?? [])
            .map((p) => Payment.fromMap(Map<String, dynamic>.from(p)))
            .toList(),
      );
}
