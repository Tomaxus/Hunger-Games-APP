import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';

class EventCard extends StatelessWidget {
  final EventModel event;

  const EventCard({super.key, required this.event});

  Color get _phaseColor {
    switch (event.eventType) {
      case 'bloodbath':
        return const Color(0xFFD96C58);
      case 'day':
        return const Color(0xFFD3A24C);
      case 'night':
        return const Color(0xFF7E8FB0);
      default:
        return const Color(0xFF97A6AE);
    }
  }

  IconData get _phaseIcon {
    switch (event.eventType) {
      case 'bloodbath':
        return Icons.whatshot_rounded;
      case 'day':
        return Icons.light_mode_rounded;
      case 'night':
        return Icons.nights_stay_rounded;
      default:
        return Icons.circle;
    }
  }

  String get _phaseLabel {
    if (event.eventType == 'bloodbath') return 'Bloodbath';
    final phase =
        event.eventType[0].toUpperCase() + event.eventType.substring(1);
    return '$phase ${event.periodNumber}';
  }

  @override
  Widget build(BuildContext context) {
    final hasDeaths =
        event.killedTributeId != null && event.killedTributeId!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF131A1F), Color(0xFF0E1418)],
        ),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _phaseColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_phaseIcon, size: 17, color: _phaseColor),
                ),
                const SizedBox(width: 8),
                Text(
                  _phaseLabel,
                  style: GoogleFonts.sora(
                    color: _phaseColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (hasDeaths)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD96C58).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${event.killedTributeId!.length} eliminados',
                      style: const TextStyle(
                        color: Color(0xFFD96C58),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              event.narrative,
              style: GoogleFonts.plusJakartaSans(
                height: 1.58,
                fontSize: 14,
                color: const Color(0xFFF2EEE7),
              ),
            ),
            if (hasDeaths) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFF221616),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFD96C58).withValues(alpha: 0.16),
                  ),
                ),
                child: Text(
                  'IDs eliminados: ${event.killedTributeId!.join(', ')}',
                  style: const TextStyle(
                    color: Color(0xFFE9AAA0),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
