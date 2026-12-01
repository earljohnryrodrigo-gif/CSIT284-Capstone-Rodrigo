import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/check_in_result.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import './settings_screen.dart';
import './teacher_login_screen.dart';
import '../theme/theme_controller.dart';
import '../utils/app_constants.dart';
import '../widgets/status_banner.dart';
import '../widgets/student_id_field.dart';
import 'qr_scanner_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  final AttendanceService service;
  final ThemeController themeController;

  const StudentHomeScreen({
    super.key,
    required this.service,
    required this.themeController,
  });

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with TickerProviderStateMixin {
  static const String _savedIdKey = 'student_id';

  final TextEditingController _idController = TextEditingController();
  Student? _student;
  CheckInResult? _result;
  bool _isLookingUp = false;
  bool _isChecking = false;
  int _lookupToken = 0;

  late final AnimationController _floatController;
  late final AnimationController _fadeController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _loadSavedId();
  }

  @override
  void dispose() {
    _idController.dispose();
    _floatController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_savedIdKey) ?? '';
    if (!mounted) return;
    _idController.text = saved;
    await _lookupStudent(saved);
  }

  Future<void> _lookupStudent(String rawId) async {
    final token = ++_lookupToken;
    final id = rawId.trim();
    if (id.isEmpty) {
      setState(() {
        _student = null;
        _isLookingUp = false;
      });
      return;
    }
    setState(() => _isLookingUp = true);
    final student = await widget.service.findStudent(id);
    if (!mounted || token != _lookupToken) return;
    setState(() {
      _student = student;
      _isLookingUp = false;
    });
  }

  Future<void> _scanAndCheckIn() async {
    final id = _idController.text.trim();
    if (_student == null) {
      setState(() {
        _result = const CheckInResult(
          status: CheckInStatus.invalidStudentId,
          title: 'Student ID Not Found',
          message: 'Enter a valid Student ID from the class roster before scanning.',
        );
      });
      return;
    }
    final scannedValue = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (!mounted || scannedValue == null) return;
    setState(() => _isChecking = true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedIdKey, id);
    final result = await widget.service.checkIn(rawQrValue: scannedValue, studentId: id);
    if (!mounted) return;
    setState(() {
      _result = result;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      appBar: AppBar(
        title: const Text(kAppName),
        actions: [
          IconButton(
            tooltip: 'Teacher Login',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TeacherLoginScreen(service: widget.service)),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (ctx) => Align(
                alignment: Alignment.centerRight,
                child: Material(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width > 600
                        ? MediaQuery.of(context).size.width * 0.4
                        : MediaQuery.of(context).size.width * 0.85,
                    height: double.infinity,
                    child: SettingsScreen(themeController: widget.themeController),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeController,
        child: isWide
            ? Row(
                children: [
                  Expanded(child: _buildLeftSection(context)),
                  Expanded(child: _buildRightSection(context)),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 360, child: _buildLeftSection(context)),
                    _buildRightSection(context),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildLeftSection(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.12),
            theme.colorScheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -40, left: -40, child: _circle(theme.colorScheme.primary.withValues(alpha: 0.15), 180)),
          Positioned(bottom: -60, right: -30, child: _circle(theme.colorScheme.secondary.withValues(alpha: 0.12), 220)),
          Center(
            child: AnimatedBuilder(
              animation: _floatController,
              builder: (context, child) {
                final offset = 12 * (0.5 - (_floatController.value - 0.5).abs());
                return Transform.translate(offset: Offset(0, -offset), child: child);
              },
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Image.asset(
                  'assets/images/student_illustration.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildRightSection(BuildContext context) {
    final theme = Theme.of(context);
    final student = _student;
    final result = _result;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1 + 0.06 * _pulseController.value;
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.qr_code_2, size: 40, color: theme.colorScheme.primary),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                kAppName.toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text('Student Attendance', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Enter your Student ID, then scan the QR code displayed by your teacher.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 28),
              StudentIdField(controller: _idController, onChanged: _lookupStudent, isValid: student != null),
              if (_isLookingUp) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
              if (student != null && !_isLookingUp)
                Padding(
                  padding: const EdgeInsets.only(top: 12, left: 4),
                  child: Text('Welcome, ${student.fullName}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                ),
              const SizedBox(height: 24),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1 + 0.03 * _pulseController.value;
                  return Transform.scale(scale: scale, child: child);
                },
                child: FilledButton.icon(
                  onPressed: _isChecking ? null : _scanAndCheckIn,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(_isChecking ? 'Checking in...' : 'Scan Class QR', style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Make sure to scan the teacher\'s active class QR code.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              if (_isChecking) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
              if (result != null && !_isChecking) ...[
                const SizedBox(height: 20),
                StatusBanner(title: result.title, message: result.message, isSuccess: result.isSuccess),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
