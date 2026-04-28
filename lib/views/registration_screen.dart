import 'package:flutter/material.dart';
import 'package:hair_care_app/services/auth_service.dart';
import 'package:hair_care_app/views/home_screen.dart';
import 'package:hair_care_app/views/auth/login_screen.dart';

class RegistrationScreen extends StatefulWidget {
  final TextEditingController? nameController;
  final String? hairType;
  final String? dysonDevice;
  final String? ritualDepth;
  final String? scalpGoal;
  final Function(String)? onNameChanged;
  final Function(String)? onHairTypeChanged;
  final Function(String)? onDysonChanged;
  final Function(String)? onDepthChanged;
  final Function(String)? onScalpGoalChanged;
  final VoidCallback? onSave;
  final bool authMode;

  const RegistrationScreen({
    super.key,
    required TextEditingController nameController,
    required String hairType,
    required String dysonDevice,
    required String ritualDepth,
    required String scalpGoal,
    required Function(String) onNameChanged,
    required Function(String) onHairTypeChanged,
    required Function(String) onDysonChanged,
    required Function(String) onDepthChanged,
    required Function(String) onScalpGoalChanged,
    required VoidCallback onSave,
  })  : nameController = nameController,
        hairType = hairType,
        dysonDevice = dysonDevice,
        ritualDepth = ritualDepth,
        scalpGoal = scalpGoal,
        onNameChanged = onNameChanged,
        onHairTypeChanged = onHairTypeChanged,
        onDysonChanged = onDysonChanged,
        onDepthChanged = onDepthChanged,
        onScalpGoalChanged = onScalpGoalChanged,
        onSave = onSave,
        authMode = false;

  const RegistrationScreen.auth({super.key})
      : nameController = null,
        hairType = null,
        dysonDevice = null,
        ritualDepth = null,
        scalpGoal = null,
        onNameChanged = null,
        onHairTypeChanged = null,
        onDysonChanged = null,
        onDepthChanged = null,
        onScalpGoalChanged = null,
        onSave = null,
        authMode = true;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isRegistering = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _registerAccount() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter a valid email and password."),
          backgroundColor: Colors.pink[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: const EdgeInsets.all(20),
        ),
      );
      return;
    }

    setState(() => _isRegistering = true);
    try {
      await AuthService.instance.register(email: email, password: password);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuraHomePage()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.pink[400],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: const EdgeInsets.all(20),
        ),
      );
    } finally {
      if (mounted) setState(() => _isRegistering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nameController = widget.nameController;
    final hairType = widget.hairType;
    final dysonDevice = widget.dysonDevice;
    final ritualDepth = widget.ritualDepth;
    final scalpGoal = widget.scalpGoal;

    if (!widget.authMode &&
        (nameController == null || hairType == null || dysonDevice == null || ritualDepth == null || scalpGoal == null)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Create your Aura Hair Care account ✨",
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.pink, height: 1),
              ),
              const SizedBox(height: 40),
              if (widget.authMode) ...[
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)), prefixIcon: const Icon(Icons.email_outlined, color: Colors.pink)),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Password", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)), prefixIcon: const Icon(Icons.lock_outline, color: Colors.pink)),
                ),
                const SizedBox(height: 40),
              ],
              if (!widget.authMode) ...[
                TextField(
                  controller: nameController!,
                  decoration: InputDecoration(labelText: "Your Name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)), prefixIcon: const Icon(Icons.person_outline, color: Colors.pink)),
                  onChanged: widget.onNameChanged,
                ),
                const SizedBox(height: 30),
                const Text("Hair Type Selection", style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _hairTypeItem("Straight", "assets/images/straight.jpg"),
                    _hairTypeItem("Wavy", "assets/images/wavy.jpg"),
                    _hairTypeItem("Curly", "assets/images/curly.jpg"),
                  ],
                ),
                const SizedBox(height: 30),
                DropdownButtonFormField<String>(
                  initialValue: dysonDevice!,
                  decoration: InputDecoration(labelText: "Your Dyson Inventory", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                  items: ["Airwrap", "Airstrait", "Both"].map((device) => DropdownMenuItem(value: device, child: Text(device))).toList(),
                  onChanged: (val) => widget.onDysonChanged!(val!),
                ),
                const SizedBox(height: 25),
                const Text("Choose your ritual depth (Scalp Care)", style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)),
                DropdownButtonFormField<String>(
                  initialValue: ritualDepth!,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                  items: const [
                    DropdownMenuItem(value: "Essential", child: Text("Essential (Skip Scalp Treatments)")),
                    DropdownMenuItem(value: "Ultimate", child: Text("Ultimate (Include Scalp Treatments)")),
                  ],
                  onChanged: (val) => widget.onDepthChanged!(val!),
                ),
                if (ritualDepth == "Ultimate") ...[
                  const SizedBox(height: 20),
                  const Text("Scalp Goal", style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: scalpGoal!,
                    decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    items: const [
                      DropdownMenuItem(value: "Treat Dandruff/Dryness", child: Text("Treat Dandruff/Dryness")),
                      DropdownMenuItem(value: "Growth & Length Stimulation", child: Text("Growth & Length Stimulation")),
                    ],
                    onChanged: (val) => widget.onScalpGoalChanged!(val!),
                  ),
                ],
                const SizedBox(height: 40),
              ],
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    if (widget.authMode) {
                      _registerAccount();
                    } else if (nameController!.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Please enter your name to start your Aura journey! ✨", style: TextStyle(fontWeight: FontWeight.bold)),
                          backgroundColor: Colors.pink[400],
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          margin: const EdgeInsets.all(20),
                        ),
                      );
                    } else {
                      widget.onSave!();
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.pink[100], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  child: Text(
                    widget.authMode ? (_isRegistering ? "Creating..." : "Register") : "Save & Continue",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              if (widget.authMode) ...[
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text("Already have an account? Login", style: TextStyle(color: Colors.pink[700], fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _hairTypeItem(String type, String imagePath) {
    final isSelected = widget.hairType == type;
    return GestureDetector(
      onTap: () => widget.onHairTypeChanged?.call(type),
      onDoubleTap: () => _showHairPreview(imagePath),
      onLongPress: () => _showHairPreview(imagePath),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? Colors.pink : Colors.transparent, width: 3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.asset(
                imagePath,
                width: 85,
                height: 85,
                fit: BoxFit.contain,
                alignment: type == "Straight"
                    ? const Alignment(0.0, -0.15)
                    : (type == "Wavy" ? const Alignment(0.0, -0.05) : const Alignment(0.0, -0.1)),
                errorBuilder: (context, error, stackTrace) =>
                    Container(
                      width: 85,
                      height: 85,
                      color: const Color(0xFFF8F8F8),
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_outlined, size: 30, color: Colors.grey),
                    ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(type, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.pink : Colors.grey[800])),
        ],
      ),
    );
  }

  void _showHairPreview(String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                height: 240,
                child: Center(child: Icon(Icons.image_outlined, size: 46, color: Colors.grey)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}