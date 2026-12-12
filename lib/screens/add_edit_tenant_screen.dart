import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/tenant.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';

class AddEditTenantScreen extends StatefulWidget {
  final Tenant? tenant;
  const AddEditTenantScreen({super.key, this.tenant});
  @override
  State<AddEditTenantScreen> createState() => _AddEditTenantScreenState();
}

class _AddEditTenantScreenState extends State<AddEditTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name, _room, _rent, _deposit, _due, _contact, _emergency, _notes;
  late String _roomType;
  late DateTime _moveIn;

  bool get _editing => widget.tenant != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tenant;
    _name = TextEditingController(text: t?.name ?? '');
    _room = TextEditingController(text: t?.room ?? '');
    _rent = TextEditingController(text: t == null ? '' : t.rent.toStringAsFixed(0));
    _deposit = TextEditingController(
      text: t == null || t.deposit == 0 ? '' : t.deposit.toStringAsFixed(0),
    );
    _due = TextEditingController(text: t?.dueDay.toString() ?? '5');
    _contact = TextEditingController(text: t?.contact ?? '');
    _emergency = TextEditingController(text: t?.emergencyContact ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');
    _roomType = t?.roomType ?? 'Solo Room';
    _moveIn = t?.moveIn ?? DateTime.now();
  }

  @override
  void dispose() {
    for (final c in [_name, _room, _rent, _deposit, _due, _contact, _emergency, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _moveIn,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _moveIn = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TenantProvider>();
    final t = Tenant(
      id: widget.tenant?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      room: _room.text.trim(),
      roomType: _roomType,
      rent: double.parse(_rent.text.trim()),
      deposit: double.tryParse(_deposit.text.trim()) ?? 0,
      dueDay: int.parse(_due.text.trim()),
      moveIn: _moveIn,
      contact: _contact.text.trim(),
      emergencyContact: _emergency.text.trim(),
      notes: _notes.text.trim(),
      payments: widget.tenant?.payments,
    );
    if (_editing) {
      await provider.updateTenant(t);
    } else {
      await provider.addTenant(t);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_editing ? 'Boarder updated' : 'Boarder added')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAlabaster,
      appBar: AppBar(
        title: Text(
          _editing ? 'Edit Boarder' : 'Register Boarder',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline_rounded, color: kOlive),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter the tenant name' : null,
            ),
            const SizedBox(height: 14),

            // Room Type Selector Pills
            const Text(
              'Room Category',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kInk),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['Solo Room', 'Twin Sharing', 'Bedspace'].map((type) {
                final sel = _roomType == type;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: type == 'Bedspace' ? 0 : 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _roomType = type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: sel ? kOlive : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          type,
                          style: TextStyle(
                            color: sel ? Colors.white : kMuted,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _room,
                    decoration: const InputDecoration(
                      labelText: 'Room / Bed #',
                      prefixIcon: Icon(Icons.meeting_room_outlined, color: kOlive),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter room' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _due,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Due Day (1–31)',
                      prefixIcon: Icon(Icons.event_outlined, color: kOlive),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n < 1 || n > 31) return '1 to 31';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _rent,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Monthly Rent',
                      prefixText: '₱ ',
                    ),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Invalid rent';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _deposit,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Deposit (opt)',
                      prefixText: '₱ ',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _contact,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number (optional)',
                prefixIcon: Icon(Icons.phone_outlined, color: kOlive),
              ),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return null;
                if (!RegExp(r'^[0-9+\- ]{7,15}$').hasMatch(s)) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _emergency,
              decoration: const InputDecoration(
                labelText: 'Emergency Contact (optional)',
                prefixIcon: Icon(Icons.contact_emergency_outlined, color: kOlive),
              ),
            ),
            const SizedBox(height: 14),

            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(20),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Move-in Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined, color: kOlive),
                ),
                child: Text(
                  DateFormat.yMMMd().format(_moveIn),
                  style: const TextStyle(fontWeight: FontWeight.w600, color: kInk),
                ),
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Room / Utility Notes (optional)',
                prefixIcon: Icon(Icons.notes_rounded, color: kOlive),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _save,
                child: Text(_editing ? 'Save Boarder Changes' : 'Save Boarder'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
