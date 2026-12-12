import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/photo_progress/models/progress_photo.dart';
import 'package:nutrifix/view/photo_progress/providers/progress_photo_provider.dart';
import 'package:nutrifix/widget/normal_button.dart';

class ComparisonView extends ConsumerStatefulWidget {
  const ComparisonView({super.key, this.before, this.after});

  final ProgressPhoto? before;
  final ProgressPhoto? after;

  @override
  ConsumerState<ComparisonView> createState() => _ComparisonViewState();
}

class _ComparisonViewState extends ConsumerState<ComparisonView> {
  ProgressPhoto? _before;
  ProgressPhoto? _after;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _before = widget.before;
    _after = widget.after;
    _load();
  }

  Future<void> _load() async {
    if (_before != null && _after != null) {
      setState(() {
        _error = false;
        _loading = false;
      });
      return;
    }
    final repository = ref.read(progressPhotoProvider);
    try {
      await repository.load();
    } catch (error) {
      AppLogger.error('_ComparisonViewState._load', error);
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
    final latest = latestTwo(repository.photos);
    setState(() {
      if (_after == null) {
        final candidates =
            latest.where((photo) => photo.id != _before?.id).toList();
        _after = candidates.isNotEmpty ? candidates.first : null;
      }
      if (_before == null) {
        final candidates =
            latest.where((photo) => photo.id != _after?.id).toList();
        _before = candidates.isNotEmpty ? candidates.first : null;
      }
      _error = false;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: context.appBar(
        backgroundColor: context.appColors.white,
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.maybePop(context);
          },
        ),
        title: Text(
          l10n.photoProgressComparisonTitle,
          style: textTheme.titleLarge?.copyWith(
            color: context.appColors.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: AppConstants.fontFamilyPoppins,
          ),
        ),
        actions: [
          appBarMoreButton(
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
                          _load();
                        },
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                )
              : _before == null || _after == null || _before!.id == _after!.id
                  ? _buildEmptyState()
                  : _buildComparison(),
    );
  }

  Widget _buildComparison() {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.photoProgressYourProgress,
            style: TextStyle(
              color: context.appColors.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppConstants.fontFamilyPoppins,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ComparisonPhotoColumn(
                  title: l10n.photoProgressBefore,
                  photo: _before!,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _ComparisonPhotoColumn(
                  title: l10n.photoProgressAfter,
                  photo: _after!,
                ),
              ),
            ],
          ),
        ],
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
              Icons.compare_outlined,
              size: 64,
              color: context.appColors.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.photoProgressNotEnoughTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.photoProgressNotEnoughBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.appColors.gray,
                fontSize: 13,
                fontFamily: AppConstants.fontFamilyBody,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: NormalButton(
                textColor: context.appColors.primaryText,
                text: l10n.photoProgressBackToPhotos,
                onPressed: () => Navigator.pop(context),
                backgroundColor: context.appColors.white,
                widthSize: 180,
                heightSize: 48,
                borderColor: context.appColors.primaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonPhotoColumn extends StatelessWidget {
  const _ComparisonPhotoColumn({required this.title, required this.photo});

  final String title;
  final ProgressPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: context.appColors.black,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFamily: AppConstants.fontFamilyPoppins,
          ),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            decoration: BoxDecoration(
              color: context.appColors.lightGray,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                File(photo.path),
                fit: BoxFit.cover,
                // The column is at most ~half the content width; 800px keeps
                // full-res originals from being decoded into memory.
                cacheWidth: 800,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: context.appColors.lightGray,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: context.appColors.gray,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          DateFormat('d MMM yyyy').format(photo.date),
          style: TextStyle(
            color: context.appColors.black,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: AppConstants.fontFamilyBody,
          ),
        ),
        if (photo.label.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            photo.label,
            style: TextStyle(
              color: context.appColors.gray,
              fontSize: 12,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
        ],
      ],
    );
  }
}
