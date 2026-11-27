import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';

extension AppLocalization on BuildContext {
  String tr(String english) => watch<LanguageProvider>().translate(english);
}
