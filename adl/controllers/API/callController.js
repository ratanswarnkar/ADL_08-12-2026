import { VoiceCallService } from "../../models/callModel.js";

import db from "../../config/db.js";
import {getUserById} from "../../models/usersModel.js";
import { sendFriendRequest } from "../../models/friendModel.js";
 
const matchingUsers = new Map(); 

export const requestVoiceMatch = async (socket, data) => {
  try {
    const { filter_type, location, gender } = data;
    const user_id = socket.userId;
     const isInActiveCall = await VoiceCallService.isUserInActiveCall(user_id);
    if (isInActiveCall) {
      return socket.emit("voice_match:error", { message: "You are already in an active call" });
    }

    // Check if user is already in matching pool
    if (matchingUsers.has(user_id)) { 
      return socket.emit("voice_match:error", { message: "Already looking for a match" });
    }

    // Create call request in database
    const callRequest = await VoiceCallService.createCallRequest({
      user_id,
      filter_type,
      location: null, // Always null for now
      gender
    });

    // Get user profile for matching
    const userProfile = await getUserById(user_id);

    // Add user to matching pool
    matchingUsers.set(user_id, {
      socketId: socket.id,
      filterType: filter_type,
      location: null,
      gender: userProfile.gender,
      timestamp: new Date(),
      userProfile: userProfile
    });

 
    // Try to find a match from existing pool
    const match = findCompatibleMatch(user_id, filter_type, userProfile.gender);

    if (match) {
       await createAndNotifyMatch(socket, user_id, match.userId, filter_type);
    } else {
       socket.emit("voice_match:waiting", { message: "Looking for a match..." });

      // Set timeout for matching (30 seconds)
      setTimeout(() => {
        if (matchingUsers.has(user_id)) {
           matchingUsers.delete(user_id);
          socket.emit("voice_match:timeout", { user_id });
        }
      }, 60000);
    }
   } catch (error) {
    console.error("Voice match request error:", error);
    socket.emit("voice_match:error", { message: "Failed to process match request" });
  }
};

// Helper function to find compatible match
function findCompatibleMatch(userId, filterType, userGender) {
  for (const [otherUserId, otherUserData] of matchingUsers.entries()) {
     if (otherUserId === userId) continue;

    // Check gender compatibility
    if (isGenderCompatible(filterType, userGender, otherUserData.filterType, otherUserData.gender)) {
      return {
        userId: otherUserId,
        socketId: otherUserData.socketId,
        userProfile: otherUserData.userProfile
      };
    }
  }
  return null;
}
 
function isGenderCompatible(user1Filter, user1Gender, user2Filter, user2Gender) {
 
  const user1Compatible = checkGenderPreference(user1Filter, user2Gender);
  const user2Compatible = checkGenderPreference(user2Filter, user1Gender);
  return user1Compatible && user2Compatible;
}

function checkGenderPreference(filterType, targetGender) {
  if (filterType === 'all') return true;
  if (filterType === 'male' && targetGender === 'male') return true;
  if (filterType === 'female' && targetGender === 'female') return true;
  return false;
}

// Create match and notify both users
async function createAndNotifyMatch(socket, user1Id, user2Id, filterType) {
  try {
    // Create matched call in database
    const matchedCall = await VoiceCallService.createMatchedCall({
      user1_id: user1Id,
      user2_id: user2Id,
      filter_type: filterType
    });
     // Get user data from matching pool
    const user1Data = matchingUsers.get(user1Id);
    const user2Data = matchingUsers.get(user2Id);
     const matchData1 = {
      call_id: matchedCall.call_id,
      user1_id: user1Id,
      user2_id: user2Id,
      status: 'connected',
      filter_type: filterType,
      user1_profile: {
        id: user1Data.userProfile.id,
        name: user1Data.userProfile.name,
        avatar_url: user1Data.userProfile.avatar_url
      },
      user2_profile: {
        id: user2Data.userProfile.id,
        name: user2Data.userProfile.name,
        avatar_url: user2Data.userProfile.avatar_url
      },
      created_at: matchedCall.created_at
    };
     const matchData2 = {
      call_id: matchedCall.call_id,
      user1_id: user2Id,
      user2_id: user1Id,
      status: 'connected',
      filter_type: filterType,
      user1_profile: {
        id: user2Data.userProfile.id,
        name: user2Data.userProfile.name,
        avatar_url: user2Data.userProfile.avatar_url
      },
      user2_profile: {
        id: user1Data.userProfile.id,
        name: user1Data.userProfile.name,
        avatar_url: user1Data.userProfile.avatar_url
      },
      created_at: matchedCall.created_at
    };
     socket.emit("voice_match:found", matchData1);
    socket.to(user2Data.socketId).emit("voice_match:found", matchData2);

    // Remove both from matching pool
    matchingUsers.delete(user1Id);
    matchingUsers.delete(user2Id);
    await sendFriendRequest(user1Id, user2Id);
    await sendFriendRequest(user2Id, user1Id);
 
  } catch (error) {
    console.error("Error creating match:", error);
  }
}

