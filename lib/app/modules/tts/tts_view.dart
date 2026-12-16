import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_banner.dart';
import '../../core/widgets/travely_buttons.dart';
import '../../core/widgets/travely_logo.dart';
import 'tts_controller.dart';

/// Text-to-Speech screen matching `travely-tts.png` and PRD FR-06.
class TtsView extends GetView<TtsController> {
  const TtsView({super.key});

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
          child: Obx(() {
            final lang = controller.activeLanguage;
            final playing = controller.isPlaying.value;
            final speed = controller.playbackSpeed.value;

            return Column(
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
                        subtitle: 'TRANSLATOR · TTS',
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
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
                            playing ? 'Speaking' : 'Voice ready',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Hear the\ntranslation.',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Listen once, then say it with confidence.',
                  style: TextStyle(fontSize: 15, color: AppColors.mutedText),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _TargetSwitchChip(
                      label: 'Translated',
                      selected: controller.speakTranslated.value,
                      onTap: () => controller.setSpeakTranslated(true),
                    ),
                    const SizedBox(width: 8),
                    _TargetSwitchChip(
                      label: 'Original',
                      selected: !controller.speakTranslated.value,
                      onTap: () => controller.setSpeakTranslated(false),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.speakTranslated.value
                            ? 'TRANSLATED TO ${lang.name.toUpperCase()}'
                            : 'ORIGINAL (${lang.name.toUpperCase()})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: AppColors.accentOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.activeText,
                        style: TextStyle(
                          fontSize: 22,
                          height: 28 / 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink900,
                        ),
                      ),
                      if (controller.speakTranslated.value &&
                          controller.sourceText.value.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          controller.sourceText.value,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 140),
                        child: IntrinsicWidth(
                          child: TravelySoftButton(
                            height: 40,
                            label: controller.copied.value
                                ? 'Copied!'
                                : 'Copy text',
                            onPressed: controller.copyActiveText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.darkPanel,
                    borderRadius: AppRadius.lgAll,
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.accentOrange,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const Key('tts_play_button'),
                          onTap: controller.play,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 72,
                            height: 72,
                            child: Icon(
                              playing
                                  ? Icons.graphic_eq_rounded
                                  : Icons.volume_up_rounded,
                              size: 34,
                              color: AppColors.ink900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.speakTranslated.value
                                  ? 'Play translation'
                                  : 'Play original',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.surfaceWhite,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${lang.name} · Device voice',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFB5B0A8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              playing ? 'SPEAKING NOW' : 'READY TO SPEAK',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: AppColors.accentOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (controller.errorMessage.value != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  StatusBanner.error(
                    title: 'Voice unavailable',
                    message: controller.errorMessage.value,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Playback speed',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink900,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [0.75, 1.0, 1.25].map((value) {
                      final active = speed == value;
                      final label = value == 1.0 ? '1×' : '$value×';
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.setSpeed(value),
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.accentOrange
                                  : Colors.transparent,
                              borderRadius: AppRadius.pillAll,
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? AppColors.ink900
                                    : AppColors.mutedText,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TravelySoftButton(
                  key: const Key('tts_stop_button'),
                  label: 'Stop playback',
                  backgroundColor: AppColors.accentWarm,
                  foregroundColor: AppColors.ink900,
                  onPressed: controller.stop,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _TargetSwitchChip extends StatelessWidget {
  const _TargetSwitchChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    AppColors.syncWith(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink900 : AppColors.surfaceSoft,
          borderRadius: AppRadius.pillAll,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.surfaceWhite : AppColors.ink950,
          ),
        ),
      ),
    );
  }
}
