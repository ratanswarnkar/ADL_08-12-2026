import Medal from "../../models/admin/medal.model.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";


export const medalListPage = async (req, res) => {
  try {
    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const search = req.query.search || "";
    const status = req.query.status || "";

    const result = await Medal.getAll({ search, status, limit, offset });

    res.render("admin/medals/list", {
      medals: result.rows,
      query: { search, status },
      pagination: {
        page,
        limit,
        total: result.total,
        totalPages: Math.ceil(result.total / limit)
      },
      activePage: 'medals'
    });

  } catch (err) {

    console.error("MEDAL LIST ERROR:", err);

    req.toast("error", "Unable to load medals");

    res.redirect("/admin/dashboard");

  }
};
export const medalCreatePage = (req, res) => {
  res.render("admin/medals/create");
};
export const medalCreateProcess = async (req, res) => {
  try {
    let iconUrl = null;

    // Icon upload
    if (req.files?.icon?.length > 0) {
      const file = req.files.icon[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/medals/icons",
        resourceType,
        file.originalname
      );

      iconUrl = result.secure_url;

      console.log("Medal icon uploaded:", iconUrl);
    }

    await Medal.create({
      name: req.body.name,
      description: req.body.description || null,
      icon: iconUrl,
      status: Number(req.body.status) || 1
    });

    req.toast(
      "success",
      "Medal created successfully"
    );

    return res.redirect("/admin/medals");
  } catch (err) {
    console.error(
      "CREATE MEDAL ERROR:",
      err
    );

    req.toast(
      "error",
      "Medal creation failed"
    );

    return res.redirect("/admin/medals");
  }
};
export const medalStatusUpdate = async (req, res) => {

  try {

    const { id, status } = req.body;

    await Medal.updateStatus(id, status);

    res.json({
      success: true
    });

  } catch (err) {

    console.error("STATUS UPDATE ERROR:", err);

    res.json({
      success: false
    });

  }

};
export const medalDelete = async (req, res) => {

  try {

    const { id } = req.body;

    await Medal.delete(id);

    res.json({
      success: true
    });

  } catch (err) {

    console.error("DELETE MEDAL ERROR:", err);

    res.json({
      success: false
    });

  }

};
export const medalEditPage = async (req, res) => {

  try {

    const medal = await Medal.getById(req.params.id);

    res.render("admin/medals/edit", { medal });

  } catch (err) {

    console.error(err);

    req.toast("error", "Unable to load medal");

    res.redirect("/admin/medals");

  }

};
export const medalUpdateProcess = async (req, res) => {
  try {
    const id = req.params.id;

    const medal = await Medal.getById(id);

    let iconUrl = medal.icon;

    // Icon upload
    if (req.files?.icon?.length > 0) {
      const file = req.files.icon[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/medals/icons",
        resourceType,
        file.originalname
      );

      iconUrl = result.secure_url;

      console.log("Medal icon uploaded:", iconUrl);
    }

    await Medal.update(id, {
      name: req.body.name,
      description: req.body.description,
      icon: iconUrl,
      status: req.body.status
    });

    req.toast("success", "Medal updated");

    return res.redirect("/admin/medals");
  } catch (err) {
    console.error("UPDATE MEDAL ERROR:", err);

    req.toast("error", "Update failed");

    return res.redirect("/admin/medals");
  }
};