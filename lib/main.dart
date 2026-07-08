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
      title: 'iPhone Bottom Bar',
      home: HomeScreen(),
    );
  }
}

// ─── Data model for each nav item ────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  final int? badge;

  const _NavItem({required this.icon, required this.label, this.badge});
}

// ─── Main screen ─────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<_NavItem> _items = [
    _NavItem(icon: CupertinoIcons.house_fill, label: 'Home'),
    _NavItem(icon: CupertinoIcons.search, label: 'Search'),
    _NavItem(icon: CupertinoIcons.plus_square, label: 'Compose'),
    _NavItem(icon: CupertinoIcons.heart, label: 'Heart', badge: 3),
    _NavItem(icon: CupertinoIcons.person_crop_circle, label: 'Profile'),
  ];

  // Content pages for each tab
  static const List<Widget> _pages = [
    _ContentPage(title: 'Home', icon: CupertinoIcons.house_fill),
    _ContentPage(title: 'Search', icon: CupertinoIcons.search),
    _ContentPage(title: 'Compose', icon: CupertinoIcons.plus_square),
    _ContentPage(title: 'Notifications', icon: CupertinoIcons.heart),
    _ContentPage(title: 'Profile', icon: CupertinoIcons.person_crop_circle),
  ];

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.lightImpact(); // subtle native tap vibration
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _IPhoneBottomBar(
        items: _items,
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}

// ─── iPhone-style Bottom Navigation Bar ──────────────────────────────────────
class _IPhoneBottomBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  const _IPhoneBottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      // Solid white, 1px top border — authentic iOS style, no blur/gradient
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(
          top: BorderSide(color: Color(0xFFE5E5E5), width: 1.0),
        ),
      ),
      child: SizedBox(
        height: 56.0 + bottomPadding,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Row(
            children: List.generate(items.length, (i) {
              return Expanded(
                child: _NavIconButton(
                  item: items[i],
                  isSelected: selectedIndex == i,
                  onTap: () => onItemTapped(i),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─── Individual icon button with scale bounce animation ──────────────────────
class _NavIconButton extends StatefulWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavIconButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavIconButton> createState() => _NavIconButtonState();
}

class _NavIconButtonState extends State<_NavIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Total bounce duration: 300ms
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // 1.0 → 1.2 → 1.0  quick bounce
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(_NavIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger bounce only when this item becomes newly selected
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Instant color change: gray → black
    final color = widget.isSelected
        ? const Color(0xFF000000) // active: black
        : const Color(0xFF999999); // inactive: light gray

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 56.0,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Animated scale icon
              ScaleTransition(
                scale: _scaleAnimation,
                child: Icon(
                  widget.item.icon,
                  size: 24.0,
                  color: color,
                ),
              ),

              // Static red badge with number (no animation)
              if (widget.item.badge != null)
                Positioned(
                  top: -6,
                  right: -10,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF3B30), // iOS system red
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${widget.item.badge}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Placeholder content page ─────────────────────────────────────────────────
class _ContentPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const _ContentPage({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 64,
                color: const Color(0xFFCCCCCC),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the icons below to navigate',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
