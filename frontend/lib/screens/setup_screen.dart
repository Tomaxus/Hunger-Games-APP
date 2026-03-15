import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../api_service.dart';
import 'simulation_screen.dart';

class _TributeEntry {
  String name;
  String gender;
  int district;
  String? imagePath;

  _TributeEntry({
    required this.name,
    required this.gender,
    required this.district,
    this.imagePath,
  });
}

class SetupScreen extends StatefulWidget {
  final ApiService api;

  const SetupScreen({super.key, required this.api});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  bool _useDefault = true;
  final List<_TributeEntry> _tributes = [];
  String _language = 'English';
  bool _loading = false;
  final _imagePicker = ImagePicker();

  static const _languages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Italian',
    'Portuguese',
  ];

  static const _defaultTributes = [
    {'name': 'Katniss Everdeen', 'gender': 'F', 'district': 12},
    {'name': 'Peeta Mellark', 'gender': 'M', 'district': 12},
    {'name': 'Haymitch Abernathy', 'gender': 'M', 'district': 12},
    {'name': 'Johanna Mason', 'gender': 'F', 'district': 7},
    {'name': 'Finnick Odair', 'gender': 'M', 'district': 4},
    {'name': 'Annie Cresta', 'gender': 'F', 'district': 4},
    {'name': 'Cato', 'gender': 'M', 'district': 2},
    {'name': 'Clove', 'gender': 'F', 'district': 2},
    {'name': 'Brutus', 'gender': 'M', 'district': 2},
    {'name': 'Enobaria', 'gender': 'F', 'district': 2},
    {'name': 'Glimmer', 'gender': 'F', 'district': 1},
    {'name': 'Marvel', 'gender': 'M', 'district': 1},
    {'name': 'Cashmere', 'gender': 'F', 'district': 1},
    {'name': 'Gloss', 'gender': 'M', 'district': 1},
    {'name': 'Rue', 'gender': 'F', 'district': 11},
    {'name': 'Thresh', 'gender': 'M', 'district': 11},
    {'name': 'Beetee', 'gender': 'M', 'district': 3},
    {'name': 'Wiress', 'gender': 'F', 'district': 3},
    {'name': 'Foxface', 'gender': 'F', 'district': 5},
    {'name': 'Mags', 'gender': 'F', 'district': 4},
  ];

  static final Map<String, String> _defaultImageMap = {
    for (final tribute in _defaultTributes)
      tribute['name'] as String:
          _buildDefaultImageUrl(tribute['name'] as String),
  };

  static String _buildDefaultImageUrl(String name) {
    final seed = Uri.encodeComponent(name);
    return 'https://api.dicebear.com/9.x/adventurer-neutral/png?seed=$seed&backgroundColor=2b2117,23403d,3a2f21';
  }

  bool get _canStart => _useDefault || _tributes.length >= 2;

  Future<void> _addTribute() async {
    final result = await showDialog<_TributeEntry>(
      context: context,
      builder: (_) => _TributeFormDialog(picker: _imagePicker),
    );
    if (result != null) {
      setState(() => _tributes.add(result));
    }
  }

  Future<void> _startSimulation() async {
    setState(() => _loading = true);
    try {
      final tributeInputs = _useDefault
          ? _defaultTributes
              .map(
                (t) => TributeInput(
                  name: t['name'] as String,
                  gender: t['gender'] as String,
                  district: t['district'] as int,
                ),
              )
              .toList()
          : _tributes
              .map(
                (t) => TributeInput(
                  name: t.name,
                  gender: t.gender,
                  district: t.district,
                ),
              )
              .toList();

      final imageMap = <String, String>{
        if (_useDefault) ..._defaultImageMap,
      };
      if (!_useDefault) {
        for (final t in _tributes) {
          if (t.imagePath != null && t.imagePath!.isNotEmpty) {
            imageMap[t.name] = t.imagePath!;
          }
        }
      }

      final registered = await widget.api.createSimulation(
        tributes: tributeInputs,
        language: _language,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SimulationScreen(
            api: widget.api,
            tributes: registered,
            imageMap: imageMap,
            language: _language,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          const _ArenaBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  children: [
                    _HeroPanel(),
                    const SizedBox(height: 16),
                    _SectionPanel(
                      step: '01',
                      title: 'Participantes',
                      subtitle: 'Elige una alineacion clasica o crea la tuya.',
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _ModeCard(
                                  title: 'Predeterminados',
                                  subtitle: '20 tributos listos',
                                  icon: Icons.auto_awesome_rounded,
                                  selected: _useDefault,
                                  onTap: () =>
                                      setState(() => _useDefault = true),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ModeCard(
                                  title: 'Personalizados',
                                  subtitle: 'Roster propio',
                                  icon: Icons.groups_2_rounded,
                                  selected: !_useDefault,
                                  onTap: () =>
                                      setState(() => _useDefault = false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (_useDefault)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _defaultTributes
                                  .map(
                                    (t) => _GlowChip(
                                      text: '${t['name']} · D${t['district']}',
                                    ),
                                  )
                                  .toList(),
                            )
                          else ...[
                            if (_tributes.isEmpty)
                              const _HintBox(
                                text:
                                    'Agrega al menos 2 participantes para comenzar.',
                              ),
                            ..._tributes.asMap().entries.map(
                                  (entry) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _CustomTributeTile(
                                      tribute: entry.value,
                                      onDelete: () => setState(
                                        () => _tributes.removeAt(entry.key),
                                      ),
                                    ),
                                  ),
                                ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _addTribute,
                              icon: const Icon(Icons.add_a_photo_outlined),
                              label: const Text('Agregar participante'),
                            ),
                            if (_tributes.length < 2)
                              const Padding(
                                padding: EdgeInsets.only(top: 10),
                                child: _HintBox(
                                  text:
                                      'Necesitas 2 o mas participantes para iniciar.',
                                  warning: true,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionPanel(
                      step: '02',
                      title: 'Idioma',
                      subtitle: 'La IA generara los eventos en este idioma.',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _languages
                            .map(
                              (lang) => ChoiceChip(
                                label: Text(lang),
                                selected: _language == lang,
                                onSelected: (_) =>
                                    setState(() => _language = lang),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFD3A24C), Color(0xFFB67F2F)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFFD3A24C).withValues(alpha: 0.2),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed:
                            _canStart && !_loading ? _startSimulation : null,
                        icon: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          _loading ? 'Preparando arena' : 'Iniciar simulacion',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 58),
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.black,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Consejo: agrega imagenes para que la experiencia se vea mas inmersiva dentro de la arena.',
                      style: textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF97A6AE),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArenaBackdrop extends StatelessWidget {
  const _ArenaBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A0E11), Color(0xFF090D10), Color(0xFF050708)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _GlowOrb(
              size: 280,
              color: const Color(0xFFD3A24C).withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: _GlowOrb(
              size: 240,
              color: const Color(0xFF3A8B82).withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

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

class _HeroPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF171E24), Color(0xFF10161B)],
        ),
        border: Border.all(color: const Color(0xFF223038)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.25),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3A24C).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFD3A24C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hunger Games Simulator',
                  style: GoogleFonts.sora(
                    color: const Color(0xFFF2EEE7),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Una arena oscura, narrativa generada por IA y una interfaz enfocada en claridad, ambientacion y control.',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFFB3C0C7),
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionPanel extends StatelessWidget {
  final String step;
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionPanel({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF10161B),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3A24C).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  step,
                  style: GoogleFonts.sora(
                    color: const Color(0xFFD3A24C),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.sora(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFF2EEE7),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF97A6AE),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? const Color(0xFF181F24) : const Color(0xFF0E1317),
          border: Border.all(
            color: selected ? const Color(0xFFD3A24C) : const Color(0xFF223038),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: selected
                    ? const Color(0xFFD3A24C)
                    : const Color(0xFF97A6AE)),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFFF2EEE7),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF97A6AE),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowChip extends StatelessWidget {
  final String text;

  const _GlowChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF141B20),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFFE0D6C4), fontSize: 12),
      ),
    );
  }
}

class _HintBox extends StatelessWidget {
  final String text;
  final bool warning;

  const _HintBox({required this.text, this.warning = false});

  @override
  Widget build(BuildContext context) {
    final color = warning ? const Color(0xFFD97F45) : const Color(0xFF3A8B82);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12.5),
      ),
    );
  }
}

