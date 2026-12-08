import 'package:grandMastii/generated/assets.dart';

class GiftBoxData {
  static List<Map<String, dynamic>> getGiftBoxes() {
    return [
      {
        'level': 'Lv.20',
        'items': <Map<String, dynamic>>[
          {
            'image': Assets.assets.icons.levels.blueLevel.path,
            'label': 'x675000',
          },
          {'image': Assets.assets.icons.profile.goldCoin.path, 'label': 'x7d'},
          {
            'image': Assets.assets.icons.myProfile.profileCircle.path,
            'label': 'x7d',
          },
          {'image': Assets.assets.icons.levels.levelIcon.path, 'label': 'x7d'},
        ],
      },
      {
        'level': 'Lv.30',
        'items': <Map<String, dynamic>>[
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x5d'},
          {
            'image': Assets.assets.icons.levels.levelIcon.path,
            'label': 'x675000',
          },
          {'image': Assets.assets.icons.levels.lavelOne.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x7d'},
        ],
      },
      {
        'level': 'Lv.40',
        'items': <Map<String, dynamic>>[
          {'image': Assets.assets.icons.levels.lavelOne.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.levelIcon.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x5d'},
          {
            'image': Assets.assets.icons.levels.lavelOne.path,
            'label': 'x675000',
          },
        ],
      },
      {
        'level': 'Lv.50',
        'items': <Map<String, dynamic>>[
          {'image': Assets.assets.icons.levels.levelIcon.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.lavelOne.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.levelIcon.path, 'label': 'x5d'},
        ],
      },
      {
        'level': 'Lv.60',
        'items': <Map<String, dynamic>>[
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x7d'},
          {
            'image': Assets.assets.icons.levels.lavelOne.path,
            'label': 'x675000',
          },
          {'image': Assets.assets.icons.levels.levelIcon.path, 'label': 'x7d'},
          {'image': Assets.assets.icons.levels.blueLevel.path, 'label': 'x7d'},
        ],
      },
    ];
  }
}
