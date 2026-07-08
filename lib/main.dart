import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dock Navigation',
      home: HomeScreen(),
    );
  }
}

// ─── Nav item model ───────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  final Color activeColor;
  final int? badge;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.activeColor,
    this.badge,
  });
}

// ─── Root screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<_NavItem> _items = [
    _NavItem(
      icon: CupertinoIcons.house_fill,
      label: 'Home',
      activeColor: Color(0xFF007AFF), // iOS blue
    ),
    _NavItem(
      icon: CupertinoIcons.search,
      label: 'Search',
      activeColor: Color(0xFF30D158), // iOS green
    ),
    _NavItem(
      icon: CupertinoIcons.plus_circle_fill,
      label: 'Create',
      activeColor: Color(0xFFFF9F0A), // iOS orange
    ),
    _NavItem(
      icon: CupertinoIcons.heart_fill,
      label: 'Activity',
      activeColor: Color(0xFFFF375F), // iOS red-pink
      badge: 3,
    ),
    _NavItem(
      icon: CupertinoIcons.person_crop_circle_fill,
      label: 'Profile',
      activeColor: Color(0xFFBF5AF2), // iOS purple
    ),
  ];

  void _onTap(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.lightImpact();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Large page icon with soft colored bubble
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.elasticOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: CurvedAnimation(parent: anim, curve: Curves.easeOut),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Container(
                  key: ValueKey(_selectedIndex),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: item.activeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Icon(item.icon, size: 80, color: item.activeColor),
                ),
              ),
              const SizedBox(height: 28),
              // Page title
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  item.label,
                  key: ValueKey(_selectedIndex),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C1C1E),
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap the dock below',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade400,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _DockBar(
        items: _items,
        selectedIndex: _selectedIndex,
        onTap: _onTap,
      ),
    );
  }
}

// ─── Floating Dock Bar ────────────────────────────────────────────────────────
class _DockBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _DockBar({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      // Same background as screen so dock "floats"
      color: const Color(0xFFF2F2F7),
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottom + 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          // Dark pill — authentic macOS/iOS dock look
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 50,
              spreadRadius: -8,
              offset: const Offset(0, 20),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              spreadRadius: -2,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(
            items.length,
            (i) => _DockIcon(
              item: items[i],
              index: i,
              selectedIndex: selectedIndex,
              onTap: () => onTap(i),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Single dock icon with bounce + magnification ─────────────────────────────
class _DockIcon extends StatefulWidget {
  final _NavItem item;
  final int index;
  final int selectedIndex;
  final VoidCallback onTap;

  const _DockIcon({
    required this.item,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  State<_DockIcon> createState() => _DockIconState();
}

class _DockIconState extends State<_DockIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _bounce;
  late final Animation<double> _labelFade;

  bool get _isSelected => widget.index == widget.selectedIndex;

  /// Neighbor magnification: icons adjacent to selected grow slightly
  double get _neighborScale {
    final dist = (widget.index - widget.selectedIndex).abs();
    if (!_isSelected) {
      if (dist == 1) return 1.14;
      if (dist == 2) return 1.05;
    }
    return 1.0;
  }

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );

    // Spring-style bounce: up → overshoot down → settle
    _bounce = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.55)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.55, end: 0.87)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.87, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 18,
      ),
    ]).animate(_ctrl);

    _labelFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(_DockIcon old) {
    super.didUpdateWidget(old);
    final wasSelected = widget.index == old.selectedIndex;
    if (_isSelected && !wasSelected) {
      _ctrl.forward(from: 0.0);
    } else if (!_isSelected && wasSelected) {
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        // Neighbor magnification for dock feel
        scale: _neighborScale,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Floating label above icon ──────────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _isSelected
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: FadeTransition(
                        opacity: _labelFade,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: widget.item.activeColor.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            widget.item.label,
                            style: TextStyle(
                              color: widget.item.activeColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // ── Icon + bubble ──────────────────────────────────────────
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Bubble background (animated in/out)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: _isSelected ? 54 : 44,
                  height: _isSelected ? 54 : 44,
                  decoration: BoxDecoration(
                    color: _isSelected
                        ? widget.item.activeColor.withOpacity(0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),

                // Icon with spring bounce
                ScaleTransition(
                  scale: _bounce,
                  child: Icon(
                    widget.item.icon,
                    size: 26,
                    color: _isSelected
                        ? widget.item.activeColor
                        : const Color(0xFF636366),
                  ),
                ),

                // Badge
                if (widget.item.badge != null)
                  Positioned(
                    top: -5,
                    right: -7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF375F),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF1C1C1E), width: 1.5),
                      ),
                      child: Text(
                        '${widget.item.badge}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // ── Bottom glow dot ────────────────────────────────────────
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: _isSelected ? 5 : 0,
              height: _isSelected ? 5 : 0,
              decoration: BoxDecoration(
                color: widget.item.activeColor,
                shape: BoxShape.circle,
                boxShadow: _isSelected
                    ? [
                        BoxShadow(
                          color: widget.item.activeColor.withOpacity(0.7),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
