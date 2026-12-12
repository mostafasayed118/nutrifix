import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/progress_photo_service.dart';
import 'package:nutrifix/view/photo_progress/providers/progress_photo_provider.dart';
import 'package:nutrifix/view/photo_progress/widgets/photo_progress_empty_state.dart';
import 'package:nutrifix/view/photo_progress/widgets/photo_progress_gallery.dart';
import 'package:nutrifix/view/photo_progress/widgets/photo_source_sheet.dart';

class PhotoProgressView extends ConsumerStatefulWidget {
  const PhotoProgressView({super.key});

  @override
  ConsumerState<PhotoProgressView> createState() => _PhotoProgressViewState();
}

class _PhotoProgressViewState extends ConsumerState<PhotoProgressView> {
  late final ProgressPhotoService _service;
  final Set<int> _selectedIds = <int>{};
  List<ProgressPhoto> _photos = <ProgressPhoto>[];
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _service = ProgressPhotoService(
      repository: ref.read(progressPhotoProvider),
    );
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    final repository = ref.read(progressPhotoProvider);
    try {
      await repository.load();
    } catch (error) {
      AppLogger.error('_PhotoProgressViewState._loadPhotos', error);
      if (!mounted) {
        return;
      }
      setState(() {
        _error = true;
        _loading = false;
      });
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _photos = repository.photos.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _error = false;
      _loading = false;
    });
  }

  Future<void> _showAddSheet() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null || !mounted) {
      return;
    }
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _service.pickAndSave(source);
      if (!mounted || photo == null) {
        return;
      }
      await _loadPhotos();
    } on ProgressPhotoException {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).photoProgressAddFailed,
        success: false,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).photoProgressAddFailed,
        success: false,
      );
    }
  }

  void _toggleSelection(ProgressPhoto photo) {
    setState(() {
      if (_selectedIds.contains(photo.id)) {
        _selectedIds.remove(photo.id);
        return;
      }
      if (_selectedIds.length == 2) {
        _selectedIds.remove(_selectedIds.first);
      }
      _selectedIds.add(photo.id);
    });
  }

  void _compareSelected() {
    final selected = _photos
        .where((photo) => _selectedIds.contains(photo.id))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (selected.length != 2) {
      return;
    }
    AppRoutes.navigate(context, AppRoutes.comparison,
        arguments: <String, dynamic>{
          'before': selected.first,
          'after': selected.last
        });
  }

  Future<void> _confirmDelete(ProgressPhoto photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final dialogL10n = AppLocalizations.of(context);
        return AlertDialog(
          backgroundColor: context.appColors.white,
          title: Text(
            dialogL10n.photoProgressDeleteTitle,
            style: TextStyle(color: context.appColors.black),
          ),
          content: Text(
            dialogL10n.photoProgressDeleteBody,
            style: TextStyle(color: context.appColors.gray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                dialogL10n.cancel,
                style: TextStyle(color: context.appColors.gray),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                dialogL10n.delete,
                style: TextStyle(color: context.appColors.red),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(progressPhotoProvider).remove(photo.id);
    } catch (error) {
      AppLogger.error('_PhotoProgressViewState._confirmDelete', error);
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).aiDeleteFailed,
        success: false,
      );
      return;
    }
    _selectedIds.remove(photo.id);
    try {
      final file = File(photo.path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error) {
      AppLogger.error('_PhotoProgressViewState._confirmDelete', error);
    }
    if (!mounted) {
      return;
    }
    await _loadPhotos();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        backgroundColor: context.appColors.white,
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.maybePop(context);
          },
        ),
        title:
            context.appBarTitle(l10n.photoProgressTitle, fontFamily: 'khand'),
        actions: [
          appBarMoreButton(
            semanticLabel: l10n.photoProgressMoreOptions,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      backgroundColor: context.appColors.white,
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                  color: context.appColors.primaryColor1),
            )
          : _error
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.errorMessage),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _loading = true;
                            _error = false;
                          });
                          _loadPhotos();
                        },
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                )
              : _photos.isEmpty
                  ? PhotoProgressEmptyState(onAddPhoto: _showAddSheet)
                  : PhotoProgressGallery(
                      photos: _photos,
                      selectedIds: _selectedIds,
                      onCompare: _compareSelected,
                      onToggleSelection: _toggleSelection,
                      onDelete: _confirmDelete,
                    ),
      floatingActionButton: Semantics(
        button: true,
        label: l10n.photoProgressAddPhoto,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: _showAddSheet,
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: context.appColors.primaryG1,
                  end: Alignment.topCenter,
                  begin: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(27.5),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(Icons.photo_camera,
                  size: 20, color: context.appColors.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
