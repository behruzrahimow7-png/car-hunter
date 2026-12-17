// The current Flutter stable channel marks Material's legacy import as deprecated.
// Keep Material widgets while the upstream migration settles.
// ignore_for_file: deprecated_member_use

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

const _bg = Color(0xFF080909);
const _surface = Color(0xFF131616);
const _accent = Color(0xFFD7FF64);
const _muted = Color(0xFF858C88);

void main() => runApp(const CarHunterApp());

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
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(primary: _accent, surface: _surface),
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
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onScan: () => setState(() => index = 1)),
      const ScannerScreen(),
      const SimplePage(title: 'YOUR GARAGE', subtitle: 'Your discovered cars will appear here.', icon: Icons.garage_outlined),
      const SimplePage(title: 'LEADERBOARD', subtitle: 'Global rankings will be enabled with online accounts.', icon: Icons.leaderboard_outlined),
      const SimplePage(title: 'PROFILE', subtitle: 'Guest hunter · Account system is coming next.', icon: Icons.person_outline),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        backgroundColor: const Color(0xFF101313),
        indicatorColor: _accent.withValues(alpha: .15),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.center_focus_weak), label: 'Scanner'),
          NavigationDestination(icon: Icon(Icons.directions_car_outlined), label: 'Garage'),
          NavigationDestination(icon: Icon(Icons.leaderboard_outlined), label: 'Ranks'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onScan});
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Row(children: [
          Icon(Icons.route, color: _accent, size: 28),
          SizedBox(width: 10),
          Text('CAR HUNTER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
        ]),
        const SizedBox(height: 34),
        const Text('THE STREETS\nARE YOUR HUNT.', style: TextStyle(fontSize: 36, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1.3)),
        const SizedBox(height: 12),
        const Text('Find cars. Build your collection. Climb the ranks.', style: TextStyle(color: _muted)),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(colors: [Color(0xFF202824), Color(0xFF121716)]),
            border: Border.all(color: Colors.white12),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR TOTAL SCORE', style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 1.5)),
            SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('0', style: TextStyle(fontSize: 50, fontWeight: FontWeight.w900)),
              SizedBox(width: 9),
              Padding(padding: EdgeInsets.only(bottom: 9), child: Text('PTS', style: TextStyle(color: _accent, fontWeight: FontWeight.w900))),
            ]),
            Text('Your collection starts with the first scan.', style: TextStyle(color: _muted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onScan,
          icon: const Icon(Icons.center_focus_strong),
          label: const Text('START SCANNING'),
          style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 17)),
        ),
        const SizedBox(height: 30),
        const Text('HOW IT WORKS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        const _Step(number: '01', title: 'Spot a car', detail: 'Find a real car out in the world.'),
        const _Step(number: '02', title: 'Scan it', detail: 'Use the in-app camera.'),
        const _Step(number: '03', title: 'Collect points', detail: 'Verified discoveries will join your garage.'),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.detail});
  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(children: [
      Text(number, style: const TextStyle(color: _accent, fontWeight: FontWeight.w900)),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(detail, style: const TextStyle(color: _muted, fontSize: 12)),
      ])),
    ]),
  );
}

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  bool _loading = false;
  bool _capturing = false;
  final List<String> _evidenceFrames = [];
  String? _error;
  String? _lastCapture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Browsers, especially iOS Safari, are more reliable when camera access
    // starts only after an explicit tap by the user.
  }

  Future<void> _startCamera() async {
    if (!mounted || _camera != null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final devices = await availableCameras();
      if (devices.isEmpty) throw CameraException('NoCamera', 'No camera detected.');
      final selected = devices.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => devices.first,
      );
      final controller = CameraController(selected, ResolutionPreset.medium, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() { _camera = controller; _loading = false; });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() { _error = _friendlyError(error); _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = 'Could not start camera: $error'; _loading = false; });
    }
  }

  String _friendlyError(CameraException error) {
    if (error.code.toLowerCase().contains('denied')) {
      return 'Camera permission is blocked. Allow camera access in your browser settings, then retry.';
    }
    if (error.code == 'NoCamera') return 'No camera was detected on this device.';
    return error.description ?? 'Camera error: ${error.code}';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Browser lifecycle transitions can report inactive while a permission
    // prompt is open. Do not tear down the web stream during that transition.
    if (kIsWeb) return;
    final current = _camera;
    if (current == null) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _camera = null;
      current.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera();
    }
  }

  Future<void> _scan() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || _capturing) return;

    setState(() => _capturing = true);
    try {
      final image = await camera.takePicture();
      if (!mounted) return;

      _evidenceFrames.add(image.path);
      setState(() {
        _lastCapture = image.path;
      });

      if (_evidenceFrames.length < 3) {
        final nextMove = _evidenceFrames.length == 1
            ? 'Now move slightly to the LEFT or RIGHT and capture another angle.'
            : 'Now change the angle slightly again and capture the third frame.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('FRAME ${_evidenceFrames.length}/3 SAVED. $nextMove')),
        );
      } else {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: const Color(0xFF171C19),
            title: const Text('SCAN RECEIVED'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('3 camera frames captured from slightly different angles.'),
                SizedBox(height: 12),
                Text('STATUS: PENDING', style: TextStyle(color: _accent, fontWeight: FontWeight.w900)),
                SizedBox(height: 8),
                Text(
                  'This is evidence collection only. Screen-recapture detection, vehicle recognition, server verification and duplicate checks are not connected yet. No points have been awarded.',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('GOT IT'),
              ),
            ],
          ),
        );
        if (mounted) {
          setState(() => _evidenceFrames.clear());
        }
      }
    } on CameraException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_friendlyError(error))),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    final ready = camera != null && camera.value.isInitialized;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('SCANNER', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('Find your next car.', style: TextStyle(color: _muted)),
        const SizedBox(height: 20),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: double.infinity,
              color: const Color(0xFF101414),
              child: Stack(fit: StackFit.expand, children: [
                if (ready) CameraPreview(camera)
                else Center(child: _loading
                  ? const CircularProgressIndicator(color: _accent)
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(_error == null ? Icons.camera_alt_outlined : Icons.no_photography_outlined, size: 52, color: _muted),
                        const SizedBox(height: 14),
                        Text(
                          _error ?? 'Camera is not running yet. Tap below to allow camera access.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: _startCamera,
                          style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.black),
                          child: Text(_error == null ? 'OPEN CAMERA' : 'TRY AGAIN'),
                        ),
                      ]),
                    )),
                if (ready) IgnorePointer(child: Center(child: Container(
                  width: 230, height: 150,
                  decoration: BoxDecoration(border: Border.all(color: _accent, width: 1.5), borderRadius: BorderRadius.circular(18)),
                ))),
                Positioned(top: 15, left: 15, child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: .65), borderRadius: BorderRadius.circular(20)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.circle, color: _accent, size: 7),
                    SizedBox(width: 7),
                    Text('LIVE CAMERA', style: TextStyle(fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800)),
                  ]),
                )),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _evidenceFrames.isEmpty
              ? 'Point your camera at a vehicle'
              : 'Move slightly for frame ${_evidenceFrames.length + 1}/3',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          _evidenceFrames.isEmpty
              ? 'Live camera only. Capture three angles to create scan evidence. Gallery uploads are disabled.'
              : 'Keep the same vehicle in view, then change your position slightly before the next capture.',
          style: const TextStyle(color: _muted, fontSize: 12, height: 1.45),
        ),
        if (_evidenceFrames.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('${_evidenceFrames.length}/3 EVIDENCE FRAMES CAPTURED', style: const TextStyle(color: _accent, fontSize: 11, fontWeight: FontWeight.w800)),
        ],
        if (_lastCapture != null && _evidenceFrames.isEmpty) ...[
          const SizedBox(height: 7),
          const Text('Last scan evidence session completed.', style: TextStyle(color: _accent, fontSize: 11)),
        ],
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: ready && !_capturing ? _scan : null,
          icon: _capturing ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.center_focus_strong),
          label: Text(_capturing ? 'CAPTURING...' : _evidenceFrames.isEmpty ? 'START SCAN · 1/3' : 'CAPTURE FRAME · ${_evidenceFrames.length + 1}/3'),
          style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)),
        )),
      ]),
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key, required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(22),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text(subtitle, style: const TextStyle(color: _muted)),
      const Spacer(),
      Center(child: Column(children: [
        Icon(icon, size: 64, color: const Color(0xFF414A45)),
        const SizedBox(height: 14),
        const Text('COMING NEXT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
      ])),
      const Spacer(),
    ]),
  );
}
