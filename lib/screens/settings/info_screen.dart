import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/units.dart';

class InfoScreen extends StatelessWidget {
  final String title;
  final List<InfoSection> sections;

  const InfoScreen({super.key, required this.title, required this.sections});

  factory InfoScreen.units() {
    final families = <UnitFamily, String>{
      UnitFamily.pieces: 'Pieces',
      UnitFamily.volume: 'Volume (auto-converts)',
      UnitFamily.weight: 'Weight (auto-converts)',
      UnitFamily.length: 'Length (auto-converts)',
    };
    return InfoScreen(
      title: 'Units of measurement',
      sections: [
        for (final family in families.keys)
          InfoSection(
            heading: families[family]!,
            body: Units.standard
                .where((u) => u.family == family)
                .map((u) => u.label)
                .join('\n'),
          ),
        const InfoSection(
          heading: 'Custom units',
          body: 'You can also enter your own unit (e.g. "box", "roll", "tube") when adding an item. Custom units never auto-convert -- that quantity is always up to you.',
        ),
      ],
    );
  }

  factory InfoScreen.help() {
    return const InfoScreen(
      title: 'Help & support',
      sections: [
        InfoSection(
          heading: 'What is FlexInventory?',
          body: 'A universal inventory engine. It has no built-in concept of what an item "is" -- you define your own categories, tags, and custom attributes for whatever you\'re tracking, from tattoo supplies to bakery ingredients to household items.',
        ),
        InfoSection(
          heading: 'Logging usage',
          body: 'Mark items as favorites (the star on any item card) so they show up in the Home tab\'s quick-select "Log usage" flow.',
        ),
        InfoSection(
          heading: 'Restocking',
          body: 'Items that drop to or below their minimum quantity appear on the Purchases tab. Use "Add to stock" there to record what arrived.',
        ),
      ],
    );
  }

  factory InfoScreen.about() {
    return const InfoScreen(
      title: 'About',
      sections: [
        InfoSection(heading: 'FlexInventory', body: 'Version 0.1 (early development)'),
        InfoSection(
          heading: 'Philosophy',
          body: 'The app treats every item the same: a name, categories, tags, custom attributes, quantity, and units. Everything else is up to you.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final section in sections) ...[
            Text(section.heading,
                style:  TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text(section.body, style:  TextStyle(color: AppColors.textSecondary, height: 1.4)),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

class InfoSection {
  final String heading;
  final String body;
  const InfoSection({required this.heading, required this.body});
}
