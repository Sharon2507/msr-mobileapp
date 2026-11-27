import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LanguageProvider>();
    return PopupMenuButton<String>(
      tooltip: 'Change language',
      initialValue: provider.languageCode,
      onSelected: provider.selectLanguage,
      itemBuilder: (_) => LanguageProvider.languages.entries
          .map((entry) => PopupMenuItem(value: entry.key, child: Text(entry.value)))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(provider.languageCode.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
          const Icon(Icons.arrow_drop_down, size: 18),
        ]),
      ),
    );
  }
}
