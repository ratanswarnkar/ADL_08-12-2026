import Order from '../../../models/admin/ecommerce/orderModel.js';

// 🔹 LIST
export const list = async (req, res) => {

  const page = parseInt(req.query.page) || 1;
  const limit = 10;
  const offset = (page - 1) * limit;
  const search = req.query.search || '';

  const { rows, total } = await Order.getOrders(search, limit, offset);

  res.render('admin/ecommerce/order-list', {
    orders: rows,
    search,
    currentPage: page,
    totalPages: Math.ceil(total / limit),
    activePage: 'orders'
  });
};

// 🔹 DETAILS
export const details = async (req, res) => {
  const id = req.params.id;

  const order = await Order.getOrderDetails(id);

  res.render('admin/ecommerce/order-details', { order, activePage: 'orders' });
};

// 🔹 ORDER STATUS
export const updateStatus = async (req, res) => {
  const { id, status } = req.body;

  await Order.updateStatus(id, status);

  res.json({ success: true });
};

// 🔹 PAYMENT STATUS
export const updatePaymentStatus = async (req, res) => {
  const { id, status } = req.body;

  await Order.updatePaymentStatus(id, status);

  res.json({ success: true });
};