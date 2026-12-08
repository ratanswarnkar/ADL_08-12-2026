import express from "express";
import { can } from "../middlewares/can.js";
import adminAuth from "../middlewares/auth.middleware.js";

const router = express.Router();

// Import ecommerce controllers
import {
  index,
  createPage,
  store,
  editPage,
  update,
  deleteCategory,
  managesubcategory,
  subcategory_edit,
  subcategory_create,
  subcategories_save
} from '../controllers/admin/ecommerce/categoryController.js';

import * as Productcontroller from '../controllers/admin/ecommerce/productController.js';
import * as Ordercontroller from '../controllers/admin/ecommerce/orderController.js';
import { getReviews } from "../controllers/admin/ecommerce/ProductReviewController.js";
import { dashboard } from "../controllers/admin/ecommerce/dashboardController.js";

// Ecommerce Dashboard
router.get('/dashboard', adminAuth, dashboard);

// Categories Management
router.get('/categories', adminAuth, can('ecommerce'), index);
router.get('/categories/create', adminAuth, can('ecommerce'), createPage);
router.post('/categories/store', adminAuth, can('ecommerce'), store);
router.get('/categories/edit/:id', adminAuth, can('ecommerce'), editPage);
router.post('/categories/update/:id', adminAuth, can('ecommerce'), update);
router.get('/categories/delete/:id', adminAuth, can('ecommerce'), deleteCategory);

// Sub-categories Management
router.get('/sub-categories', adminAuth, can('ecommerce'), managesubcategory);
router.get('/sub-categories-create', adminAuth, can('ecommerce'), subcategory_create);
router.get('/sub-categories-edit/:id', adminAuth, can('ecommerce'), subcategory_edit);
router.post('/sub-categories-save', adminAuth, can('ecommerce'), subcategories_save);

// Products Management
router.get('/products-list', adminAuth, can('ecommerce'), Productcontroller.productList);
router.get('/products-view/:id', adminAuth, can('ecommerce'), Productcontroller.viewProduct);
router.get('/products-create', adminAuth, can('ecommerce'), Productcontroller.product_add);
router.get('/products-edit/:id', adminAuth, can('ecommerce'), Productcontroller.product_add);
router.delete('/products-delete/:id', adminAuth, can('ecommerce'), Productcontroller.removeProduct);
router.post('/products-status', adminAuth, can('ecommerce'), Productcontroller.updateStatus);
router.post('/products-save', adminAuth, can('ecommerce'), Productcontroller.save);

// Orders Management
router.get('/orders', adminAuth, can('ecommerce'), Ordercontroller.list);
router.get('/orders/:id', adminAuth, can('ecommerce'), Ordercontroller.details);
router.post('/order-status', adminAuth, can('ecommerce'), Ordercontroller.updateStatus);
router.post('/payment-status', adminAuth, can('ecommerce'), Ordercontroller.updatePaymentStatus);

// Reviews
router.get('/reviews', adminAuth, can('ecommerce'), getReviews);

export default router;