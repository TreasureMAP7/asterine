import { Router } from "express";
import OrderController from "../controllers/order.controller";
import { authenticate } from "../middlewares/auth.middleware";
import { isStaff } from "../middlewares/role.middleware";

const router = Router();

router.use(authenticate);

router.post("/", OrderController.createOrder);
router.get("/", OrderController.getOrders);
router.get("/statistics", isStaff, OrderController.getOrderStatistics)

router.post("/:orderId/rating", OrderController.createRating)
router.get("/:orderId", OrderController.getOrderById);
router.delete("/:orderId", OrderController.cancelOrder);
router.patch("/:orderId/status", isStaff, OrderController.updateOrderStatus);


export default router;
