import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'registration_screen.dart';
import 'cabinet_screen.dart';
import 'about_us_screen.dart';
import 'package:hair_care_app/product_database.dart';
import 'package:hair_care_app/ritual_recommendation.dart';
import 'package:hair_care_app/services/auth_service.dart';
import 'package:hair_care_app/services/cabinet_service.dart';
import 'package:hair_care_app/services/notification_service.dart';
import 'package:hair_care_app/services/profile_service.dart';

class AuraHomePage extends StatefulWidget {
  const AuraHomePage({super.key});

  @override
  State<AuraHomePage> createState() => _AuraHomePageState();
}

class _AuraHomePageState extends State<AuraHomePage> with TickerProviderStateMixin {
  bool _isLoading = true; 
  bool _isRegistered = false; 
  String _userName = "";
  String _hairType = "Wavy"; 
  String _dysonDevice = "Airwrap"; 
  String _ritualDepth = "Ultimate"; 
  String _scalpGoal = "Treat Dandruff/Dryness";
  int _currentStep = 0; 
  String? _selectedWash; 
  String? _stylingChoice;

  List<String> _ownedIds = [];
  List<String> _favIds = [];
  Map<String, DateTime> _expiryDates = {};
  double _airwrapHealth = 1.0;
  double _airstraitHealth = 1.0;
  int _streakDays = 0;
  DateTime? _lastRitualAt;
  bool _notificationPrompted = false;

  final math.Random _rng = math.Random();

  final TextEditingController _nameController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _filterCleanPulseController;
  /// Short device key while pulse plays: `Airwrap` or `Airstrait`.
  String? _filterPulseForDevice;

  @override
  void initState() {
    super.initState();
    _filterCleanPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadUserData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _filterCleanPulseController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final profile = await ProfileService.instance.getProfile();
    if (!mounted) return;
    final cabinet = await CabinetService.instance.getCabinet();
    if (!mounted) return;
    final expiryDates = await CabinetService.instance.getExpiryDates();
    if (!mounted) return;

    setState(() {
      if (profile != null) {
        _userName = profile['name'];
        _nameController.text = _userName; 
        _hairType = profile['hair_type'];
        _dysonDevice = profile['dyson_device'];
        _ritualDepth = profile['ritual_depth'];
        _scalpGoal = (profile['scalp_goal'] ?? "Treat Dandruff/Dryness").toString();
        _notificationPrompted = (profile['notification_prompted'] ?? false) as bool;
        _airwrapHealth = profile['airwrap_health'];
        _airstraitHealth = profile['airstrait_health'];
        _streakDays = profile['streak_days'];
        _lastRitualAt = profile['last_ritual_at'] as DateTime?;
        _isRegistered = true;
      } else {
        _isRegistered = false;
      }

      _ownedIds = cabinet['owned'] ?? [];
      _favIds = cabinet['fav'] ?? [];
      _expiryDates = expiryDates;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile({bool wipeLastRitual = false}) async {
    if (_userName.isNotEmpty) {
      await ProfileService.instance.saveProfile({
        'name': _userName,
        'hair_type': _hairType,
        'dyson_device': _dysonDevice,
        'ritual_depth': _ritualDepth,
        'scalp_goal': _ritualDepth == "Ultimate" ? _scalpGoal : null,
        'notification_prompted': _notificationPrompted,
        'airwrap_health': _airwrapHealth,
        'airstrait_health': _airstraitHealth,
        'streak_days': _streakDays,
        'last_ritual_at': _lastRitualAt,
        if (wipeLastRitual) 'wipe_last_ritual': true,
      });
      if (!mounted) return;
      setState(() => _isRegistered = true);
    }
  }

  void _cancelRoutine() {
    setState(() {
      _currentStep = 0;
      _selectedWash = null;
      _stylingChoice = null;
    });
  }

  Product? _findBestProduct(
    String category, {
    List<String> preferredIds = const [],
    List<String> excludedIds = const [],
  }) {
    return findBestInCategory(
      category,
      _hairType,
      ownedIds: _ownedIds.toSet(),
      favIds: _favIds.toSet(),
      random: _rng,
      preferredIds: preferredIds,
      excludedIds: excludedIds.toSet(),
    );
  }

  Future<void> _completeRoutine() async {
    if (!mounted) return;
    final now = DateTime.now();
    final streakUp = applyConsistencyStreak(
      now: now,
      lastRitualAt: _lastRitualAt,
      currentStreak: _streakDays,
    );
    setState(() {
      const double degradation = 0.025;

      if (_stylingChoice?.contains("airwrap") == true) {
        _airwrapHealth = (_airwrapHealth - degradation).clamp(0.0, 1.0);
      } else if (_stylingChoice?.contains("airstrait") == true) {
        _airstraitHealth = (_airstraitHealth - degradation).clamp(0.0, 1.0);
      }

      _streakDays = streakUp.newStreak;
      _lastRitualAt = streakUp.newLastRitualAt;
      _currentStep = 0;
      _selectedWash = null;
      _stylingChoice = null;
    });

    await _saveProfile();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "✨ Routine complete! Consistency: ${streakUp.newStreak} day${streakUp.newStreak == 1 ? "" : "s"}. 🌸",
        ),
        backgroundColor: Colors.pink,
      ),
    );
  }

