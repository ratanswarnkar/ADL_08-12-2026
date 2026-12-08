import Gold from "../../models/admin/gold.model.js";

export const goldListPage = async (req, res) => {
  try {
    const page  = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const search = req.query.search?.trim() || "";
    const status = req.query.status ?? "";

    let where = "WHERE 1=1";
    const params = [];

    if (search) {
      where += " AND package_name LIKE ?";
      params.push(`%${search}%`);
    }

    if (status !== "") {
      where += " AND status = ?";
      params.push(status);
    }

    const [[countRow]] = await Gold.count({ where, params });
    const total = countRow.total;

    const [golds] = await Gold.getList({
      where,
      params,
      limit,
      offset
    });

    res.render("admin/gold/gold_list", {
      pageTitle: "Gold Packages",
      activePage: "gold_packages",
      golds,
      query: req.query,
      pagination: { page, limit, total }
    });

  } catch (error) {
    console.error(error);
    req.toast("error", "Failed to load gold packages");
    res.redirect("/admin/dashboard");
  }
};
export const toggleGoldStatus = async (req, res) => {
  try {
    const { id, status } = req.body;

    await Gold.updateStatus(id, status);

    res.json({ success: true });
  } catch (error) {
    console.error(error);
    res.json({ success: false });
  }
};
export const goldPurchaseListPage = async (req, res) => {
  try {
    const page  = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const userName = req.query.user_name?.trim() || "";
    const status   = req.query.payment_status || "";

    let where = "WHERE 1=1";
    const params = [];

    if (userName) {
      where += " AND u.name LIKE ?";
      params.push(`%${userName}%`);
    }

    if (status) {
      where += " AND gp.payment_status = ?";
      params.push(status);
    }

    const [[countRow]] = await Gold.countPurchases({ where, params });
    const total = countRow.total;

    const [purchases] = await Gold.getPurchaseList({
      where,
      params,
      limit,
      offset
    });

    res.render("admin/gold/gold_purchases", {
      pageTitle: "Gold Purchases",
      activePage: "gold_purchases",
      purchases,
      query: req.query,
      pagination: { page, limit, total }
    });

  } catch (error) {
    console.error(error);
    req.toast("error", "Failed to load purchases");
    res.redirect("/admin/dashboard");
  }
};
export const goldTransactionListPage = async (req, res) => {
  try {

    const page  = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const search = req.query.search?.trim() || "";
    const type   = req.query.type || "";

    let where = "WHERE 1=1";
    const params = [];

    if (search) {
      where += " AND u.name LIKE ?";
      params.push(`%${search}%`);
    }

    if (type) {
      where += " AND gt.type = ?";
      params.push(type);
    }

    const [[countRow]] = await Gold.countTransactions({ where, params });
    const total = countRow.total;

    const [transactions] = await Gold.getTransactionList({
      where,
      params,
      limit,
      offset
    });

    res.render("admin/gold/gold_transactions", {
      pageTitle: "Gold Transactions",
      activePage: "gold_transactions",
      transactions,
      query: req.query,
      pagination: { page, limit, total }
    });

  } catch (error) {
    console.error(error);
    res.redirect("/admin/dashboard");
  }
};
export const toggleGoldPopular = async (req, res) => {
  try {
    const { id, is_popular } = req.body;

    await Gold.updatePopular(id, is_popular);

    res.json({ success: true });

  } catch (error) {
    console.error(error);
    res.json({ success: false });
  }
};
export const goldCreatePage = (req, res) => {
  res.render("admin/gold/gold_add", {
    pageTitle: "Add Gold Package",
    activePage: "gold_packages"
  });
};
export const goldCreateProcess = async (req, res) => {
  try {

    await Gold.create({
      package_name: req.body.package_name,
      golds: Number(req.body.golds),
      bonus_golds: Number(req.body.bonus_golds) || 0,
      price: Number(req.body.price),
      currency: req.body.currency,
      status: 1,
      is_popular: 0
    });

    req.toast("success", "Gold package created successfully");
    res.redirect("/admin/golds/packages");

  } catch (error) {
    console.error(error);
    req.toast("error", "Creation failed");
    res.redirect("/admin/golds/create");
  }
};
export const goldEditPage = async (req, res) => {
  try {

    const { id } = req.params;

    const [[gold]] = await Gold.getById(id);

    if (!gold) {
      req.toast("error", "Package not found");
      return res.redirect("/admin/golds/packages");
    }

    res.render("admin/gold/gold_edit", {
      pageTitle: "Edit Gold Package",
      activePage: "gold_packages",
      gold
    });

  } catch (error) {
    console.error(error);
    res.redirect("/admin/golds/packages");
  }
};
export const goldUpdateProcess = async (req, res) => {
  try {

    const { id } = req.params;

    await Gold.update(id, {
      package_name: req.body.package_name,
      golds: Number(req.body.golds),
      bonus_golds: Number(req.body.bonus_golds) || 0,
      price: Number(req.body.price),
      currency: req.body.currency
    });

    req.toast("success", "Package updated successfully");
    res.redirect("/admin/golds/packages");

  } catch (error) {
    console.error(error);
    req.toast("error", "Update failed");
    res.redirect(`/admin/golds/edit/${req.params.id}`);
  }
};