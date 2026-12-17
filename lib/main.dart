import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const CarHunterApp());
}

const Color _background = Color(0xFF080909);
const Color _surface = Color(0xFF131616);
const Color _surfaceLight = Color(0xFF1B2020);
const Color _accent = Color(0xFFD7FF64);
const Color _muted = Color(0xFF858C88);

class CarHunterApp extends StatelessWidget {
  const CarHunterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CAR HUNTER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        colorScheme: const ColorScheme.dark(
          primary: _accent,
          secondary: _accent,
          surface: _surface,
          onPrimary: Colors.black,
          onSurface: Colors.white,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onStartScanning: () => setState(() => _index = 1)),
            const ScannerScreen(),
            const GarageScreen(),
            const LeaderboardScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: const Color(0xFF101313),
        indicatorColor: _accent.withValues(alpha: 0.15),
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: _accent),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.center_focus_weak_outlined),
            selectedIcon: Icon(Icons.center_focus_strong, color: _accent),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car, color: _accent),
            label: 'Garage',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard, color: _accent),
            label: 'Ranks',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: _accent),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onStartScanning});

  final VoidCallback onStartScanning;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        const _TopBar(),
        const SizedBox(height: 30),
        const Text(
          'THE STREETS\nARE YOUR HUNT.',
          style: TextStyle(
            fontSize: 35,
            height: 1.02,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Find cars. Build your collection. Climb the ranks.',
          style: TextStyle(color: _muted, fontSize: 14),
        ),
        const SizedBox(height: 26),
        const _StatsCard(),
        const SizedBox(height: 18),
        _PrimaryAction(
          title: 'START SCANNING',
          subtitle: 'Discover a car around you',
          icon: Icons.center_focus_strong,
          onTap: onStartScanning,
        ),
        const SizedBox(height: 30),
        const _SectionHeading(title: 'YOUR HUNT', trailing: 'SEASON 01'),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.directions_car_outlined,
                value: '0',
                label: 'CARS FOUND',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                icon: Icons.bolt,
                value: '0',
                label: 'POINTS EARNED',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const _SectionHeading(title: 'HOW IT WORKS'),
        const SizedBox(height: 14),
        const _HowStep(
          number: '01',
          title: 'Spot a car',
          description: 'Find a real car out in the world.',
          icon: Icons.visibility_outlined,
        ),
        const _HowStep(
          number: '02',
          title: 'Scan it',
          description: 'Use the in-app camera to identify it.',
          icon: Icons.camera_alt_outlined,
        ),
        const _HowStep(
          number: '03',
          title: 'Collect points',
          description: 'Add new cars to your personal garage.',
          icon: Icons.workspace_premium_outlined,
        ),
      ],
    );
  }
}


class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.route_rounded, color: Colors.black, size: 22),
        ),
        const SizedBox(width: 10),
        const Text(
          'CAR HUNTER',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.8),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.white70),
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF202824), Color(0xFF121716)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('YOUR TOTAL SCORE', style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('0', style: TextStyle(fontSize: 48, height: 1, fontWeight: FontWeight.w900, letterSpacing: -2)),
              SizedBox(width: 9),
              Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text('PTS', style: TextStyle(color: _accent, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0,
              minHeight: 5,
              backgroundColor: Color(0xFF343B37),
              valueColor: AlwaysStoppedAnimation(_accent),
            ),
          ),
          const SizedBox(height: 10),
          const Text('Your collection starts with the first scan.', style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _accent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          child: Row(
            children: [
              Icon(icon, color: Colors.black, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: const TextStyle(color: Color(0xFF343D2A), fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const Spacer(),
        if (trailing != null)
          Text(trailing!, style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.2)),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _accent, size: 20),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  const _HowStep({required this.number, required this.title, required this.description, required this.icon});

  final String number;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(number, style: const TextStyle(color: _accent, fontWeight: FontWeight.w900, fontSize: 12)),
          const SizedBox(width: 14),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: _surfaceLight, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 3),
                Text(description, style: const TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
  class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _loading = true;
  bool _capturing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (_controller != null || !mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', 'No camera was found.');
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _cameraErrorMessage(error);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Camera could not start. Check camera permissions.';
        _loading = false;
      });
    }
  }

  String _cameraErrorMessage(CameraException error) {
    if (error.code.contains('Denied')) {
      return 'Camera permission is blocked. Allow camera access in browser or device settings.';
    }
    if (error.code == 'NoCamera') return 'No camera was found on this device.';
    return error.description ?? 'Camera error: ${error.code}';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _controller = null;
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _captureFrame() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      await controller.takePicture();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Frame captured. Vehicle recognition comes next.'),
        ),
      );
    } on CameraException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_cameraErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PageHeader(title: 'SCANNER', subtitle: 'Find your next car.'),
          const SizedBox(height: 22),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: double.infinity,
                color: const Color(0xFF101414),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (controller != null && controller.value.isInitialized)
                      CameraPreview(controller)
                    else
                      Center(
                        child: _loading
                            ? const CircularProgressIndicator(color: _accent)
                            : Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.no_photography_outlined,
                                        size: 54, color: Color(0xFF68736B)),
                                    const SizedBox(height: 14),
                                    Text(
                                      _error ?? 'Camera is unavailable.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 13),
                                    ),
                                    const SizedBox(height: 14),
                                    OutlinedButton(
                                      onPressed: _initializeCamera,
                                      child: const Text('TRY AGAIN'),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    if (controller != null && controller.value.isInitialized)
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 230,
                            height: 150,
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: _accent.withValues(alpha: 0.9),
                                  width: 1.5),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, color: _accent, size: 7),
                            SizedBox(width: 7),
                            Text('LIVE CAMERA',
                                style: TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Point your camera at a vehicle',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text(
            'Live camera only. Gallery uploads are disabled. Recognition and point validation will be connected next.',
            style: TextStyle(color: _muted, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: controller != null && !_capturing
                  ? _captureFrame
                  : null,
              icon: _capturing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black),
                    )
                  : const Icon(Icons.center_focus_strong),
              label: Text(_capturing ? 'CAPTURING...' : 'SCAN VEHICLE'),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.black,
                disabledBackgroundColor: _surfaceLight,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


      ),
    );
  }
}