  Future<void> _resetFilterHealth(String device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Filter Reset"),
        content: const Text("Have you cleaned your filter?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Not yet"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text("Yes, reset", style: TextStyle(color: Colors.pink[400], fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    if (!mounted) return;
    setState(() {
      if (device == "Airwrap") {
        _airwrapHealth = 1.0;
        _filterPulseForDevice = "Airwrap";
      } else {
        _airstraitHealth = 1.0;
        _filterPulseForDevice = "Airstrait";
      }
    });
    _filterCleanPulseController.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _filterPulseForDevice = null);
      _filterCleanPulseController.reset();
    });
    await _saveProfile();
    if (!mounted) return;
  }

  void _showProductImagePreview(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              Material(
                color: const Color(0xFF0D0D0D),
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.88,
                    maxWidth: MediaQuery.sizeOf(context).width * 0.95,
                  ),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.2,
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Padding(
                        padding: EdgeInsets.all(48.0),
                        child: Icon(Icons.spa, color: Colors.white, size: 64),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton.filledTonal(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDetail(Product? product, String categoryFallback) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (product?.imagePath == null) return;
                    _showProductImagePreview(product!.imagePath);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 88,
                      height: 88,
                      color: Colors.pink[50],
                      child: product?.imagePath != null
                          ? Image.asset(
                              product!.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Icon(Icons.spa, color: Colors.pink[300], size: 34),
                            )
                          : Icon(Icons.spa, color: Colors.pink[300], size: 34),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(product?.category.toUpperCase() ?? categoryFallback.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.pink[300])),
            Text(product?.name ?? "Product", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            if (product != null) Text(product.brand, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Text(product?.tip ?? "Apply as directed.", style: const TextStyle(fontSize: 16, height: 1.4)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Hero image for share / ritual summary from current styling and profile.
  String _routineShareImageAsset() {
    final s = _stylingChoice;
    if (s != null && s.contains('airstrait')) return 'assets/images/sleek_airstrait.jpg';
    if (s == 'airwrap_dry' && _hairType == 'Straight' && (_dysonDevice == 'Airwrap' || _dysonDevice == 'Both')) {
      return 'assets/images/straight_airwrap_dry.jpg';
    }
    if (s == 'airwrap_dry') return 'assets/images/curly_diffuser.jpg';
    if (s != null && s.contains('airwrap')) return 'assets/images/wavy_airwrap.jpg';
    if (s == 'natural' && _hairType == 'Straight') {
      return 'assets/images/straightHairZoom.jpg';
    }
    if (s == 'natural' && _hairType == 'Wavy') return 'assets/images/wavy_natural.jpg';
    if (s == 'natural' && _hairType == 'Curly') {
      return 'assets/images/naturalCurlyZoom.jpg';
    }
    return 'assets/images/wavy_airwrap.jpg';
  }

  /// Share-dialog hero. Natural (Straight/Curly) uses [BoxFit.contain] with max bounds so the full illustration is visible (no cover crop).
  Widget _buildShareRitualHero(String heroPath) {
    final bool fullFrameNatural =
        _stylingChoice == 'natural' && (_hairType == 'Straight' || _hairType == 'Curly');
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.pink.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: fullFrameNatural
            ? Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.48,
                    maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                  ),
                  child: Image.asset(
                    heroPath,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.pink[50],
                      height: 200,
                      alignment: Alignment.center,
                      child: Icon(Icons.spa, color: Colors.pink[300], size: 40),
                    ),
                  ),
                ),
              )
            : AspectRatio(
                aspectRatio: 1.12,
                child: Image.asset(
                  heroPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.pink[50],
                    alignment: Alignment.center,
                    child: Icon(Icons.spa, color: Colors.pink[300], size: 40),
                  ),
                ),
              ),
      ),
    );
  }

  /// Registered Dyson tools from profile (Airwrap / Airstrait / Both).
  List<({String label, String shortName, double health})> _activeDysonFilters() {
    final list = <({String label, String shortName, double health})>[];
    if (_dysonDevice == "Airwrap" || _dysonDevice == "Both") {
      list.add((label: "Dyson Airwrap", shortName: "Airwrap", health: _airwrapHealth));
    }
    if (_dysonDevice == "Airstrait" || _dysonDevice == "Both") {
      list.add((label: "Dyson Airstrait", shortName: "Airstrait", health: _airstraitHealth));
    }
    return list;
  }

  void _showDysonFilterGuide(String device) {
    final String method = device == "Airwrap"
        ? "1. Remove the magnetic filter cage from the base.\n2. Use the Dyson cleaning brush under warm running water to gently clear the mesh.\n3. Air dry completely before reattaching."
        : "1. Slide the filter unit down to remove it.\n2. Wipe the mesh with a dry soft cloth or a clean, soft toothbrush—do not use water.\n3. Slide the filter back until it clicks.";
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Dyson $device Filter Care", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.pink[800])),
            const SizedBox(height: 10),
            const Text(
              "A clean filter is the heartbeat of your Dyson. Neglecting it severely restricts airflow, forcing the motor to overheat and significantly reducing the lifespan of your luxury tool. Consistent cleaning ensures optimal styling performance and protects your investment.",
              style: TextStyle(height: 1.45, fontSize: 13.5),
            ),
            const SizedBox(height: 14),
            Text(method, style: const TextStyle(height: 1.45, fontSize: 13.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicAlerts() {
    final expired = _expiryDates.entries.where((entry) => entry.value.difference(DateTime.now()).inDays <= 0).toList();
    Product? expiredProduct;
    if (expired.isNotEmpty) {
      final matches = AuraHairProducts.curatedProducts.where((p) => p.id == expired.first.key);
      if (matches.isNotEmpty) expiredProduct = matches.first;
    }

    final List<Widget> alerts = [];
    if (expiredProduct != null) {
      alerts.add(_alertCard(
        background: Colors.red.shade100,
        border: Colors.red.shade300,
        textColor: Colors.red.shade900,
        message: "⚠️ Expired Products Detected: Please discard ${expiredProduct.name} to protect your scalp health.",
      ));
    }

    // Dyson home alerts: only registered devices; hidden when every active filter is > 50%.
    final dysonDevices = _activeDysonFilters();
    if (dysonDevices.isNotEmpty && !dysonDevices.every((d) => d.health > 0.5)) {
      final urgent = dysonDevices.where((d) => d.health <= 0.2).toList()
        ..sort((a, b) => a.health.compareTo(b.health));
      if (urgent.isNotEmpty) {
        final d = urgent.first;
        final pct = (d.health * 100).round();
        alerts.add(_alertCard(
          background: Colors.red.shade100,
          border: Colors.red.shade400,
          textColor: Colors.red.shade900,
          message:
              "🚨 Urgent: ${d.label} filter health is critically low ($pct%). Clean the filter now to protect the motor and airflow.",
        ));
      } else {
        final gentle = dysonDevices.where((d) => d.health <= 0.5).toList()
          ..sort((a, b) => a.health.compareTo(b.health));
        if (gentle.isNotEmpty) {
          final d = gentle.first;
          final pct = (d.health * 100).round();
          alerts.add(_alertCard(
            background: const Color(0xFFFFF0E0),
            border: const Color(0xFFFFB366),
            textColor: const Color(0xFF7A4500),
            message:
                "🧹 Maintenance: ${d.label} filter is at $pct%. A quick clean soon will keep styling performance and airflow at their best.",
          ));
        }
      }
    }

    if (alerts.isEmpty) return const SizedBox.shrink();
    return Column(children: [...alerts, const SizedBox(height: 14)]);
  }

  Widget _alertCard({
    required Color background,
    required Color border,
    required Color textColor,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Text(message, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, height: 1.35)),
    );
  }

  String _storyStyleLabel() {
    final s = _stylingChoice;
    if (s == null) return '—';
    if (s.contains('airwrap')) return 'Dyson Airwrap';
    if (s.contains('airstrait')) return 'Dyson Airstrait';
    return 'Natural Air Dry';
  }

  Widget _auraGlassCard({required Widget child, BorderRadius? borderRadius}) {
    final r = borderRadius ?? BorderRadius.circular(25);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.74),
            borderRadius: r,
            border: Border.all(color: Colors.pink.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE8D5F0).withValues(alpha: 0.5),
                blurRadius: 22,
                offset: const Offset(0, 10),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: const Color(0xFFFFE4ED).withValues(alpha: 0.45),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  void _showStreakInfo() {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Aura Streak"),
        content: const Text(
          "Aura Streak: Tracks your consistency. Keep the chain alive by completing your scheduled wash or styling rituals!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildAuraFooter() {
    return Text(
      "© 2026 Aura Hair Care by Ridan. All rights reserved.",
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 10,
        height: 1.25,
        letterSpacing: 0.2,
        color: Colors.grey[500]?.withValues(alpha: 0.85),
        fontWeight: FontWeight.w400,
      ),
    );
  }

  void _showExportStory() {
    final heroPath = _routineShareImageAsset();
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: Colors.pink.withValues(alpha: 0.12), blurRadius: 30, offset: const Offset(0, 10))],
            border: Border.all(color: Colors.pink[50]!),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("MY AURA RITUAL ✨", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.pink[900], letterSpacing: 2)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.pink[50], borderRadius: BorderRadius.circular(20)),
                child: Text("$_userName's Daily Guide", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.pink[900], fontSize: 11)),
              ),
              const SizedBox(height: 26),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _storyStatCard(Icons.water_drop_outlined, "Wash Day", _selectedWash == "1" ? "Deep" : "Daily", const Color(0xFFFFEEF5)),
                  _storyStatCard(Icons.brush_outlined, "Style", _storyStyleLabel(), const Color(0xFFF4EEFF)),
                  _storyStatCard(Icons.local_fire_department_outlined, "Consistency", "$_streakDays Days", const Color(0xFFFFF2EB)),
                ],
              ),
              const SizedBox(height: 22),
              _buildShareRitualHero(heroPath),
              const SizedBox(height: 24),
              Text("Take a screenshot to share your progress!", style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: Icon(Icons.share_outlined, size: 18, color: Colors.pink[900]),
                  label: Text("Share", style: TextStyle(color: Colors.pink[900], fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.pink[200]!),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text("Close", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 4),
              _buildAuraFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _storyStatCard(IconData icon, String label, String value, Color color) => Container(
    constraints: const BoxConstraints(minWidth: 96, maxWidth: 140),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.pink[700], size: 16),
        const SizedBox(height: 6),
        Text(label.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 9.5, letterSpacing: 0.8, color: Colors.grey[500])),
        const SizedBox(height: 2),
        Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: Colors.black87)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.pink)));
    
    if (!_isRegistered) {
      return RegistrationScreen(
        nameController: _nameController, hairType: _hairType, dysonDevice: _dysonDevice, ritualDepth: _ritualDepth, scalpGoal: _scalpGoal,
        onNameChanged: (val) => _userName = val, onHairTypeChanged: (val) => setState(() => _hairType = val),
        onDysonChanged: (val) => setState(() => _dysonDevice = val), onDepthChanged: (val) => setState(() => _ritualDepth = val),
        onScalpGoalChanged: (val) => setState(() => _scalpGoal = val),
        onSave: () async {
          final firstSave = !_notificationPrompted;
          await _saveProfile();
          if (!mounted) return;
          if (firstSave) {
            await NotificationService.instance.requestPermissions();
            if (!mounted) return;
            _notificationPrompted = true;
            await _saveProfile();
          }
        },
      );
    }

    String deepWashLabel = _ritualDepth == "Ultimate" ? "Option 1: Oil + Scrub + Mask" : "Option 1: Scrub + Mask";

    List<Widget> stylingOptions = [
      _optionButton("Natural (Air Dry) 🌿", _stylingChoice == "natural", () => setState(() {_stylingChoice = "natural"; _currentStep = 3;}))
    ];

    if (_dysonDevice == "Airwrap") {
      stylingOptions.add(_optionButton("Dyson Airwrap Drying (No Styling) 💨", _stylingChoice == "airwrap_dry", () => setState(() {_stylingChoice = "airwrap_dry"; _currentStep = 3;})));
      stylingOptions.add(_optionButton("Dyson Airwrap Styling (Waves/Smooth) ✨", _stylingChoice == "airwrap_style", () => setState(() {_stylingChoice = "airwrap_style"; _currentStep = 3;})));
    } else if (_dysonDevice == "Airstrait") {
      stylingOptions.add(_optionButton("Dyson Airstrait Smoothing ✨", _stylingChoice == "airstrait_style", () => setState(() {_stylingChoice = "airstrait_style"; _currentStep = 3;})));
    } else if (_dysonDevice == "Both") {
      stylingOptions.add(_optionButton("Dyson Airwrap Styling 🌀", _stylingChoice == "airwrap_style", () => setState(() {_stylingChoice = "airwrap_style"; _currentStep = 3;})));
      stylingOptions.add(_optionButton("Dyson Airstrait Smoothing 📏", _stylingChoice == "airstrait_style", () => setState(() {_stylingChoice = "airstrait_style"; _currentStep = 3;})));
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: _currentStep > 0 
            ? IconButton(icon: const Icon(Icons.close, color: Colors.pink), onPressed: _cancelRoutine, tooltip: "Cancel Routine") 
            : null,
        title: const Text("AURA HAIR ✨", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Colors.pink)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        
        // 🧠 التعديل الجذري هون: الأزرار الثلاثة المطلوبة
        actions: [
          // كبسة الـ About Us
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.pink),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutUsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.pink),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (sheetContext) => SafeArea(
                  minimum: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      18,
                      18,
                      32 + MediaQuery.paddingOf(sheetContext).bottom,
                    ),
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline, color: Colors.pink),
                        title: const Text("Edit Profile"),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          setState(() {
                            _isRegistered = false;
                            _currentStep = 0;
                          });
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.mail_outline, color: Colors.pink),
                        title: const Text("Contact Us"),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _showContactUsDialog();
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.restart_alt, color: Colors.amber[800]),
                        title: const Text("Reset Streak"),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _confirmResetStreak();
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                  ),
                ),
              );
            },
          ),
          // كبسة الخزانة
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined, color: Colors.pink),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const CabinetScreen()));
              if (!mounted) return;
              await _loadUserData();
            },
          ),
          // كبسة الـ Logout مع الـ Dialog
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.pink),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Logout?"),
                  content: const Text(
                    "Are you sure you want to log out? You will need to log in again to access your routines.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context), 
                      child: const Text("Cancel")
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await AuthService.instance.logout();
                      },
                      child: const Text("Logout", style: TextStyle(color: Colors.red))
                    ),
                  ],
                ),
              );
            }
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Column(
                    children: [
                      _buildDynamicAlerts(),
                      _buildUserStatusHeader(),
                      const SizedBox(height: 12),
                      _buildDysonHealthCard(),
                      if (_currentStep == 0) ...[
                        const SizedBox(height: 24),
                        _buildWisdomCard(),
                      ],
                      const SizedBox(height: 24),
                      if (_currentStep >= 1) ...[
                        _buildQuestionContainer(
                          question: "Is it a wash day?",
                          options: [
                            _optionButton(deepWashLabel, _selectedWash == "1", () => setState(() {
                                  _selectedWash = "1";
                                  _currentStep = 2;
                                })),
                            _optionButton("Option 2: Shampoo + Conditioner", _selectedWash == "2", () => setState(() {
                                  _selectedWash = "2";
                                  _currentStep = 2;
                                })),
                          ],
                        ),
                      ],
                      if (_currentStep >= 2) ...[
                        _buildQuestionContainer(
                          question: "What's your styling plan?",
                          options: stylingOptions,
                        ),
                      ],
                      if (_currentStep >= 3) _buildFinalOrganizedRoutine(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
              child: _buildAuraFooter(),
            ),
          ),
        ],
      ),
      floatingActionButton: _currentStep == 0 
          ? FloatingActionButton.extended(onPressed: () => setState(() => _currentStep = 1), label: const Text("Start Daily Ritual"), backgroundColor: Colors.pink[50])
          : null,
    );
  }

  Widget _buildWisdomCard() => _auraGlassCard(
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.pink[50]!.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0.4),
          ],
        ),
        border: Border.all(color: Colors.pink[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.lightbulb_outline, size: 18, color: Colors.pink), SizedBox(width: 8), Text("AURA WISDOM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.pink))]),
          const SizedBox(height: 10),
          Text("Radiant hair starts from within. We highly recommend checking your Vitamin D, Ferritin, and B12 levels before starting any new routine. Your body's health is the foundation of your beauty.",
            style: TextStyle(fontSize: 13, color: Colors.pink[900], height: 1.4)),
        ],
      ),
    ),
  );

  Widget _buildFinalOrganizedRoutine() {
    final bool isDeep = _selectedWash == "1";
    final bool isWavyOrCurly = _hairType == "Wavy" || _hairType == "Curly";
    final bool isUltimate = _ritualDepth == "Ultimate";
    final bool isStraight = _hairType == "Straight";
    final bool hasScrub = isDeep;
    final bool blockHeavyLushOnStraight = isStraight && !allowsLushStyleTreatmentForStraight(_scalpGoal);

    final postWashSteps = <Widget>[];
    var postWashCounter = 1;

    if (isUltimate) {
      final pool = buildUltimatePowerOfOnePool(
        hairType: _hairType,
        scalpGoal: _scalpGoal,
      );
      final pick = pickByHierarchy(
        pool,
        ownedIds: _ownedIds.toSet(),
        favIds: _favIds.toSet(),
        random: _rng,
      );
      if (pick != null) {
        postWashSteps.add(
          _dynamicStepItem(
            postWashCounter++,
            "Serum or Finishing Oil",
            "(One radiance product — your Power of One pick)",
            productOverride: pick,
          ),
        );
      }
    }

    if (_stylingChoice == "natural") {
      postWashSteps.add(
        _dynamicStepItem(
          postWashCounter++,
          "Leave-in Conditioner",
          "(Hydration base)",
          preferredIds: const ['lush_super_milk'],
          excludedIds: const ['gisou_leave_in'],
        ),
      );
      if (isWavyOrCurly) postWashSteps.add(_dynamicStepItem(postWashCounter++, "Mousse", "(Optional for texture)"));
      if (!isUltimate) {
        postWashSteps.add(_dynamicStepItem(postWashCounter++, "Hair Oil", "(Final touch for shine)"));
      }
    } else if (_stylingChoice == "airwrap_style") {
      postWashSteps.add(_dynamicStepItem(postWashCounter++, "Heat Protection", "(❗ HIGHLY ESSENTIAL)"));
      if (isWavyOrCurly && !isStraight) {
        postWashSteps.add(_dynamicStepItem(postWashCounter++, "Mousse", "(Preferred for texture)"));
      }
      postWashSteps.add(_dynamicStepItem(postWashCounter++, "Hairspray", "(Optional for hold)", preferredIds: const ['color_wow_hairspray']));
      if (!isUltimate) {
        postWashSteps.add(_dynamicStepItem(postWashCounter++, "Hair Oil", "(Final touch for shine)"));
      }
    } else if (_stylingChoice == "airwrap_dry") {
      postWashSteps.add(_dynamicStepItem(postWashCounter++, "Heat Protection", "(❗ HIGHLY ESSENTIAL)"));
      if (isWavyOrCurly) postWashSteps.add(_dynamicStepItem(postWashCounter++, "Mousse", "(Optional for texture)"));
      if (!isStraight) postWashSteps.add(_dynamicStepItem(postWashCounter++, "Gel", "(Optional for hold)"));
      if (!isUltimate) {
        postWashSteps.add(_dynamicStepItem(postWashCounter++, "Hair Oil", "(Final touch for shine)"));
      }
    } else if (_stylingChoice!.contains("airstrait")) {
      postWashSteps.add(_dynamicStepItem(postWashCounter++, "Heat Protection", "(❗ HIGHLY ESSENTIAL)"));
      postWashSteps.add(_dynamicStepItem(postWashCounter++, "Leave-in Conditioner", "(For smooth finish)", preferredIds: const ['gisou_leave_in']));
      if (!isUltimate) {
        postWashSteps.add(_dynamicStepItem(postWashCounter++, "Hair Oil", "(Final touch for shine)"));
      }
    }

    return _auraGlassCard(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Text("YOUR AURORA ROUTINE", style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.pink))),
            const SizedBox(height: 20),
            if (isDeep && isUltimate) ...[
              _sectionHeader("PRE-WASH RITUAL 🧖‍♀️"),
              _dynamicStepItem(
                1,
                "Hair Oil",
                "(20 mins before shower)",
                preferredIds: blockHeavyLushOnStraight ? const ['oil_all_003', 'oil_all_001', 'limas_oil_serum'] : const ['oil_all_002'],
                excludedIds: blockHeavyLushOnStraight ? const ['oil_all_002'] : const ['oil_all_001'],
              ),
              const SizedBox(height: 10),
              _dynamicStepItem(
                2,
                "Pre-Shower Treatment",
                "(Apply before shower)",
                preferredIds: blockHeavyLushOnStraight ? const ['lush_hsuan_mask'] : const ['lush_roots_treatment'],
                excludedIds: blockHeavyLushOnStraight ? const [kLushRootsPreShowerId] : const ['lush_hsuan_mask'],
              ),
              const SizedBox(height: 15),
            ],
            _sectionHeader("IN-SHOWER RITUAL 🚿"),
            if (hasScrub)
              _dynamicStepItem(1, "Scalp Scrub", "(Before shampoo)"),
            _dynamicStepItem(
              hasScrub ? 2 : 1,
              "Shampoo",
              hasScrub
                  ? "(Optional: You may skip shampoo if your scalp is not very oily.)"
                  : "(Hydrating Cleanser)",
            ),
            _dynamicStepItem(hasScrub ? 3 : 2, "Conditioner", "(Moisture Seal)"),
            const SizedBox(height: 20),
            _sectionHeader("POST-WASH CARE 🧖‍♀️"),
            ...postWashSteps,
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.pink[50], padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                    onPressed: _completeRoutine,
                    child: Text("Finish Routine ✨", style: TextStyle(color: Colors.pink[900], fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, side: BorderSide(color: Colors.pink[100]!), padding: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0),
                  onPressed: _showExportStory,
                  child: Icon(Icons.share_outlined, color: Colors.pink[900]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dynamicStepItem(
    int num,
    String category,
    String defaultTip, {
    List<String> preferredIds = const [],
    List<String> excludedIds = const [],
    Product? productOverride,
  }) {
    final product = productOverride ??
        _findBestProduct(
          category,
          preferredIds: preferredIds,
          excludedIds: excludedIds,
        );
    final isOwned = product != null && _ownedIds.contains(product.id);
    final isFav = product != null && _favIds.contains(product.id);

    String productName = product?.name ?? "General $category";
    if (category == "Leave-in Conditioner" && _hairType == "Straight") {
      productName = "Leave-in Conditioner • $productName";
    }
    final String hint;
    if (isFav) {
      hint = "♥ Favorite — ${product.brand} • $defaultTip";
    } else if (isOwned) {
      hint = "✨ In your Cabinet • ${product.brand}";
    } else {
      hint = defaultTip;
    }
    
    return ListTile(
      onTap: () => _showDetail(product, category), 
      contentPadding: const EdgeInsets.only(bottom: 12),
      leading: CircleAvatar(radius: 12, backgroundColor: Colors.pink[50], child: Text(num.toString(), style: const TextStyle(fontSize: 11, color: Colors.pink, fontWeight: FontWeight.bold))),
      title: Text(category.toUpperCase(), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.grey[500], letterSpacing: 1.5)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
          const SizedBox(height: 2),
          Text(hint, style: TextStyle(fontSize: 11, color: hint.contains('❗') ? Colors.red : (isOwned ? Colors.pink[400] : Colors.grey))),
        ],
      ),
      trailing: const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
    );
  }

  Widget _sectionHeader(String title) => Padding(padding: const EdgeInsets.only(bottom: 10, top: 10), child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.pink[200])));
  
  Future<void> _confirmResetStreak() async {
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Reset Consistency Streak?"),
        content: const Text("Your streak and last ritual date will be cleared. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Reset", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return;
    setState(() {
      _streakDays = 0;
      _lastRitualAt = null;
    });
    await _saveProfile(wipeLastRitual: true);
  }

  /// Public-facing URL of the Aura web portal. Replace with the production
  /// GitHub Pages URL before release.
  static const String _kWebPortalUrl =
      'https://your-github.username.github.io/aura-web';

  /// Opens the Aura web portal in the system browser. Wraps `launchUrl` with
  /// proper async/await + try/catch so transient errors (no browser, offline,
  /// missing intent on Android) surface as a friendly SnackBar instead of
  /// crashing the app.
  Future<void> _openAuraWebPortal() async {
    final uri = Uri.parse(_kWebPortalUrl);
    try {
      final ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't open the Aura web portal."),
            backgroundColor: Colors.pink,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error opening web portal: $e"),
          backgroundColor: Colors.pink,
        ),
      );
    }
  }

  /// "Contact Us" dialog redesigned for the final presentation:
  /// elegant baby-pink palette, support copy, a soft cross-promotion blurb
  /// announcing the web portal, and a premium "Visit Web Portal ✨" button
  /// that deep-links into the browser via [_openAuraWebPortal].
  void _showContactUsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFFF8FB),
        titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.pink.shade100, Colors.pink.shade300],
                ),
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              "Contact Us",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF3D2C2E),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Have a question, suggestion, or partnership idea?",
              style: TextStyle(
                color: Color(0xFF3D2C2E),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "support@aurahaircare.com",
              style: TextStyle(
                color: Colors.pink.shade400,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.pink.shade50,
                    const Color(0xFFEDE9FE),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.pink.shade100,
                  width: 1,
                ),
              ),
              child: const Text(
                "Want to see your favorite brand in Aura? You can now submit "
                "product requests directly through our official Web Portal.",
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Color(0xFF3D2C2E),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF8C8DC),
                  foregroundColor: const Color(0xFF3D2C2E),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: Colors.pink.shade200,
                      width: 1,
                    ),
                  ),
                  shadowColor: Colors.pink.shade100,
                ).copyWith(
                  overlayColor: WidgetStateProperty.all(
                    Colors.pink.shade100,
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await _openAuraWebPortal();
                },
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text(
                  "Visit Web Portal ✨",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: Colors.pink.shade400,
            ),
            child: const Text(
              "Close",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserStatusHeader() => _auraGlassCard(
    borderRadius: BorderRadius.circular(25),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello, $_userName ✨", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text("$_hairType Hair Routine", style: TextStyle(fontSize: 12, color: Colors.grey[800])),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      "🌸 $_streakDays Day Consistency",
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange[800]),
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    tooltip: "About consistency",
                    onPressed: _showStreakInfo,
                    icon: Icon(Icons.info_outline, size: 18, color: Colors.orange[700]),
                  ),
                ],
              ),
            ],
          ),
          const Icon(Icons.auto_awesome, color: Colors.pink, size: 30),
        ],
      ),
    ),
  );

  Widget _buildDysonHealthCard() => _auraGlassCard(
    borderRadius: BorderRadius.circular(20),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_dysonDevice == "Airwrap" || _dysonDevice == "Both") _buildFilterBar("Dyson Airwrap", _airwrapHealth),
          if (_dysonDevice == "Both") const SizedBox(height: 20),
          if (_dysonDevice == "Airstrait" || _dysonDevice == "Both") _buildFilterBar("Dyson Airstrait", _airstraitHealth),
        ],
      ),
    ),
  );

  Widget _buildFilterBar(String device, double health) {
    final bool isWarning = health < 0.20;
    final String shortName = device.replaceAll("Dyson ", "");
    final bool pulseThisBar = _filterPulseForDevice != null && shortName == _filterPulseForDevice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _showDysonFilterGuide(shortName),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 10, right: 8),
                  child: Text("$device Filter Health:", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                ),
              ),
            ),
            InkWell(
              onTap: () => _resetFilterHealth(shortName),
              child: Padding(
                padding: const EdgeInsets.only(left: 4, top: 2, bottom: 10),
                child: const Text("Reset", style: TextStyle(color: Colors.pink, fontSize: 12, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _showDysonFilterGuide(shortName),
          child: AnimatedBuilder(
            animation: _filterCleanPulseController,
            builder: (context, _) {
              final t = _filterCleanPulseController.value;
              final bell = t <= 0.5 ? t * 2 : (1 - t) * 2;
              final pulseOpacity = pulseThisBar ? math.pow(bell, 1.2).toDouble().clamp(0.0, 1.0) : 0.0;
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    LinearProgressIndicator(
                      value: health,
                      minHeight: 8,
                      backgroundColor: Colors.pink[50],
                      valueColor: AlwaysStoppedAnimation<Color>(isWarning ? Colors.red.shade400 : Colors.pink),
                    ),
                    if (pulseOpacity > 0.02)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.55 * pulseOpacity),
                                  const Color(0xFFFFC1E3).withValues(alpha: 0.45 * pulseOpacity),
                                  Colors.white.withValues(alpha: 0.55 * pulseOpacity),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionContainer({required String question, required List<Widget> options}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 12), ...options, const SizedBox(height: 20)]);
  Widget _optionButton(String text, bool isSel, VoidCallback onPr) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: OutlinedButton(onPressed: onPr, style: OutlinedButton.styleFrom(backgroundColor: isSel ? Colors.pink[50] : null, side: BorderSide(color: isSel ? Colors.pink : Colors.grey[300]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), padding: const EdgeInsets.symmetric(vertical: 16)), child: Text(text, style: TextStyle(color: isSel ? Colors.pink[900] : Colors.grey[700])))));
}