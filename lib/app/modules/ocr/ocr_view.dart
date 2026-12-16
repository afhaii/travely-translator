import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import '../../data/services/ocr_service.dart';
import 'ocr_controller.dart';

/// OCR screen matching `travely-ocr-camera.png` and PRD FR-05.
class OcrView extends GetView<OcrController> {
  const OcrView({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.chevron_left_rounded, size: 28),
                  ),
                  const Expanded(
                    child: TravelyHeaderBar(
                      title: 'Travely',
                      subtitle: 'TRANSLATOR · OCR',
                    ),
                  ),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 4,
                            backgroundColor: AppColors.accentOrange,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            controller.statusLabel.value,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Translate a sign.',
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Take a photo or choose one from your gallery.',
                style: TextStyle(fontSize: 15, color: AppColors.mutedText),
              ),
              const SizedBox(height: AppSpacing.lg),
              _OcrPreviewCard(controller: controller),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TravelyPrimaryButton(
                      key: const Key('ocr_camera_button'),
                      icon: Icons.camera_alt_outlined,
                      label: 'Take photo',
                      onPressed: () => controller.scan(OcrSource.camera),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TravelyOutlinedButton(
                      key: const Key('ocr_gallery_button'),
                      icon: Icons.photo_library_outlined,
                      label: 'Gallery',
                      onPressed: () => controller.scan(OcrSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TEXT FOUND',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.accentOrange,
                      ),
                    ),
                    TextField(
                      key: const Key('ocr_extracted_field'),
                      controller: controller.textController,
                      maxLines: 3,
                      minLines: 2,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Recognized text appears here (editable)',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${controller.detectedLanguageName.value} · ${controller.sourceLabel.value}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() {
                final err = controller.errorMessage.value;
                if (err == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: StatusBanner.error(
                    title: 'No text detected',
                    message: err,
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.md),
              TravelyPrimaryButton(
                key: const Key('ocr_translate_button'),
                label: 'Translate this text',
                onPressed: controller.sendToTranslator,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OcrPreviewCard extends StatelessWidget {
  const _OcrPreviewCard({required this.controller});
  final OcrController controller;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 150,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: AppRadius.mdAll,
              border: Border.all(
                color: AppColors.accentOrange.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
            child: Center(
              child: Obx(() {
                if (controller.isScanning.value) {
                  return CircularProgressIndicator(
                    color: AppColors.accentOrange,
                  );
                }
                final text = controller.textController.text.trim();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCream,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Text(
                    text.isEmpty
                        ? 'Tap Camera or Gallery to extract text'
                        : text,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: text.isEmpty
                          ? AppColors.mutedText
                          : AppColors.ink900,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accentOrange,
              borderRadius: AppRadius.pillAll,
            ),
            child: Obx(
              () => Row(
                children: [
                  CircleAvatar(radius: 5, backgroundColor: AppColors.ink900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${controller.statusLabel.value} · ${controller.detectedLanguageName.value}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
