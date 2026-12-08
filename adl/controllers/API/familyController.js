import Family from "../../models/familyModel.js";
import { deductDiamonds, deductgolds,getWalletByUser } from "../../models/UserWalletModel.js";
import { insertDiamondTransaction,insertDiamondToGoldTransactions ,insertGoldTransaction,getDiamondToGoldHistoryByUserId} from "../../models/DiamondTransactionModel.js";
import FamilyHistory from "../../models/familyHistoryModel.js";
import db from "../../config/db.js";
export const createFamily = async (req, res) => {
  try {
    const { name, logo, description, owner_id, type, family_create_cost } = req.body;

    const existingFamily = await Family.checkFamilyByHead(owner_id);
    if (existingFamily) {
      return res.status(400).json({
        status: false,
        message: "You already created a family"
      });
    }

    const wallet = await getWalletByUser(owner_id);
    const diamonds = wallet?.golds ?? 0;

    if (diamonds < family_create_cost) {
      return res.status(400).json({
        status: false,
        message: "Insufficient Golds"
      });
    }

    const deducted = await deductgolds(owner_id, family_create_cost);
    if (!deducted) {
      return res.status(400).json({
        status: false,
        message: "Wallet update failed"
      });
    }

    // ✅ Generate unique 6-digit family_id
    let family_code;
    let isExists = true;

    while (isExists) {
      family_code = Math.floor(100000 + Math.random() * 900000);
      const [rows] = await db.query(
        "SELECT id FROM families WHERE familyid = ? LIMIT 1",
        [family_code]
      );

      if (rows.length === 0) {
        isExists = false;
      }
    }

    // ✅ Pass family_code in createFamily
    const result = await Family.createFamily(
      name,
      logo,
      description,
      owner_id,
      type,
      family_create_cost,
      family_code // 👈 NEW PARAM
    );

    const role = "owner";
    const status="approved";

    await Family.addFamilyMember(result.insertId, owner_id, role,status);

    await FamilyHistory.addHistory({
      family_id: result.insertId,
      actor_id: owner_id,
      target_id: owner_id,
      action_type: "CREATE_FAMILY"
    });

    await insertGoldTransaction({
      user_id: owner_id,
      type: "debit",
      golds: family_create_cost,
      reason: "Create family",
      reference_id: result.insertId,
      reference_type: "family"
    });

    res.json({
      status: true,
      message: "Family created successfully",
      family_id: result.insertId
    });

  } catch (error) {
    if (error.code === "ER_DUP_ENTRY") {
      return res.status(400).json({
        status: false,
        message: "Family already exists for this user"
      });
    }

    res.status(500).json({
      status: false,
      message: error.message
    });
  }
};
export const updateFamily = async (req, res) => {
//   try {
    const family_id=req.params.family_id;
    const data = {
      family_id: req.params.family_id,
      head_id: req.body.owner_id,
      name: req.body.name,
      logo: req.body.logo,
      description: req.body.description,
      type: req.body.type,
      family_announcement: req.body.family_announcement
    };

    const result = await Family.updateFamily(family_id,data);

    return res.status(200).json({
      status: true,
      message: "Family details update successfully"
    });

//   } catch (error) {

//     return res.status(500).json({
//       status: false,
//       message: error.message
//     });

//   }
};
export const sendGift = async (req, res) => {

  try {

    const { family_id, user_id, gift_id, gift_value } = req.body;

    const exp = gift_value;

    // Add EXP
    await Family.addFamilyExp(family_id, exp);

    // Log gift
    await Family.logGiftExp({
      family_id,
      user_id,
      gift_id,
      gift_value,
      exp_points: exp
    });

    // Get family
    const family = await Family.getFamilyById(family_id);
    const levelData = await Family.getFamilyLevel(family.exp_points);
    if (levelData && levelData.level !== family.level) {

      await Family.updateFamilyLevel(family_id, levelData.level);

    }

    res.json({
      status: true,
      message: "Gift sent & family EXP updated"
    });

  } catch (error) {

    res.status(500).json({ error: error.message });

  }

};
export const addFamilyMember = async (req, res) => {
//   try {
    const { family_id, user_id } = req.body;
    // check if already member
    const exist = await Family.checkMembers(family_id, user_id);
    if (exist) {
      return res.json({
        status: false,
        message: "User already in family"
      });
    } 
    console.log("test msg private");
     await Family.addFamilyMember(family_id, user_id);
    
     await FamilyHistory.addHistory({
          family_id:family_id,
          actor_id: user_id,
          target_id: user_id,
          action_type: "JOIN"
        });
    res.json({
      status: true,
      message: "User added to family successfully"
    });
//   } catch (error) {
//     res.status(500).json({
//       error: error.message
//     });
//   }

};
export const getFamilyListController = async (req, res) => {
  try {

    const limit = parseInt(req.query.limit) || 20;
    const offset = parseInt(req.query.offset) || 0;

    const families = await Family.getFamilyList(limit, offset);

    res.json({
      status: true,
      data: families
    });

  } catch (error) {

    res.status(500).json({
      status: false,
      message: error.message
    });

  }

};
export const quitFamily = async (req, res) => {
  try {
    const { family_id, user_id } = req.body;
    // check if user is member
    const member = await Family.checkMember(family_id, user_id);
   await FamilyHistory.addHistory({
          family_id,
          actor_id: user_id,
          target_id: user_id,
          action_type: "QUIT"
        });
    if (!member) {
      return res.json({
        status: false,
        message: "User is not a member of this family"
      });
    }
    // check if user is owner
    const family = await Family.getFamilyById(family_id);
    if (family.owner_id == user_id) {
      return res.json({
        status: false,
        message: "Family owner cannot quit the family"
      });
    }
    // remove member
    await Family.removeFamilyMember(family_id, user_id);
    res.json({
      status: true,
      message: "Successfully left the family"
    });

  } catch (error) {

    res.status(500).json({
      status: false,
      message: error.message
    });
  }

};
export const getFamilyMembers = async (req, res) => {
  try {
    const { family_id } = req.params;

    // 1️⃣ Accepted Members
    const acceptedMembers = await Family.getMembersByStatus(family_id, "approved");

    // 2️⃣ Pending Members
    const pendingMembers = await Family.getMembersByStatus(family_id, "pending");

    // 3️⃣ Managers (owner + admins)
    const managers = await Family.getManagers(family_id);

    return res.json({
      status: true,
      data: {
        accepted_members: acceptedMembers || [],
        pending_members: pendingMembers || [],
        managers: managers || []
      }
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: error.message
    });
  }
};
export const changeMemberRole = async (req, res) => {
  try {
    const { family_id, user_id, role, action_by } = req.body;
    // ✅ Validate role
    const validRoles = ["member", "admin", "manager"];
    if (!validRoles.includes(role)) {
      return res.json({
        status: false,
        message: "Invalid role"
      });
    }
    // ✅ Check member exists
    const member = await Family.checkMember(family_id, user_id);
    if (!member) {
      return res.json({
        status: false,
        message: "User is not a member of this family"
      });
    }
    // ✅ Check who is performing action (must be owner/admin)
    const actor = await Family.getMemberRole(family_id, action_by);

     

    // ❌ Owner role cannot be changed
    if (member.role === "owner") {
      return res.json({
        status: false,
        message: "Cannot change owner role"
      });
    }

    // ✅ Update role
    await Family.updateMemberRole(family_id, user_id, role);

    return res.json({
      status: true,
      message: "Member role updated successfully"
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: error.message
    });
  }
};
export const removeFamilyMember = async (req, res) => {
  try {
    const { family_id, user_id, action_by } = req.body;

    // ✅ Check member exists
    const member = await Family.checkMembers(family_id, user_id);
    if (!member) {
      return res.json({
        status: false,
        message: "User is not a member of this family"
      });
    }

    // ✅ Get actor role (who is removing)
    const actor = await Family.getMemberRole(family_id, action_by);
    if (!actor || !["owner", "admin"].includes(actor.role)) {
      return res.json({
        status: false,
        message: "Permission denied"
      });
    }
    if (member.role === "owner") {
      return res.json({
        status: false,
        message: "Cannot remove family owner"
      });
    }
    if (actor.role === "admin" && member.role !== "member") {
      return res.json({
        status: false,
        message: "Admin can only remove normal members"
      });
    }
    await Family.removeFamilyMember(family_id, user_id);
    await FamilyHistory.addHistory({
      family_id,
      actor_id: action_by,
      target_id: user_id,
      action_type: "REMOVE_MEMBER"
    });
    return res.json({
      status: true,
      message: "Member removed successfully"
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: error.message
    });
  }
};
export const updateStatusFamilyMember = async (req, res) => {
  try {
    const { family_id, user_id } = req.body;

    // ✅ who is approving (admin / family owner)
    const action_by = req.user?.id || user_id;  

    // ✅ Check member exists
    const member = await Family.checkMembers(family_id, user_id);
    if (!member) {
      return res.json({
        status: false,
        message: "User is not a member of this family"
      });
    }

    // ✅ Update status (approve)
    await Family.updateFamilyMemberStatus(family_id, user_id);

    // ✅ Add history for APPROVE
    await FamilyHistory.addHistory({
      family_id,
      actor_id: action_by,
      target_id: user_id,
      action_type: "APPROVE_MEMBER" // 🔥 changed
    });

    return res.json({
      status: true,
      message: "Member approved successfully"
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: error.message
    });
  }
};
