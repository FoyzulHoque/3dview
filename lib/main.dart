import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

void main() => runApp(const ModelViewerApp());

// ─── Add your model files here ────────────────────────────────────────────────
// Put .glb / .gltf / .obj files inside  assets/models/
// then add a _ModelEntry for each one below.
const List<_ModelEntry> kModels = [
  _ModelEntry(name: 'Astronaut', path: 'assets/models/test.glb', icon: '🧑‍🚀'),
  _ModelEntry(name: 'Car', path: 'assets/models/test2.glb', icon: '🚗'),

  // _ModelEntry(name: 'My Model', path: 'assets/models/myfile.glb', icon: '🎯'),
];

class _ModelEntry {
  final String name;
  final String path;
  final String icon;
  const _ModelEntry(
      {required this.name, required this.path, required this.icon});
}

// ─── App ──────────────────────────────────────────────────────────────────────

class ModelViewerApp extends StatelessWidget {
  const ModelViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '3D Viewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ViewerPage(),
    );
  }
}

// ─── Viewer Page ──────────────────────────────────────────────────────────────

class ViewerPage extends StatefulWidget {
  const ViewerPage({super.key});

  @override
  State<ViewerPage> createState() => _ViewerPageState();
}

class _ViewerPageState extends State<ViewerPage> {
  int _selectedIndex = 0;
  bool _autoRotate = false;
  bool _ar = false;

  // Rebuild the viewer by changing this key whenever the model changes
  Key _viewerKey = const ValueKey(0);

  void _selectModel(int index) {
    setState(() {
      _selectedIndex = index;
      // New key forces ModelViewer to fully rebuild with the new src
      _viewerKey = ValueKey('$index-${DateTime.now().millisecondsSinceEpoch}');
    });
  }

  void _toggleAutoRotate() => setState(() => _autoRotate = !_autoRotate);
  void _toggleAR() => setState(() => _ar = !_ar);

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final model = kModels[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A14),
      body: Column(
        children: [
          _buildHeader(),
          _buildModelSelector(),
          Expanded(child: _buildViewer(model)),
          _buildControlBar(),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.view_in_ar_rounded,
                color: Color(0xFF6C63FF), size: 22),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('3D Viewer',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              Text('Pinch · rotate · pan',
                  style: TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Model selector ────────────────────────────────────────────────────────

  Widget _buildModelSelector() {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: kModels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = kModels[i];
          final selected = i == _selectedIndex;
          return GestureDetector(
            onTap: () => _selectModel(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFF1C1C2E),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selected ? const Color(0xFF6C63FF) : Colors.white12,
                ),
              ),
              child: Row(
                children: [
                  Text(m.icon, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(m.name,
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white60,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── 3D Viewer ─────────────────────────────────────────────────────────────

  Widget _buildViewer(_ModelEntry model) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF12121F),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.15),
            blurRadius: 32,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // ModelViewer handles all touch: rotate, pinch-zoom, pan
          ModelViewer(
            key: _viewerKey,
            src: model.path,
            alt: model.name,
            autoRotate: _autoRotate,
            autoRotateDelay: 0,
            cameraControls: true, // drag to rotate, pinch to zoom
            disableZoom: false,
            ar: _ar, // AR button on supported devices
            shadowIntensity: 1,
            backgroundColor: const Color(0x00000000), // transparent
          ),

          // Model name badge
          Positioned(
            bottom: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${model.icon}  ${model.name}',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12, letterSpacing: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Control Bar ───────────────────────────────────────────────────────────

  Widget _buildControlBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ctrlBtn(
            icon: _autoRotate
                ? Icons.pause_circle_outline
                : Icons.rotate_right_rounded,
            label: _autoRotate ? 'Pause' : 'Auto-Rotate',
            active: _autoRotate,
            onTap: _toggleAutoRotate,
          ),
          _ctrlBtn(
            icon: Icons.view_in_ar_rounded,
            label: 'AR Mode',
            active: _ar,
            onTap: _toggleAR,
          ),
        ],
      ),
    );
  }

  Widget _ctrlBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: active ? const Color(0xFF6C63FF) : Colors.white60,
                size: 24),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: active ? const Color(0xFF6C63FF) : Colors.white38,
                    fontSize: 11,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}
