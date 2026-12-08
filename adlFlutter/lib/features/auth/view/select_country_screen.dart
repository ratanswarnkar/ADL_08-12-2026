import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../../settings/providers/config_provider.dart';
import '../../settings/providers/config_state.dart';

class SelectCountryScreen extends ConsumerStatefulWidget {
  const SelectCountryScreen({super.key, this.onCountrySelected});

  final ValueChanged<Country>? onCountrySelected;

  @override
  ConsumerState<SelectCountryScreen> createState() =>
      _SelectCountryScreenState();
}

class _SelectCountryScreenState extends ConsumerState<SelectCountryScreen> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()
      ..addListener(() {
        setState(() {
          _query = _searchController.text.trim().toLowerCase();
        });
      });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configState = ref.watch(configControllerProvider);
    final configCountries = ref.watch(countriesProvider);
    final countries = ref.watch(countryProvider);

    // Show loading state if config is still loading and we don't have config countries yet
    // (but we still show fallback countries if available)
    final isLoading =
        configState.status == ConfigStatus.loading && configCountries.isEmpty;

    final filtered = countries.where((country) {
      if (_query.isEmpty) return true;
      final nameMatch = country.name.toLowerCase().contains(_query);
      final codeMatch = country.dialCode.toLowerCase().contains(_query);
      return nameMatch || codeMatch;
    }).toList();

    final Map<String, List<Country>> grouped = {};
    for (final country in filtered) {
      final key = country.leadingInitial;
      grouped.putIfAbsent(key, () => []).add(country);
    }
    final sortedKeys = grouped.keys.toList()..sort();

    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: const AppBarBackButton(),
        title: AppText(
          TranslationKeys.authSelectCountry.tr(ref),
          style: TextStyles.heading3(
            context,
          ).copyWith(color: theme.colorScheme.onSurface),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: _SearchField(controller: _searchController),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : grouped.isEmpty
                ? Center(
                    child: AppText(
                      TranslationKeys.authNoMatchesFound.tr(ref),
                      style: TextStyles.body(context).copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha:0.4),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(
                      bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
                    ),
                    itemCount: sortedKeys.length,
                    itemBuilder: (context, index) {
                      final key = sortedKeys[index];
                      final entries = grouped[key]!;
                      return _CountrySection(
                        title: key,
                        countries: entries,
                        onTap: (country) {
                          widget.onCountrySelected?.call(country);
                          Navigator.of(context).pop(country);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        fillColor: Colors.grey.shade200,
        prefixIcon: Icon(
          Icons.search_rounded,
          color: theme.colorScheme.onSurface.withValues(alpha:0.45),
        ),
        hintText: TranslationKeys.authSearch.tr(ref),
        border: borderStyle,
        enabledBorder: borderStyle,
        hintStyle: TextStyles.body(
          context,
        ).copyWith(color: theme.colorScheme.onSurface.withValues(alpha:0.4)),
      ),
    );
  }
}

class _CountrySection extends StatelessWidget {
  const _CountrySection({
    required this.title,
    required this.countries,
    required this.onTap,
  });

  final String title;
  final List<Country> countries;
  final ValueChanged<Country> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: AppText(
            title,
            style: TextStyles.caption(context).copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withValues(alpha:0.45),
            ),
          ),
        ),
        ...countries.map(
          (country) => _CountryTile(country: country, onTap: onTap),
        ),
      ],
    );
  }
}

class _CountryTile extends ConsumerWidget {
  const _CountryTile({required this.country, required this.onTap});

  final Country country;
  final ValueChanged<Country> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onTap(country),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(alpha:0.1),
              ),
              alignment: Alignment.center,
              child: country.image != null && country.image!.isNotEmpty
                  ? ClipOval(
                      child: CachedImage(
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        imageUrl: country.image!,
                      ),
                    )
                  : Icon(Icons.flag, color: theme.colorScheme.primary),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    country.name,
                    style: TextStyles.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    TranslationKeys.authDialCode
                        .tr(ref)
                        .replaceAll('{0}', country.dialCode),
                    style: TextStyles.caption(context).copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha:0.45),
                    ),
                  ),
                ],
              ),
            ),
            AppText(
              country.dialCode,
              style: TextStyles.body(
                context,
              ).copyWith(color: theme.colorScheme.onSurface.withValues(alpha:0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
