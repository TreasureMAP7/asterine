import { Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import {
  applicationIdSchema,
  createEmploymentSchema,
  createResignationSchema,
  updateApplicationStatusSchema,
} from "../validations/application.validation";
import { db } from "../config/db";
import { and, desc, eq, like, or } from "drizzle-orm";
import {
  applicationsTable,
  restaurantsTable,
  usersTable,
} from "../config/schema";
import { uploadFileToCloudinary } from "../services/cloudinary.service";

export class ApplicationController {
  createEmployment = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;

      if (req.user!.restaurantId) {
        return res.status(409).json({
          success: false,
          message: "You are already employed at a restaurant",
        });
      }
      const validation = createEmploymentSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { restaurantId, message } = validation.data;

      const restaurant = await db.query.restaurantsTable.findFirst({
        where: and(
          eq(restaurantsTable.id, restaurantId),
          eq(restaurantsTable.isDeleted, false),
        ),
      });

      if (!restaurant) {
        return res.status(404).json({
          success: false,
          message: "Restaurant not found",
        });
      }

      const existingApplication = await db.query.applicationsTable.findFirst({
        where: and(
          eq(applicationsTable.userId, userId),
          eq(applicationsTable.restaurantId, restaurantId),
          eq(applicationsTable.status, "pending"),
        ),
      });

      if (existingApplication) {
        return res.status(409).json({
          success: false,
          message: "You already have a pending application for this restaurant",
        });
      }

      let fileUrl: string | null = null;
      let filePublicId: string | null = null;
      let fileName: string | null = null;

      if (req.file) {
        const uploadResult = await uploadFileToCloudinary(
          req.file.buffer,
          req.file.originalname,
        );
        fileUrl = uploadResult.secure_url;
        filePublicId = uploadResult.public_id;
        fileName = req.file.originalname;
      }

      const [insertedApplication] = await db
        .insert(applicationsTable)
        .values({
          userId,
          restaurantId,
          message,
          type: "employment",
          status: "pending",
          fileUrl,
          filePublicId,
          fileName,
        })
        .$returningId();

      const newApplication = await db.query.applicationsTable.findFirst({
        where: eq(applicationsTable.id, insertedApplication.id),
      });

      if (!newApplication) {
        return res.status(500).json({
          success: false,
          message: "Failed to retrieve created application",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Employment application created successfully",
        data: {
          application: {
            id: newApplication.id,
            userId: newApplication.userId,
            restaurantId: newApplication.restaurantId,
            message: newApplication.message,
            type: newApplication.type,
            status: newApplication.status,
            fileUrl: newApplication.fileUrl,
            fileName: newApplication.fileName,
            createdAt: newApplication.createdAt,
          },
        },
      });
    } catch (error) {
      console.error("Create employment error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  createResignation = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;
      const restaurantId = req.user!.restaurantId;

      if (req.user!.role === "owner") {
        return res.status(403).json({
          success: false,
          message: "Owner cannot resign",
        });
      }

      const validation = createResignationSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { message } = validation.data;

      if (!restaurantId) {
        return res.status(400).json({
          success: false,
          message: "You are not currently employed at any restaurant",
        });
      }

      const existingApplication = await db.query.applicationsTable.findFirst({
        where: and(
          eq(applicationsTable.userId, userId),
          eq(applicationsTable.restaurantId, restaurantId),
          eq(applicationsTable.type, "resignation"),
          eq(applicationsTable.status, "pending"),
        ),
      });

      if (existingApplication) {
        return res.status(409).json({
          success: false,
          message: "You already have a pending resignation request",
        });
      }

      let fileUrl: string | null = null;
      let filePublicId: string | null = null;
      let fileName: string | null = null;

      if (req.file) {
        const uploadResult = await uploadFileToCloudinary(
          req.file.buffer,
          req.file.originalname,
        );
        fileUrl = uploadResult.secure_url;
        filePublicId = uploadResult.public_id;
        fileName = req.file.originalname;
      }

      const [insertedApplication] = await db
        .insert(applicationsTable)
        .values({
          userId,
          restaurantId,
          message,
          type: "resignation",
          status: "pending",
          fileUrl,
          filePublicId,
          fileName,
        })
        .$returningId();

      const newApplication = await db.query.applicationsTable.findFirst({
        where: eq(applicationsTable.id, insertedApplication.id),
      });

      if (!newApplication) {
        return res.status(500).json({
          success: false,
          message: "Failed to retrieve created application",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Resignation application created successfully",
        data: {
          application: {
            id: newApplication.id,
            userId: newApplication.userId,
            restaurantId: newApplication.restaurantId,
            message: newApplication.message,
            type: newApplication.type,
            status: newApplication.status,
            fileUrl: newApplication.fileUrl,
            fileName: newApplication.fileName,
            createdAt: newApplication.createdAt,
          },
        },
      });
    } catch (error) {
      console.error("Create resignation error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getMyApplications = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;
      const status = req.query.status as
        | "approved"
        | "pending"
        | "rejected"
        | undefined;
      const { search } = req.query;

      const whereConditions = [eq(applicationsTable.userId, userId)];

      if (status && ["pending", "approved", "rejected"].includes(status)) {
        whereConditions.push(eq(applicationsTable.status, status));
      }

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(applicationsTable.message, `%${search}%`),
            like(applicationsTable.fileName, `%${search}%`),
          )!,
        );
      }

      const applications = await db.query.applicationsTable.findMany({
        where: and(...whereConditions),
        orderBy: desc(applicationsTable.createdAt),
      });

      return res.status(200).json({
        success: true,
        message: "Applications retrieved successfully",
        data: {
          applications: applications.map((app) => ({
            id: app.id,
            userId: app.userId,
            restaurantId: app.restaurantId,
            message: app.message,
            type: app.type,
            status: app.status,
            fileUrl: app.fileUrl,
            fileName: app.fileName,
            createdAt: app.createdAt,
            updatedAt: app.updatedAt,
          })),
        },
      });
    } catch (error) {
      console.error("Get my applications error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getApplications = async (req: AuthRequest, res: Response) => {
    try {
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      const status = req.query.status as
        | "approved"
        | "pending"
        | "rejected"
        | undefined;
      const { search } = req.query;

      const whereConditions = [
        eq(applicationsTable.restaurantId, restaurantId),
      ];

      if (status && ["pending", "approved", "rejected"].includes(status)) {
        whereConditions.push(eq(applicationsTable.status, status));
      }

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(applicationsTable.message, `%${search}%`),
            like(applicationsTable.fileName, `%${search}%`),
          )!,
        );
      }

      const applications = await db.query.applicationsTable.findMany({
        where: and(...whereConditions),
        orderBy: desc(applicationsTable.createdAt),
      });

      return res.status(200).json({
        success: true,
        message: "Applications retrieved successfully",
        data: {
          applications: applications.map((app) => ({
            id: app.id,
            userId: app.userId,
            restaurantId: app.restaurantId,
            message: app.message,
            type: app.type,
            status: app.status,
            fileUrl: app.fileUrl,
            fileName: app.fileName,
            createdAt: app.createdAt,
            updatedAt: app.updatedAt,
          })),
        },
      });
    } catch (error) {
      console.error("Get applications error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getApplicationById = async (req: AuthRequest, res: Response) => {
    try {
      const params = applicationIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { applicationId } = params.data;
      const userId = req.user!.id;
      const userRestaurantId = req.user!.restaurantId;

      const application = await db.query.applicationsTable.findFirst({
        where: eq(applicationsTable.id, applicationId),
      });

      if (!application) {
        return res.status(404).json({
          success: false,
          message: "Application not found",
        });
      }

      if (
        application.userId !== userId &&
        application.restaurantId !== userRestaurantId
      ) {
        return res.status(403).json({
          success: false,
          message: "You do not have permission to view this application",
        });
      }

      const user = await db.query.usersTable.findFirst({
        where: eq(usersTable.id, application.userId),
        columns: {
          id: true,
          username: true,
          email: true,
          phone: true,
        },
      });

      return res.status(200).json({
        success: true,
        message: "Application retrieved successfully",
        data: {
          application: {
            id: application.id,
            userId: application.userId,
            restaurantId: application.restaurantId,
            message: application.message,
            type: application.type,
            status: application.status,
            fileUrl: application.fileUrl,
            fileName: application.fileName,
            createdAt: application.createdAt,
            updatedAt: application.updatedAt,
            user: user,
          },
        },
      });
    } catch (error: any) {
      console.error("Get application by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
        error: {
          name: error?.name ?? "UnknownError",
          message: error?.message ?? "No message",
          stack:
            process.env.NODE_ENV === "development"
              ? error?.stack?.split("\n").slice(0, 5)
              : undefined,
        },
      });
    }
  };

  updateApplicationStatus = async (req: AuthRequest, res: Response) => {
    try {
      const userRestaurantId = req.user!.restaurantId;
      const params = applicationIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { applicationId } = params.data;

      const validation = updateApplicationStatusSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { status } = validation.data;

      if (!userRestaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      const application = await db.query.applicationsTable.findFirst({
        where: eq(applicationsTable.id, applicationId),
      });

      if (!application) {
        return res.status(404).json({
          success: false,
          message: "Application not found",
        });
      }

      if (application.restaurantId !== userRestaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not have permission to update this application",
        });
      }

      if (application.status !== "pending") {
        return res.status(400).json({
          success: false,
          message: "Application has already been processed",
        });
      }

      await db.transaction(async (tx) => {
        await tx
          .update(applicationsTable)
          .set({ status })
          .where(eq(applicationsTable.id, applicationId));

        if (status === "approved") {
          if (application.type === "employment") {
            await tx
              .update(usersTable)
              .set({
                restaurantId: application.restaurantId,
                role: "staff",
              })
              .where(eq(usersTable.id, application.userId));
          } else if (application.type === "resignation") {
            await tx
              .update(usersTable)
              .set({
                restaurantId: null,
                role: "user",
              })
              .where(eq(usersTable.id, application.userId));
          }
        }
      });

      return res.status(200).json({
        success: true,
        message: `Application ${status} successfully`,
      });
    } catch (error) {
      console.error("Update application status error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new ApplicationController();
