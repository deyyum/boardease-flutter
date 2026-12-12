import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tenant_tile.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;
  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _quickFilter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TenantProvider>();
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 0);
    final ratio = p.expected > 0 ? (p.collected / p.expected).clamp(0.0, 1.0) : 0.0;

    final filteredTenants = p.tenants.where((t) {
      final st = p.statusOf(t);
      if (_quickFilter == 'Paid' && st != 'Paid') return false;
      if (_quickFilter == 'Unpaid' && st == 'Paid') return false;
      if (_quickFilter == 'Overdue' && st != 'Overdue') return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        return t.name.toLowerCase().contains(q) || t.room.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: kAlabaster,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
          children: [
            // Top Reference Header: Two-line title on left + pill search bar on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.houseName.split(' ').first,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                        height: 1.15,
                      ),
                    ),
                    const Text(
                      'BoardEase',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(fontSize: 13.5, color: kInk),
                      decoration: const InputDecoration(
                        hintText: 'Search room or tenant...',
                        hintStyle: TextStyle(color: kMuted, fontSize: 13),
                        prefixIcon: Icon(Icons.search_rounded, color: kMuted, size: 20),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // "Filter Status" row matching Reference Screen 2 ("Choose an animal" + Olive/Stone pills)
            Row(
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Overview', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kInk)),
                    Text('by status', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kInk)),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Unpaid', 'Paid', 'Overdue'].map((tab) {
                        final selected = _quickFilter == tab;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _quickFilter = tab),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected ? kOlive : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                tab,
                                style: TextStyle(
                                  color: selected ? Colors.white : kMuted,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Dual Reference Showcase Cards: Terracotta Card (Left) + Muted Olive Card (Right)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onNavigateTab?.call(2),
                    child: Container(
                      height: 196,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kTerracotta,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  DateFormat('MMM yyyy').format(DateTime.now()),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Image.asset('assets/images/calendar.png', height: 42),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'Rent Collected',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            money.format(p.collected),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: Colors.white.withValues(alpha: 0.35),
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'of ${money.format(p.expected)} goal',
                            style: const TextStyle(color: Colors.white, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onNavigateTab?.call(1),
                    child: Container(
                      height: 196,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kOlive,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${p.vacantSlots} Vacant',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Image.asset('assets/images/house.png', height: 44),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'Active Boarders',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${p.tenants.length} / ${p.totalCapacity}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.check_circle_outline, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${p.paidCount} Paid • ${p.unpaid.length} Due',
                                style: const TextStyle(color: Colors.white, fontSize: 11.5),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.houseAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Quick Action Bar + Tenants List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _quickFilter == 'All' ? 'Boarder Directory' : '$_quickFilter Boarders',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
                  ),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: kOlive),
                  label: const Text(
                    'Add Tenant',
                    style: TextStyle(color: kOlive, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: filteredTenants.isEmpty
                  ? EmptyState(
                      p.tenants.isEmpty
                          ? 'No tenants added yet.\nTap "+ Add Tenant" to register a room.'
                          : 'No boarders match "$_quickFilter".',
                      asset: _quickFilter == 'Unpaid'
                          ? 'assets/images/tea.png'
                          : 'assets/images/key.png',
                    )
                  : Column(
                      children: List.generate(filteredTenants.length, (i) {
                        final t = filteredTenants[i];
                        return Column(
                          children: [
                            TenantTile(
                              tenant: t,
                              highlighted: i % 2 == 0,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TenantDetailScreen(tenantId: t.id),
                                ),
                              ),
                            ),
                            if (i < filteredTenants.length - 1)
                              const Divider(height: 1, color: kAlabaster),
                          ],
                        );
                      }),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}