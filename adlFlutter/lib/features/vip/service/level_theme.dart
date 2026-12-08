// import 'package:grandMastii/generated/assets.dart';
//
// class LevelTheme {
//   final levelsHead = [
//     Assets.levelVL1,
//     Assets.levelVL2,
//     Assets.levelVL3,
//     Assets.levelVL4,
//   ];
//   LevelContent getLevelContent(int level) {
//     if (level < 1 || level > levelsBody.length) {
//       throw ArgumentError('Invalid level: $level');
//     }
//     return levelsBody[level - 1];
//   }
//   LevelContent geExclusiveContent(int level) {
//     if (level < 1 || level > exclusiveBody.length) {
//       throw ArgumentError('Invalid level: $level');
//     }
//     return exclusiveBody[level - 1];
//   }
//
//   final levelsBody = [
//     // Level 1
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'VIP identity', img: Assets.levelOneVI1),
//         LevelContentData(title: 'Exclusive bubbles', img: Assets.levelOneEB1),
//         LevelContentData(title: 'Exclusive headwear', img: Assets.levelOneEH1),
//         LevelContentData(title: 'Room card', img: Assets.levelOneRC1),
//         LevelContentData(title: 'Mic SoundWave', img: Assets.levelOneEH1),
//         LevelContentData(title: 'Entry animation', img: Assets.levelOneEA1),
//       ],
//     ),
//
//     // Level 2
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'VIP identity', img: Assets.levelTwoVI2),
//         LevelContentData(title: 'Exclusive bubbles', img: Assets.levelTwoEB2),
//         LevelContentData(title: 'Exclusive headwear', img: Assets.levelTwoEH2),
//         LevelContentData(title: 'Room card', img: Assets.levelTwoRC2),
//         LevelContentData(title: 'Mic SoundWave', img: Assets.levelTwoMS2),
//         LevelContentData(title: 'Entry animation', img: Assets.levelTwoEA2),
//       ],
//     ),
//
//     // Level 3
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'VIP identity', img: Assets.levelThreeVI3),
//         LevelContentData(title: 'Exclusive bubbles', img: Assets.levelThreeEB3),
//         LevelContentData(
//           title: 'Exclusive headwear',
//           img: Assets.levelThreeEH3,
//         ),
//         LevelContentData(title: 'Room card', img: Assets.levelThreeRC3),
//         LevelContentData(title: 'Mic SoundWave', img: Assets.levelThreeMS3),
//         LevelContentData(title: 'Entry animation', img: Assets.levelThreeEA3),
//       ],
//     ),
//
//     // Level 4
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'VIP identity', img: Assets.levelFourVI4),
//         LevelContentData(title: 'Exclusive bubbles', img: Assets.levelFourEB4),
//         LevelContentData(title: 'Exclusive headwear', img: Assets.levelFourEH4),
//         LevelContentData(title: 'Room card', img: Assets.levelFourRC4),
//         LevelContentData(title: 'Mic SoundWave', img: Assets.levelFourMS4),
//         LevelContentData(title: 'Entry animation', img: Assets.levelFourEA4),
//       ],
//     ),
//   ];
//
//   final exclusiveBody = [
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'Exclusive Gift', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Increase EXP', img: Assets.myProfileCpNest),
//         LevelContentData(title: '1000 coins/day', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Tap on the online', img: Assets.myProfileCpNest),
//         LevelContentData(title: '20 % of in Store', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Create family for free', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Exp* 110% Speed Up', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Super mic', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Invisibility', img: Assets.myProfileCpNest),
//         LevelContentData(title: 'Anti- kick', img: Assets.myProfileCpNest),
//       ],
//     ),
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'Exclusive Gift', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Increase EXP', img: Assets.profileGiftBox),
//         LevelContentData(title: '1000 coins/day', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Tap on the online', img: Assets.profileGiftBox),
//         LevelContentData(title: '20 % of in Store', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Create family for free', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Exp* 110% Speed Up', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Super mic', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Invisibility', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Anti- kick', img: Assets.profileGiftBox),
//       ],
//     ),
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'Exclusive Gift', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Increase EXP', img: Assets.profileGiftBox),
//         LevelContentData(title: '1000 coins/day', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Tap on the online', img: Assets.profileGiftBox),
//         LevelContentData(title: '20 % of in Store', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Create family for free', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Exp* 110% Speed Up', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Super mic', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Invisibility', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Anti- kick', img: Assets.profileGiftBox),
//       ],
//     ),
//     LevelContent(
//       cData: [
//         LevelContentData(title: 'Exclusive Gift', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Increase EXP', img: Assets.profileGiftBox),
//         LevelContentData(title: '1000 coins/day', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Tap on the online', img: Assets.profileGiftBox),
//         LevelContentData(title: '20 % of in Store', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Create family for free', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Exp* 110% Speed Up', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Super mic', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Invisibility', img: Assets.profileGiftBox),
//         LevelContentData(title: 'Anti- kick', img: Assets.profileGiftBox),
//       ],
//     ),
//   ];
// }
//
// class LevelContent {
//   final List<LevelContentData> cData;
//   LevelContent({required this.cData});
// }
//
// class LevelContentData {
//   final String title;
//   final String img;
//
//   LevelContentData({required this.title, required this.img});
// }
