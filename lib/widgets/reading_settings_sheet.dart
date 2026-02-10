import 'package:flutter/material.dart';
import '../models/mushaf_font.dart';
import '../services/reading_settings_service.dart';

/// Modal de configuration de la lecture (Zoom, Police, Tajwid).
class ReadingSettingsSheet extends StatefulWidget {
  final double currentScale;
  final String currentFontId;
  final bool currentTajwidEnabled;
  final Function(double, String, bool) onSettingsChanged;

  const ReadingSettingsSheet({
    super.key,
    required this.currentScale,
    required this.currentFontId,
    required this.currentTajwidEnabled,
    required this.onSettingsChanged,
  });

  @override
  State<ReadingSettingsSheet> createState() => _ReadingSettingsSheetState();
}

class _ReadingSettingsSheetState extends State<ReadingSettingsSheet> {
  late double _scale;
  late String _fontId;
  late bool _tajwidEnabled;

  @override
  void initState() {
    super.initState();
    _scale = widget.currentScale;
    _fontId = widget.currentFontId;
    _tajwidEnabled = widget.currentTajwidEnabled;
  }

  Future<void> _updateSettings() async {
    // Sauvegarde via le service
    await ReadingSettingsService.instance.setMushafScale(_scale);
    await ReadingSettingsService.instance.setArabicFontId(_fontId);
    await ReadingSettingsService.instance.setTajwidEnabled(_tajwidEnabled);
    
    // Notifie le parent pour mise à jour immédiate
    widget.onSettingsChanged(_scale, _fontId, _tajwidEnabled);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paramètres de lecture',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // --- Taille du texte (Zoom) ---
          Text('Taille du texte', style: theme.textTheme.titleSmall),
          Row(
            children: [
              Icon(Icons.text_decrease, size: 20, color: theme.colorScheme.primary),
              Expanded(
                child: Slider(
                  value: _scale,
                  min: ReadingSettingsService.instance.minScale,
                  max: ReadingSettingsService.instance.maxScale,
                  divisions: 10, // ajuster selon step
                  label: '${(_scale * 100).round()}%',
                  onChanged: (val) {
                    setState(() => _scale = val);
                    _updateSettings();
                  },
                ),
              ),
              Icon(Icons.text_increase, size: 28, color: theme.colorScheme.primary),
            ],
          ),
          const SizedBox(height: 24),

          // --- Police d'écriture ---
          Text('Police arabe', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: MushafFontId.values.map((font) {
                final isSelected = _fontId == font.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(font.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _fontId = font.id);
                        _updateSettings();
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // --- Mode Tajwid ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mode Tajwid', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Coloration des règles de lecture',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              Switch(
                value: _tajwidEnabled,
                onChanged: (val) {
                  setState(() => _tajwidEnabled = val);
                  _updateSettings();
                },
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom + 16),
        ],
      ),
    );
  }
}
