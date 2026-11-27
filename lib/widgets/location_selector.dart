import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/localization.dart';
import '../providers/location_provider.dart';

/// An anchored, searchable location menu for the app's top navigation.
class LocationSelector extends StatefulWidget {
  const LocationSelector({super.key});

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  final _menuController = MenuController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _select(String location, LocationProvider provider) {
    provider.selectLocation(location);
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() => _query = '');
    _menuController.close();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();
    final query = _query.trim().toLowerCase();
    final matches = provider.availableLocations
        .where((location) => location.toLowerCase().contains(query))
        .toList();
    final hasExactMatch = provider.availableLocations.any(
      (location) => location.toLowerCase() == query,
    );

    return MenuAnchor(
      controller: _menuController,
      crossAxisUnconstrained: false,
      menuChildren: [
        SizedBox(
          width: 270,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: context.tr('Search locations...'),
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
        ),
        if (matches.isEmpty && query.isEmpty)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(context.tr('No locations available.')),
          ),
        for (final location in matches)
          SizedBox(
            width: 270,
            child: MenuItemButton(
              leadingIcon: location == provider.selectedLocation
                  ? const Icon(Icons.check, color: AppColors.navy)
                  : const Icon(Icons.location_on_outlined),
              onPressed: () => _select(location, provider),
              child: Text(
                location == LocationProvider.allLocations
                    ? context.tr(location)
                    : location,
              ),
            ),
          ),
        if (query.isNotEmpty && !hasExactMatch)
          SizedBox(
            width: 270,
            child: MenuItemButton(
              leadingIcon: const Icon(Icons.search),
              onPressed: () => _select(_searchController.text.trim(), provider),
              child: Text('Search for "${_searchController.text.trim()}"'),
            ),
          ),
      ],
      builder: (context, menuController, child) => SizedBox(
        width: 240,
        child: OutlinedButton.icon(
          onPressed: () {
            _searchController.clear();
            setState(() => _query = '');
            if (menuController.isOpen) {
              _searchFocusNode.unfocus();
              menuController.close();
            } else {
              menuController.open();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _searchFocusNode.requestFocus();
              });
            }
          },
          icon: const Icon(Icons.location_on_outlined, size: 18),
          label: Row(
            children: [
              Expanded(
                child: Text(
                  provider.selectedLocation == LocationProvider.allLocations
                      ? context.tr(LocationProvider.allLocations)
                      : provider.selectedLocation,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(menuController.isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down),
            ],
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            side: BorderSide.none,
            shape: const StadiumBorder(),
          ),
        ),
      ),
    );
  }
}
