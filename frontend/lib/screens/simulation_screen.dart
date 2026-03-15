import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../widgets/event_card.dart';
import '../widgets/tribute_card.dart';
import 'setup_screen.dart';
import 'winner_screen.dart';

class SimulationScreen extends StatefulWidget {
  final ApiService api;
  final List<TributeModel> tributes;
  final Map<String, String> imageMap;
  final String language;

  const SimulationScreen({
    super.key,
    required this.api,
    required this.tributes,
    required this.imageMap,
    required this.language,
  });

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late List<TributeModel> _tributes;
  final List<EventModel> _events = [];
  bool _loading = false;
  bool _simulationOver = false;
  int _aliveCount = 0;
  String _currentPhase = 'BLOODBATH';
  int _currentPeriod = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tributes = List.from(widget.tributes);
    _aliveCount = _tributes.length;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  TributeModel? _winnerFromTributes(List<TributeModel> tributes) {
    final alive = tributes.where((tribute) => tribute.isAlive).toList();
    if (alive.length == 1) {
      return alive.first;
    }
    return null;
  }

  Future<void> _openWinner(TributeModel winner) async {
    if (!mounted) return;
    setState(() => _simulationOver = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WinnerScreen(
          winner: winner,
          imageMap: widget.imageMap,
          api: widget.api,
        ),
      ),
    );
  }

  Future<TributeModel?> _resolveWinner({
    TributeModel? candidate,
    List<TributeModel>? tributes,
  }) async {
    if (candidate != null) {
      return candidate;
    }

    final localWinner = _winnerFromTributes(tributes ?? _tributes);
    if (localWinner != null) {
      return localWinner;
    }

    try {
      return await widget.api.getWinner();
    } catch (_) {
      return null;
    }
  }

  Future<void> _advancePeriod() async {
    setState(() => _loading = true);
    try {
      final result = await widget.api.advancePeriod();
      final refreshed = await widget.api.getTributes();
      final resolvedWinner = await _resolveWinner(
        candidate: result.winner,
        tributes: refreshed,
      );

      setState(() {
        _events.insertAll(0, result.events);
        _tributes = refreshed;
        _aliveCount = refreshed.where((tribute) => tribute.isAlive).length;
        if (result.events.isNotEmpty) {
          _currentPhase = result.events.last.eventType.toUpperCase();
          _currentPeriod = result.events.last.periodNumber;
        }
        _simulationOver = resolvedWinner != null;
      });

      if (resolvedWinner != null) {
        await _openWinner(resolvedWinner);
      }
    } catch (e) {
      if (e is ApiException &&
          e.statusCode == 409 &&
          e.message.toLowerCase().contains('finished')) {
        await _openWinnerIfExists();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _runFull() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF10161B),
        title: const Text('Completar simulacion'),
        content: const Text(
          'Se ejecutaran todos los periodos hasta obtener un ganador.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _loading = true);
    try {
      final winner = await widget.api.runFull();
      final refreshed = await widget.api.getTributes();
      final resolvedWinner = await _resolveWinner(
        candidate: winner,
        tributes: refreshed,
      );

      setState(() {
        _tributes = refreshed;
        _aliveCount = refreshed.where((tribute) => tribute.isAlive).length;
        _simulationOver = resolvedWinner != null;
      });

      if (resolvedWinner != null) {
        await _openWinner(resolvedWinner);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo resolver el ganador.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openWinnerIfExists() async {
    final winner = await _resolveWinner();
    if (winner != null) {
      await _openWinner(winner);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La simulacion ya termino.')),
      );
      setState(() => _simulationOver = true);
    }
  }

  void _newGame() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => SetupScreen(api: widget.api)),
      (_) => false,
    );
  }

  String get _phaseLabel {
    if (_events.isEmpty) return 'Sin iniciar';
    if (_currentPhase == 'BLOODBATH') return 'Bloodbath';
    return '${_currentPhase[0]}${_currentPhase.substring(1).toLowerCase()} $_currentPeriod';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arena en vivo'),
        actions: [
          IconButton(
            tooltip: 'Nueva simulacion',
            onPressed: _newGame,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          const _ArenaBackground(),
          Column(
            children: [
              _TopSummary(
                aliveCount: _aliveCount,
                total: widget.tributes.length,
                phaseLabel: _phaseLabel,
                language: widget.language,
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10161B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF223038)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF201A12),
                    border: Border.all(color: const Color(0xFF3A2C1A)),
                  ),
                  labelColor: const Color(0xFFD3A24C),
                  unselectedLabelColor: const Color(0xFF97A6AE),
                  labelStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: [
                    Tab(text: 'Eventos (${_events.length})'),
                    Tab(text: 'Participantes (${_tributes.length})'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [_buildEventsTab(), _buildTributesTab()],
                ),
              ),
              if (!_simulationOver)
                Container(
                  margin: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10161B),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF223038)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _advancePeriod,
                          icon: _loading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : const Icon(Icons.skip_next_rounded),
                          label: Text(
                            _loading ? 'Procesando' : 'Siguiente periodo',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _loading ? null : _runFull,
                          icon: const Icon(Icons.fast_forward_rounded),
                          label: const Text('Completar'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventsTab() {
    if (_events.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF10161B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF223038)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_stories_outlined,
                size: 36,
                color: Color(0xFF97A6AE),
              ),
              const SizedBox(height: 8),
              Text(
                'Aun no hay eventos',
                style: GoogleFonts.sora(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFF2EEE7),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ejecuta el primer periodo para comenzar la narrativa.',
                style: TextStyle(color: Color(0xFF97A6AE)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      itemCount: _events.length,
      itemBuilder: (_, i) => EventCard(event: _events[i]),
    );
  }

  Widget _buildTributesTab() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.86,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _tributes.length,
      itemBuilder: (_, i) => TributeCard(
        tribute: _tributes[i],
        imagePath: widget.imageMap[_tributes[i].name],
      ),
    );
  }
}

class _ArenaBackground extends StatelessWidget {
  const _ArenaBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF090D10), Color(0xFF070A0C), Color(0xFF050708)],
            ),
          ),
        ),
        Positioned(
          right: -90,
          top: -100,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD3A24C).withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopSummary extends StatelessWidget {
  final int aliveCount;
  final int total;
  final String phaseLabel;
  final String language;

  const _TopSummary({
    required this.aliveCount,
    required this.total,
    required this.phaseLabel,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1310), Color(0xFF10161B)],
        ),
        border: Border.all(color: const Color(0xFF2F261B)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _InfoPill(label: 'Vivos $aliveCount/$total'),
          _InfoPill(label: 'Fase $phaseLabel'),
          _InfoPill(label: 'Idioma $language'),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;

  const _InfoPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2228),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: const Color(0xFFE7D9BE),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
