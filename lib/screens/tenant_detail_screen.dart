import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/tenant.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'add_edit_tenant_screen.dart';

class TenantDetailScreen extends StatelessWidget {
  final String tenantId;
  const TenantDetailScreen({super.key, required this.tenantId});

  Future<void> _showRecordPaymentSheet(BuildContext context, Tenant t) async {
    String selectedMethod = 'GCash';
    final refCtrl = TextEditingController();
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 0);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Record Rent Payment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kInk),
              ),
              const SizedBox(height: 4),
              Text(
                '${t.name} • Room ${t.room} (${money.format(t.rent)})',
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
              const SizedBox(height: 18),
              const Text(
                'Payment Method',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: kInk),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['GCash', 'Maya', 'Cash', 'Bank Transfer'].map((m) {
                  final sel = selectedMethod == m;
                  return ChoiceChip(
                    label: Text(m),
                    selected: sel,
                    selectedColor: kOlive,
                    backgroundColor: kAlabaster,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : kInk,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => setModalState(() => selectedMethod = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: refCtrl,
                decoration: InputDecoration(
                  labelText: 'Reference / Receipt No. (optional)',
                  fillColor: kAlabaster,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: () async {
                    await context.read<TenantProvider>().markPaid(
                          t,
                          method: selectedMethod,
                          referenceNo: refCtrl.text,
                        );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Recorded ${money.format(t.rent)} via $selectedMethod'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text('Confirm ${money.format(t.rent)} Payment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TenantProvider>();
    final t = p.byId(tenantId);
    if (t == null) {
      return const Scaffold(body: Center(child: Text('Tenant not found')));
    }

    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 0);
    final paid = p.isPaid(t);
    final status = p.statusOf(t);
    final history = [...t.payments]..sort((a, b) => b.paidOn.compareTo(a.paidOn));

    return Scaffold(
      backgroundColor: kAlabaster,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar matching Reference Screen 3 (circular back button & action buttons)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Boarder Profile',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kInk),
                  ),
                  Row(
                    children: [
                      _circleBtn(
                        icon: Icons.edit_outlined,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AddEditTenantScreen(tenant: t)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _circleBtn(
                        icon: Icons.delete_outline_rounded,
                        iconColor: kOverdue,
                        onTap: () async {
                          if (await confirmDialog(
                            context,
                            'Remove tenant?',
                            'Delete ${t.name} and all payment records?',
                          )) {
                            if (!context.mounted) return;
                            await context.read<TenantProvider>().deleteTenant(t.id);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Top Illustration + Room Badge
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Image.asset(
                    paid ? 'assets/images/tea.png' : 'assets/images/key.png',
                    height: 112,
                  ),
                  const SizedBox(height: 6),
                  StatusChip(status),
                ],
              ),
            ),

            // Two-tier Reference Screen 3 Bottom Sheet (Olive Summary Header + White Sheet Body)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: kOlive,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: Column(
                  children: [
                    // Olive Tier: Monthly Rent, Due Day, and Action Pill Button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                money.format(t.rent),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Monthly Rent',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 22),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Every ${t.dueDay}th',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Due Date',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kInk,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: paid ? null : () => _showRecordPaymentSheet(context, t),
                            icon: Icon(
                              paid ? Icons.check_circle_rounded : Icons.payments_rounded,
                              size: 16,
                              color: paid ? kPaid : kOlive,
                            ),
                            label: Text(
                              paid ? 'Paid' : 'Pay Now',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // White Inner Curved Sheet
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                        ),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: kTerracotta.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    t.room,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: kInk,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.name,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: kInk,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${t.roomType} • Moved in ${DateFormat.yMMMd().format(t.moveIn)}',
                                        style: const TextStyle(color: kMuted, fontSize: 12.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: kAlabaster,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  _detailRow(
                                    Icons.phone_outlined,
                                    'Contact Number',
                                    t.contact.isEmpty ? 'Not provided' : t.contact,
                                  ),
                                  const Divider(height: 18, color: kGreige),
                                  _detailRow(
                                    Icons.shield_outlined,
                                    'Security Deposit',
                                    t.deposit > 0 ? money.format(t.deposit) : 'None',
                                  ),
                                  if (t.emergencyContact.isNotEmpty) ...[
                                    const Divider(height: 18, color: kGreige),
                                    _detailRow(
                                      Icons.contact_emergency_outlined,
                                      'Emergency Contact',
                                      t.emergencyContact,
                                    ),
                                  ],
                                  if (t.notes.isNotEmpty) ...[
                                    const Divider(height: 18, color: kGreige),
                                    _detailRow(Icons.notes_rounded, 'Room Notes', t.notes),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 22),
                            const Text(
                              'Payment Receipts',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                              ),
                            ),
                            const SizedBox(height: 10),

                            if (history.isEmpty)
                              const EmptyState('No payments recorded yet.')
                            else
                              ...history.map(
                                (pay) => Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: kAlabaster,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8EFE2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.check_rounded, color: kPaid, size: 18),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              DateFormat('MMMM yyyy')
                                                  .format(DateTime.parse('${pay.month}-01')),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                                color: kInk,
                                              ),
                                            ),
                                            Text(
                                              '${pay.method} • ${DateFormat.yMMMd().format(pay.paidOn)}',
                                              style: const TextStyle(color: kMuted, fontSize: 11.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        money.format(pay.amount),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5,
                                          color: kInk,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.undo_rounded, size: 19, color: kMuted),
                                        tooltip: 'Undo payment',
                                        onPressed: () async {
                                          if (await confirmDialog(
                                            context,
                                            'Undo payment?',
                                            'This will mark ${pay.month} as unpaid again.',
                                            action: 'Undo',
                                          )) {
                                            if (!context.mounted) return;
                                            context.read<TenantProvider>().removePayment(t, pay.id);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = kInk,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: kOlive),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(color: kMuted, fontSize: 13)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: kInk),
          ),
        ),
      ],
    );
  }
}
