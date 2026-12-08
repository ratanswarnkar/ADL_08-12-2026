import Tag from "../../models/admin/tag.model.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";


/* TAG LIST */

export const tagListPage = async (req, res) => {

  try {
    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const search = req.query.search || "";
    const status = req.query.status || "";

    const result = await Tag.getAll({ search, status, limit, offset });

    res.render("admin/tags/list", {
      tags: result.rows,
      query: { search, status },
      pagination: {
        page,
        limit,
        total: result.total,
        totalPages: Math.ceil(result.total / limit)
      },
      activePage: 'tags'
    });

  } catch (err) {

    console.error(err);

    req.toast("error", "Unable to load tags");

    res.redirect("/admin/dashboard");

  }

};



/* CREATE PAGE */

export const tagCreatePage = (req, res) => {

  res.render("admin/tags/create");

};



/* CREATE PROCESS */

export const tagCreateProcess = async (req, res) => {
  try {
    let iconUrl = null;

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
        "loca/tags/icons",
        resourceType,
        file.originalname
      );

      iconUrl = result.secure_url;

      console.log("Tag icon uploaded:", iconUrl);
    }

    await Tag.create({
      name: req.body.name,
      description: req.body.description,
      icon: iconUrl,
      status: req.body.status
    });

    req.toast("success", "Tag created");

    return res.redirect("/admin/tags");
  } catch (err) {
    console.error("CREATE TAG ERROR:", err);

    req.toast("error", "Create failed");

    return res.redirect("/admin/tags");
  }
};



/* EDIT PAGE */

export const tagEditPage = async (req, res) => {

  const tag = await Tag.getById(req.params.id);

  res.render("admin/tags/edit", { tag });

};



/* UPDATE PROCESS */
export const tagUpdateProcess = async (req, res) => {
  try {
    const id = req.params.id;
    const tag = await Tag.getById(id);

    let iconUrl = tag.icon;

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
        "loca/tags/icons",
        resourceType,
        file.originalname
      );

      iconUrl = result.secure_url;

      console.log("Tag icon uploaded:", iconUrl);
    }

    await Tag.update(id, {
      name: req.body.name,
      description: req.body.description,
      icon: iconUrl,
      status: req.body.status
    });

    req.toast("success", "Tag updated");

    return res.redirect("/admin/tags");
  } catch (err) {
    console.error("UPDATE TAG ERROR:", err);

    req.toast("error", "Update failed");

    return res.redirect("/admin/tags");
  }
};



/* STATUS UPDATE */

export const tagStatusUpdate = async (req, res) => {

  try {

    const { id, status } = req.body;

    await Tag.updateStatus(id, status);

    res.json({ success: true });

  } catch (err) {

    res.json({ success: false });

  }

};



/* DELETE */

export const tagDelete = async (req, res) => {

  try {

    const { id } = req.body;

    await Tag.delete(id);

    res.json({ success: true });

  } catch (err) {

    res.json({ success: false });

  }

};