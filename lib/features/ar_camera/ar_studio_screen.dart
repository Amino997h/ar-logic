import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ar_models.dart';
import '../../shared/widgets/creature_painter.dart';
import '../settings/settings_screen.dart';

class ArStudioScreen extends StatefulWidget {
  const ArStudioScreen({super.key});

  @override
  State<ArStudioScreen> createState() => _ArStudioScreenState();
}

class _ArStudioScreenState extends State<ArStudioScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  PlacementMode _mode = PlacementMode.auto;
  DetectedSurface _activeSurface = DetectedSurface.presets.first;
  CreatureType _creatureType = CreatureType.cat;
  CreatureBehavior _behavior = CreatureBehavior.walking;
  AiDecision? _lastDecision;

  bool _isScanning = false;
  bool _hasPlacedCreature = true;
  bool _showGrid = true;
  bool _excited = false;
  String _scanMessage = '';
  Offset _creatureOffset = Offset.zero;

  static const List<String> _scanSteps = [
    'Scanning your world...',
    'Understanding objects...',
    'Analyzing surfaces...',
    'Finding the perfect creature...',
    'Creating your AR experience...',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
    _lastDecision = AiDecisionEngine.decideForSurface(_activeSurface);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _runAiScan({DetectedSurface? targetSurface}) async {
    if (_isScanning) return;
    final surface = targetSurface ?? _activeSurface;

    setState(() {
      _isScanning = true;
      _activeSurface = surface;
      _scanMessage = _scanSteps.first;
    });

    for (final step in _scanSteps) {
      if (!mounted) return;
      setState(() => _scanMessage = step);
      await Future.delayed(const Duration(milliseconds: 420));
    }

    if (!mounted) return;
    final decision = AiDecisionEngine.decideForSurface(surface);
    setState(() {
      _isScanning = false;
      _hasPlacedCreature = true;
      _lastDecision = decision;
      _creatureOffset = Offset.zero;
      if (_mode == PlacementMode.auto || _mode == PlacementMode.surprise) {
        _creatureType = _mode == PlacementMode.surprise
            ? CreatureType.values[math.Random().nextInt(CreatureType.values.length)]
            : decision.creature;
        _behavior = decision.initialBehavior;
      }
    });
  }

  void _triggerExcite() {
    setState(() => _excited = true);
    Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _excited = false);
    });
  }

  void _openCreatureLibrary() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'مكتبة الكائنات • Creature Library',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              ...CreatureInfo.all.map((info) {
                final selected = info.type == _creatureType;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: selected ? AppTheme.accentCyan : Colors.white10,
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: info.color.withValues(alpha: 0.2),
                    child: Icon(Icons.pets_rounded, color: info.color),
                  ),
                  title: Text('${info.nameAr} (${info.name})'),
                  subtitle: Text(
                    info.descriptionAr,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle, color: AppTheme.accentCyan)
                      : null,
                  onTap: () {
                    setState(() {
                      _creatureType = info.type;
                      _hasPlacedCreature = true;
                    });
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final creatureInfo = CreatureInfo.byType(_creatureType);

    return Scaffold(
      body: Stack(
        children: [
          // Spatial environment backdrop
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0A1120),
                  Color(0xFF101D33),
                  Color(0xFF070A12),
                ],
              ),
            ),
          ),

          // Perspective spatial grid
          if (_showGrid)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animController,
                builder: (_, __) => CustomPaint(
                  painter: _SpatialGridPainter(
                    time: _animController.value * 60,
                    scanning: _isScanning,
                  ),
                ),
              ),
            ),

          // Interactive creature stage
          if (_hasPlacedCreature)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final baseLeft =
                      constraints.maxWidth * _activeSurface.normalizedCenter.dx -
                          110 +
                          _creatureOffset.dx;
                  final baseTop =
                      constraints.maxHeight * _activeSurface.normalizedCenter.dy -
                          140 +
                          _creatureOffset.dy;
                  return Stack(
                    children: [
                      Positioned(
                        left: baseLeft,
                        top: baseTop,
                        child: GestureDetector(
                          onTap: _triggerExcite,
                          onPanUpdate: (d) {
                            setState(() {
                              _creatureOffset += d.delta;
                            });
                          },
                          child: SizedBox(
                            width: 220,
                            height: 220,
                            child: AnimatedBuilder(
                              animation: _animController,
                              builder: (_, __) => CustomPaint(
                                painter: ProceduralCreaturePainter(
                                  type: _creatureType,
                                  behavior: _behavior,
                                  time: _animController.value * 60,
                                  excited: _excited,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGlass,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.accentCyan.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.view_in_ar_rounded,
                          color: AppTheme.accentCyan,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'AR LOGIC',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGlass,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppTheme.accentEmerald,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isScanning ? 'AI SCANNING' : 'OFFLINE AI',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.accentEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.surfaceGlass,
                    ),
                    icon: const Icon(Icons.settings_rounded, size: 20),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsScreen(
                            showGrid: _showGrid,
                            onToggleGrid: (v) => setState(() => _showGrid = v),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Surface selector chips + AI reasoning pill
          Positioned(
            top: 98,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DetectedSurface.presets.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, index) {
                      final s = DetectedSurface.presets[index];
                      final active = s.kind == _activeSurface.kind;
                      return ChoiceChip(
                        label: Text(
                          '${s.labelAr} • ${s.label}',
                          style: TextStyle(
                            fontSize: 11,
                            color: active
                                ? const Color(0xFF031018)
                                : AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: active,
                        selectedColor: AppTheme.accentCyan,
                        backgroundColor: AppTheme.surfaceGlass,
                        side: BorderSide(
                          color: active ? AppTheme.accentCyan : Colors.white12,
                        ),
                        onSelected: (_) => _runAiScan(targetSurface: s),
                      );
                    },
                  ),
                ),
                if (_lastDecision != null && !_isScanning) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGlass,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      _lastDecision!.reasoningAr,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Scanning overlay
          if (_isScanning)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xDD0B1324),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.7),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.8,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _scanMessage,
                      style: const TextStyle(
                        color: AppTheme.accentCyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom controls
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceGlass,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Behavior row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _behaviorBtn('Idle', CreatureBehavior.idle),
                        _behaviorBtn('Walk', CreatureBehavior.walking),
                        _behaviorBtn('Sit', CreatureBehavior.sitting),
                        _behaviorBtn('Sleep', CreatureBehavior.sleeping),
                        _behaviorBtn(
                          creatureInfo.actionLabel,
                          CreatureBehavior.action,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Primary actions row
                    Row(
                      children: [
                        _iconAction(
                          icon: Icons.pets_rounded,
                          label: 'Library',
                          onTap: _openCreatureLibrary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentCyan,
                              foregroundColor: const Color(0xFF031018),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: () => _runAiScan(),
                            icon: const Icon(Icons.radar_rounded),
                            label: const Text(
                              'AI SCAN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _iconAction(
                          icon: Icons.auto_awesome_rounded,
                          label: _mode.name.toUpperCase(),
                          onTap: () {
                            setState(() {
                              final next =
                                  (_mode.index + 1) % PlacementMode.values.length;
                              _mode = PlacementMode.values[next];
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _iconAction(
                          icon: Icons.refresh_rounded,
                          label: 'Reset',
                          onTap: () {
                            setState(() {
                              _creatureOffset = Offset.zero;
                              _behavior = CreatureBehavior.idle;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _behaviorBtn(String label, CreatureBehavior b) {
    final active = _behavior == b;
    return InkWell(
      onTap: () => setState(() => _behavior = b),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.accentPurple.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppTheme.accentPurple : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _iconAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: AppTheme.textPrimary),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpatialGridPainter extends CustomPainter {
  final double time;
  final bool scanning;

  _SpatialGridPainter({required this.time, required this.scanning});

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.44;
    final gridPaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: scanning ? 0.25 : 0.12)
      ..strokeWidth = 1;

    // Horizontal depth lines
    for (int i = 0; i < 10; i++) {
      final t = i / 9;
      final y = horizonY + (size.height - horizonY) * math.pow(t, 1.8);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Perspective vertical lines
    final vanish = Offset(size.width / 2, horizonY - 40);
    for (int i = -6; i <= 6; i++) {
      final bottomX = size.width / 2 + i * (size.width * 0.14);
      canvas.drawLine(vanish, Offset(bottomX, size.height), gridPaint);
    }

    // Scanning radar pulse ring
    if (scanning) {
      final progress = (time * 0.9) % 1.0;
      final ringPaint = Paint()
        ..color = AppTheme.accentCyan.withValues(alpha: (1 - progress) * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height * 0.62),
          width: 90 + progress * 260,
          height: 28 + progress * 85,
        ),
        ringPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpatialGridPainter oldDelegate) {
    return oldDelegate.time != time || oldDelegate.scanning != scanning;
  }
}
