import '../models/style_models.dart';
import 'style_recipes.dart';

class PromptBuilder {
  static String forStyle(StyleSettings s) => StyleRecipes.buildPrompt(s);
}
