import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hair_care_app/product_database.dart';
import 'package:hair_care_app/views/product_detail_screen.dart';

class ExpiryDashboardScreen extends StatelessWidget {
  final Map<String, DateTime> expiryDates;

  const ExpiryDashboardScreen({super.key, required this.expiryDates});

  @override
  Widget build(BuildContext context) {
    final entries = expiryDates.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "EXPIRY DASHBOARD",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1.4),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: entries.isEmpty
          ? Center(
              child: Text(
                "No owned products with expiry dates yet.",
                style: TextStyle(color: Colors.grey[600]),
              ),
            )
          : Scrollbar(
              thumbVisibility: true,
              child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemBuilder: (context, index) {
                final item = entries[index];
                final product = AuraHairProducts.curatedProducts.firstWhere(
                  (p) => p.id == item.key,
                  orElse: () => AuraHairProducts.curatedProducts.first,
                );
                final daysLeft = item.value.difference(DateTime.now()).inDays;
                final bool warningWindow = daysLeft <= 30;
                final Color badgeBg = warningWindow ? Colors.red.shade100 : Colors.pink[50]!.withValues(alpha: 0.55);
                final Color badgeFg = warningWindow ? Colors.red.shade800 : Colors.pink[700]!;

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailScreen(
                            product: product,
                            expiryDate: item.value,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.pink[50]!.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.pink[100]!),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                const SizedBox(height: 4),
                                Text("EXP: ${DateFormat('dd/MM/yyyy').format(item.value)}", style: TextStyle(color: Colors.grey[800], fontSize: 12)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              daysLeft >= 0 ? "$daysLeft d" : "Expired",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: badgeFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemCount: entries.length,
            ),
            ),
    );
  }
}
