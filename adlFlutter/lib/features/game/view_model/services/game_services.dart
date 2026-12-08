// import 'dart:math';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../res/color_const.dart' show ChessColor;
// import 'dart:async';
//
// class GameController extends ChangeNotifier {
//   final TextEditingController codeController = TextEditingController();
//   String gameName = "Chess Game";
//   String? _gameRoomId;
//   Map<String, dynamic>? _liveGameData;
//   Map<String, dynamic>? get liveGameData => _liveGameData;
//   int _status = 0;
//   int? selectedGameType;
//   bool _isLoading = false;
//   bool? _isWhite;
//   bool _showCopyIcon = false;
//   bool _isReadOnly = false;
//   ChessAI? computerOpponent;
//   BuildContext? context;
//
//   // Add callback for winner/loser detection
//   Function(String winnerId, String loserId, String winnerName)? onWinnerDetected;
//
//   int _gameTypeId = 0;
//   int get gameTypeId => _gameTypeId;
//
//   setGameTypeId(int id) {
//     _gameTypeId = id;
//     notifyListeners();
//   }
//
//   // Getters
//   String? get gameRoomId => _gameRoomId;
//   int get status => _status;
//   bool get isLoading => _isLoading;
//   bool? get isWhite => _isWhite;
//   bool get showCopyIcon => _showCopyIcon;
//   bool get isReadOnly => _isReadOnly;
//
//   // Setter for isReadOnly
//   set isReadOnly(bool value) {
//     _isReadOnly = value;
//     notifyListeners();
//   }
//
//   /// Initialize the game based on the selected type
//   Future<void> initGame(int gameType, BuildContext context) async {
//     selectedGameType = gameType;
//     debugPrint("Initializing game with type: $gameType");
//
//     switch (gameType) {
//       case 1:
//         // Online game - find or create room
//         final roomCode = await findOrCreateGameRoom(context);
//         if (roomCode != null) {
//           listenToGameRoom(roomCode, context);
//         } else {
//           debugPrint("Failed to create or find game room");
//           Utils.show("Failed to create or find game room", context);
//         }
//         AppLoading.hide();
//         break;
//       case 2:
//         // Play with computer
//         Navigator.pushNamed(context, RoutesName.playWithComputer);
//         AppLoading.hide();
//         break;
//       case 3:
//         // Play with friend - navigate to friend screen
//         debugPrint("Navigating to Play with Friend screen");
//         Navigator.pushNamed(context, RoutesName.playWFrdLoadScreen);
//         AppLoading.hide();
//         break;
//       default:
//         debugPrint("Unknown game type: $gameType");
//         AppLoading.hide();
//         break;
//     }
//   }
//
//   /// Generate random room name
//   String generateRandomName() {
//     const chars = 'abcdefghijklmnopqrstuvwxyz';
//     final rand = Random();
//     int length = rand.nextBool() ? 5 : 6;
//     return List.generate(
//       length,
//       (index) => chars[rand.nextInt(chars.length)],
//     ).join();
//   }
//
//   /// Generate channel code for Agora
//   String generateChannelCode() {
//     const chars = 'AB23HK';
//     final rand = Random();
//     return List.generate(
//       6,
//       (index) => chars[rand.nextInt(chars.length)],
//     ).join();
//   }
//
//   /// Get user profile data safely
//   Future<Map<String, String>?> _getUserProfileData(BuildContext context) async {
//     try {
//       final profileViewModel = Provider.of<ProfileViewModel>(context, listen: false);
//
//       // Ensure profile data is loaded
//       if (profileViewModel.viewProfileModel == null) {
//         await profileViewModel.profileApi(context);
//       }
//
//       final profile = profileViewModel.viewProfileModel;
//
//       // Add null safety checks
//       if (profile?.data == null || profile!.data!.isEmpty) {
//         debugPrint("Profile data is null or empty");
//         return null;
//       }
//
//       final userName = profile.data![0].username;
//       final userId = profile.data![0].id.toString();
//
//       // Validate that we have the required data
//       if (userName == null || userName.isEmpty || userId.isEmpty) {
//         debugPrint("Username or userId is null or empty");
//         return null;
//       }
//
//       return {
//         'userName': userName,
//         'userId': userId,
//       };
//     } catch (e) {
//       debugPrint("Error getting user profile data: $e");
//       return null;
//     }
//   }
//
//   /// Clean up abandoned rooms (rooms with inactive players)
//   Future<void> _cleanupAbandonedRooms() async {
//     try {
//       final now = DateTime.now();
//       final timeoutDuration = Duration(minutes: 5); // 5 minutes timeout
//
//       // Get all rooms that are waiting for players
//       QuerySnapshot waitingRooms = await FirebaseFirestore.instance
//           .collection('games')
//           .where('status', isEqualTo: 0)
//           .get();
//
//       for (var roomDoc in waitingRooms.docs) {
//         final roomData = roomDoc.data() as Map<String, dynamic>;
//         final createdAt = roomData['createdAt'] as Timestamp?;
//         final lastActivity = roomData['lastActivity'] as Timestamp?;
//         final playerData = List<Map<String, dynamic>>.from(roomData['playerData'] ?? []);
//
//         // Check if room is abandoned (no activity for 5 minutes)
//         if (createdAt != null) {
//           final roomAge = now.difference(createdAt.toDate());
//           if (roomAge > timeoutDuration) {
//             debugPrint("Cleaning up abandoned room: ${roomDoc.id}");
//             await roomDoc.reference.delete();
//             continue;
//           }
//         }
//
//         // Check if room has inactive players
//         if (lastActivity != null) {
//           final timeSinceLastActivity = now.difference(lastActivity.toDate());
//           if (timeSinceLastActivity > timeoutDuration) {
//             debugPrint("Cleaning up room with inactive players: ${roomDoc.id}");
//             await roomDoc.reference.delete();
//             continue;
//           }
//         }
//
//         // Check if room has only one player for too long
//         if (playerData.length == 1) {
//           final firstPlayerJoinTime = roomData['firstPlayerJoinTime'] as Timestamp?;
//           if (firstPlayerJoinTime != null) {
//             final timeSinceFirstPlayer = now.difference(firstPlayerJoinTime.toDate());
//             if (timeSinceFirstPlayer > timeoutDuration) {
//               debugPrint("Cleaning up room with single player for too long: ${roomDoc.id}");
//               await roomDoc.reference.delete();
//             }
//           }
//         }
//       }
//     } catch (e) {
//       debugPrint("Error cleaning up abandoned rooms: $e");
//     }
//   }
//
//   /// Update room activity timestamp
//   Future<void> _updateRoomActivity(String roomId) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('games')
//           .doc(roomId)
//           .update({
//             'lastActivity': FieldValue.serverTimestamp(),
//           });
//     } catch (e) {
//       debugPrint("Error updating room activity: $e");
//     }
//   }
//
//   /// Handle player disconnection
//   Future<void> handlePlayerDisconnection(String roomId, String userId) async {
//     try {
//       final roomRef = FirebaseFirestore.instance.collection('games').doc(roomId);
//       final roomSnapshot = await roomRef.get();
//
//       if (!roomSnapshot.exists) {
//         return;
//       }
//
//       final roomData = roomSnapshot.data() as Map<String, dynamic>;
//       final playerDataList = List<Map<String, dynamic>>.from(roomData['playerData'] ?? []);
//
//       // Remove the disconnected player
//       playerDataList.removeWhere((player) => player['userId'] == userId);
//
//       if (playerDataList.isEmpty) {
//         // No players left, delete the room
//         debugPrint("No players left in room, deleting: $roomId");
//         await roomRef.delete();
//       } else {
//         // Update room with remaining players
//         await roomRef.update({
//           'playerData': playerDataList,
//           'status': 0, // Back to waiting
//           'lastActivity': FieldValue.serverTimestamp(),
//           'disconnectedPlayers': FieldValue.arrayUnion([userId]),
//         });
//         debugPrint("Updated room after player disconnection: $roomId");
//       }
//     } catch (e) {
//       debugPrint("Error handling player disconnection: $e");
//     }
//   }
//
//   /// Check if a player is still active in the room
//   Future<bool> _isPlayerActive(String roomId, String userId) async {
//     try {
//       final roomDoc = await FirebaseFirestore.instance
//           .collection('games')
//           .doc(roomId)
//           .get();
//
//       if (!roomDoc.exists) {
//         return false;
//       }
//
//       final roomData = roomDoc.data() as Map<String, dynamic>;
//       final playerDataList = List<Map<String, dynamic>>.from(roomData['playerData'] ?? []);
//       final disconnectedPlayers = List<String>.from(roomData['disconnectedPlayers'] ?? []);
//
//       // Check if player is in the room and not disconnected
//       final playerExists = playerDataList.any((player) => player['userId'] == userId);
//       final isDisconnected = disconnectedPlayers.contains(userId);
//
//       return playerExists && !isDisconnected;
//     } catch (e) {
//       debugPrint("Error checking player activity: $e");
//       return false;
//     }
//   }
//
//   /// Check if a room is still valid for joining
//   Future<bool> _isRoomValidForJoining(String roomId) async {
//     try {
//       final roomDoc = await FirebaseFirestore.instance
//           .collection('games')
//           .doc(roomId)
//           .get();
//
//       if (!roomDoc.exists) {
//         return false;
//       }
//
//       final roomData = roomDoc.data() as Map<String, dynamic>;
//       final status = roomData['status'] ?? 0;
//       final playerData = List<Map<String, dynamic>>.from(roomData['playerData'] ?? []);
//       final lastActivity = roomData['lastActivity'] as Timestamp?;
//
//       // Check if room is full
//       if (playerData.length >= 2) {
//         return false;
//       }
//
//       // Check if room is inactive (no activity for 3 minutes)
//       if (lastActivity != null) {
//         final now = DateTime.now();
//         final timeSinceLastActivity = now.difference(lastActivity.toDate());
//         if (timeSinceLastActivity > Duration(minutes: 3)) {
//           debugPrint("Room is inactive: $roomId");
//           return false;
//         }
//       }
//
//       // Check if room status is valid
//       if (status != 0) {
//         return false;
//       }
//
//       return true;
//     } catch (e) {
//       debugPrint("Error checking room validity: $e");
//       return false;
//     }
//   }
//
//   /// Find or Create a game room with abandoned room cleanup
//   Future<String?> findOrCreateGameRoom(BuildContext context) async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       // Clean up abandoned rooms first
//       await _cleanupAbandonedRooms();
//
//       final userData = await _getUserProfileData(context);
//       if (userData == null) {
//         debugPrint("Failed to get user profile data");
//         return null;
//       }
//
//       final userName = userData['userName']!;
//       final userId = userData['userId']!;
//
//       // Check for available rooms with validation
//       QuerySnapshot availableRooms = await FirebaseFirestore.instance
//           .collection('games')
//           .where('status', isEqualTo: 0)
//           .limit(5) // Check multiple rooms
//           .get();
//
//       // Filter valid rooms
//       List<QueryDocumentSnapshot> validRooms = [];
//       for (var roomDoc in availableRooms.docs) {
//         if (await _isRoomValidForJoining(roomDoc.id)) {
//           validRooms.add(roomDoc);
//         }
//       }
//
//       if (validRooms.isNotEmpty) {
//         // Join the first valid room
//         return await _joinExistingRoom(validRooms.first, userId, userName);
//       } else {
//         // Create new room
//         return await _createNewRoom(context, userId, userName);
//       }
//     } catch (e) {
//       debugPrint("Error finding or creating game room: $e");
//       return null;
//     } finally {
//       if (_gameRoomId != null) {
//         listenToGameRoom(_gameRoomId!, context);
//       }
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   /// Join an existing room
//   Future<String?> _joinExistingRoom(
//     QueryDocumentSnapshot roomDoc,
//     String userId,
//     String userName,
//   ) async {
//     try {
//       String roomId = roomDoc.id;
//       var roomData = roomDoc.data() as Map<String, dynamic>;
//       List<dynamic> playerDataList = roomData["playerData"] ?? [];
//
//       // Validate room is still valid before joining
//       if (!await _isRoomValidForJoining(roomId)) {
//         debugPrint("Room is no longer valid for joining: $roomId");
//         return null;
//       }
//
//       // Check if user is already in this room
//       final existingPlayer = playerDataList.firstWhere(
//         (player) => player['userId'] == userId,
//         orElse: () => {},
//       );
//
//       if (existingPlayer.isNotEmpty) {
//         debugPrint("User is already in this room - setting existing data");
//         _gameRoomId = roomId;
//         _isWhite = existingPlayer['isWhite'] ?? false;
//         debugPrint("User is white: $_isWhite");
//         // Update activity when rejoining
//         await _updateRoomActivity(roomId);
//         return roomId;
//       }
//
//       // Check if room is full
//       if (playerDataList.length >= 2) {
//         debugPrint("Room is already full");
//         return null;
//       }
//
//       // Add player to room
//       final playerData = {
//         'userId': userId,
//         'isWhite': false, // Second player is black
//         'name': userName,
//       };
//
//       playerDataList.add(playerData);
//
//       // Update room with new player and activity
//       await FirebaseFirestore.instance.collection('games').doc(roomId).update({
//         'playerData': playerDataList,
//         'status': 1, // Game ready
//         'showRoomCode': roomId,
//         'turnPlayerId': playerDataList.first['userId'], // Set first player as turn
//         'lastActivity': FieldValue.serverTimestamp(),
//         'secondPlayerJoinTime': FieldValue.serverTimestamp(),
//       });
//
//       _isWhite = false;
//       _gameRoomId = roomId;
//       debugPrint("Joined existing game room: $roomId");
//       debugPrint("is pawn color: $_isWhite");
//       notifyListeners();
//       return roomId;
//     } catch (e) {
//       debugPrint("Error joining existing room: $e");
//       return null;
//     }
//   }
//
//   /// Create a new room
//   Future<String?> _createNewRoom(
//     BuildContext context,
//     String userId,
//     String userName,
//   ) async {
//     try {
//       final agoraData = await Provider.of<AudioCallService>(
//         context,
//         listen: false,
//       ).voiceChatApi(generateChannelCode());
//
//       if (agoraData == null) {
//         debugPrint("Agora data is null");
//         return null;
//       }
//
//       final playerData = {
//         'userId': userId,
//         'isWhite': true, // First player is white
//         'name': userName,
//       };
//
//       DocumentReference newGameRoomRef = await FirebaseFirestore.instance
//           .collection('games')
//           .add({
//             'live_chat': {
//               'channel_name': agoraData.channelName,
//               'token': agoraData.tokens?.tokenWithIntUid ?? '',
//             },
//             'gameName': gameName,
//             'gameType': selectedGameType,
//             'createdAt': FieldValue.serverTimestamp(),
//             'status': 0, // Waiting for players
//             'playerData': [playerData],
//             'isWhiteTurn': true,
//             'turnPlayerId': userId,
//             'winnerId': "",
//             'loserId': "",
//             'showRoomCode': _gameRoomId,
//             'moves': {
//               "row": "null",
//               "col": "null",
//               "playerId": userId,
//               "timestamp": FieldValue.serverTimestamp(),
//             },
//             'lastActivity': FieldValue.serverTimestamp(),
//             'firstPlayerJoinTime': FieldValue.serverTimestamp(),
//           });
//
//       _isWhite = true;
//       _gameRoomId = newGameRoomRef.id;
//       _status = 0;
//       debugPrint("Created new game room: $_gameRoomId");
//       notifyListeners();
//       return newGameRoomRef.id;
//     } catch (e) {
//       debugPrint("Error creating new room: $e");
//       return null;
//     }
//   }
//
//   /// Create a game room (for friend mode)
//   Future<String?> createGameRoom(BuildContext context) async {
//     try {
//       debugPrint("Creating game room...");
//
//       final userData = await _getUserProfileData(context);
//       if (userData == null) {
//         debugPrint("Failed to get user profile data");
//         Utils.show("Failed to load user profile", context);
//         return null;
//       }
//
//       final userName = userData['userName']!;
//       final userId = userData['userId']!;
//
//       debugPrint("User data - Name: $userName, ID: $userId");
//
//       final agoraData = await Provider.of<AudioCallService>(
//         context,
//         listen: false,
//       ).voiceChatApi(generateChannelCode());
//
//       if (agoraData == null) {
//         debugPrint("Agora data is null");
//         return null;
//       }
//
//       debugPrint("Creating Firebase document...");
//       DocumentReference newGameRoomRef = await FirebaseFirestore.instance
//           .collection('games')
//           .add({
//             'live_chat': {
//               'channel_name': agoraData.channelName,
//               'token': agoraData.tokens?.tokenWithIntUid ?? '',
//             },
//             'gameName': gameName,
//             'gameType': selectedGameType,
//             'createdAt': FieldValue.serverTimestamp(),
//             'status': 0, // Waiting for players
//             'playerData': [], // Empty initially - players will join separately
//             'isWhiteTurn': true,
//             'turnPlayerId': "", // Will be set when first player joins
//             'winnerId': "",
//             'loserId': "",
//             'showRoomCode': _gameRoomId,
//             'moves': {
//               "row": "null",
//               "col": "null",
//               "playerId": "",
//               "timestamp": FieldValue.serverTimestamp(),
//             },
//           });
//
//       // Set the game room ID for the current game
//       _gameRoomId = newGameRoomRef.id;
//       _showCopyIcon = true;
//       _isReadOnly = true;
//       codeController.text = newGameRoomRef.id;
//       notifyListeners();
//
//       debugPrint("Game room created successfully: $_gameRoomId");
//       debugPrint("Room status: Waiting for players to join");
//       return newGameRoomRef.id;
//     } catch (e) {
//       debugPrint("Error creating game room: $e");
//       Utils.show("Failed to create game room: $e", context);
//       return null;
//     }
//   }
//
//   /// Join a game room with validation
//   Future<bool?> joinGameRoom(String roomId, BuildContext context) async {
//     try {
//       debugPrint("Attempting to join room: $roomId");
//
//       // Validate room is still valid before attempting to join
//       if (!await _isRoomValidForJoining(roomId)) {
//         debugPrint("Room is no longer valid for joining: $roomId");
//         Utils.show("This room is no longer available. Please try creating a new game.", context);
//         return false;
//       }
//
//       final roomRef = FirebaseFirestore.instance.collection('games').doc(roomId);
//       final roomSnapshot = await roomRef.get();
//
//       if (!roomSnapshot.exists) {
//         debugPrint("Room not found: $roomId");
//         throw Exception("Room not found.");
//       }
//
//       final userData = await _getUserProfileData(context);
//       if (userData == null) {
//         debugPrint("Failed to get user profile data for join");
//         return false;
//       }
//
//       final userName = userData['userName']!;
//       final userId = userData['userId']!;
//
//       debugPrint("User data for join - Name: $userName, ID: $userId");
//
//       final roomData = roomSnapshot.data() as Map<String, dynamic>;
//       final playerDataList = List<Map<String, dynamic>>.from(
//         roomData['playerData'] ?? [],
//       );
//
//       debugPrint("Current players in room: ${playerDataList.length}");
//
//       // Check if room is full
//       if (playerDataList.length >= 2) {
//         debugPrint("Room is already full");
//         throw Exception("Room is already full.");
//       }
//
//       // Check if user is already in the room (prevent multiple devices)
//       final existingPlayer = playerDataList.firstWhere(
//         (player) => player['userId'] == userId,
//         orElse: () => {},
//       );
//
//       if (existingPlayer.isNotEmpty) {
//         debugPrint("User is already in this room - setting existing data");
//         _gameRoomId = roomId;
//         _isWhite = existingPlayer['isWhite'] ?? false;
//         debugPrint("User is white: $_isWhite");
//         // Update activity when rejoining
//         await _updateRoomActivity(roomId);
//         return true;
//       }
//
//       // Determine if this player should be white or black
//       final isWhite = playerDataList.isEmpty; // First player is white, second is black
//       final playerData = {
//         'userId': userId,
//         'isWhite': isWhite,
//         'name': userName,
//       };
//
//       debugPrint("Adding player to room - isWhite: $isWhite");
//
//       _isWhite = isWhite;
//       _gameRoomId = roomId;
//
//       playerDataList.add(playerData);
//
//       // Update the room with the new player and activity
//       await roomRef.update({
//         'showRoomCode': roomId,
//         'playerData': playerDataList,
//         'status': playerDataList.length == 2 ? 1 : 0, // 1 = game ready, 0 = waiting
//         'updatedAt': FieldValue.serverTimestamp(),
//         'turnPlayerId': playerDataList.first['userId'], // Set first player as turn
//         'lastActivity': FieldValue.serverTimestamp(),
//         'secondPlayerJoinTime': FieldValue.serverTimestamp(),
//       });
//
//       debugPrint(
//         "Successfully joined game room: $roomId as ${isWhite ? 'white' : 'black'}",
//       );
//       debugPrint(
//         "Room status updated to: ${playerDataList.length == 2 ? 'ready' : 'waiting'}",
//       );
//       return true;
//     } catch (e) {
//       debugPrint("Error joining game room: $e");
//       return false;
//     }
//   }
//
//   bool isMyTurn = false;
//   Future<void> updatePlayerTurnFrom() async {
//     try {
//       print("update player turn");
//       isWhiteTurn = !isWhiteTurn;
//       print("is White:${(isWhiteTurn)}");
//       print("turn updated");
//       notifyListeners();
//       final nextTurnPlayerId =
//           _liveGameData!['playerData'].firstWhere(
//             (e) => e["isWhite"] == isWhiteTurn,
//           )['userId'];
//       await FirebaseFirestore.instance
//           .collection('games')
//           .doc(_gameRoomId!)
//           .update({
//             'isWhiteTurn': isWhiteTurn,
//             'turnPlayerId': nextTurnPlayerId,
//           });
//     } catch (e) {
//       debugPrint("Error in updatePlayerTurnFrom: $e");
//     }
//   }
//
//   bool isWhiteTurn = true;
//   bool isNavigated = false;
//
//   void listenToGameRoom(String roomId, BuildContext context) {
//     // Validate room ID
//     if (roomId.isEmpty) {
//       debugPrint("Room ID is empty");
//       Utils.show("Invalid room ID", context);
//       return;
//     }
//
//     // Set the game room ID for the current game
//     _gameRoomId = roomId;
//
//     Navigator.pushNamed(context, RoutesName.waitingScreen);
//
//     // Update room activity when starting to listen
//     _updateRoomActivity(roomId);
//
//     FirebaseFirestore.instance.collection('games').doc(roomId).snapshots().listen((
//       snapshot,
//     ) async {
//       try {
//         debugPrint("Snapshot received: ${snapshot.data()}");
//         if (snapshot.exists) {
//           var data = snapshot.data() as Map<String, dynamic>;
//           _liveGameData = data;
//           isWhiteTurn = data['isWhiteTurn'] ?? true;
//           final userId = await UserViewModel().getUser();
//           notifyListeners();
//
//           var fromRow = data['moves']?['fromRow'];
//           var fromCol = data['moves']?['fromCol'];
//           var toRow = data['moves']?['toRow'];
//           var toCol = data['moves']?['toCol'];
//
//           // Update turn status
//           if (liveGameData?["turnPlayerId"].toString() == userId.toString()) {
//             isMyTurn = true;
//           } else {
//             isMyTurn = false;
//           }
//
//           // Handle moves from other players
//           if (fromRow != null &&
//               fromCol != null &&
//               toRow != null &&
//               toCol != null) {
//             // Check if this move was made by the current player
//             String movePlayerId = data['moves']?['playerId'] ?? '';
//             if (movePlayerId != userId) {
//               debugPrint(
//                 "Move detected from ($fromRow, $fromCol) to ($toRow, $toCol) by player $movePlayerId",
//               );
//               try {
//                 executeMoveFromFirebase(
//                   int.parse(fromRow.toString()),
//                   int.parse(fromCol.toString()),
//                   int.parse(toRow.toString()),
//                   int.parse(toCol.toString()),
//                   context,
//                 );
//               } catch (e) {
//                 debugPrint("Error executing move from Firebase: $e");
//               }
//             } else {
//               debugPrint("Ignoring own move to prevent double update");
//             }
//           }
//
//           // Update board state from Firebase if available
//           if (data['board'] != null) {
//             // Only update board from Firebase if it's not our own move
//             String movePlayerId = data['moves']?['playerId'] ?? '';
//             if (movePlayerId != userId) {
//               try {
//                 updateBoardFromFirebase(
//                   data['board'],
//                   whiteCapturedData: data['whitePiecesTaken'],
//                   blackCapturedData: data['blackPiecesTaken'],
//                 );
//               } catch (e) {
//                 debugPrint("Error updating board from Firebase: $e");
//               }
//             }
//           }
//
//           // Handle game start when both players are ready
//           if (data['playerData'] != null &&
//               data['playerData'].length == 2 &&
//               data["status"] == 1 &&
//               isNavigated == false) {
//             try {
//               // Initialize board from Firebase if available
//               if (data['board'] != null) {
//                 updateBoardFromFirebase(
//                   data['board'],
//                   whiteCapturedData: data['whitePiecesTaken'],
//                   blackCapturedData: data['blackPiecesTaken'],
//                 );
//               } else {
//                 // Initialize fresh board if no board data exists
//                 initializeBoard(context);
//                 // Send initial board state to Firebase
//                 if (userId != null) {
//                   await sendBoardToFirebase(board, userId);
//                 }
//               }
//
//               // Get player names for display
//               final players = List<Map<String, dynamic>>.from(
//                 data['playerData'],
//               );
//               final currentPlayer = players.firstWhere(
//                 (p) => p['userId'].toString() == userId.toString(),
//                 orElse: () => {},
//               );
//               final opponentPlayer = players.firstWhere(
//                 (p) => p['userId'].toString() != userId.toString(),
//                 orElse: () => {},
//               );
//
//               String player1Name = currentPlayer['name'] ?? 'You';
//               String player2Name = opponentPlayer['name'] ?? 'Opponent';
//
//               // Navigate to game screen
//               Navigator.pushReplacementNamed(
//                 context,
//                 RoutesName.dashBoardScreen,
//                 arguments: {'player1': player1Name, 'player2': player2Name},
//               );
//               isNavigated = true;
//               clearWaitTimer();
//               notifyListeners();
//             } catch (e) {
//               debugPrint("Error during game initialization: $e");
//             }
//           }
//
//           _status = data['status'] ?? 0;
//           notifyListeners();
//
//           // Check for winner/loser data and notify screen via callback
//           if (data['winnerId'] != null &&
//               data['winnerId'].toString().isNotEmpty &&
//               data['loserId'] != null &&
//               data['loserId'].toString().isNotEmpty) {
//             debugPrint("Winner/Loser data detected in Firebase listener");
//             debugPrint("Winner ID: ${data['winnerId']}");
//             debugPrint("Loser ID: ${data['loserId']}");
//
//             final winnerId = data['winnerId'].toString();
//             final loserId = data['loserId'].toString();
//
//             // Get winner's name from player data
//             final players = List<Map<String, dynamic>>.from(data['playerData']);
//             final winner = players.firstWhere(
//               (p) => p['userId'].toString() == winnerId,
//               orElse: () => {},
//             );
//             final winnerName =
//                 winner['name'] ?? winner['userName'] ?? 'Opponent';
//
//             // Notify screen via callback
//             if (onWinnerDetected != null) {
//               onWinnerDetected!(winnerId, loserId, winnerName);
//             }
//           }
//         }
//       } catch (e) {
//         debugPrint("Error in listenToGameRoom: $e");
//       }
//     });
//   }
//
//   Future<void> validateFirestoreState() async {
//     var docSnapshot =
//         await FirebaseFirestore.instance
//             .collection('games')
//             .doc(_gameRoomId)
//             .get();
//
//     if (docSnapshot.exists) {
//       var data = docSnapshot.data() as Map<String, dynamic>;
//       debugPrint("Current game state: $data");
//     } else {
//       debugPrint("Error: Game room does not exist.");
//     }
//   }
//
//   Future<void> sendBoardToFirebase(
//     List<List<ChessPiece?>> board,
//     String userId,
//   ) async {
//     List<Map<String, dynamic>> boardData = [];
//
//     // Loop through the chessboard to prepare data for firebase
//     for (int row = 0; row < board.length; row++) {
//       for (int col = 0; col < board[row].length; col++) {
//         ChessPiece? piece = board[row][col];
//         if (piece != null) {
//           boardData.add({
//             'row': row,
//             'col': col,
//             'type': piece.type.toString().split('.').last,
//             'isWhite': piece.isWhite,
//             'imagePath': piece.imagePath,
//           });
//         }
//       }
//     }
//
//     // Prepare captured pieces data
//     List<Map<String, dynamic>> whiteCapturedData = [];
//     List<Map<String, dynamic>> blackCapturedData = [];
//
//     for (var piece in whitePiecesTaken) {
//       whiteCapturedData.add({
//         'type': piece.type.toString().split('.').last,
//         'isWhite': piece.isWhite,
//         'imagePath': piece.imagePath,
//       });
//     }
//
//     for (var piece in blackPiecesTaken) {
//       blackCapturedData.add({
//         'type': piece.type.toString().split('.').last,
//         'isWhite': piece.isWhite,
//         'imagePath': piece.imagePath,
//       });
//     }
//
//     try {
//       await FirebaseFirestore.instance
//           .collection('games')
//           .doc(_gameRoomId)
//           .update({
//             'board': boardData,
//             'whitePiecesTaken': whiteCapturedData,
//             'blackPiecesTaken': blackCapturedData,
//             'playerId': userId,
//             'timestamp': FieldValue.serverTimestamp(),
//           });
//       debugPrint('Board sent successfully to Firebase!');
//     } catch (e) {
//       debugPrint('Error sending board to Firebase: $e');
//     }
//   }
//
//   Future<void> sendToFirebase(int row, int col, String userId) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('games')
//           .doc(_gameRoomId)
//           .update({
//             'moves': {
//               "fromRow": selectedRow,
//               "fromCol": selectedCol,
//               "toRow": row,
//               "toCol": col,
//               "playerId": userId,
//               "timestamp": FieldValue.serverTimestamp(),
//             },
//           });
//     } catch (e) {
//       debugPrint("Error sending move to Firebase: $e");
//     }
//   }
//
//   Future<void> winnerUpdate(
//     String gameRoomId,
//     String currentPlayerId,
//     bool isWhiteTurn,
//   ) async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('games')
//           .doc(gameRoomId)
//           .update({
//             "winnerData": {"winnerId": currentPlayerId, "isWhite": isWhiteTurn},
//           });
//       debugPrint("Winner data updated successfully in games collection!");
//     } catch (e) {
//       debugPrint("Error updating winner data: $e");
//     }
//   }
//
//   Future<void> addGameToHistory(
//     BuildContext context,
//     int gameType,
//     dynamic winnerData,
//     dynamic loserData,
//   ) async {
//     selectedGameType = gameType;
//     final userId = await UserViewModel().getUser();
//     try {
//       await FirebaseFirestore.instance.collection('game_history').add({
//         'userId': userId,
//         'gameType': selectedGameType,
//         winnerData['id'].toString(): winnerData,
//         loserData['id'].toString(): loserData,
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//       Utils.show("Game History Created successfully!", context);
//     } catch (e) {
//       debugPrint("Error: $e");
//       Utils.show("Failed to create game room: $e", context);
//     }
//   }
//
//   Future<String> getUserName(String userId) async {
//     try {
//       DocumentSnapshot userDoc =
//           await FirebaseFirestore.instance
//               .collection('users')
//               .doc(userId)
//               .get();
//
//       if (userDoc.exists) {
//         var userData = userDoc.data() as Map<String, dynamic>;
//         return "${userData['first_name']} ${userData['last_name']}";
//       } else {
//         return "Player Not Found";
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print("Error fetching username: $e");
//       }
//       return "Unknown Player";
//     }
//   }
//
//   // A 2-dimensional list representing the chessboard
//   // with each position possible containing a chess piece
//   List<List<ChessPiece?>> board = List.generate(
//     8,
//     (index) => List.generate(8, (index) => null),
//   );
//
//   // The currently selected piece on the chess board,
//   // If no piece is selected,this is null.
//   ChessPiece? selectedPiece;
//
//   // The row index of the selected piece.
//   // Default value -1 indicated no piece is currently selected;
//   int selectedRow = -1;
//
//   // The col index of the selected piece
//   // Default value -1 indicated no piece is currently selected;
//   int selectedCol = -1;
//
//   // A list of valid moves for the currently selected piece
//   // each move is represented as a list with 2 element : row and col
//
//   // A list of white pieces that have been taken by the black player
//   List<ChessPiece> whitePiecesTaken = [];
//
//   // A list of black pieces that have been taken by the white player
//   List<ChessPiece> blackPiecesTaken = [];
//   List<List<int>> validMoves = [];
//
//   // initial position of kings (keep track of this to make it easier later to see if king is in check)
//   List<int> whiteKingPosition = [7, 4];
//   List<int> blackKingPosition = [0, 4];
//   bool checkStatus = false;
//
//   // Add timer controller instance
//   // Timer controller for circular timer
//   // final CircularTimerController timerController = CircularTimerController();
//
//   final ValueNotifier<double> progress = ValueNotifier(
//     1.0,
//   ); // 1.0 = full, 0.0 = empty
//   Timer? _timer;
//   int _elapsed = 0;
//   int _duration = 1;
//   VoidCallback? onComplete;
//
//   void startTimer(int duration, {VoidCallback? onComplete}) {
//     _duration = duration;
//     _elapsed = duration;
//     this.onComplete = onComplete;
//     progress.value = 1.0;
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
//       _elapsed--;
//       progress.value = _elapsed / _duration;
//
//       // Send timer value to Firebase
//       if (_gameRoomId != null) {
//         try {
//           await FirebaseFirestore.instance
//               .collection('games')
//               .doc(_gameRoomId)
//               .update({'timerSecondsLeft': _elapsed});
//         } catch (e) {
//           debugPrint('Failed to update timer in Firebase: $e');
//         }
//       } else {
//         debugPrint("no data uploade to firebase");
//       }
//
//       if (_elapsed <= 0) {
//         final userId = await UserViewModel().getUser();
//         if (liveGameData?["turnPlayerId"].toString() == userId.toString()) {
//           final winnerData = liveGameData?["playerData"].firstWhere(
//             (player) => player['userId'].toString() != userId,
//             orElse: () => {},
//           );
//
//           final winnerId = winnerData['userId'];
//           await FirebaseFirestore.instance
//               .collection('games')
//               .doc(_gameRoomId!)
//               .update({'loserId': userId, "winnerId": winnerId});
//
//           // update kar dege meri user id as a loose
//         } else {}
//         _timer?.cancel();
//         progress.value = 0.0;
//         onComplete?.call();
//       }
//     });
//   }
//
//   // Stops the timer.
//   void stopTimer() {
//     _timer?.cancel();
//   }
//
//   // Resets the timer to full (no ticking).
//   void resetTimer() {
//     stopTimer();
//     _elapsed = _duration;
//     progress.value = 1.0;
//   }
//
//   void listenToTimerFromFirebase() {
//     if (_gameRoomId == null) return;
//     FirebaseFirestore.instance
//         .collection('games')
//         .doc(_gameRoomId)
//         .snapshots()
//         .listen((snapshot) {
//           if (snapshot.exists) {
//             final data = snapshot.data();
//             if (data != null && data['timerSecondsLeft'] != null) {
//               int secondsLeft = data['timerSecondsLeft'];
//               // Update local timer/progress
//               _elapsed = secondsLeft;
//               progress.value = _elapsed / _duration;
//               notifyListeners();
//             }
//           }
//         });
//   }
//
//   int secondsLeft = 40;
//   Timer? _waitingTimer;
//   bool _timeoutHandled = false;
//
//   startWaitTimer(BuildContext context) {
//     _timeoutHandled=false;
//     _waitingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       // if (!mounted) return;
//
//       if (secondsLeft > 0) {
//         secondsLeft--;
//         notifyListeners();
//       }
//       if (secondsLeft == 0 && !_timeoutHandled) {
//         _timeoutHandled = true;
//         _waitingTimer?.cancel();
//         // Show message
//         showDialog(
//           context: context,
//           barrierDismissible: false,
//           builder:
//               (_) => AlertDialog(
//                 title: const Text('User not found'),
//                 content: const Text('No player joined within the time limit.'),
//                 actions: [
//                   TextButton(
//                     onPressed: () {
//                       Navigator.of(context).pop();
//                     },
//                     child: const Text('OK'),
//                   ),
//                 ],
//               ),
//         );
//         // After a short delay, navigate back to game screen
//         Future.delayed(const Duration(seconds: 2), () {
//           // if (mounted) {/
//           Navigator.pushReplacementNamed(context, RoutesName.bottomNavScreen);
//           // }
//         });
//       }
//     });
//   }
//
//   clearWaitTimer(){
//     _waitingTimer!.cancel();
//     _timeoutHandled=true;
//     secondsLeft=40;
//     notifyListeners();
//   }
//
//   void initializeBoard(context) {
//     final gameCon = Provider.of<GameThemeService>(context, listen: false);
//     final white = gameCon.whitePieces;
//     final black = gameCon.blackPieces;
//     print("jvvvhjvjh: $black");
//     print("jvvvhjvjh: $white");
//     List<List<ChessPiece?>> newBoard = List.generate(
//       8,
//       (index) => List.generate(8, (index) => null),
//     );
//
//     // Place pawns
//     for (int i = 0; i < 8; i++) {
//       newBoard[1][i] = ChessPiece(
//         type: ChessPieceType.pawn,
//         isWhite: false,
//         imagePath: black['pawn_b'],
//       );
//       newBoard[6][i] = ChessPiece(
//         type: ChessPieceType.pawn,
//         isWhite: true,
//         imagePath: white['pawn_w'],
//       );
//     }
//
//     // Place rooks
//     newBoard[0][0] = ChessPiece(
//       type: ChessPieceType.rook,
//       isWhite: false,
//       imagePath: black['rook_b'],
//     );
//     newBoard[0][7] = ChessPiece(
//       type: ChessPieceType.rook,
//       isWhite: false,
//       imagePath: black['rook_b'],
//     );
//     newBoard[7][0] = ChessPiece(
//       type: ChessPieceType.rook,
//       isWhite: true,
//       imagePath: white['rook_w'],
//     );
//     newBoard[7][7] = ChessPiece(
//       type: ChessPieceType.rook,
//       isWhite: true,
//       imagePath: white['rook_w'],
//     );
//
//     // Place knights
//     newBoard[0][1] = ChessPiece(
//       type: ChessPieceType.knight,
//       isWhite: false,
//       imagePath: black['knight_b'],
//     );
//     newBoard[0][6] = ChessPiece(
//       type: ChessPieceType.knight,
//       isWhite: false,
//       imagePath: black['knight_b'],
//     );
//     newBoard[7][1] = ChessPiece(
//       type: ChessPieceType.knight,
//       isWhite: true,
//       imagePath: white['knight_w'],
//     );
//     newBoard[7][6] = ChessPiece(
//       type: ChessPieceType.knight,
//       isWhite: true,
//       imagePath: white['knight_w'],
//     );
//
//     // Place bishops
//     newBoard[0][2] = ChessPiece(
//       type: ChessPieceType.bishop,
//       isWhite: false,
//       imagePath: black['bishop_b'],
//     );
//     newBoard[0][5] = ChessPiece(
//       type: ChessPieceType.bishop,
//       isWhite: false,
//       imagePath: black['bishop_b'],
//     );
//     newBoard[7][2] = ChessPiece(
//       type: ChessPieceType.bishop,
//       isWhite: true,
//       imagePath: white['bishop_w'],
//     );
//     newBoard[7][5] = ChessPiece(
//       type: ChessPieceType.bishop,
//       isWhite: true,
//       imagePath: white['bishop_w'],
//     );
//
//     // Place queens
//     newBoard[0][3] = ChessPiece(
//       type: ChessPieceType.queen,
//       isWhite: false,
//       imagePath: black['queen_b'],
//     );
//     newBoard[7][3] = ChessPiece(
//       type: ChessPieceType.queen,
//       isWhite: true,
//       imagePath: white['queen_w'],
//     );
//
//     // Place kings
//     newBoard[0][4] = ChessPiece(
//       type: ChessPieceType.king,
//       isWhite: false,
//       imagePath: black['king_b'],
//     );
//     newBoard[7][4] = ChessPiece(
//       type: ChessPieceType.king,
//       isWhite: true,
//       imagePath: white['king_w'],
//     );
//
//     board = newBoard;
//   }
//
//   // USER SELECTED A PIECE
//   void pieceSelected(int row, int col, context) {
//     print("row: $row || col: $col");
//     // no piece has been selected yet, this is the first selection
//     if (selectedPiece == null && board[row][col] != null) {
//       // changes first isWhiteTurn Tha False
//       print('zz${board[row][col]!.isWhite}');
//       print('zz$isWhiteTurn');
//       if (board[row][col]!.isWhite == isWhiteTurn) {
//         selectedPiece = board[row][col];
//         print("selected: ${selectedPiece!.isWhite}");
//         selectedRow = row;
//         selectedCol = col;
//       }
//     }
//     // There is a piece already selected , but user can selected another one of their pieces
//     else if (selectedPiece != null &&
//         board[row][col] != null &&
//         board[row][col]!.isWhite == selectedPiece!.isWhite) {
//       selectedPiece = board[row][col];
//       selectedRow = row;
//       selectedCol = col;
//     }
//     // if there is a piece selected and user taps on a square that is valid move,
//     else if (selectedPiece != null &&
//         validMoves.any((element) => element[0] == row && element[1] == col)) {
//       movePiece(row, col, context);
//     }
//     // If clicking on empty square or enemy piece, clear selection
//     else if (selectedPiece != null &&
//         (board[row][col] == null || board[row][col]!.isWhite != isWhiteTurn)) {
//       selectedPiece = null;
//       selectedRow = -1;
//       selectedCol = -1;
//       validMoves = [];
//     }
//
//     // if a piece is selected , calculate it's valid moves
//     validMoves = calculateRealValidMoves(
//       selectedRow,
//       selectedCol,
//       selectedPiece,
//       true,
//     );
//     notifyListeners();
//   }
//
//   // CALCULATE RAW VALID MOVES
//   List<List<int>> calculateRawValidMoves(int row, int col, ChessPiece? piece) {
//     List<List<int>> candidateMoves = [];
//     if (piece == null) {
//       return [];
//     }
//     //different directions based on their color
//     int direction = piece.isWhite ? -1 : 1;
//     switch (piece.type) {
//       case ChessPieceType.pawn:
//         //pawns can move forward if the square is not occupied
//         if (isInBoard(row + direction, col) &&
//             board[row + direction][col] == null) {
//           candidateMoves.add([row + direction, col]);
//         }
//
//         //pawns can move 2 squares forward if they are their initial position
//         if ((row == 1 && !piece.isWhite) || (row == 6 && piece.isWhite)) {
//           if (isInBoard(row + 2 * direction, col) &&
//               board[row + 2 * direction][col] == null &&
//               board[row + direction][col] == null) {
//             candidateMoves.add([row + 2 * direction, col]);
//           }
//         }
//         // pawns can kill diagonally
//         if (isInBoard(row + direction, col - 1) &&
//             board[row + direction][col - 1] != null &&
//             board[row + direction][col - 1]!.isWhite != piece.isWhite) {
//           candidateMoves.add([row + direction, col - 1]);
//         }
//         if (isInBoard(row + direction, col + 1) &&
//             board[row + direction][col + 1] != null &&
//             board[row + direction][col + 1]!.isWhite != piece.isWhite) {
//           candidateMoves.add([row + direction, col + 1]);
//         }
//         break;
//       case ChessPieceType.rook:
//         // horizontal and vertical direction
//         var directions = [
//           [-1, 0], //up
//           [1, 0], //down
//           [0, -1], //left
//           [0, 1], //right
//         ];
//         for (var direction in directions) {
//           var i = 1;
//           while (true) {
//             var newRow = row + i * direction[0];
//             var newCol = col + i * direction[1];
//             if (!isInBoard(newRow, newCol)) {
//               break;
//             }
//             if (board[newRow][newCol] != null) {
//               if (board[newRow][newCol]!.isWhite != piece.isWhite) {
//                 candidateMoves.add([newRow, newCol]); //kill
//               }
//               break; // blocked
//             }
//             candidateMoves.add([newRow, newCol]);
//             i++;
//           }
//         }
//         break;
//       case ChessPieceType.knight:
//         // all eight possible L shapes the knight can move
//         var knightMoves = [
//           [-2, -1], // up 2 left 1
//           [-2, 1], // up 2 right 1
//           [-1, -2], //up 1 left 2
//           [-1, 2], // up 1 right 2
//           [1, -2], // down 1 left 2
//           [1, 2], // down 1 right 2
//           [2, -1], //down 2 left 1
//           [2, 1], // down 2 right 1
//         ];
//
//         for (var move in knightMoves) {
//           var newRow = row + move[0];
//           var newCol = col + move[1];
//           if (!isInBoard(newRow, newCol)) {
//             continue;
//           }
//           if (board[newRow][newCol] != null) {
//             if (board[newRow][newCol]!.isWhite != piece.isWhite) {
//               candidateMoves.add([newRow, newCol]); // capture
//             }
//             continue; // blocked
//           }
//           candidateMoves.add([newRow, newCol]);
//         }
//         break;
//       case ChessPieceType.bishop:
//         // diagonal direction
//         var directions = [
//           [-1, -1], // up left
//           [-1, 1], // up right
//           [1, -1], // down left
//           [1, 1], // down right
//         ];
//         for (var direction in directions) {
//           var i = 1;
//           while (true) {
//             var newRow = row + i * direction[0];
//             var newCol = col + i * direction[1];
//             if (!isInBoard(newRow, newCol)) {
//               break;
//             }
//             if (board[newRow][newCol] != null) {
//               if (board[newRow][newCol]!.isWhite != piece.isWhite) {
//                 candidateMoves.add([newRow, newCol]);
//               }
//               break; //block
//             }
//             candidateMoves.add([newRow, newCol]);
//             i++;
//           }
//         }
//         break;
//       case ChessPieceType.queen:
//         // all eight directions : left,right,up,down,and 4 diagonals
//
//         var directions = [
//           [-1, 0], //up
//           [1, 0], // down
//           [0, -1], //left
//           [0, 1], //right
//           [-1, -1], //up left
//           [-1, 1], //up right
//           [1, -1], // down left
//           [1, 1], // down right
//         ];
//         for (var direction in directions) {
//           var i = 1;
//           while (true) {
//             var newRow = row + i * direction[0];
//             var newCol = col + i * direction[1];
//             if (!isInBoard(newRow, newCol)) {
//               break;
//             }
//             if (board[newRow][newCol] != null) {
//               if (board[newRow][newCol]!.isWhite != piece.isWhite) {
//                 candidateMoves.add([newRow, newCol]); //capture
//               }
//               break; //blocked
//             }
//             candidateMoves.add([newRow, newCol]);
//             i++;
//           }
//         }
//         break;
//       case ChessPieceType.king:
//         // all eight directions
//         var directions = [
//           [-1, 0], //up
//           [1, 0], // down
//           [0, -1], //left
//           [0, 1], //right
//           [-1, -1], //up left
//           [-1, 1], //up right
//           [1, -1], // down left
//           [1, 1], // down right
//         ];
//         for (var direction in directions) {
//           var newRow = row + direction[0];
//           var newCol = col + direction[1];
//           if (!isInBoard(newRow, newCol)) {
//             continue;
//           }
//           if (board[newRow][newCol] != null) {
//             if (board[newRow][newCol]!.isWhite != piece.isWhite) {
//               candidateMoves.add([newRow, newCol]); //capture
//             }
//             continue; // blocked
//           }
//           candidateMoves.add([newRow, newCol]);
//         }
//         notifyListeners();
//         break;
//       default:
//         notifyListeners();
//     }
//     return candidateMoves;
//   }
//
//   // CALCULATE REAL VALID MOVES
//   List<List<int>> calculateRealValidMoves(
//     int row,
//     int col,
//     ChessPiece? piece,
//     bool checkSimulation,
//   ) {
//     List<List<int>> realValidMoves = [];
//     List<List<int>> candidateMoves = calculateRawValidMoves(row, col, piece);
//
//     // after generating all candidates moves, filter out any that would result in a check
//     if (checkSimulation) {
//       for (var move in candidateMoves) {
//         int endRow = move[0];
//         int endCol = move[1];
//         //this will simulate the future move to see if it's safe
//         if (simulatedMoveIsSafe(piece!, row, col, endRow, endCol)) {
//           realValidMoves.add(move);
//         }
//       }
//     } else {
//       realValidMoves = candidateMoves;
//     }
//     notifyListeners();
//     return realValidMoves;
//   }
//
//   // MOVE PIECE
//
//   Future<void> movePiece(int newRow, int newCol, context) async {
//     try {
//       // if the new spot has an enemy piece
//
//       // Computer makes move after player
//       if (selectedGameType == 2 && !isWhiteTurn) {
//         await computerOpponent?.makeMove();
//       }
//
//       if (board[newRow][newCol] != null) {
//         // add the capture piece to the appropriate list
//         var capturedPiece = board[newRow][newCol];
//         if (capturedPiece!.isWhite) {
//           whitePiecesTaken.add(capturedPiece);
//         } else {
//           blackPiecesTaken.add(capturedPiece);
//         }
//       }
//       //check if the piece being moved in a king
//       if (selectedPiece!.type == ChessPieceType.king) {
//         // update the appropriate king pos
//         if (selectedPiece!.isWhite) {
//           whiteKingPosition = [newRow, newCol];
//         } else {
//           blackKingPosition = [newRow, newCol];
//         }
//       }
//
//       // move the piece and clear the old spot
//       board[newRow][newCol] = selectedPiece;
//       board[selectedRow][selectedCol] = null;
//
//       // see if any kings are under attack
//       if (isKingInCheck(!isWhiteTurn)) {
//         checkStatus = true;
//       } else {
//         checkStatus = false;
//       }
//
//       // clear selection
//       selectedPiece = null;
//       selectedRow = -1;
//       selectedCol = -1;
//       validMoves = [];
//
//       // check if it's Checkmate
//       if (isCheckMate(!isWhiteTurn)) {
//         final userId = await UserViewModel().getUser();
//         String winnerName = isWhiteTurn ? "White" : "Black";
//         final winnerId =
//             _liveGameData!['playerData'].firstWhere(
//               (e) => e['isWhite'] == isWhiteTurn,
//             )['userId'];
//         final looserId =
//             _liveGameData!['playerData'].firstWhere(
//               (e) => e['isWhite'] != isWhiteTurn,
//             )['userId'];
//         final winnerData = {
//           'id': winnerId,
//           'name': await getUserName(winnerId),
//           'status': 'Win',
//         };
//         final looserData = {
//           'id': looserId,
//           'name': await getUserName(looserId),
//           'status': 'Loss',
//         };
//         if (winnerId == userId) {
//           winnerUpdate(gameRoomId!, winnerId, isWhiteTurn);
//           addGameToHistory(context, selectedGameType!, winnerData, looserData);
//         } else {}
//
//         // Update winner and loser IDs in Firebase
//         await FirebaseFirestore.instance
//             .collection('games')
//             .doc(gameRoomId!)
//             .update({'winnerId': winnerId, 'loserId': looserId});
//
//         showDialog(
//           context: context,
//           builder:
//               (context) => AlertDialog(
//                 backgroundColor: Colors.transparent,
//                 title: const Text(
//                   textAlign: TextAlign.center,
//                   "CHECK MATE!",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 content: Container(
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [ChessColor.blue, ChessColor.buttonColor],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Image(
//                         image: AssetImage(Assets.assetsCheckmate),
//                         height: 100,
//                       ), // Adjust height here
//                       const SizedBox(height: 8),
//                       const Image(
//                         image: AssetImage("assets/winner.gif"),
//                         height: 60,
//                         fit: BoxFit.contain,
//                       ),
//                       const SizedBox(height: 12),
//                       Text(
//                         "$winnerName Wins!",
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                     ],
//                   ),
//                 ),
//                 actions: [
//                   GestureDetector(
//                     onTap: () {
//                       if (selectedGameType == 1) {
//                         Navigator.pushReplacementNamed(
//                           context,
//                           RoutesName.dashBoardScreen,
//                         );
//                       } else {
//                         resetGame();
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [ChessColor.blue, ChessColor.buttonColor],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(15),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.1),
//                             spreadRadius: 1,
//                             blurRadius: 3,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: const Text(
//                         "Play Again",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//         );
//       }
//
//       // change turns
//       updatePlayerTurnFrom();
//
//       // Send updated board state to Firebase for online games
//       if (selectedGameType == 1 || selectedGameType == 3) {
//         final userId = await UserViewModel().getUser();
//         if (userId != null) {
//           await sendBoardToFirebase(board, userId);
//         }
//       }
//     } catch (e) {
//       debugPrint("Error in movePiece: $e");
//     }
//   }
//
//   //IS KING IN CHECK?
//   bool isKingInCheck(bool isWhiteKing) {
//     // Get the position of the king
//     List<int> kingPosition =
//         isWhiteKing ? whiteKingPosition : blackKingPosition;
//     // check if any enemy piece can attack the king
//     for (int i = 0; i < 8; i++) {
//       for (int j = 0; j < 8; j++) {
//         // Skip empty squares and piece of the same color as the king
//         if (board[i][j] == null || board[i][j]!.isWhite == isWhiteKing) {
//           continue;
//         }
//         List<List<int>> pieceValidMoves = calculateRealValidMoves(
//           i,
//           j,
//           board[i][j],
//           false,
//         );
//
//         // check if the king's position is in this piece's valid moves
//         if (pieceValidMoves.any(
//           (move) => move[0] == kingPosition[0] && move[1] == kingPosition[1],
//         )) {
//           return true;
//         }
//       }
//     }
//     notifyListeners();
//     return false;
//   }
//
//   // SIMULATE A FUTURE MOVE TO SEE IF IT'S SAFE (DOESN'T PUT YOUR OWN KING UNDER ATTACK!)
//   bool simulatedMoveIsSafe(
//     ChessPiece piece,
//     int startRow,
//     int startCol,
//     int endRow,
//     int endCol,
//   ) {
//     // save the current board state
//     ChessPiece? originalDestinationPiece = board[endRow][endCol];
//
//     //if the piece is the king ,save it's current position and update to the new
//
//     List<int>? originalKingPosition;
//     if (piece.type == ChessPieceType.king) {
//       originalKingPosition =
//           piece.isWhite ? whiteKingPosition : blackKingPosition;
//
//       // update the king position
//       if (piece.isWhite) {
//         whiteKingPosition = [endRow, endCol];
//       } else {
//         blackKingPosition = [endRow, endCol];
//       }
//     }
//     //simulate the move
//     board[endRow][endCol] = piece;
//     board[startRow][startCol] = null;
//
//     //check if our own king is under attack
//     bool kingInCheck = isKingInCheck(piece.isWhite);
//
//     //restore board to original state
//     board[startRow][startCol] = piece;
//     board[endRow][endCol] = originalDestinationPiece;
//
//     // if the piece was the king , restore it original position
//     if (piece.type == ChessPieceType.king) {
//       if (piece.isWhite) {
//         whiteKingPosition = originalKingPosition!;
//       } else {
//         blackKingPosition = originalKingPosition!;
//       }
//     }
//     notifyListeners();
//     // if king is in check = true,means it's not a safe move.safe move = false
//     return !kingInCheck;
//   }
//
//   // IS IT CHECK MATE
//   bool isCheckMate(bool isWhiteKing) {
//     // if the king is not in check, then it's  not checkmate
//     if (!isKingInCheck(isWhiteKing)) {
//       return false;
//     }
//     //if there is at least one legal move for any of the player's piece, then it's not checkmate
//     for (int i = 0; i < 8; i++) {
//       for (int j = 0; j < 8; j++) {
//         // skip empty squares and pieces of the other color
//         if (board[i][j] == null || board[i][j]!.isWhite != isWhiteKing) {
//           continue;
//         }
//         List<List<int>> pieceValidMoves = calculateRealValidMoves(
//           i,
//           j,
//           board[i][j],
//           true,
//         );
//
//         // if this piece has any valid moves , then it's not checkmate
//         if (pieceValidMoves.isNotEmpty) {
//           return false;
//         }
//       }
//     }
//     notifyListeners();
//     // if none of the above conditions are met, then there are no legal moves left to make
//     //it's check mate!
//     return true;
//   }
//
//   // RESET TO NEW GAME
//   void resetGame() {
//     initializeBoard(context);
//     checkStatus = false;
//     whitePiecesTaken.clear();
//     blackPiecesTaken.clear();
//     whiteKingPosition = [7, 4];
//     blackKingPosition = [0, 4];
//     validMoves = [];
//     notifyListeners();
//   }
//
//   // Reset winner popup flag - call this when starting a new game
//   void resetWinnerPopupFlag() {
//     // This will be called from the screen to reset the popup flag
//     notifyListeners();
//   }
//
//   // Clean up game resources
//   void dispose() {
//     // Handle player disconnection when disposing
//     if (_gameRoomId != null) {
//       UserViewModel().getUser().then((userId) {
//         if (userId != null) {
//           handlePlayerDisconnection(_gameRoomId!, userId.toString());
//         }
//       });
//     }
//
//     // Clear any listeners or subscriptions
//     _isLoading = false;
//     _gameRoomId = null;
//     _liveGameData = null;
//     selectedPiece = null;
//     selectedRow = -1;
//     selectedCol = -1;
//     validMoves.clear();
//     whitePiecesTaken.clear();
//     blackPiecesTaken.clear();
//     _timer?.cancel();
//     progress.dispose();
//
//     notifyListeners();
//   }
//
//   /// Start periodic cleanup of abandoned rooms
//   void startPeriodicCleanup() {
//     Timer.periodic(Duration(minutes: 2), (timer) async {
//       await _cleanupAbandonedRooms();
//     });
//   }
//
//   // Debug method to print current board state
//   void debugPrintBoard() {
//     debugPrint("Current Board State:");
//     for (int row = 0; row < 8; row++) {
//       String rowStr = "";
//       for (int col = 0; col < 8; col++) {
//         if (board[row][col] == null) {
//           rowStr += ".";
//         } else {
//           String piece =
//               board[row][col]!.type.toString().split('.').last[0].toUpperCase();
//           rowStr += board[row][col]!.isWhite ? piece : piece.toLowerCase();
//         }
//         rowStr += " ";
//       }
//       debugPrint("Row $row: $rowStr");
//     }
//     debugPrint("White King Position: $whiteKingPosition");
//     debugPrint("Black King Position: $blackKingPosition");
//     debugPrint("Is White Turn: $isWhiteTurn");
//   }
//
//   // Debug method to print selection state
//   void debugPrintSelection() {
//     debugPrint("Selection State:");
//     debugPrint("Selected Piece: ${selectedPiece?.type}");
//     debugPrint("Selected Position: ($selectedRow, $selectedCol)");
//     debugPrint("Valid Moves Count: ${validMoves.length}");
//     debugPrint("Is White Turn: $isWhiteTurn");
//   }
//
//   // Method to handle connection issues
//   void handleConnectionIssue(BuildContext context) {
//     debugPrint("Connection issue detected");
//     // You can show a dialog or notification to the user
//     Utils.show(
//       "Connection issue detected. Please check your internet connection.",
//       context,
//     );
//   }
//
//   // Method to validate game state
//   bool validateGameState() {
//     try {
//       if (_liveGameData == null) {
//         debugPrint("Game data is null");
//         return false;
//       }
//
//       if (_gameRoomId == null) {
//         debugPrint("Game room ID is null");
//         return false;
//       }
//
//       if (board.isEmpty) {
//         debugPrint("Board is empty");
//         return false;
//       }
//
//       return true;
//     } catch (e) {
//       debugPrint("Error validating game state: $e");
//       return false;
//     }
//   }
//
//   // Execute move received from Firebase (other player's move)
//   void executeMoveFromFirebase(
//     int fromRow,
//     int fromCol,
//     int toRow,
//     int toCol,
//     BuildContext context,
//   ) async {
//     debugPrint(
//       "Executing move from Firebase: ($fromRow, $fromCol) to ($toRow, $toCol)",
//     );
//     // Execute the move that was made by the other player
//     if (board[fromRow][fromCol] != null) {
//       // Move the piece from fromRow,fromCol to toRow,toCol
//       ChessPiece? piece = board[fromRow][fromCol];
//
//       // Check if there's a piece at the destination (capture)
//       ChessPiece? capturedPiece = board[toRow][toCol];
//
//       // Move the piece
//       board[toRow][toCol] = piece;
//       board[fromRow][fromCol] = null;
//
//       // Handle captured pieces
//       if (capturedPiece != null) {
//         if (capturedPiece.isWhite) {
//           whitePiecesTaken.add(capturedPiece);
//         } else {
//           blackPiecesTaken.add(capturedPiece);
//         }
//       }
//
//       // Update king positions if the moved piece is a king
//       if (piece!.type == ChessPieceType.king) {
//         if (piece.isWhite) {
//           whiteKingPosition = [toRow, toCol];
//         } else {
//           blackKingPosition = [toRow, toCol];
//         }
//       }
//
//       // Check for check status
//       if (isKingInCheck(!isWhiteTurn)) {
//         checkStatus = true;
//       } else {
//         checkStatus = false;
//       }
//
//       // Clear any selected piece
//       selectedPiece = null;
//       selectedRow = -1;
//       selectedCol = -1;
//       validMoves = [];
//
//       notifyListeners();
//     }
//   }
//
//   // Update board state from Firebase data
//   void updateBoardFromFirebase(
//     List<dynamic> boardData, {
//     List<dynamic>? whiteCapturedData,
//     List<dynamic>? blackCapturedData,
//   }) {
//     debugPrint("Updating board from Firebase with ${boardData.length} pieces");
//     // Clear the current board
//     for (int row = 0; row < 8; row++) {
//       for (int col = 0; col < 8; col++) {
//         board[row][col] = null;
//       }
//     }
//
//     // Clear captured pieces lists when updating from Firebase
//     whitePiecesTaken.clear();
//     blackPiecesTaken.clear();
//
//     // Update board with data from Firebase
//     for (var pieceData in boardData) {
//       int row = pieceData['row'];
//       int col = pieceData['col'];
//       String type = pieceData['type'];
//       bool isWhite = pieceData['isWhite'];
//       String imagePath = pieceData['imagePath'];
//
//       ChessPieceType pieceType;
//       switch (type) {
//         case 'pawn':
//           pieceType = ChessPieceType.pawn;
//           break;
//         case 'rook':
//           pieceType = ChessPieceType.rook;
//           break;
//         case 'knight':
//           pieceType = ChessPieceType.knight;
//           break;
//         case 'bishop':
//           pieceType = ChessPieceType.bishop;
//           break;
//         case 'queen':
//           pieceType = ChessPieceType.queen;
//           break;
//         case 'king':
//           pieceType = ChessPieceType.king;
//           break;
//         default:
//           pieceType = ChessPieceType.pawn;
//       }
//
//       board[row][col] = ChessPiece(
//         type: pieceType,
//         isWhite: isWhite,
//         imagePath: imagePath,
//       );
//
//       // Update king positions
//       if (pieceType == ChessPieceType.king) {
//         if (isWhite) {
//           whiteKingPosition = [row, col];
//         } else {
//           blackKingPosition = [row, col];
//         }
//       }
//     }
//
//     // Update captured pieces from Firebase data
//     if (whiteCapturedData != null) {
//       for (var pieceData in whiteCapturedData) {
//         String type = pieceData['type'];
//         bool isWhite = pieceData['isWhite'];
//         String imagePath = pieceData['imagePath'];
//
//         ChessPieceType pieceType;
//         switch (type) {
//           case 'pawn':
//             pieceType = ChessPieceType.pawn;
//             break;
//           case 'rook':
//             pieceType = ChessPieceType.rook;
//             break;
//           case 'knight':
//             pieceType = ChessPieceType.knight;
//             break;
//           case 'bishop':
//             pieceType = ChessPieceType.bishop;
//             break;
//           case 'queen':
//             pieceType = ChessPieceType.queen;
//             break;
//           case 'king':
//             pieceType = ChessPieceType.king;
//             break;
//           default:
//             pieceType = ChessPieceType.pawn;
//         }
//
//         whitePiecesTaken.add(
//           ChessPiece(type: pieceType, isWhite: isWhite, imagePath: imagePath),
//         );
//       }
//     }
//
//     if (blackCapturedData != null) {
//       for (var pieceData in blackCapturedData) {
//         String type = pieceData['type'];
//         bool isWhite = pieceData['isWhite'];
//         String imagePath = pieceData['imagePath'];
//
//         ChessPieceType pieceType;
//         switch (type) {
//           case 'pawn':
//             pieceType = ChessPieceType.pawn;
//             break;
//           case 'rook':
//             pieceType = ChessPieceType.rook;
//             break;
//           case 'knight':
//             pieceType = ChessPieceType.knight;
//             break;
//           case 'bishop':
//             pieceType = ChessPieceType.bishop;
//             break;
//           case 'queen':
//             pieceType = ChessPieceType.queen;
//             break;
//           case 'king':
//             pieceType = ChessPieceType.king;
//             break;
//           default:
//             pieceType = ChessPieceType.pawn;
//         }
//
//         blackPiecesTaken.add(
//           ChessPiece(type: pieceType, isWhite: isWhite, imagePath: imagePath),
//         );
//       }
//     }
//
//     debugPrint("Board updated from Firebase successfully");
//     notifyListeners();
//   }
//
//   Future<void> setBoardCase(int row, int col, BuildContext context) async {
//     try {
//       final userId = await UserViewModel().getUser();
//       debugPrint("Turn Player ID: ${liveGameData?["turnPlayerId"]}");
//       debugPrint("User ID: $userId");
//       debugPrint("Selected Game Type: $selectedGameType");
//       debugPrint("Is White Turn: $isWhiteTurn");
//       debugPrint("Selected Piece: ${selectedPiece?.type}");
//       debugPrint("Valid Moves Count: ${validMoves.length}");
//
//       // Debug selection state
//       debugPrintSelection();
//
//       if (selectedGameType == 1 || selectedGameType == 3) {
//         // For game type 1 (Online game) and 3 (Play with Friend)
//         debugPrint("Multiplayer game move");
//         if (liveGameData?["turnPlayerId"].toString() == userId.toString()) {
//           debugPrint("Valid move initiated");
//           if (userId != null) {
//             // First, try to select a piece if none is selected
//             if (selectedPiece == null && board[row][col] != null) {
//               // Check if this piece belongs to the current player
//               if (board[row][col]!.isWhite == isWhiteTurn) {
//                 pieceSelected(row, col, context);
//               }
//             }
//             // If a piece is selected and this is a valid move, make the move
//             else if (selectedPiece != null &&
//                 validMoves.any((move) => move[0] == row && move[1] == col)) {
//               // Send move to Firebase before making the move
//               await sendToFirebase(row, col, userId);
//               // Make the move
//               await movePiece(row, col, context);
//               debugPrint('Move and board updated successfully.');
//             }
//             // If clicking on the same piece, deselect it
//             else if (selectedPiece != null &&
//                 selectedRow == row &&
//                 selectedCol == col) {
//               selectedPiece = null;
//               selectedRow = -1;
//               selectedCol = -1;
//               validMoves = [];
//             }
//             // If clicking on a different piece of the same color, select that piece instead
//             else if (selectedPiece != null &&
//                 board[row][col] != null &&
//                 board[row][col]!.isWhite == isWhiteTurn) {
//               pieceSelected(row, col, context);
//             }
//             // If clicking on an empty square or enemy piece, clear selection
//             else if (selectedPiece != null &&
//                 (board[row][col] == null ||
//                     board[row][col]!.isWhite != isWhiteTurn)) {
//               selectedPiece = null;
//               selectedRow = -1;
//               selectedCol = -1;
//               validMoves = [];
//             }
//           }
//         } else {
//           debugPrint('Not your turn!');
//         }
//       } else if (selectedGameType == 2) {
//         // For game type 2 (Play with Computer)
//         if (isWhiteTurn) {
//           // Only allow player to move when it's their turn
//           debugPrint("Player move against computer");
//           pieceSelected(row, col, context);
//           // Computer will make move after player
//           if (!isWhiteTurn) {
//             await Future.delayed(Duration(milliseconds: 500));
//             computerOpponent?.makeMove();
//           }
//         } else {
//           debugPrint('Not your turn! Computer is thinking...');
//         }
//       } else {
//         // For other game types (Offline games)
//         debugPrint("Offline game move");
//         pieceSelected(row, col, context);
//       }
//       notifyListeners();
//     } catch (e) {
//       debugPrint("Error in setBoardCase: $e");
//     }
//   }
// }
//
// class ChessAI {
//   final bool isWhite;
//   final GameController gameController;
//
//   ChessAI({required this.isWhite, required this.gameController});
//
//   Future<void> makeMove() async {
//     if (!gameController.isWhiteTurn && gameController.selectedGameType == 2) {
//       await Future.delayed(Duration(milliseconds: 500)); // Thinking delay
//
//       // Find all computer pieces
//       List<Map<String, dynamic>> computerPieces = [];
//       for (int row = 0; row < 8; row++) {
//         for (int col = 0; col < 8; col++) {
//           if (gameController.board[row][col] != null &&
//               gameController.board[row][col]!.isWhite == isWhite) {
//             computerPieces.add({
//               'row': row,
//               'col': col,
//               'piece': gameController.board[row][col],
//             });
//           }
//         }
//       }
//
//       // Try to find a valid move
//       computerPieces.shuffle();
//       for (var pieceData in computerPieces) {
//         var validMoves = gameController.calculateRealValidMoves(
//           pieceData['row'],
//           pieceData['col'],
//           pieceData['piece'],
//           true,
//         );
//
//         if (validMoves.isNotEmpty) {
//           var move = validMoves[Random().nextInt(validMoves.length)];
//           gameController.pieceSelected(
//             pieceData['row'],
//             pieceData['col'],
//             gameController.context!,
//           );
//           await gameController.movePiece(
//             move[0],
//             move[1],
//             gameController.context!,
//           );
//           return;
//         }
//       }
//     }
//   }
// }
//
// class ChessBoardModel {
//   final String title;
//   final String subtitle;
//   final int gameType;
//   final String image;
//
//   ChessBoardModel({
//     required this.title,
//     required this.subtitle,
//     required this.gameType,
//     required this.image,
//   });
// }
