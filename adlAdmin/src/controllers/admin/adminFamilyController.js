import FamilyModel from "../../models/admin/FamilyModel.js";
import FamilyRulesModel from "../../models/admin/FamilyRules.js";

export async function getFamilyListAdmin(req, res) {

  try {

    const page = parseInt(req.query.page) || 1;
    const limit = 20;
    const offset = (page - 1) * limit;

    const search = req.query.search || "";
    const status = req.query.status || "";

    const families = await FamilyModel.getFamilyList({
      search,
      status,
      limit,
      offset
    });

    const total = await FamilyModel.countFamilies({
      search,
      status
    });

    res.render("admin/family/list", {
      families,
      query: req.query,
      pagination: {
        page,
        limit,
        total
      }
    });

  } catch (error) {

    console.error(error);

    res.status(500).send("Server Error");

  }

}
export async function updateFamilyStatusAdmin(req, res) {

  try {

    const { id, status } = req.body;

    const newStatus = status == 1 ? "active" : "banned";

    await FamilyModel.updateFamilyStatus(id, newStatus);

    res.json({
      success: true
    });

  } catch (error) {

    console.error(error);

    res.json({
      success: false
    });

  }

}
export async function deleteFamilyAdmin(req, res) {

  try {

    const { id } = req.body;

    await FamilyModel.deleteFamily(id);

    res.json({
      success: true
    });

  } catch (error) {

    console.error(error);

    res.json({
      success: false
    });

  }

}
export async function getFamilyDetailsAdmin(req, res) {

  try {

    const { id } = req.params;

    const family = await FamilyModel.getFamilyById(id);

    const members = await FamilyModel.getFamilyMembers(id);

    res.render("admin/family/details", {
      family,
      members
    });

  } catch (error) {

    console.error(error);

    res.status(500).send("Server Error");

  }

}
export async function getFamilyLevelsAdmin(req, res) {
  try {
    const levels = await FamilyModel.getAllLevels();
    console.log(levels);
    res.render("admin/family/levels", {
      levels
    });
  } catch (error) {
    console.error(error);
    res.status(500).send("Server Error");

  }

}
export async function createFamilyLevelAdmin(req, res) {
  try {
    await FamilyModel.createLevel(req.body);
    res.json({
      success: true
    });
  } catch (error) {

    console.error(error);
    res.json({
      success: false
    });


  }

}
export async function updateFamilyLevelAdmin(req, res) {

  try {
    await FamilyModel.updateLevel(req.body);
       res.json({
          success: true
        });

  } catch (error) {

    console.error(error);
    res.json({
      success: false
    });


  }

}
export async function deleteFamilyLevelAdmin(req, res) {

  try {

    const { id } = req.body;

    await FamilyModel.deleteLevel(id);
    res.json({
      success: true
    });

  } catch (error) {

    console.error(error);
     res.json({
      success: false
    });

  }

}
export async function getFamilyExpLogsAdmin(req,res){

  try{

    const page = parseInt(req.query.page) || 1;
    const limit = 20;
    const offset = (page-1)*limit;

    const logs = await FamilyModel.getExpLogs(limit,offset);
    const total = await FamilyModel.countLogs();

    res.render("admin/family/family_exp_logs",{
      logs,
      pagination:{
        page,
        limit,
        total
      }
    });

  }catch(error){

    console.error(error);
    res.status(500).send("Server Error");

  }

}
export async function getFamilyRulesAdmin(req,res){

  try{

    const page = parseInt(req.query.page) || 1;
    const limit = 20;
    const offset = (page-1)*limit;

    const rules = await FamilyRulesModel.getAll();
    

    res.render("admin/family/familyrules",{
      rules,
      pagination:{
        page,
        limit
      }
    });

  }catch(error){

    console.error(error);
    res.status(500).send("Server Error");

  }

}
export async function editFamilyRules(req, res) {
  const rule = await FamilyRulesModel.getById(req.params.id);

  res.render("admin/family/edit_family_rule", { rule });
}
export async function addFamilyRules(req, res) {
  res.render("admin/family/add_family_rule");
}
export async function updateFamilyRulesAdmin(req, res) {

  try {

    const { id } = req.params;

    // 🔹 Basic validation
    if (!id) {
      return res.json({
        success: false,
        message: "Rule ID missing"
      });
    }
    let description = req.body.description || "";
     const data = {
      title: req.body.title,
      description: description,
      sort_order: req.body.sort_order || 0
    };

    // 🔹 Call Model
    await FamilyRulesModel.updateRule(id, data);

    return res.redirect('/admin/family-rules');

    

  } catch (error) {

    console.error(error);

    return res.json({
      success: false,
      message: "Error updating rule"
    });

  }

}
export async function createFamilyRulesAdmin(req, res) {

  try {

    const data = {
      title: req.body.title,
      description: req.body.description,
      sort_order: req.body.sort_order || 0
    };

    await FamilyRulesModel.create(data);

    return res.redirect('/admin/family-rules');

  } catch (error) {

    console.error(error);

    return res.json({
      success: false
    });

  }

}
export async function deleteFamilyRuleAdmin(req, res) {

  try {

    const { id } = req.params;

    // 🔹 Validation
    if (!id) {
      return res.json({
        success: false,
        message: "Rule ID missing"
      });
    }

    // 🔹 Delete from DB
    await FamilyRulesModel.delete(id);

    return res.json({
      success: true,
      message: "Rule deleted successfully"
    });

  } catch (error) {

    console.error(error);

    return res.json({
      success: false,
      message: "Error deleting rule"
    });

  }

}