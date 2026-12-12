import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _capacity = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = context.read<TenantProvider>();
    _name.text = p.houseName;
    _address.text = p.houseAddress;
    _capacity.text = p.totalCapacity.toString();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<TenantProvider>().updatePropertySettings(
          name: _name.text.trim(),
          address: _address.text.trim(),
          capacity: int.parse(_capacity.text.trim()),
        );
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Boarding house profile saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAlabaster,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
          children: [
            const Text(
              'Boarding House',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: kInk,
                letterSpacing: -0.5,
              ),
            ),
            const Text(
              'Customize property details and offline storage',
              style: TextStyle(color: kMuted, fontSize: 13),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/house.png', height: 48),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Property Profile',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kInk),
                              ),
                              Text(
                                'Displayed on your dashboard header',
                                style: TextStyle(color: kMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: 'Boarding House Name',
                        fillColor: kAlabaster,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _address,
                      decoration: InputDecoration(
                        labelText: 'Location / Barangay',
                        fillColor: kAlabaster,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _capacity,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Total Room / Bed Capacity',
                        fillColor: kAlabaster,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null || n < 1) return 'Enter at least 1';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _save,
                        child: const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kAlabaster,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.restore_rounded, color: kOlive),
                    ),
                    title: const Text(
                      'Restore Demo Boarders',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      'Reload sample rooms & payment history for testing',
                      style: TextStyle(color: kMuted, fontSize: 12),
                    ),
                    onTap: () async {
                      if (await confirmDialog(
                        context,
                        'Restore sample data?',
                        'This replaces current entries with 5 sample boarders.',
                        action: 'Restore',
                        actionColor: kOlive,
                      )) {
                        if (!context.mounted) return;
                        await context.read<TenantProvider>().resetSampleData();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sample boarders restored')),
                        );
                      }
                    },
                  ),
                  const Divider(color: kAlabaster),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9E4E0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.delete_sweep_outlined, color: kOverdue),
                    ),
                    title: const Text(
                      'Clear All Records',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: kOverdue,
                      ),
                    ),
                    subtitle: const Text(
                      'Remove all tenants and payment receipts from device',
                      style: TextStyle(color: kMuted, fontSize: 12),
                    ),
                    onTap: () async {
                      if (await confirmDialog(
                        context,
                        'Clear all data?',
                        'All tenants and payment records will be permanently deleted.',
                        action: 'Clear',
                      )) {
                        if (!context.mounted) return;
                        await context.read<TenantProvider>().clearAll();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All data cleared')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kSageSoft.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.offline_pin_outlined, color: kOlive),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'BoardEase v2.0 • 100% offline local storage via SharedPreferences. No credentials or API keys required.',
                      style: TextStyle(color: kInk, fontSize: 12, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
