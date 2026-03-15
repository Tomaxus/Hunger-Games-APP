import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';

class TributeCard extends StatelessWidget {
  final TributeModel tribute;
  final String? imagePath;

  const TributeCard({
    super.key,
    required this.tribute,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: tribute.isAlive ? 1 : 0.62,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF131A1F), Color(0xFF0E1418)],
          ),
          border: Border.all(color: const Color(0xFF223038)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(imagePath: imagePath, name: tribute.name),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tribute.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.sora(
                            fontSize: 14,
                            color: const Color(0xFFF2EEE7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Distrito ${tribute.district}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF97A6AE),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Tag(
                    text: tribute.isAlive ? 'Vivo' : 'Eliminado',
                    accent: tribute.isAlive
                        ? const Color(0xFF3A8B82)
                        : const Color(0xFFD96C58),
                  ),
                  _Tag(text: tribute.gender == 'M' ? 'M' : 'F'),
                  _Tag(text: 'Kills ${tribute.kills}'),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: tribute.items.isEmpty
                    ? const Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          'Sin items',
                          style: TextStyle(
                            color: Color(0xFF7F919A),
                            fontSize: 12,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: tribute.items
                            .map((item) => _Tag(text: item))
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? imagePath;
  final String name;

  const _Avatar({required this.imagePath, required this.name});

  bool get _isRemoteImage {
    final path = imagePath;
    return path != null &&
        (path.startsWith('http://') || path.startsWith('https://'));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF223038), Color(0xFF182126)],
        ),
      ),
      child: imagePath == null
          ? Center(
              child: Text(
                name[0].toUpperCase(),
                style: GoogleFonts.sora(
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
                        color: const Color(0xFFF2EEE7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Image.file(File(imagePath!), fit: BoxFit.cover),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color? accent;

  const _Tag({required this.text, this.accent});

  @override
  Widget build(BuildContext context) {
    final base = accent ?? const Color(0xFFE7D9BE);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: base.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: base,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
