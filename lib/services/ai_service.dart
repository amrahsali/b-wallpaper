import 'dart:math';
import 'package:bwallpaper/constants/football_prompts.dart';

class AiService {
  static const _base = 'https://image.pollinations.ai/prompt';

  /// Builds a Pollinations.ai URL that returns a 1080×1920 image.
  static String buildUrl({
    required String prompt,
    String style = 'Cinematic',
    int width = 1080,
    int height = 1920,
  }) {
    final modifier = FootballPrompts.styleModifiers[style] ?? '';
    final full =
        '$prompt, football soccer theme, $modifier, '
        'vertical phone wallpaper 9:16, ultra high quality';
    final encoded = Uri.encodeComponent(full);
    final seed = Random().nextInt(999999);
    return '$_base/$encoded?width=$width&height=$height&nologo=true&seed=$seed&model=flux';
  }
}
