import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hair_care_app/product_database.dart';
import 'package:hair_care_app/widgets/safe_asset_image.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final DateTime? expiryDate;

  const ProductDetailScreen({super.key, required this.product, this.expiryDate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(product.brand, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => showDialog(
                context: context,
                builder: (dialogContext) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(12),
                      child: InteractiveViewer(
                        child: SafeAssetImage(path: product.imagePath, fit: BoxFit.contain, iconSize: 90),
                      ),
                    ),
                  ),
                ),
              ),
              child: Hero(
                tag: product.id,
                child: InteractiveViewer(
                  panEnabled: false,
                  boundaryMargin: const EdgeInsets.all(20),
                  minScale: 1,
                  maxScale: 3,
                  child: SafeAssetImage(path: product.imagePath, height: 250, fit: BoxFit.contain, iconSize: 100),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.pink[50], borderRadius: BorderRadius.circular(20)),
              child: Text(product.category.toUpperCase(), style: TextStyle(color: Colors.pink[900], fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.5)),
            ),
            const SizedBox(height: 15),
            Text(product.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 10),
            Text("Price Category: ${product.priceTier}", style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w600)),
            const SizedBox(height: 30),
            if (expiryDate != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Center(
                  child: Text(
                    "EXP: ${DateFormat('dd/MM/yyyy').format(expiryDate!)}",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.pink[700], letterSpacing: 0.7),
                  ),
                ),
              ),
            const Align(alignment: Alignment.centerLeft, child: Text("Description", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink))),
            const SizedBox(height: 10),
            Text(product.description, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
            const SizedBox(height: 14),
            const Align(alignment: Alignment.centerLeft, child: Text("Aura Tip 🤍", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink))),
            const SizedBox(height: 8),
            Text(product.auraTip, style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87)),
            const SizedBox(height: 14),
            const Text(
              "If this product is nearing expiry and you won't finish it, consider sharing it with a friend or family member to reduce waste. ✨",
              style: TextStyle(fontSize: 13, height: 1.45, color: Colors.black54),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
