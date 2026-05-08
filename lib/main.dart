import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF000000),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SettingsApp());
}

// ============================================================================
//  TOKENS
// ============================================================================

class T {
  static const bg = Color(0xFF000000);
  static const card = Color(0xFF1C1C1E);
  static const cardHi = Color(0xFF2C2C2E);
  static const stroke = Color(0x14FFFFFF);
  static const sep = Color(0x1AFFFFFF);
  static const text = Color(0xFFF5F5F7);
  static const textDim = Color(0xFF8E8E93);
  static const textMute = Color(0xFF636366);
  static const success = Color(0xFF30D158);
}

class SettingsApp extends StatelessWidget {
  const SettingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Settings',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: T.bg,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      home: const SettingsPage(),
    );
  }
}

// ============================================================================
//  STAGGER PRIMITIVE
// ============================================================================

class _Stagger extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final double slideY;
  final Widget child;

  const _Stagger({
    required this.controller,
    required this.index,
    required this.child,
    this.slideY = 18,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final delay = (index * 0.04).clamp(0.0, 0.7);
        final t = ((controller.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * slideY),
            child: Transform.scale(
              scale: 0.985 + 0.015 * eased,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
//  SETTINGS PAGE
// ============================================================================

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final AnimationController _entry;
  double _offset = 0;

  bool _airplane = false;
  bool _wifi = true;
  bool _bluetooth = true;
  bool _cellular = true;
  bool _hotspot = false;
  bool _notifications = true;
  bool _sounds = true;
  bool _haptics = true;
  bool _faceId = true;
  bool _twoFactor = true;
  bool _icloud = true;
  bool _autoSync = false;

  double _brightness = 0.72;
  double _volume = 0.55;

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _scroll.addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    _entry.dispose();
    super.dispose();
  }
  
  int _i = 0;
  Widget _s(Widget child, {double slideY = 18}) =>
      _Stagger(controller: _entry, index: _i++, slideY: slideY, child: child);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final collapse = (_offset / 140).clamp(0.0, 1.0);
    _i = 0;

    return Scaffold(
      backgroundColor: T.bg,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(collapse: collapse, entry: _entry),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                sliver: SliverList.list(
                  children: [
                    _s(_profileCard(), slideY: 24),

                    _s(_section('Connectivity')),
                    _group([
                      _s(_toggleTile(
                        icon: Icons.airplanemode_active_rounded,
                        tint: const Color(0xFFFF9500),
                        title: 'Airplane Mode',
                        value: _airplane,
                        onChanged: (v) => setState(() => _airplane = v),
                      )),
                      _s(_toggleExpandable(
                        icon: Icons.wifi_rounded,
                        tint: const Color(0xFF007AFF),
                        title: 'Wi-Fi',
                        value: _wifi,
                        onChanged: (v) => setState(() => _wifi = v),
                        detail: _wifi ? 'Home_5G' : 'Off',
                        rows: [
                          _kv('Network', 'Home_5G'),
                          _kv('Signal', 'Excellent'),
                          _kv('IP Address', '192.168.1.42'),
                        ],
                      )),
                      _s(_toggleExpandable(
                        icon: Icons.bluetooth_rounded,
                        tint: const Color(0xFF007AFF),
                        title: 'Bluetooth',
                        value: _bluetooth,
                        onChanged: (v) => setState(() => _bluetooth = v),
                        detail: _bluetooth ? '3 devices' : 'Off',
                        rows: [
                          _device('AirPods Pro', 0.78),
                          _device('Magic Mouse', 0.42),
                          _device('Apple Watch', 0.91),
                        ],
                      )),
                      _s(_toggleTile(
                        icon: Icons.signal_cellular_alt_rounded,
                        tint: const Color(0xFF34C759),
                        title: 'Cellular',
                        value: _cellular,
                        onChanged: (v) => setState(() => _cellular = v),
                      )),
                      _s(_toggleTile(
                        icon: Icons.wifi_tethering_rounded,
                        tint: const Color(0xFF34C759),
                        title: 'Personal Hotspot',
                        value: _hotspot,
                        onChanged: (v) => setState(() => _hotspot = v),
                        last: true,
                      )),
                    ]),

                    _s(_section('Display & Sound')),
                    _group([
                      _s(_sliderTile(
                        icon: Icons.brightness_6_rounded,
                        tint: const Color(0xFF8E8E93),
                        label: 'Brightness',
                        value: _brightness,
                        onChanged: (v) => setState(() => _brightness = v),
                      )),
                      _s(_sliderTile(
                        icon: Icons.volume_up_rounded,
                        tint: const Color(0xFF8E8E93),
                        label: 'Volume',
                        value: _volume,
                        onChanged: (v) => setState(() => _volume = v),
                        last: true,
                      )),
                    ]),

                    _s(_section('Notifications')),
                    _group([
                      _s(_toggleExpandable(
                        icon: Icons.notifications_rounded,
                        tint: const Color(0xFFFF3B30),
                        title: 'Notifications',
                        value: _notifications,
                        onChanged: (v) => setState(() => _notifications = v),
                        detail: _notifications ? 'Allow' : 'Silenced',
                        rows: [
                          _kv('Banners', 'Persistent'),
                          _kv('Lock Screen', 'Show'),
                          _kv('Badges', 'On'),
                        ],
                      )),
                      _s(_toggleTile(
                        icon: Icons.graphic_eq_rounded,
                        tint: const Color(0xFFFF2D55),
                        title: 'Sounds',
                        value: _sounds,
                        onChanged: (v) => setState(() => _sounds = v),
                      )),
                      _s(_toggleTile(
                        icon: Icons.vibration_rounded,
                        tint: const Color(0xFF5856D6),
                        title: 'Haptics',
                        value: _haptics,
                        onChanged: (v) => setState(() => _haptics = v),
                        last: true,
                      )),
                    ]),

                    _s(_section('Privacy & Security')),
                    _group([
                      _s(_toggleExpandable(
                        icon: Icons.face_rounded,
                        tint: const Color(0xFF30D158),
                        title: 'Face ID',
                        value: _faceId,
                        onChanged: (v) => setState(() => _faceId = v),
                        detail: _faceId ? 'Active' : 'Disabled',
                        rows: [
                          _kv('Unlock iPhone', 'On'),
                          _kv('Apple Pay', 'On'),
                          _kv('Password AutoFill', 'On'),
                        ],
                      )),
                      _s(_toggleTile(
                        icon: Icons.shield_rounded,
                        tint: const Color(0xFF007AFF),
                        title: 'Two-Factor Auth',
                        value: _twoFactor,
                        onChanged: (v) => setState(() => _twoFactor = v),
                        last: true,
                      )),
                    ]),

                    _s(_section('iCloud')),
                    _group([
                      _s(_toggleExpandable(
                        icon: Icons.cloud_rounded,
                        tint: const Color(0xFF007AFF),
                        title: 'iCloud Backup',
                        value: _icloud,
                        onChanged: (v) => setState(() => _icloud = v),
                        detail: _icloud ? 'Last: 2 hr ago' : 'Off',
                        rows: [
                          _kv('Storage', '142.3 GB of 200 GB'),
                          _kv('Photos', '12,847 items'),
                          _kv('Documents', '1,238 files'),
                        ],
                      )),
                      _s(_toggleTile(
                        icon: Icons.sync_rounded,
                        tint: const Color(0xFF8E8E93),
                        title: 'Auto Sync',
                        value: _autoSync,
                        onChanged: (v) => setState(() => _autoSync = v),
                        last: true,
                      )),
                    ]),

                    const SizedBox(height: 26),
                    _s(Center(
                      child: Text(
                        'iOS 18.4  •  Build 2026.5',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: T.textMute,
                          letterSpacing: 0.2,
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ],
          ),

          IgnorePointer(
            ignoring: collapse < 0.5,
            child: AnimatedOpacity(
              opacity: collapse,
              duration: const Duration(milliseconds: 200),
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: Container(
                    height: topPad + 44,
                    color: T.bg.withValues(alpha: 0.72),
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Text(
                          'Settings',
                          style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: T.text,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -0.5,
                          child: Container(height: 0.5, color: T.sep),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  //  composers
  // --------------------------------------------------------------------------

  Widget _section(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: T.textDim,
            letterSpacing: 0.5,
          ),
        ),
      );

  // The group is just a rounded clip with a soft outline — rows fill it as
  // they fade in, so an "empty" group isn't visible.
  Widget _group(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: T.stroke, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _profileCard() {
    return Container(
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: T.stroke, width: 0.5),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          _Avatar(animation: _entry),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DailyFlutterUI',
                  style: GoogleFonts.inter(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: T.text,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Apple ID, iCloud, Media & Purchases',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: T.textDim,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: T.textMute,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required Color tint,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool last = false,
  }) {
    return _Row(
      last: last,
      child: Row(
        children: [
          _IconTile(icon: icon, tint: tint),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: T.text,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.1,
              ),
            ),
          ),
          PremiumSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _toggleExpandable({
    required IconData icon,
    required Color tint,
    required String title,
    required String detail,
    required bool value,
    required ValueChanged<bool> onChanged,
    required List<Widget> rows,
    bool last = false,
  }) {
    return _ExpandRow(
      last: last,
      icon: icon,
      tint: tint,
      title: title,
      detail: detail,
      value: value,
      onChanged: onChanged,
      rows: rows,
    );
  }

  Widget _sliderTile({
    required IconData icon,
    required Color tint,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    bool last = false,
  }) {
    return _Row(
      last: last,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(icon: icon, tint: tint),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.inter(fontSize: 15, color: T.text),
              ),
              const Spacer(),
              Text(
                '${(value * 100).round()}%',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: T.textDim,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: _Slider(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: GoogleFonts.inter(fontSize: 13, color: T.textDim),
            ),
          ),
          Text(
            v,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: T.text,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _device(String name, double battery) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          const Icon(
            Icons.bluetooth_connected_rounded,
            size: 14,
            color: T.textDim,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.inter(fontSize: 13, color: T.text),
            ),
          ),
          Text(
            '${(battery * 100).round()}%',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: T.textDim,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),
          _BatteryBar(value: battery),
        ],
      ),
    );
  }
}

// ============================================================================
//  HEADER
// ============================================================================

class _Header extends StatelessWidget {
  final double collapse;
  final AnimationController entry;
  const _Header({required this.collapse, required this.entry});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return AnimatedBuilder(
      animation: entry,
      builder: (context, _) {
        // header runs early in the timeline
        final raw = (entry.value / 0.4).clamp(0.0, 1.0);
        final t = Curves.easeOutCubic.transform(raw);
        final opacity = (1 - collapse * 1.4).clamp(0.0, 1.0) * t;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, topPad + 12, 20, 6),
          child: Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 14),
              child: Text(
                'Settings',
                style: GoogleFonts.inter(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: T.text,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
//  AVATAR
// ============================================================================

class _Avatar extends StatelessWidget {
  final AnimationController animation;
  const _Avatar({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final raw = (animation.value / 0.5).clamp(0.0, 1.0);
        final t = Curves.easeOutBack.transform(raw).clamp(0.0, 1.2);
        return Transform.scale(
          scale: t,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3A3A3D), Color(0xFF1C1C1E)],
              ),
              border: Border.all(color: T.stroke, width: 0.5),
            ),
            alignment: Alignment.center,
            child: Text(
              'KZ',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: T.text,
                letterSpacing: -0.3,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
//  ROW
// ============================================================================

class _Row extends StatelessWidget {
  final Widget child;
  final bool last;
  const _Row({required this.child, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: T.card,
        border: last
            ? null
            : const Border(bottom: BorderSide(color: T.sep, width: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: child,
      ),
    );
  }
}

// ============================================================================
//  EXPANDABLE ROW
// ============================================================================

class _ExpandRow extends StatefulWidget {
  final IconData icon;
  final Color tint;
  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;
  final List<Widget> rows;
  final bool last;

  const _ExpandRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
    required this.rows,
    required this.last,
  });

  @override
  State<_ExpandRow> createState() => _ExpandRowState();
}

class _ExpandRowState extends State<_ExpandRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _curve;
  bool _open = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _curve = CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    HapticFeedback.selectionClick();
    _open ? _ctrl.forward() : _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _pressed ? T.cardHi : T.card,
        border: widget.last
            ? null
            : const Border(bottom: BorderSide(color: T.sep, width: 0.5)),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(
                children: [
                  _IconTile(icon: widget.icon, tint: widget.tint),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: T.text,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            widget.detail,
                            key: ValueKey(widget.detail),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: T.textDim,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PremiumSwitch(
                    value: widget.value,
                    onChanged: widget.onChanged,
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: T.textMute,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: SizeTransition(
              sizeFactor: _curve,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: _curve,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 0.5,
                        margin: const EdgeInsets.only(bottom: 4, left: 44),
                        color: T.sep,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 44),
                        child: Column(
                          children: List.generate(widget.rows.length, (i) {
                            return _ExpandStagger(
                              animation: _ctrl,
                              index: i,
                              total: widget.rows.length,
                              child: widget.rows[i],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// per-row stagger inside expanded panel
class _ExpandStagger extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  final int total;
  final Widget child;

  const _ExpandStagger({
    required this.animation,
    required this.index,
    required this.total,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final delay = (index / (total + 2)) * 0.5;
        final t = ((animation.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        final eased = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * 8),
            child: child,
          ),
        );
      },
    );
  }
}

// ============================================================================
//  ICON TILE
// ============================================================================

class _IconTile extends StatelessWidget {
  final IconData icon;
  final Color tint;
  const _IconTile({required this.icon, required this.tint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        color: tint,
      ),
      child: Icon(icon, size: 17, color: Colors.white),
    );
  }
}

// ============================================================================
//  SWITCH
// ============================================================================

class PremiumSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const PremiumSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<PremiumSwitch> createState() => _PremiumSwitchState();
}

class _PremiumSwitchState extends State<PremiumSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _curve;
  bool _holding = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: widget.value ? 1 : 0,
    );
    _curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void didUpdateWidget(PremiumSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      widget.value ? _ctrl.forward() : _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const trackOff = Color(0xFF39393D);
    const trackOn = T.success;

    return GestureDetector(
      onTapDown: (_) => setState(() => _holding = true),
      onTapUp: (_) => setState(() => _holding = false),
      onTapCancel: () => setState(() => _holding = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onChanged(!widget.value);
      },
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, _) {
          final t = _curve.value;
          final stretch = _holding ? 4.0 : 0.0;
          final width = 51.0 + stretch;
          return SizedBox(
            width: width,
            height: 31,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: width,
                  height: 31,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15.5),
                    color: Color.lerp(trackOff, trackOn, t),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: 2 + t * (20 + stretch),
                  top: 2,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 27 + (_holding ? 4 : 0),
                    height: 27,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13.5),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 4,
                          offset: const Offset(0, 1.5),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
//  SLIDER
// ============================================================================

class _Slider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const _Slider({required this.value, required this.onChanged});

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26,
      child: LayoutBuilder(
        builder: (context, c) {
          return GestureDetector(
            onHorizontalDragStart: (_) => setState(() => _dragging = true),
            onHorizontalDragEnd: (_) => setState(() => _dragging = false),
            onHorizontalDragCancel: () => setState(() => _dragging = false),
            onHorizontalDragUpdate: (d) {
              final v = (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0);
              widget.onChanged(v);
            },
            onTapDown: (d) {
              setState(() => _dragging = true);
              final v = (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0);
              widget.onChanged(v);
            },
            onTapUp: (_) => setState(() => _dragging = false),
            onTapCancel: () => setState(() => _dragging = false),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: T.cardHi,
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 60),
                  height: 4,
                  width: c.maxWidth * widget.value,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: T.text,
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 60),
                  left: (c.maxWidth - 22) * widget.value,
                  child: AnimatedScale(
                    scale: _dragging ? 1.18 : 1.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
//  BATTERY BAR
// ============================================================================

class _BatteryBar extends StatelessWidget {
  final double value;
  const _BatteryBar({required this.value});

  @override
  Widget build(BuildContext context) {
    final color = value > 0.2 ? T.success : const Color(0xFFFF3B30);
    return Container(
      width: 24,
      height: 11,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.5),
        border: Border.all(color: T.textMute, width: 0.8),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1),
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
