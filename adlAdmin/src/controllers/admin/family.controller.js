export const familyListPage = async (req, res) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = [10, 25, 50, 100].includes(Number(req.query.limit))
      ? Number(req.query.limit)
      : 10;
    return res.status(200).render("admin/pages/family/list", {
      pageTitle: "Family List",
      activePage: "family",
      user: req.session.user,
      permissions: req.permissions,
      query: req.query || {},
      families: [],
      pagination: {
        page,
        limit,
        total: 0
      }
    });
  } catch (error) {
    console.error("Family List Page Error:", error);

    return res.status(200).render("admin/pages/family/list", {
      pageTitle: "Family List",
      activePage: "family",

      user: req.session.user,
      permissions: req.permissions,

      query: {},
      families: [],
      pagination: {
        page: 1,
        limit: 10,
        total: 0
      }
    });
  }
};


export const familyLevelListPage = async (req, res) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = [10, 25, 50, 100].includes(Number(req.query.limit))
      ? Number(req.query.limit)
      : 10;

    return res.status(200).render("admin/pages/family/levels", {
      pageTitle: "Family Level List",
      activePage: "family",

      user: req.session.user,
      permissions: req.permissions,

      query: req.query || {},
      levels: [],

      pagination: {
        page,
        limit,
        total: 0
      }
    });
  } catch (error) {
    console.error("Family Level List Page Error:", error);

    return res.status(200).render("admin/pages/family/levels", {
      pageTitle: "Family Level List",
      activePage: "family",

      user: req.session.user,
      permissions: req.permissions,

      query: {},
      levels: [],
      pagination: {
        page: 1,
        limit: 10,
        total: 0
      }
    });
  }
};

export const familyPageList = async (req, res) => {
  const page = Math.max(Number(req.query.page) || 1, 1);
  const limit = [10, 25, 50, 100].includes(Number(req.query.limit))
    ? Number(req.query.limit)
    : 10;

  return res.render("admin/pages/family/page", {
    pageTitle: "Family Information",
    activePage: "family",

    user: req.session.user,
    permissions: req.permissions,

    query: req.query || {},
    pages: [], // UI-only

    pagination: {
      page,
      limit,
      total: 0
    }
  });
};

export const contributionPageList = async (req, res) => {
  const page = Math.max(Number(req.query.page) || 1, 1);
  const limit = [10, 25, 50, 100].includes(Number(req.query.limit))
    ? Number(req.query.limit)
    : 10;

  return res.render("admin/pages/family/contribution", {
    pageTitle: "Family Contribution Information",
    activePage: "family",

    user: req.session.user,
    permissions: req.permissions,

    query: req.query || {},
    contributions: [], // UI-only

    pagination: {
      page,
      limit,
      total: 0
    }
  });
};
