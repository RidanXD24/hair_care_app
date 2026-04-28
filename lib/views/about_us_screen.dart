import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDFE),
      appBar: AppBar(
        title: const Text("About Us", style: TextStyle(color: Color(0xFFBC4B77), fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 2)),
        centerTitle: true,
        backgroundColor: const Color(0xFFFFFDFE),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFBC4B77)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xFFFDECF2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFF6D3E1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.auto_awesome, size: 46, color: Color(0xFFBC4B77)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text("Aura is a high-end ritual companion for intelligent hair care.", 
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey[700])),
            const SizedBox(height: 28),
            Center(
              child: GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (dialogContext) => Dialog(
                    insetPadding: const EdgeInsets.all(16),
                    backgroundColor: Colors.transparent,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/ritual_trio.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFFDECF2),
                          alignment: Alignment.center,
                          child: const Icon(Icons.auto_awesome, size: 72, color: Color(0xFFBC4B77)),
                        ),
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFBC4B77).withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Image.asset(
                        'assets/images/ritual_trio.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFFFDECF2),
                          alignment: Alignment.center,
                          child: const Icon(Icons.auto_awesome, size: 48, color: Color(0xFFBC4B77)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            _buildInfoCard("Mission", "Aura blends luxury design with practical intelligence. We help users create consistent, personalized rituals powered by their hair profile and owned tools."),
            const SizedBox(height: 20),
            _buildInfoCard("Philosophy", "Beauty routines should feel calm, premium, and purposeful. Aura keeps guidance minimal, elegant, and scientifically mindful."),
            const SizedBox(height: 50),
            Text("Version 2.0.0", style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF6D3E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFBC4B77), fontSize: 14)),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87)),
        ],
      ),
    );
  }
}