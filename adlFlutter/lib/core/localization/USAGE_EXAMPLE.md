# Usage Examples

## Example 1: In find_match_screen.dart

**BEFORE:**
```dart
AppText(
  'Finding your perfect match',
  style: TextStyles.body(context),
)

AppText(
  'Match Successfully',
  style: TextStyles.heading2(context),
)

AppButton(
  text: 'Cancel',
  onPressed: () => Navigator.of(context).pop(),
)

AppButton(
  text: 'Done',
  onPressed: () => context.pop(),
)
```

**AFTER:**
```dart
// Add import at top
import 'package:grandMastii/core/localization/localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Change StatefulWidget to ConsumerStatefulWidget
class FindFriendScreen extends ConsumerStatefulWidget {
  const FindFriendScreen({super.key});

  @override
  ConsumerState<FindFriendScreen> createState() => _FindFriendScreenState();
}

class _FindFriendScreenState extends ConsumerState<FindFriendScreen>
    with TickerProviderStateMixin {
  // ... your existing code ...

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return Scaffold(
      body: Column(
        children: [
          // Use translations
          AppText(
            TranslationKeys.findMatchFinding.tr(ref),  // 👈 Clean!
            style: TextStyles.body(context),
          ),
          
          AppText(
            TranslationKeys.findMatchSuccessfully.tr(ref),
            style: TextStyles.heading2(context),
          ),
          
          AppButton(
            text: TranslationKeys.commonCancel.tr(ref),
            onPressed: () => Navigator.of(context).pop(),
          ),
          
          AppButton(
            text: TranslationKeys.commonDone.tr(ref),
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
```

## Example 2: In login_screen.dart

**BEFORE:**
```dart
AppText(
  'Welcome to ${Label.appName}',
  style: TextStyles.heading1(context),
)

AppText(
  'Meet friends with common interests',
  style: TextStyles.body(context),
)

AppButton(
  text: _isLoading ? 'Sending...' : 'Next',
  onPressed: _handleSendOtp,
)
```

**AFTER:**
```dart
// Change to ConsumerStatefulWidget and add import
import 'package:grandMastii/core/localization/localization.dart';

// In build method:
final loc = ref.watch(localizationControllerProvider.notifier);

AppText(
  TranslationKeys.authWelcome.tr(ref, args: [Label.appName]),  // 👈 With args!
  style: TextStyles.heading1(context),
)

AppText(
  TranslationKeys.authWelcomeMessage.tr(ref),
  style: TextStyles.body(context),
)

AppButton(
  text: _isLoading 
    ? TranslationKeys.authSending.tr(ref) 
    : TranslationKeys.authNext.tr(ref),
  onPressed: _handleSendOtp,
)
```

## Example 3: Changing Language (Settings Screen)

```dart
import 'package:grandMastii/core/localization/localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageSelector extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(currentLocaleProvider);
    
    return ListView.builder(
      itemCount: AppLocale.values.length,
      itemBuilder: (context, index) {
        final locale = AppLocale.values[index];
        final isSelected = locale == currentLocale;
        
        return ListTile(
          title: Text(locale.displayName),
          trailing: isSelected ? Icon(Icons.check) : null,
          onTap: () {
            // Change language
            ref.read(localizationControllerProvider.notifier)
                .setLocale(locale);
          },
        );
      },
    );
  }
}
```

## Quick Migration Steps

1. **Add import:**
```dart
import 'package:grandMastii/core/localization/localization.dart';
```

2. **Convert widget to ConsumerWidget/ConsumerStatefulWidget** (if not already):
```dart
// Change from:
class MyWidget extends StatelessWidget { }
// To:
class MyWidget extends ConsumerWidget { }

// Or:
class MyWidget extends ConsumerStatefulWidget { }
class _MyWidgetState extends ConsumerState<MyWidget> { }
```

3. **Replace hardcoded strings:**
```dart
// From:
AppText('Login')

// To:
AppText(TranslationKeys.authLogin.tr(ref))
```

4. **For buttons/text fields:**
```dart
// From:
AppButton(text: 'Next', ...)

// To:
AppButton(text: TranslationKeys.commonNext.tr(ref), ...)
```

## Tips

- Always use `TranslationKeys` constants (don't use raw strings like `'auth.login'.tr(ref)`)
- Use `.tr(ref)` extension method for cleaner code
- For arguments, use `args: ['value1', 'value2']`
- Language preference is saved automatically
- App will remember user's language choice

