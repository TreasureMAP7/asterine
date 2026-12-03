import { Router } from "express";
import ProductController from "../controllers/product.controller";
import { authenticate } from "../middlewares/auth.middleware";
import { isStaff } from "../middlewares/role.middleware";
import { uploadSingleImage } from "../middlewares/upload.middleware";

const router = Router({ mergeParams: true });

router.get("/", ProductController.getProducts);
router.get("/:productId", ProductController.getProductById);

router.use(authenticate, isStaff);

router.post("/", uploadSingleImage, ProductController.createProduct);
router.patch("/:productId", ProductController.updateProduct);
router.patch("/:productId/image", uploadSingleImage, ProductController.updateProductImage);
router.delete("/:productId", ProductController.deleteProduct);

export default router;
