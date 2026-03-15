import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import 'setup_screen.dart';

class WinnerScreen extends StatelessWidget {
  final TributeModel winner;
  final Map<String, String> imageMap;
  final ApiService api;

  const WinnerScreen({
    super.key,
    required this.winner,
    required this.imageMap,
    required this.api,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = imageMap[winner.name];

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF090D10), Color(0xFF06080A)],
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -80,
            child: _Glow(
                size: 260,
                color: const Color(0xFFD3A24C).withValues(alpha: 0.12)),
          ),
          Positioned(
            bottom: -100,
            left: -70,
            child: _Glow(
                size: 220,
                color: const Color(0xFF3A8B82).withValues(alpha: 0.1)),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF151B20), Color(0xFF0E1317)],
                      ),
                      border: Border.all(color: const Color(0xFF223038)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 28,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ganador de la arena',
                          style: GoogleFonts.sora(
                            fontSize: 26,
                            color: const Color(0xFFF2EEE7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'La simulacion ha concluido',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF97A6AE),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _WinnerAvatar(imagePath: imagePath, name: winner.name),
                        const SizedBox(height: 16),
                        Text(
                          winner.name,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sora(
                            fontSize: 26,
                            color: const Color(0xFFF2EEE7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2228),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFF223038)),
                          ),
                          child: Text(
                            'Distrito ${winner.district} · ${winner.gender == 'M' ? 'Masculino' : 'Femenino'}',
                            style: const TextStyle(
                              color: Color(0xFFE7D9BE),
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            _StatCard(
                              label: 'Eliminaciones',
                              value: '${winner.kills}',
                              icon: Icons.flash_on_rounded,
                            ),
                            _StatCard(
                              label: 'Items',
                              value: '${winner.items.length}',
                              icon: Icons.inventory_2_outlined,
                            ),
                            _StatCard(
                              label: 'Estado',
                              value: winner.isAlive ? 'Vivo' : 'Eliminado',
                              icon: Icons.shield_moon_outlined,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) => SetupScreen(api: api)),
                              (_) => false,
                            ),
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: const Text('Nueva simulacion'),
                          ),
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
}

class _WinnerAvatar extends StatelessWidget {
  final String? imagePath;
  final String name;

  const _WinnerAvatar({required this.imagePath, required this.name});

  bool get _isRemoteImage {
    final path = imagePath;
    return path != null &&
        (path.startsWith('http://') || path.startsWith('https://'));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 132,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD3A24C), Color(0xFF3A8B82)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD3A24C).withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF223038),
        ),
        child: imagePath == null
            ? Center(
                child: Text(
                  name[0].toUpperCase(),
                  style: GoogleFonts.sora(
                    fontSize: 44,
                    color: const Color(0xFFF2EEE7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : _isRemoteImage || kIsWeb
                ? Image.network(
                    imagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(
                        name[0].toUpperCase(),
                        style: GoogleFonts.sora(
                          fontSize: 44,
                          color: const Color(0xFFF2EEE7),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                : Image.file(File(imagePath!), fit: BoxFit.cover),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF11181D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFD3A24C)),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.sora(
              fontSize: 20,
              color: const Color(0xFFF2EEE7),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF97A6AE),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}
