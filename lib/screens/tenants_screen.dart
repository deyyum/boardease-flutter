import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tenant_tile.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_detail_screen.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({super.key});
  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  String _filter = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TenantProvider>();
    final list = p.tenants.where((t) {
      final st = p.statusOf(t);
      if (_filter == 'Paid' && st != 'Paid') return false;
      if (_filter == 'Unpaid' && st == 'Paid') return false;
      if (_filter == 'Overdue' && st != 'Overdue') return false;
      final q = _query.toLowerCase();
      return q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.room.toLowerCase().contains(q) ||
          t.roomType.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: kAlabaster,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tenants',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        '${p.tenants.length} active • ${p.vacantSlots} beds vacant',
                        style: const TextStyle(color: kMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kOlive,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('New', style: TextStyle(fontSize: 13.5)),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search name, room number, or room type...',
                  prefixIcon: Icon(Icons.search_rounded, color: kMuted),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Paid', 'Unpaid', 'Overdue'].map((f) {
                    final sel = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = f),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? kOlive : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              color: sel ? Colors.white : kMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: list.isEmpty
                  ? EmptyState(
                      p.tenants.isEmpty
                          ? 'No tenants yet.\nTap "New" above to add your first tenant.'
                          : 'No tenants match your search or filter.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 115),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final t = list[i];
                        return Dismissible(
                          key: ValueKey(t.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            decoration: BoxDecoration(
                              color: kOverdue,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                          ),
                          confirmDismiss: (_) => confirmDialog(
                            context,
                            'Remove tenant?',
                            'Delete ${t.name} and all payment records?',
                          ),
                          onDismissed: (_) {
                            context.read<TenantProvider>().deleteTenant(t.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Tenant removed')),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TenantTile(
                              tenant: t,
                              highlighted: i % 2 == 0,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TenantDetailScreen(tenantId: t.id),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}