export const cancelVoiceMatch = async (socket, data) => {
  try {
    const user_id = socket.userId;
 
    // Remove from matching pool
      matchingUsers.delete(user_id);
     await VoiceCallService.endPendingRequest(user_id);
     socket.emit("voice_match:cancelled", { user_id });
  } catch (error) {
    console.error("Cancel voice match error:", error);
    socket.emit("voice_match:error", { message: "Failed to cancel match" });
  }
};

export const acceptVoiceCall = async (socket, data) => {
  try {
    const { call_id } = data;
    // Update call status
    await VoiceCallService.updateCallStatus({ call_id, status: "connected" });
    
    socket.emit("voice_match:connected", { call_id });
    socket.broadcast.emit("voice_match:connected", { call_id });
    // -------- START 3 MINUTES TIMER (180 SECONDS) --------
    let remainingTime = 30; // 3 minutes

    const timerInterval = setInterval(async () => {
      remainingTime--;
       socket.emit("voice_match:timer", { call_id, remainingTime });
      socket.broadcast.emit("voice_match:timer", { call_id, remainingTime });
       if (remainingTime <= 0) {
        clearInterval(timerInterval);
         await VoiceCallService.updateCallStatus({ call_id, status: "ended" });

        socket.emit("voice_match:ended", { call_id });
        socket.broadcast.emit("voice_match:ended", { call_id });
      }

    }, 1000);  
    global.callTimers = global.callTimers || {};
    global.callTimers[call_id] = timerInterval;

  } catch (error) {
    console.error("Accept voice call error:", error);
    socket.emit("voice_match:error", { message: "Failed to accept call" });
  }
};

 
export const endVoiceCall = async (socket, data) => {
  try {
    const { call_id, opponent_user_id, reason } = data;
    const user_id = socket.userId;
    
    await VoiceCallService.endConnectedCalls(user_id, opponent_user_id);
    const endData = {
      call_id,
      ended_by_user_id: user_id,
      opponent_user_id: opponent_user_id,
      reason: reason || "Call ended"
    };
    socket.emit("voice_match:ended", endData);
    socket.broadcast.emit("voice_match:ended", endData);
   } catch (error) {
    console.error("End voice call error:", error);
    socket.emit("voice_match:error", { message: "Failed to end call" });
  }
};

export const handleVoiceCallDisconnect = (socket) => {
  const user_id = socket.userId;
  if (user_id && matchingUsers.has(user_id)) {
     matchingUsers.delete(user_id);
  }
};

export const cleanupOldCallRequests = async () => {
  try {
    const beforeCount = matchingUsers.size;
    const fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000);

    for (const [userId, userData] of matchingUsers.entries()) {
      if (userData.timestamp < fiveMinutesAgo) {
        matchingUsers.delete(userId);
      }
    }

    const removedCount = beforeCount - matchingUsers.size;
    if (removedCount > 0) {
     }

    await VoiceCallService.cleanupOldRequests();
  } catch (error) {
    console.error("Cleanup error:", error);
  }
};

export const updateProfileRevealStatus = async (socket, data) => {
  try {
    const { user_id, status } = data; 
    const response = {
      user_id,
      status
    };
     socket.emit("voice_match:profile_status_updated", response);
  } catch (error) {
    console.error("Profile reveal status update error:", error);
    socket.emit("voice_match:error", { message: "Failed to update reveal status" });
  }
};


// Debug endpoint to see matching pool
export const getMatchingUsers = (req, res) => {
  const users = Array.from(matchingUsers.entries()).map(([userId, data]) => ({
    userId,
    filterType: data.filterType,
    gender: data.gender,
    timestamp: data.timestamp
  }));
  res.json({
    status: true,
    matchingUsers: users,
    count: users.length
  });
};
