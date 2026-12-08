export const index = async (req, res) => {
  try {
    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const search = req.query.search || "";

    // For now, return empty coupons with pagination
    const coupons = [];
    const total = 0;

    res.render('admin/coupons', { 
      coupons,
      search,
      pagination: {
        page,
        limit,
        total,
        totalPages: 0
      },
      activePage: 'coupons'
    });
  } catch (err) {
    console.error(err);
    res.send("Error fetching coupons");
  }
};

export const createPage = (req, res) => {
  res.render('admin/coupon-create', { coupon: null, activePage: 'coupons' });
};

export const store = async (req, res) => {
  try {
    // TODO: Implement coupon creation
    req.session.flash = {
      type: "success",
      message: "Coupon created successfully (placeholder)"
    };
    res.redirect("/admin/coupons");
  } catch (err) {
    console.error(err);
    res.send("Error creating coupon");
  }
};