import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
// شلنا الـ SharedPreferences من هون
import 'package:hair_care_app/product_database.dart'; 
// ضفنا مسار قاعدة البيانات تبعتنا
import 'package:hair_care_app/views/expiry_dashboard.dart';
import 'package:hair_care_app/views/product_detail_screen.dart';
import 'package:hair_care_app/services/cabinet_service.dart';
import 'package:hair_care_app/services/notification_service.dart';
import 'package:hair_care_app/widgets/safe_asset_image.dart';

class CabinetScreen extends StatefulWidget {
  const CabinetScreen({super.key});

  @override
  State<CabinetScreen> createState() => _CabinetScreenState();
}

class _CabinetScreenState extends State<CabinetScreen> {
  List<String> _ownedIds = [];
  List<String> _favIds = [];
  Map<String, DateTime> _expiryDates = {};
  bool _isLoading = true;

  bool _showOwnedOnly = false;
  bool _showFavsOnly = false;
  String _sortOrder = 'none';
  
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadCabinet();
  }

  // 🧠 التحديث الأول: القراءة من SQLite بدل SharedPreferences
  Future<void> _loadCabinet() async {
    final data = await CabinetService.instance.getCabinet();
    if (!mounted) return;
    final expiryDates = await CabinetService.instance.getExpiryDates();
    if (!mounted) return;
    setState(() {
      _ownedIds = data['owned'] ?? [];
      _favIds = data['fav'] ?? [];
      _expiryDates = expiryDates;
      _isLoading = false;
    });
  }

  Future<void> _toggleOwned(String id) async {
    if (!_ownedIds.contains(id)) {
      final pickedDate = await showDatePicker(
        context: context,
        helpText: "Select product expiry date",
        initialDate: DateTime.now().add(const Duration(days: 120)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 3650)),
      );
      if (pickedDate == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Expiry date is required for owned products."),
            backgroundColor: Colors.pink[400],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            margin: const EdgeInsets.all(20),
          ),
        );
        return;
      }
      if (!mounted) return;
      _expiryDates[id] = pickedDate;
      final product = AuraHairProducts.curatedProducts.firstWhere((p) => p.id == id);
      await NotificationService.instance.scheduleProductExpiryReminder(
        id: id.hashCode.abs(),
        productName: product.name,
        expiryDate: pickedDate,
      );
      if (!mounted) return;
    }

    setState(() {
      if (_ownedIds.contains(id)) {
        _ownedIds.remove(id);
        _favIds.remove(id); 
        _expiryDates.remove(id);
      } else {
        _ownedIds.add(id);
      }
    });
    _saveCabinet();
  }

  Future<void> _toggleFav(String id) async {
    setState(() {
      if (_favIds.contains(id)) {
        _favIds.remove(id);
      } else {
        _favIds.add(id);
      }
    });
    _saveCabinet();
  }

  // 🧠 التحديث الثاني: الحفظ في SQLite بدل SharedPreferences
  Future<void> _saveCabinet() async {
    await CabinetService.instance.saveCabinet(
      _ownedIds,
      _favIds,
      expiryDates: _expiryDates,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _cabinetGlassRow({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.pink.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE8D5F0).withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 6),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: const Color(0xFFFFE4ED).withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.pink)));

    List<Product> displayedProducts = List.from(AuraHairProducts.curatedProducts);

    if (_showOwnedOnly) displayedProducts = displayedProducts.where((p) => _ownedIds.contains(p.id)).toList();
    if (_showFavsOnly) displayedProducts = displayedProducts.where((p) => _favIds.contains(p.id)).toList();

    if (_sortOrder == 'low_to_high') {
      displayedProducts.sort((a, b) => a.priceTier.length.compareTo(b.priceTier.length));
    } else if (_sortOrder == 'high_to_low') {
      displayedProducts.sort((a, b) => b.priceTier.length.compareTo(a.priceTier.length));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("MY AURA CABINET ✨", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_note, color: Colors.black87),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpiryDashboardScreen(expiryDates: _expiryDates),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text("Owned"),
                    selected: _showOwnedOnly,
                    onSelected: (val) => setState(() => _showOwnedOnly = val),
                    selectedColor: Colors.pink[50],
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey[200]!)),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text("Favorites"),
                    selected: _showFavsOnly,
                    onSelected: (val) => setState(() => _showFavsOnly = val),
                    selectedColor: Colors.pink[50],
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey[200]!)),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    child: Chip(
                      label: Row(
                        children: [
                          Text(_sortOrder == 'none' ? "Sort by Price" : (_sortOrder == 'low_to_high' ? "Low to High" : "High to Low")),
                          const Icon(Icons.arrow_drop_down, size: 18),
                        ],
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey[200]!)),
                    ),
                    onSelected: (val) => setState(() => _sortOrder = val),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'none', child: Text("No Sorting")),
                      const PopupMenuItem(value: 'low_to_high', child: Text("Low to High")),
                      const PopupMenuItem(value: 'high_to_low', child: Text("High to Low")),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: _showOwnedOnly && displayedProducts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.spa_outlined, size: 52, color: Colors.pink[200]),
                          const SizedBox(height: 22),
                          Text(
                            "Your cabinet is waiting for its first luxury product 🤍",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                              color: Colors.pink.shade900.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "Turn off the Owned filter to explore the library, then tap the checkmark to add a product with an expiry date.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, height: 1.4, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  )
                : RawScrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    thumbColor: Colors.pink[200],
                    radius: const Radius.circular(10),
                    thickness: 5,
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(20),
                      itemCount: displayedProducts.length,
                      separatorBuilder: (context, index) {
                        final product = displayedProducts[index];
                        final isHighlight = _ownedIds.contains(product.id) && _favIds.contains(product.id);
                        return isHighlight ? const SizedBox(height: 8) : const Divider(height: 30, color: Color(0xFFEEEEEE));
                      },
                      itemBuilder: (context, index) {
                        final product = displayedProducts[index];
                        final isOwned = _ownedIds.contains(product.id);
                        final isFav = _favIds.contains(product.id);
                        final bool isHighlight = isOwned && isFav;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailScreen(
                                    product: product,
                                    expiryDate: _expiryDates[product.id],
                                  ),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(15),
                              child: _cabinetGlassRow(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isHighlight ? Colors.pink[50]!.withValues(alpha: 0.32) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    children: [
                                      const SizedBox(width: 10),
                                      SafeAssetImage(path: product.imagePath, width: 50, height: 50, fit: BoxFit.contain),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
                                            const SizedBox(height: 4),
                                            Text("${product.brand} • ${product.category}", style: TextStyle(color: Colors.grey[700], fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(isOwned ? Icons.check_circle : Icons.check_circle_outline, color: isOwned ? Colors.black87 : Colors.grey[300], size: 22),
                                        onPressed: () => _toggleOwned(product.id),
                                      ),
                                      IconButton(
                                        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.pink[300] : Colors.grey[300], size: 22),
                                        onPressed: () => _toggleFav(product.id),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}