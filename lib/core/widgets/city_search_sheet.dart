import 'package:flutter/material.dart';

import '../../theme/noor_theme_barrel.dart';

typedef CitySelection = ({String city, String? country});

const List<CitySelection> _popularCities = [
  (city: 'Mumbai', country: 'India'),
  (city: 'Delhi', country: 'India'),
  (city: 'Bengaluru', country: 'India'),
  (city: 'Hyderabad', country: 'India'),
  (city: 'Chennai', country: 'India'),
  (city: 'Kolkata', country: 'India'),
  (city: 'Pune', country: 'India'),
  (city: 'Ahmedabad', country: 'India'),
  (city: 'Lucknow', country: 'India'),
  (city: 'Jaipur', country: 'India'),
  (city: 'Surat', country: 'India'),
  (city: 'Kochi', country: 'India'),
  (city: 'Kozhikode', country: 'India'),
  (city: 'Srinagar', country: 'India'),
  (city: 'Bhopal', country: 'India'),
  (city: 'Patna', country: 'India'),
  (city: 'Makkah', country: 'Saudi Arabia'),
  (city: 'Madinah', country: 'Saudi Arabia'),
  (city: 'Riyadh', country: 'Saudi Arabia'),
  (city: 'Jeddah', country: 'Saudi Arabia'),
  (city: 'Dubai', country: 'UAE'),
  (city: 'Abu Dhabi', country: 'UAE'),
  (city: 'Sharjah', country: 'UAE'),
  (city: 'Doha', country: 'Qatar'),
  (city: 'Kuwait City', country: 'Kuwait'),
  (city: 'Muscat', country: 'Oman'),
  (city: 'Manama', country: 'Bahrain'),
  (city: 'Istanbul', country: 'Turkey'),
  (city: 'Ankara', country: 'Turkey'),
  (city: 'Cairo', country: 'Egypt'),
  (city: 'Alexandria', country: 'Egypt'),
  (city: 'Amman', country: 'Jordan'),
  (city: 'Kuala Lumpur', country: 'Malaysia'),
  (city: 'Singapore', country: 'Singapore'),
  (city: 'Jakarta', country: 'Indonesia'),
  (city: 'Bandung', country: 'Indonesia'),
  (city: 'Karachi', country: 'Pakistan'),
  (city: 'Lahore', country: 'Pakistan'),
  (city: 'Islamabad', country: 'Pakistan'),
  (city: 'Dhaka', country: 'Bangladesh'),
  (city: 'Chittagong', country: 'Bangladesh'),
  (city: 'London', country: 'United Kingdom'),
  (city: 'Birmingham', country: 'United Kingdom'),
  (city: 'Manchester', country: 'United Kingdom'),
  (city: 'Bradford', country: 'United Kingdom'),
  (city: 'Leicester', country: 'United Kingdom'),
  (city: 'Paris', country: 'France'),
  (city: 'Berlin', country: 'Germany'),
  (city: 'Frankfurt', country: 'Germany'),
  (city: 'Amsterdam', country: 'Netherlands'),
  (city: 'Brussels', country: 'Belgium'),
  (city: 'Toronto', country: 'Canada'),
  (city: 'Montreal', country: 'Canada'),
  (city: 'Vancouver', country: 'Canada'),
  (city: 'New York', country: 'United States'),
  (city: 'Chicago', country: 'United States'),
  (city: 'Houston', country: 'United States'),
  (city: 'Dallas', country: 'United States'),
  (city: 'Los Angeles', country: 'United States'),
  (city: 'Detroit', country: 'United States'),
  (city: 'Sydney', country: 'Australia'),
  (city: 'Melbourne', country: 'Australia'),
  (city: 'Auckland', country: 'New Zealand'),
  (city: 'Tokyo', country: 'Japan'),
];

Future<CitySelection?> showCitySearchSheet(
  BuildContext context, {
  String? initialCity,
  String? initialCountry,
}) {
  return showModalBottomSheet<CitySelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: NoorColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => _CitySearchSheet(
      initialCity: initialCity,
      initialCountry: initialCountry,
    ),
  );
}

class _CitySearchSheet extends StatefulWidget {
  const _CitySearchSheet({
    this.initialCity,
    this.initialCountry,
  });

  final String? initialCity;
  final String? initialCountry;

  @override
  State<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<_CitySearchSheet> {
  late final TextEditingController _searchCtrl = TextEditingController(
    text: widget.initialCity ?? '',
  );
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = _searchCtrl.text.trim();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _query.toLowerCase();
    final filtered = normalized.isEmpty
        ? _popularCities
        : _popularCities
            .where(
              (c) =>
                  c.city.toLowerCase().contains(normalized) ||
                  (c.country?.toLowerCase().contains(normalized) ?? false),
            )
            .toList(growable: false);

    final hasExactMatch = normalized.isNotEmpty &&
        filtered.any((c) => c.city.toLowerCase() == normalized);

    final sheetHeight = MediaQuery.sizeOf(context).height * 0.72;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: sheetHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: NoorColors.borderSubtle,
                          borderRadius: NoorRadii.pill,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Search your city',
                      style: NoorTypography.headingSection,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                      decoration: InputDecoration(
                        hintText: 'Type city or country (e.g. Mumbai, London)',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: NoorColors.borderSubtle),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    if (_query.isNotEmpty && !hasExactMatch)
                      ListTile(
                        leading: const Icon(
                          Icons.add_location_alt_outlined,
                          color: NoorColors.accentPrimary,
                        ),
                        title: Text(
                          'Use "$_query"',
                          style: NoorTypography.labelPrayer.copyWith(
                            color: NoorColors.accentPrimary,
                          ),
                        ),
                        subtitle: const Text(
                          'Use this custom city name for prayer times',
                        ),
                        onTap: () => Navigator.of(context).pop((
                          city: _query,
                          country: widget.initialCountry,
                        )),
                      ),
                    for (final item in filtered)
                      ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: NoorColors.textSecondary,
                        ),
                        title: Text(item.city, style: NoorTypography.labelPrayer),
                        subtitle: item.country != null
                            ? Text(
                                item.country!,
                                style: NoorTypography.captionDefault,
                              )
                            : null,
                        onTap: () => Navigator.of(context).pop(item),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