class _CustomTributeTile extends StatelessWidget {
  final _TributeEntry tribute;
  final VoidCallback onDelete;

  const _CustomTributeTile({required this.tribute, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1317),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF223038)),
      ),
      child: Row(
        children: [
          _Avatar(imagePath: tribute.imagePath, name: tribute.name),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tribute.name,
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFFF2EEE7),
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Distrito ${tribute.district} · ${tribute.gender == 'M' ? 'Masculino' : 'Femenino'}',
                  style: const TextStyle(
                    color: Color(0xFF97A6AE),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.close_rounded, color: Color(0xFF97A6AE)),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? imagePath;
  final String name;

  const _Avatar({required this.imagePath, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF223038),
      ),
      child: imagePath == null
          ? Center(
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFF2EEE7),
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : kIsWeb
              ? Image.network(
                  imagePath!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFFF2EEE7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Image.file(File(imagePath!), fit: BoxFit.cover),
    );
  }
}

class _TributeFormDialog extends StatefulWidget {
  final ImagePicker picker;

  const _TributeFormDialog({required this.picker});

  @override
  State<_TributeFormDialog> createState() => _TributeFormDialogState();
}

class _TributeFormDialogState extends State<_TributeFormDialog> {
  final _nameCtrl = TextEditingController();
  String _gender = 'M';
  int _district = 1;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await widget.picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _imagePath = file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF10161B),
      title: Text(
        'Nuevo participante',
        style: GoogleFonts.sora(
          fontWeight: FontWeight.w600,
          color: const Color(0xFFF2EEE7),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: _Avatar(
                imagePath: _imagePath,
                name:
                    _nameCtrl.text.trim().isEmpty ? '?' : _nameCtrl.text.trim(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: 'Genero'),
                    dropdownColor: const Color(0xFF10161B),
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('Masculino')),
                      DropdownMenuItem(value: 'F', child: Text('Femenino')),
                    ],
                    onChanged: (v) => setState(() => _gender = v ?? 'M'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _district,
                    decoration: const InputDecoration(labelText: 'Distrito'),
                    dropdownColor: const Color(0xFF10161B),
                    items: List.generate(12, (i) => i + 1)
                        .map(
                          (d) => DropdownMenuItem(value: d, child: Text('$d')),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _district = v ?? 1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _nameCtrl.text.trim().isEmpty
              ? null
              : () => Navigator.pop(
                    context,
                    _TributeEntry(
                      name: _nameCtrl.text.trim(),
                      gender: _gender,
                      district: _district,
                      imagePath: _imagePath,
                    ),
                  ),
          child: const Text('Agregar'),
        ),
      ],
    );
  }
}
