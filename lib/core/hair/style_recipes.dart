import '../models/style_models.dart';

class StyleRecipe {
  final String name;
  final String guards; // clipper guard progression
  final String geometry; // where the fade sits
  final String extras; // optional notes
  const StyleRecipe(this.name, this.guards, this.geometry, this.extras);
}

class StyleRecipes {
  static StyleRecipe of(FadeStyle s, int heightPct, int contrastPct,
      int featherPct, bool lineup, bool emphasiseSide) {
    final lineUp = lineup
        ? 'with sharp line-up at hairline'
        : 'with natural hairline (no line-up)';
    final side = emphasiseSide
        ? 'emphasise side fade symmetry and temple transition'
        : 'balanced blend both sides';

    switch (s) {
      case FadeStyle.low:
        return StyleRecipe(
          'Low Fade',
          'Guards: #0 at base → #1 → #2 by ~${heightPct}% head height',
          'Fade sits low around ear and nape; keep crown density unchanged',
          '$lineUp; $side',
        );
      case FadeStyle.mid:
        return StyleRecipe(
          'Mid Fade',
          'Guards: #0/#0.5 base → #2/#3 around temple level (~${heightPct}% height)',
          'Even transition across temple/occipital; preserve top length',
          '$lineUp; $side',
        );
      case FadeStyle.high:
        return StyleRecipe(
          'High Fade',
          'Guards: #0 skin up to upper parietal ridge → #2/#3',
          'Aggressive height; keep top/crown intact; no weight lines',
          '$lineUp; $side',
        );
      case FadeStyle.drop:
        return StyleRecipe(
          'Drop Fade',
          'Guards: #0 at nape/behind ear → #2/#3 following curved arc',
          'Arc drops behind ear then rises to temple; crown untouched',
          '$lineUp; $side',
        );
      case FadeStyle.burst:
        return StyleRecipe(
          'Burst Fade',
          'Guards: #0 circle around ear → blend outward to #2/#3',
          'Circular burst centered on ears; keep neckline natural',
          '$lineUp; emphasise temple/ear area',
        );
      case FadeStyle.skin:
        return StyleRecipe(
          'Skin Fade',
          'Guards: #0 (skin close) base → #2/#3 clean blend',
          'Ultra-clean base; realistic scalp texture; top unchanged',
          '$lineUp; $side',
        );
      case FadeStyle.taper:
        return StyleRecipe(
          'Taper',
          'Guards: #0 at sideburns/nape → very soft blend into sides',
          'Subtle, conservative; keep bulk and shape',
          '$lineUp; $side',
        );
      case FadeStyle.temple:
        return StyleRecipe(
          'Temple Fade',
          'Guards: #0 at temples → #1 → #2 into sides (temples only)',
          'Localised fade at temples; rest of sides mostly preserved',
          '$lineUp; emphasise temple area only',
        );
    }
  }

  static String buildPrompt(StyleSettings s) {
    final r = of(s.fadeStyle, s.height.round(), s.contrast.round(),
        (s.smoothness * 100).round(), s.lineup, s.emphasiseSide);

    // Strong identity lock (repeated and explicit)
    final hardNoFace =
        'DO NOT modify identity, facial structure, eyes, nose, mouth, jaw, ears, beard or mustache. '
        'Preserve face, expression, skin tone, lighting and background EXACTLY. '
        'Edit ONLY scalp hair inside the provided transparent mask (opaque areas must remain unchanged).';

    final quality =
        'Photorealistic, barber-grade result; realistic hair grain; no plastic texture; no extra makeup; no colour shifts. '
        'Blend smooth with ~${(s.smoothness * 100).round()}% feather; target contrast ${s.contrast.round()}%.';

    final prompt = [
      hardNoFace,
      '${r.name}. ${r.guards}. ${r.geometry}. ${r.extras}.',
      quality,
      // Repeat constraint at end (helps the model)
      'Again: change HAIR ONLY within mask; keep beard and face untouched.',
    ].join(' ');

    print('🏆 Barber recipe for ${r.name}: ${r.guards}');
    print('🎯 Hard-locked prompt: $prompt');

    return prompt;
  }
}