class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PageHeader(title: 'YOUR GARAGE', subtitle: 'Every discovery lives here.'),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(18)),
            child: const Row(
              children: [
                Expanded(child: _GarageStat(value: '0', label: 'TOTAL CARS')),
                Expanded(child: _GarageStat(value: '0', label: 'RARE FINDS')),
                Expanded(child: _GarageStat(value: '0', label: 'POINTS')),
              ],
            ),
          ),
          const Spacer(),
          const Center(
            child: Column(
              children: [
                Icon(Icons.garage_outlined, size: 64, color: Color(0xFF414A45)),
                SizedBox(height: 16),
                Text('YOUR GARAGE IS EMPTY', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                SizedBox(height: 7),
                Text('Your first scanned car will appear here.', style: TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _GarageStat extends StatelessWidget {
  const _GarageStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PageHeader(title: 'LEADERBOARD', subtitle: 'The best hunters this season.'),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(18)),
            child: const Column(
              children: [
                Icon(Icons.emoji_events_outlined, color: _accent, size: 42),
                SizedBox(height: 12),
                Text('RANKINGS NOT LIVE YET', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                SizedBox(height: 6),
                Text('A global leaderboard will appear when accounts and cloud sync are connected.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PageHeader(title: 'PROFILE', subtitle: 'Your hunter identity.'),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(color: _surfaceLight, borderRadius: BorderRadius.circular(26), border: Border.all(color: _accent.withValues(alpha: 0.35))),
                  child: const Icon(Icons.person_outline, size: 42, color: _accent),
                ),
                const SizedBox(height: 14),
                const Text('GUEST HUNTER', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
                const SizedBox(height: 5),
                const Text('Create an account to keep your garage safe.', style: TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _ProfileTile(icon: Icons.login_rounded, title: 'Sign in / Create account', onTap: () => _showComingSoon(context)),
          _ProfileTile(icon: Icons.settings_outlined, title: 'Settings', onTap: () => _showComingSoon(context)),
          _ProfileTile(icon: Icons.shield_outlined, title: 'Privacy & safety', onTap: () => _showComingSoon(context)),
          _ProfileTile(icon: Icons.info_outline, title: 'About CAR HUNTER', onTap: () => _showAbout(context)),
          const Spacer(),
          const Center(child: Text('CAR HUNTER  •  EARLY BUILD', style: TextStyle(color: Color(0xFF626B65), fontSize: 10, letterSpacing: 1.3))),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This feature will be added in a future update.')));
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CAR HUNTER',
      applicationVersion: '0.1.0',
      children: const [
        Text('A real-world car discovery game. Scan vehicles, collect points and build your garage.'),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: _accent),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right, color: _muted),
      onTap: onTap,
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
      ],
    );
  }
}
