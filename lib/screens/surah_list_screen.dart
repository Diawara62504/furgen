import 'package:flutter/material.dart';

import '../models/surah_resume_model.dart';
import '../services/coran_service.dart';
import '../widgets/surah_tile.dart';
import 'surah_detail_screen.dart';

/// Écran principal : liste des 114 sourates depuis resumeCoran.json.
class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  late Future<List<SurahResume>> _surahsFuture;

  @override
  void initState() {
    super.initState();
    debugPrint('SurahListScreen initState called');
    _surahsFuture = CoranService.instance.loadSurahResumes();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Furqan Coran'), centerTitle: true),
      body: FutureBuilder<List<SurahResume>>(
        future: _surahsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Impossible de charger les sourates.\n'
                  'Erreur: ${snapshot.error}\n'
                  'Vérifie les fichiers JSON dans les assets.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final surahs = snapshot.data ?? [];
          if (surahs.isEmpty) {
            return Center(
              child: Text(
                'Aucune sourate trouvée.',
                style: theme.textTheme.bodyMedium,
              ),
            );
          }

          return ListView.separated(
            itemCount: surahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final surah = surahs[index];
              return SurahTile(
                surah: surah,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SurahDetailScreen(surahResume: surah),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
