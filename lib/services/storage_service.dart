import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tenant.dart';

class StorageService {
  static const _tenantsKey = 'boardease_tenants_v2';
  static const _houseKey = 'boardease_house_name';
  static const _addressKey = 'boardease_house_address';
  static const _capacityKey = 'boardease_total_beds';
  static const _seededKey = 'boardease_seeded_v2';

  Future<List<Tenant>> loadTenants() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tenantsKey);
    final seeded = prefs.getBool(_seededKey) ?? false;

    if (raw == null && !seeded) {
      final defaults = _defaultSampleTenants();
      await saveTenants(defaults);
      await prefs.setBool(_seededKey, true);
      return defaults;
    }
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.map((e) => Tenant.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> saveTenants(List<Tenant> tenants) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tenantsKey, jsonEncode(tenants.map((t) => t.toMap()).toList()));
    await prefs.setBool(_seededKey, true);
  }

  Future<String> loadHouseName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_houseKey) ?? 'Casa Alabaster';
  }

  Future<void> saveHouseName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_houseKey, name);
  }

  Future<String> loadHouseAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_addressKey) ?? 'Sampaloc, Manila';
  }

  Future<void> saveHouseAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_addressKey, address);
  }

  Future<int> loadTotalCapacity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_capacityKey) ?? 10;
  }

  Future<void> saveTotalCapacity(int capacity) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_capacityKey, capacity);
  }

  Future<void> resetSampleData() async {
    final prefs = await SharedPreferences.getInstance();
    final defaults = _defaultSampleTenants();
    await saveTenants(defaults);
    await prefs.setBool(_seededKey, true);
  }

  List<Tenant> _defaultSampleTenants() {
    final now = DateTime.now();
    final curKey = monthKey(now);
    final prev1 = monthKey(DateTime(now.year, now.month - 1, 1));
    final prev2 = monthKey(DateTime(now.year, now.month - 2, 1));
    final prev3 = monthKey(DateTime(now.year, now.month - 3, 1));

    return [
      Tenant(
        id: 't1',
        name: 'Camille Mendoza',
        room: '101',
        roomType: 'Solo Room',
        rent: 4500,
        deposit: 4500,
        dueDay: 5,
        moveIn: DateTime(now.year, now.month - 4, 3),
        contact: '0917 482 1904',
        emergencyContact: 'Rosa Mendoza • 0918 332 9012',
        notes: '4th year nursing student; includes mini-fridge power fee.',
        payments: [
          Payment(id: 'p101', month: prev3, amount: 4500, paidOn: DateTime(now.year, now.month - 3, 4), method: 'GCash', referenceNo: 'GC-89412'),
          Payment(id: 'p102', month: prev2, amount: 4500, paidOn: DateTime(now.year, now.month - 2, 5), method: 'GCash', referenceNo: 'GC-90341'),
          Payment(id: 'p103', month: prev1, amount: 4500, paidOn: DateTime(now.year, now.month - 1, 4), method: 'GCash', referenceNo: 'GC-91882'),
          Payment(id: 'p104', month: curKey, amount: 4500, paidOn: DateTime(now.year, now.month, 3), method: 'GCash', referenceNo: 'GC-93105'),
        ],
      ),
      Tenant(
        id: 't2',
        name: 'Rafael Santos',
        room: '102',
        roomType: 'Twin Sharing',
        rent: 3200,
        deposit: 3200,
        dueDay: 10,
        moveIn: DateTime(now.year, now.month - 3, 10),
        contact: '0926 715 4420',
        emergencyContact: 'Mario Santos • 0917 889 2104',
        notes: 'Review center board examinee; night shift study schedule.',
        payments: [
          Payment(id: 'p201', month: prev2, amount: 3200, paidOn: DateTime(now.year, now.month - 2, 9), method: 'Maya', referenceNo: 'MY-44120'),
          Payment(id: 'p202', month: prev1, amount: 3200, paidOn: DateTime(now.year, now.month - 1, 10), method: 'Cash', referenceNo: 'OR-0042'),
        ],
      ),
      Tenant(
        id: 't3',
        name: 'Bianca Reyes',
        room: '103',
        roomType: 'Solo Room',
        rent: 4800,
        deposit: 4800,
        dueDay: 15,
        moveIn: DateTime(now.year, now.month - 5, 14),
        contact: '0995 301 7789',
        emergencyContact: 'Elena Reyes • 0919 654 1180',
        notes: 'Corner window unit with private study desk.',
        payments: [
          Payment(id: 'p301', month: prev3, amount: 4800, paidOn: DateTime(now.year, now.month - 3, 14), method: 'Bank Transfer', referenceNo: 'BPI-7731'),
          Payment(id: 'p302', month: prev2, amount: 4800, paidOn: DateTime(now.year, now.month - 2, 15), method: 'Bank Transfer', referenceNo: 'BPI-8109'),
          Payment(id: 'p303', month: prev1, amount: 4800, paidOn: DateTime(now.year, now.month - 1, 14), method: 'Bank Transfer', referenceNo: 'BPI-8540'),
          Payment(id: 'p304', month: curKey, amount: 4800, paidOn: DateTime(now.year, now.month, 11), method: 'Bank Transfer', referenceNo: 'BPI-8994'),
        ],
      ),
      Tenant(
        id: 't4',
        name: 'Jerome Villanueva',
        room: '201',
        roomType: 'Bedspace',
        rent: 2800,
        deposit: 2800,
        dueDay: 20,
        moveIn: DateTime(now.year, now.month - 2, 18),
        contact: '0908 612 9034',
        emergencyContact: 'Liza Villanueva • 0920 441 7762',
        notes: 'Lower bunk bedspace; prefers paying every 18th.',
        payments: [
          Payment(id: 'p401', month: prev2, amount: 2800, paidOn: DateTime(now.year, now.month - 2, 19), method: 'Cash', referenceNo: 'OR-0038'),
          Payment(id: 'p402', month: prev1, amount: 2800, paidOn: DateTime(now.year, now.month - 1, 20), method: 'GCash', referenceNo: 'GC-92004'),
        ],
      ),
      Tenant(
        id: 't5',
        name: 'Tricia Navarro',
        room: '202',
        roomType: 'Twin Sharing',
        rent: 3500,
        deposit: 3500,
        dueDay: 25,
        moveIn: DateTime(now.year, now.month - 1, 24),
        contact: '0939 814 2250',
        emergencyContact: 'Nestor Navarro • 0917 503 8812',
        notes: 'Newly moved in; paid advance deposit + 1st month.',
        payments: [
          Payment(id: 'p501', month: prev1, amount: 3500, paidOn: DateTime(now.year, now.month - 1, 24), method: 'Cash', referenceNo: 'OR-0049'),
          Payment(id: 'p502', month: curKey, amount: 3500, paidOn: DateTime(now.year, now.month, 12), method: 'GCash', referenceNo: 'GC-93488'),
        ],
      ),
    ];
  }
}
