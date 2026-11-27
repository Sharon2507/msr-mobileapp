import 'package:flutter/foundation.dart';

/// Frontend location state shared by the news feeds and search.
/// Replace [availableLocations] with the locations returned by the API later.
class LocationProvider extends ChangeNotifier {
  static const allLocations = 'All Locations';

  List<String> availableLocations = const [
    allLocations,
    'Vizianagaram',
    'Gajapathinagaram Mandal',
    'Cantonment Flyover',
    'Ward 14, Ring Road',
  ];

  String selectedLocation = allLocations;

  void setAvailableLocations(Iterable<String> locations) {
    final cleaned = locations
        .map((location) => location.trim())
        .where((location) => location.isNotEmpty && location != allLocations)
        .toSet()
        .toList()
      ..sort();
    availableLocations = [allLocations, ...cleaned];
    if (!availableLocations.contains(selectedLocation)) {
      selectedLocation = allLocations;
    }
    notifyListeners();
  }

  void selectLocation(String location) {
    final cleaned = location.trim();
    if (cleaned.isEmpty || cleaned == selectedLocation) {
      return;
    }
    if (!availableLocations.contains(cleaned)) {
      availableLocations = [...availableLocations, cleaned];
    }
    selectedLocation = cleaned;
    notifyListeners();
  }

  bool includes(String storyLocation) {
    if (selectedLocation == allLocations) return true;
    return storyLocation.toLowerCase().contains(selectedLocation.toLowerCase());
  }
}
