import 'dart:io';

import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/widget/normal_button.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/app_colors.dart';
import '../main_tab/main_tab_view.dart';
import '../main_tab/select_view.dart';
import 'models/progress_photo.dart';
import 'progress_photo_store.dart';

class ComparisonView extends StatefulWidget {
  const ComparisonView({super.key, this.before, this.after});

  final ProgressPhoto? before;
  final ProgressPhoto? after;

  @override
  State<ComparisonView> createState() => _ComparisonViewState();
}

class _ComparisonViewState extends State<ComparisonView> {
  ProgressPhoto? _before;
  ProgressPhoto? _after;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _before = widget.before;
    _after = widget.after;
    _load();
  }

  Future<void> _load() async {
    if (_before != null && _after != null) {
      setState(() => _loading = false);
      return;
    }
    await ProgressPhotoStore.load();
    if (!mounted) {
      return;
    }
    final latest = latestTwo(ProgressPhotoStore.photos);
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
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.white,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const MainTabView();
                },
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.all(10),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.photoProgressComparisonTitle,
          style: textTheme.titleLarge?.copyWith(
            color: AppColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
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
        ],
      ),
      backgroundColor: AppColor.white,
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: AppColor.primaryColor1),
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
              color: AppColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: AppStrings.fontFamilyPoppins,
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
              color: AppColor.gray.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.photoProgressNotEnoughTitle,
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
              l10n.photoProgressNotEnoughBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 13,
                fontFamily: AppStrings.fontFamilyHind,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 45,
              child: NormalButton(
                textColor: AppColor.primaryText,
                text: l10n.photoProgressBackToPhotos,
                onPressed: () => Navigator.pop(context),
                backgroundColor: AppColor.white,
                widthSize: 180,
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
            color: AppColor.black,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            decoration: BoxDecoration(
              color: AppColor.lightGray,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                File(photo.path),
                fit: BoxFit.cover,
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
          ),
        ),
        const SizedBox(height: 8),
        Text(
          DateFormat('d MMM yyyy').format(photo.date),
          style: TextStyle(
            color: AppColor.black,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFamily: AppStrings.fontFamilyHind,
          ),
        ),
        if (photo.label.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            photo.label,
            style: TextStyle(
              color: AppColor.gray,
              fontSize: 12,
              fontFamily: AppStrings.fontFamilyHind,
            ),
          ),
        ],
      ],
    );
  }
}
