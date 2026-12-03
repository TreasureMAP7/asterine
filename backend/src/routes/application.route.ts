import { Router } from "express";
import ApplicationController from "../controllers/application.controller";
import { authenticate } from "../middlewares/auth.middleware";
import { isOwner, isStaff } from "../middlewares/role.middleware";
import { uploadSingleFile } from "../middlewares/upload.middleware";

const router = Router();

router.use(authenticate);

router.post("/", uploadSingleFile, ApplicationController.createEmployment);
router.post(
  "/resign",
  isStaff,
  uploadSingleFile,
  ApplicationController.createResignation,
);
router.get("/me", ApplicationController.getMyApplications);
router.get("/", isOwner, ApplicationController.getApplications);
router.get("/:applicationId", ApplicationController.getApplicationById);
router.patch(
  "/:applicationId/status",
  isOwner,
  ApplicationController.updateApplicationStatus,
);

export default router;
