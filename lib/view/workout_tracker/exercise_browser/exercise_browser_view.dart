import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/content/wger_models.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/credits_screen.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/exercise_detail_view.dart';

/// Offline-first WGER exercise browser (Phase 3): debounced search,
/// pagination through the API `next` cursor, and detail navigation.
/// Reached only through the credits gate (see [CreditsScreen]); the
/// app-bar action reopens the credits at any time.
class ExerciseBrowserView extends ConsumerStatefulWidget {
  const ExerciseBrowserView({super.key});

  @override
  ConsumerState<ExerciseBrowserView> createState() =>
      _ExerciseBrowserViewState();
}

class _ExerciseBrowserViewState extends ConsumerState<ExerciseBrowserView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  List<WgerExercise> _exercises = const <WgerExercise>[];
  String? _nextUrl;
  String _search = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    unawaited(_load(search: ''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loading || _nextUrl == null || !_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      unawaited(_load(search: _search, pageUrl: _nextUrl, append: true));
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_load(search: value));
    });
  }

  Future<void> _load({
    required String search,
    String? pageUrl,
    bool append = false,
  }) async {
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = true;
      if (!append) {
        _search = search;
      }
    });
    final result = await ref
        .read(wgerRepositoryProvider)
        .browse(search: search, pageUrl: pageUrl);
    if (!mounted) {
      return;
    }
    setState(() {
      _exercises =
          append ? [..._exercises, ...result.exercises] : result.exercises;
      _nextUrl = result.nextUrl;
      _loading = false;
    });
  }

  Future<void> _openDetail(WgerExercise exercise) {
    return Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailView(exercise: exercise),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exerciseBrowserTitle),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: l10n.wgerCreditsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const CreditsScreen(gate: false),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.wgerSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(child: _buildList(l10n)),
        ],
      ),
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    if (_loading && _exercises.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_exercises.isEmpty) {
      return Center(child: Text(l10n.wgerNoResults));
    }
    return ListView.builder(
      controller: _scrollController,
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        return ListTile(
          leading: const Icon(Icons.fitness_center),
          title: Text(exercise.name),
          subtitle: exercise.categoryName.isEmpty
              ? null
              : Text(exercise.categoryName),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openDetail(exercise),
        );
      },
    );
  }
}
