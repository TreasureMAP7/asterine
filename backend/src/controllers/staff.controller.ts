import { Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import {
  restaurantIdSchema,
  staffIdSchema,
} from "../validations/staff.validation";
import { db } from "../config/db";
import { and, eq, like, or } from "drizzle-orm";
import { usersTable } from "../config/schema";

export class StaffController {
  getStaff = async (req: AuthRequest, res: Response) => {
    try {
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }
      
      const { search } = req.query;

      const whereConditions = [
        eq(usersTable.restaurantId, restaurantId),
        eq(usersTable.role, "staff"),
        eq(usersTable.isDeleted, false),
      ];

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(usersTable.username, `%${search}%`),
            like(usersTable.email, `%${search}%`),
            like(usersTable.phone, `%${search}%`),
          )!,
        );
      }

      const staffs = await db.query.usersTable.findMany({
        where: and(...whereConditions),
      });

      return res.status(200).json({
        success: true,
        message: "Staff retrieved successfully",
        data: {
          staffs: staffs.map((s) => ({
            id: s.id,
            username: s.username,
            email: s.email,
            phone: s.phone,
            role: s.role,
            restaurantId: s.restaurantId,
            imageUrl: s.imageUrl,
            createdAt: s.createdAt,
          })),
        },
      });
    } catch (error) {
      console.error("Get staffs error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getStaffById = async (req: AuthRequest, res: Response) => {
    try {
      const params = staffIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { staffId } = params.data;
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      const staff = await db.query.usersTable.findFirst({
        where: and(
          eq(usersTable.id, staffId),
          eq(usersTable.role, "staff"),
          eq(usersTable.isDeleted, false),
        ),
      });

      if (!staff) {
        return res.status(404).json({
          success: false,
          message: "Staff not found",
        });
      }

      if (restaurantId !== staff.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not have permission to view this staff",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Staff retrieved successfully",
        data: {
          staff: {
            id: staff.id,
            username: staff.username,
            email: staff.email,
            phone: staff.phone,
            role: staff.role,
            restaurantId: staff.restaurantId,
            imageUrl: staff.imageUrl,
            createdAt: staff.createdAt,
          },
        },
      });
    } catch (error) {
      console.error("Get staff by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  removeStaff = async (req: AuthRequest, res: Response) => {
    try {
      const params = staffIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { staffId } = params.data;
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      const staff = await db.query.usersTable.findFirst({
        where: and(
          eq(usersTable.id, staffId),
          eq(usersTable.role, "staff"),
          eq(usersTable.isDeleted, false),
        ),
      });

      if (!staff) {
        return res.status(404).json({
          success: false,
          message: "Staff not found",
        });
      }

      if (restaurantId !== staff.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not have permission to delete this staff",
        });
      }

      await db
        .update(usersTable)
        .set({
          isDeleted: true,
          role: "user",
          restaurantId: null,
        })
        .where(eq(usersTable.id, staffId));

      return res.status(200).json({
        success: true,
        message: "Staff deleted successfully",
      });
    } catch (error) {
      console.error("Delete staff error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new StaffController();
