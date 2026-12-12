import 'package:flutter/material.dart';
import '../models/tenant.dart';
import 'storage_service.dart';

class TenantProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  List<Tenant> _tenants = [];
  String _houseName = 'Casa Alabaster';
  String _houseAddress = 'Sampaloc, Manila';
  int _totalCapacity = 10;

  List<Tenant> get tenants => _tenants;
  String get houseName => _houseName;
  String get houseAddress => _houseAddress;
  int get totalCapacity => _totalCapacity;
  String get currentKey => monthKey(DateTime.now());

  Future<void> load() async {
    _tenants = await _storage.loadTenants();
    _houseName = await _storage.loadHouseName();
    _houseAddress = await _storage.loadHouseAddress();
    _totalCapacity = await _storage.loadTotalCapacity();
    _sort();
    notifyListeners();
  }

  void _sort() =>
      _tenants.sort((a, b) => a.room.toLowerCase().compareTo(b.room.toLowerCase()));

  Future<void> _save() => _storage.saveTenants(_tenants);

  Tenant? byId(String id) {
    for (final t in _tenants) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- CRUD ----------
  Future<void> addTenant(Tenant t) async {
    _tenants.add(t);
    _sort();
    await _save();
    notifyListeners();
  }

  Future<void> updateTenant(Tenant t) async {
    final i = _tenants.indexWhere((x) => x.id == t.id);
    if (i != -1) {
      _tenants[i] = t;
      _sort();
      await _save();
      notifyListeners();
    }
  }

  Future<void> deleteTenant(String id) async {
    _tenants.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _tenants = [];
    await _save();
    notifyListeners();
  }

  Future<void> resetSampleData() async {
    await _storage.resetSampleData();
    await load();
  }

  Future<void> updatePropertySettings({
    required String name,
    required String address,
    required int capacity,
  }) async {
    _houseName = name;
    _houseAddress = address;
    _totalCapacity = capacity;
    await _storage.saveHouseName(name);
    await _storage.saveHouseAddress(address);
    await _storage.saveTotalCapacity(capacity);
    notifyListeners();
  }

  // ---------- Payments ----------
  bool isPaid(Tenant t, [String? key]) =>
      t.payments.any((p) => p.month == (key ?? currentKey));

  String statusOf(Tenant t) {
    if (isPaid(t)) return 'Paid';
    return DateTime.now().day > t.dueDay ? 'Overdue' : 'Unpaid';
  }

  Future<void> markPaid(
    Tenant t, {
    String method = 'GCash',
    String referenceNo = '',
    double? customAmount,
  }) async {
    if (isPaid(t)) return;
    final ref = referenceNo.trim().isEmpty
        ? 'OR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'
        : referenceNo.trim();
    t.payments.add(Payment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      month: currentKey,
      amount: customAmount ?? t.rent,
      paidOn: DateTime.now(),
      method: method,
      referenceNo: ref,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> removePayment(Tenant t, String paymentId) async {
    t.payments.removeWhere((p) => p.id == paymentId);
    await _save();
    notifyListeners();
  }

  // ---------- Summaries ----------
  double get expected => _tenants.fold(0.0, (s, t) => s + t.rent);

  double collectedIn(String key) => _tenants.fold(
      0.0,
      (s, t) =>
          s + t.payments.where((p) => p.month == key).fold(0.0, (a, p) => a + p.amount));

  double get collected => collectedIn(currentKey);
  double get remaining => (expected - collected).clamp(0.0, double.infinity);
  List<Tenant> get unpaid => _tenants.where((t) => !isPaid(t)).toList();
  List<Tenant> get overdue => _tenants.where((t) => statusOf(t) == 'Overdue').toList();
  int get paidCount => _tenants.length - unpaid.length;
  int get vacantSlots => (_totalCapacity - _tenants.length).clamp(0, 999);

  List<MapEntry<DateTime, double>> get last6Months {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final d = DateTime(now.year, now.month - (5 - i), 1);
      return MapEntry(d, collectedIn(monthKey(d)));
    });
  }

  List<MapEntry<Tenant, Payment>> get recentPayments {
    final all = <MapEntry<Tenant, Payment>>[];
    for (final t in _tenants) {
      for (final p in t.payments) {
        all.add(MapEntry(t, p));
      }
    }
    all.sort((a, b) => b.value.paidOn.compareTo(a.value.paidOn));
    return all.take(4).toList();
  }
}
