import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/tenant_provider.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TenantProvider>();
    final money = NumberFormat.currency(symbol: '₱', decimalDigits: 0);
    final months = p.last6Months;
    final maxY = months.map((m) => m.value).fold(0.0, (a, b) => a > b ? a : b);
    final unpaid = p.unpaid;

    return Scaffold(
      backgroundColor: kAlabaster,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 115),
          children: [
            const Text(
              'Rent Ledger',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: kInk,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Collection summary for ${DateFormat('MMMM yyyy').format(DateTime.now())}',
              style: const TextStyle(color: kMuted, fontSize: 13),
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: _statBox(
                    'Collected',
                    money.format(p.collected),
                    kOlive,
                    Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statBox(
                    'Remaining',
                    money.format(p.remaining),
                    kTerracotta,
                    Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 6-Month Bar Chart Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '6-Month Collections',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kInk),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kAlabaster,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'PHP (₱)',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kOlive),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 175,
                    child: BarChart(
                      BarChartData(
                        maxY: maxY == 0 ? 100 : maxY * 1.25,
                        gridData: const FlGridData(drawVerticalLine: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (v, _) {
                                final i = v.toInt();
                                if (i < 0 || i >= months.length) return const SizedBox();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    DateFormat('MMM').format(months[i].key),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: i == months.length - 1
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: i == months.length - 1 ? kInk : kMuted,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0; i < months.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: months[i].value,
                                  color: i == months.length - 1 ? kTerracotta : kOlive,
                                  width: 24,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Pending Collections List
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pending in ${DateFormat('MMMM').format(DateTime.now())}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kInk),
                  ),
                  const SizedBox(height: 8),
                  if (p.tenants.isEmpty)
                    const EmptyState('Add tenants to start tracking rent payments.')
                  else if (unpaid.isEmpty)
                    const EmptyState(
                      'All monthly rent has been collected!',
                      asset: 'assets/images/tea.png',
                    )
                  else
                    ...unpaid.map(
                      (t) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: kSageSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                t.room,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: kInk,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: kInk,
                                    ),
                                  ),
                                  Text(
                                    '${money.format(t.rent)} • ${p.statusOf(t)} (Due ${t.dueDay}th)',
                                    style: TextStyle(
                                      color: statusColor(p.statusOf(t)),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: kOlive,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () async {
                                await context.read<TenantProvider>().markPaid(t);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${t.name} marked as paid')),
                                );
                              },
                              child: const Text('Mark Paid', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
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

  Widget _statBox(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: fg.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: fg,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'This month',
            style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
