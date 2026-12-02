import 'dart:io';

import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/helper/show_snack_bar.dart';
import '../../core/utils/app_colors.dart';
import '../main_tab/select_view.dart';
import 'comparison_view.dart';
import 'models/progress_photo.dart';
import 'progress_photo_service.dart';
import 'progress_photo_store.dart';

class PhotoProgressView extends StatefulWidget {
  const PhotoProgressView({super.key});

  @override
  State<PhotoProgressView> createState() => _PhotoProgressViewState();
}

class _PhotoProgressViewState extends State<PhotoProgressView> {
  final ProgressPhotoService _service = ProgressPhotoService();
  final Set<int> _selectedIds = <int>{};
  List<ProgressPhoto> _photos = <ProgressPhoto>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    await ProgressPhotoStore.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _photos = ProgressPhotoStore.photos.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _loading = false;
    });
  }

  Future<void> _showAddSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      // Keep the sheet readable on tablets instead of stretching it full width.
      constraints: const BoxConstraints(maxWidth: 640),
      context: context,
      backgroundColor: AppColor.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final sheetL10n = AppLocalizations.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.secondaryColor2,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  sheetL10n.photoProgressAddPhoto,
                  style: TextStyle(
                    color: AppColor.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.photo_camera_outlined,
                    color: AppColor.primaryText,
                  ),
                  title: Text(
                    sheetL10n.photoProgressCamera,
                    style: TextStyle(
                      color: AppColor.black,
                      fontFamily: AppStrings.fontFamilyBody,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: AppColor.primaryText,
                  ),
                  title: Text(
                    sheetL10n.photoProgressGallery,
                    style: TextStyle(
                      color: AppColor.black,
                      fontFamily: AppStrings.fontFamilyBody,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );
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
    } on ProgressPhotoException catch (error) {
      if (!mounted) {
        return;
      }
      showSnackBar(context, error.message, AppColor.red);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).photoProgressAddFailed,
        AppColor.red,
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ComparisonView(
          before: selected.first,
          after: selected.last,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ProgressPhoto photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final dialogL10n = AppLocalizations.of(context);
        return AlertDialog(
          backgroundColor: AppColor.white,
          title: Text(
            dialogL10n.photoProgressDeleteTitle,
            style: TextStyle(color: AppColor.black),
          ),
          content: Text(
            dialogL10n.photoProgressDeleteBody,
            style: TextStyle(color: AppColor.gray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                dialogL10n.cancel,
                style: TextStyle(color: AppColor.gray),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                dialogL10n.delete,
                style: TextStyle(color: AppColor.red),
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
      await ProgressPhotoStore.remove(photo.id);
    } catch (error) {
      AppLogger.error('_PhotoProgressViewState._confirmDelete', error);
      if (!mounted) {
        return;
      }
      showSnackBar(
        context,
        AppLocalizations.of(context).aiDeleteFailed,
        AppColor.red,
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
      appBar: AppBar(
        backgroundColor: AppColor.white,
        centerTitle: true,
        elevation: 0,
        leading: Semantics(
          button: true,
          label: l10n.back,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () {
                Navigator.maybePop(context);
              },
              child: Container(
                margin: const EdgeInsets.all(10),
                height: 40,
                width: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.asset(
                  AppAssets.leftArrowIcon,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          l10n.photoProgressTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'khand',
          ),
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.photoProgressMoreOptions,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SelectView()),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  height: 40,
                  width: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Image.asset(
                    AppAssets.twoDotsIcon,
                    width: 30,
                    height: 30,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColor.white,
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: AppColor.primaryColor1),
            )
          : _photos.isEmpty
              ? _buildEmptyState()
              : _buildPhotoList(),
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
                  colors: AppColor.primaryG1,
                  end: Alignment.topCenter,
                  begin: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(27.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.shadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child:
                  Icon(Icons.photo_camera, size: 20, color: AppColor.onPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: 64,
              color: AppColor.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.photoProgressEmptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.photoProgressEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 13,
                fontFamily: AppStrings.fontFamilyBody,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 45,
              child: NormalButton(
                textColor: AppColor.primaryText,
                text: l10n.addPhoto,
                onPressed: _showAddSheet,
                backgroundColor: AppColor.white,
                widthSize: 170,
                heightSize: 45,
                borderColor: AppColor.primaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoList() {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
            decoration: BoxDecoration(
              color: AppColor.primaryColor7.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.photoProgressCompareMyPhoto,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedIds.length == 2
                            ? l10n.photoProgressReadyToCompare
                            : l10n.photoProgressSelectTwo,
                        style: TextStyle(
                          color: AppColor.gray,
                          fontSize: 11,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 48,
                  child: Opacity(
                    opacity: _selectedIds.length == 2 ? 1 : 0.5,
                    child: NormalButton(
                      textColor: AppColor.primaryText,
                      text: l10n.compare,
                      onPressed:
                          _selectedIds.length == 2 ? _compareSelected : () {},
                      backgroundColor: AppColor.white,
                      widthSize: 100,
                      heightSize: 45,
                      borderColor: AppColor.primaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.photoProgressGallery,
                style: TextStyle(
                  color: AppColor.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppStrings.fontFamilyPoppins,
                ),
              ),
              Text(
                _photos.length == 1
                    ? l10n.photoProgressPhotoCount(_photos.length)
                    : l10n.photoProgressPhotosCount(_photos.length),
                style: TextStyle(
                  color: AppColor.gray,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: _photos.length,
          // Three tiles on a phone, four on a tablet and six on a wide panel;
          // a fixed count left 260dp-wide tiles on an 800dp screen.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: switch (MediaQuery.sizeOf(context).width) {
              < 600 => 3,
              < 1024 => 4,
              _ => 6,
            },
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            return _buildPhotoTile(_photos[index]);
          },
        ),
      ],
    );
  }

  Widget _buildPhotoTile(ProgressPhoto photo) {
    final l10n = AppLocalizations.of(context);
    final selected = _selectedIds.contains(photo.id);
    return GestureDetector(
      onTap: () => _toggleSelection(photo),
      onLongPress: () => _confirmDelete(photo),
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.lightGray,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColor.primaryColor1 : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: Image.file(
                      File(photo.path),
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColor.lightGray,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColor.gray,
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColor.primarySurface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 14,
                          color: AppColor.onPrimary,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 0,
                    right: 0,
                    width: 48,
                    height: 48,
                    child: Semantics(
                      button: true,
                      label: l10n.photoProgressDeletePhotoLabel,
                      child: ExcludeSemantics(
                        child: InkWell(
                          onTap: () => _confirmDelete(photo),
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: AppColor.scrim,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: AppColor.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (photo.label.isNotEmpty)
                    Text(
                      photo.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                  Text(
                    DateFormat('d MMM yyyy').format(photo.date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.gray,
                      fontSize: 10,
                      fontFamily: AppStrings.fontFamilyBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
