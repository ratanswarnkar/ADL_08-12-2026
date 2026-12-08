import { getUserProfileService } from "../models/usersModel.js";
import { calculateProfileMatch } from "../utils/profileMatch.js";

export async function getProfileMatchPercent(userId, opponentId) {
  const user = await getUserProfileService(userId);
 
  const opponent = await getUserProfileService(opponentId);

  if (!user || !opponent) {
    throw new Error("User not found");
  }

  const matchPercent = calculateProfileMatch(user, opponent);
  console.log(matchPercent); return false;

  return {
    userId,
    opponentId,
    matchPercent
  };
}
