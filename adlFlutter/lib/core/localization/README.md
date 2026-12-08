# Localization System

This localization system follows your existing Riverpod patterns and architecture.

## Usage

### Method 1: Using Extension Method (Recommended - Cleaner Syntax)

```dart
import 'package:grandMastii/core/localization/localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppText(
      TranslationKeys.authLogin.tr(ref),  // 👈 Simple and clean
      style: TextStyles.heading1(context),
    );
  }
}
```

### Method 2: Using Direct Translation

```dart
import 'package:grandMastii/core/localization/localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(localizationControllerProvider.notifier);
    
    return AppText(
      controller.translate(TranslationKeys.authLogin),  // 👈 Direct call
      style: TextStyles.heading1(context),
    );
  }
}
```

### Method 3: Using Translate Provider

```dart
import 'package:grandMastii/core/localization/localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = ref.watch(translateProvider);
    
    return AppText(
      translate(TranslationKeys.authLogin),  // 👈 Using provider
      style: TextStyles.heading1(context),
    );
  }
}
```

## Changing Language

```dart
// In any widget with ref access
ref.read(localizationControllerProvider.notifier).setLocale(AppLocale.turkish);
```

## Adding Translation Keys

1. Add key to `TranslationKeys` class:
```dart
// lib/core/localization/models/translation_keys.dart
static const myNewKey = 'my.section.new_key';
```

2. Add translations to JSON files:
```json
// assets/translations/en.json
{
  "my": {
    "section": {
      "new_key": "My New Text"
    }
  }
}

// assets/translations/tr.json
{
  "my": {
    "section": {
      "new_key": "Yeni Metnim"
    }
  }
}
```

## Translation with Arguments

```dart
// Key in JSON: "welcome": "Welcome to {0}"
AppText(
  TranslationKeys.authWelcome.tr(ref, args: ['A Chat']),
  // Output: "Welcome to A Chat"
)
```

## Supported Languages

- English (en)
- Turkish (tr)

## Architecture

- **Models**: `TranslationKeys`, `AppLocale`
- **State**: `LocalizationState` (like `ConfigState`)
- **Controller**: `LocalizationController` (like `ConfigController`)
- **Service**: `LocalizationService` (like `ConfigRepository`)
- **Providers**: Riverpod providers following your patterns

## File Structure

```
lib/core/localization/
├── models/
│   ├── translation_keys.dart
│   └── app_locale.dart
├── state/
│   └── localization_state.dart
├── services/
│   └── localization_service.dart
├── controllers/
│   └── localization_controller.dart
├── providers/
│   └── localization_provider.dart
└── extensions/
    └── translation_extension.dart

assets/translations/
├── en.json
└── tr.json
```

