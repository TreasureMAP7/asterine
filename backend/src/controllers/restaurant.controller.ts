import { Request, Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import { ordersTable, restaurantsTable, usersTable } from "../config/schema";
import { db } from "../config/db";
import { and, desc, eq, isNotNull, like, or } from "drizzle-orm";
import {
  deleteFromCloudinary,
  uploadToCloudinary,
} from "../services/cloudinary.service";
import {
  createRestaurantSchema,
  idSchema,
  updateRestaurantSchema,
} from "../validations/restaurant.validation";

export class RestaurantController {
  createRestaurant = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;

      const existingUser = await db.query.usersTable.findFirst({
        where: eq(usersTable.id, userId),
      });

      if (existingUser?.restaurantId) {
        return res.status(409).json({
          success: false,
          message: "You already own a restaurant",
        });
      }

      const validation = createRestaurantSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { name, description, address, email, phone, deliveryFee } =
        validation.data;

      const existingRestaurant = await db.query.restaurantsTable.findFirst({
        where: and(
          or(
            eq(restaurantsTable.email, email),
            eq(restaurantsTable.phone, phone),
          ),
          eq(restaurantsTable.isDeleted, false),
        ),
      });

      if (existingRestaurant) {
        return res.status(409).json({
          success: false,
          message:
            existingRestaurant.email === email
              ? "Restaurant email already exists"
              : "Restaurant phone number already exists",
        });
      }

      let imageUrl: string | null = null;
      let imagePublicId: string | null = null;

      if (req.file) {
        const uploadResult = await uploadToCloudinary(req.file.buffer);

        imageUrl = uploadResult.secure_url;
        imagePublicId = uploadResult.public_id;
      }

      const [insertedRestaurant] = await db
        .insert(restaurantsTable)
        .values({
          name,
          description,
          address,
          email,
          phone,
          deliveryFee: String(deliveryFee),
          imageUrl,
          imagePublicId,
        })
        .$returningId();

      await db
        .update(usersTable)
        .set({
          restaurantId: insertedRestaurant.id,
          role: "owner",
        })
        .where(eq(usersTable.id, userId));

      const newRestaurant = await db.query.restaurantsTable.findFirst({
        where: eq(restaurantsTable.id, insertedRestaurant.id),
      });

      if (!newRestaurant) {
        return res.status(500).json({
          success: false,
          message: "Failed to retrieve created restaurant",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Restaurant created successfully",
        data: {
          restaurant: {
            id: newRestaurant.id,
            name: newRestaurant.name,
            description: newRestaurant.description,
            address: newRestaurant.address,
            email: newRestaurant.email,
            phone: newRestaurant.phone,
            imageUrl: newRestaurant.imageUrl,
          },
        },
      });
    } catch (error) {
      console.error("Create restaurant error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getRestaurants = async (req: Request, res: Response) => {
    try {
      const { search } = req.query;

      const whereConditions = [eq(restaurantsTable.isDeleted, false)];

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(restaurantsTable.name, `%${search}%`),
            like(restaurantsTable.description, `%${search}%`),
            like(restaurantsTable.address, `%${search}%`),
          )!,
        );
      }

      const restaurants = await db.query.restaurantsTable.findMany({
        where: and(...whereConditions),
        orderBy: desc(restaurantsTable.createdAt),
      });

      const ratedOrders = await db.query.ordersTable.findMany({
        where: and(
          eq(ordersTable.status, "completed"),
          isNotNull(ordersTable.rating),
        ),
      });

      const ratingMap = new Map<number, { total: number; count: number }>();

      for (const order of ratedOrders) {
        const restaurantId = order.restaurantId;
        const existing = ratingMap.get(restaurantId);

        if (existing) {
          existing.total += order.rating || 0;
          existing.count += 1;
        } else {
          ratingMap.set(restaurantId, {
            total: order.rating || 0,
            count: 1,
          });
        }
      }

      return res.status(200).json({
        success: true,
        message: "Restaurants retrieved successfully",
        data: {
          restaurants: restaurants.map((restaurant) => {
            const ratingData = ratingMap.get(restaurant.id);
            const totalRatings = ratingData?.count || 0;
            const averageRating =
              totalRatings > 0
                ? Number((ratingData!.total / totalRatings).toFixed(1))
                : 0;

            return {
              id: restaurant.id,
              name: restaurant.name,
              description: restaurant.description,
              address: restaurant.address,
              email: restaurant.email,
              phone: restaurant.phone,
              deliveryFee: restaurant.deliveryFee,
              imageUrl: restaurant.imageUrl,
              averageRating,
              totalRatings,
            };
          }),
        },
      });
    } catch (error) {
      console.error("Get restaurants error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getRestaurantById = async (req: Request, res: Response) => {
    try {
      const params = idSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { restaurantId } = params.data;

      if (isNaN(restaurantId)) {
        return res.status(400).json({
          success: false,
          message: "Invalid restaurant ID",
        });
      }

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

      const ratedOrders = await db.query.ordersTable.findMany({
        where: and(
          eq(ordersTable.restaurantId, restaurantId),
          eq(ordersTable.status, "completed"),
          isNotNull(ordersTable.rating),
        ),
      });

      const totalRatings = ratedOrders.length;
      const averageRating =
        totalRatings > 0
          ? Number(
              (
                ratedOrders.reduce(
                  (sum, order) => sum + (order.rating || 0),
                  0,
                ) / totalRatings
              ).toFixed(1),
            )
          : 0;

      return res.status(200).json({
        success: true,
        message: "Restaurant retrieved successfully",
        data: {
          restaurant: {
            id: restaurant.id,
            name: restaurant.name,
            description: restaurant.description,
            address: restaurant.address,
            email: restaurant.email,
            phone: restaurant.phone,
            deliveryFee: restaurant.deliveryFee,
            imageUrl: restaurant.imageUrl,
            averageRating,
            totalRatings,
          },
        },
      });
    } catch (error) {
      console.error("Get restaurant by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateRestaurant = async (req: AuthRequest, res: Response) => {
    try {
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      const validation = updateRestaurantSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { name, description, address, email, phone, deliveryFee } =
        validation.data;

      const existingRestaurant = await db.query.restaurantsTable.findFirst({
        where: and(
          eq(restaurantsTable.isDeleted, false),
          or(
            email ? eq(restaurantsTable.email, email) : undefined,
            phone ? eq(restaurantsTable.phone, phone) : undefined,
          ),
        ),
      });

      if (existingRestaurant && existingRestaurant.id !== restaurantId) {
        return res.status(409).json({
          success: false,
          message:
            existingRestaurant.email === email
              ? "Restaurant email already exists"
              : "Restaurant phone number already exists",
        });
      }

      await db
        .update(restaurantsTable)
        .set({
          ...(name !== undefined && { name }),
          ...(description !== undefined && { description }),
          ...(address !== undefined && { address }),
          ...(email !== undefined && { email }),
          ...(phone !== undefined && { phone }),
          ...(deliveryFee !== undefined && {
            deliveryFee: String(deliveryFee),
          }),
        })
        .where(eq(restaurantsTable.id, restaurantId));

      const updatedRestaurant = await db.query.restaurantsTable.findFirst({
        where: eq(restaurantsTable.id, restaurantId),
      });

      return res.status(200).json({
        success: true,
        message: "Restaurant updated successfully",
        data: {
          restaurant: {
            id: updatedRestaurant?.id,
            name: updatedRestaurant?.name,
            description: updatedRestaurant?.description,
            address: updatedRestaurant?.address,
            email: updatedRestaurant?.email,
            phone: updatedRestaurant?.phone,
            deliveryFee: updatedRestaurant?.deliveryFee,
            imageUrl: updatedRestaurant?.imageUrl,
          },
        },
      });
    } catch (error) {
      console.error("Update restaurant error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateRestaurantImage = async (req: AuthRequest, res: Response) => {
    try {
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      if (!req.file) {
        return res.status(400).json({
          success: false,
          message: "Restaurant image is required",
        });
      }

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

      const uploadResult = await uploadToCloudinary(req.file.buffer);

      await db
        .update(restaurantsTable)
        .set({
          imageUrl: uploadResult.secure_url,
          imagePublicId: uploadResult.public_id,
        })
        .where(eq(restaurantsTable.id, restaurantId));

      if (restaurant.imagePublicId) {
        try {
          await deleteFromCloudinary(restaurant.imagePublicId);
        } catch (error) {
          console.error("Failed to delete old restaurant image:", error);
        }
      }

      return res.status(200).json({
        success: true,
        message: "Restaurant image updated successfully",
        data: {
          imageUrl: uploadResult.secure_url,
        },
      });
    } catch (error) {
      console.error("Update restaurant image error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  deleteRestaurant = async (req: AuthRequest, res: Response) => {
    try {
      const restaurantId = req.user!.restaurantId;

      if (!restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own any restaurant",
        });
      }

      await db
        .update(restaurantsTable)
        .set({
          isDeleted: true,
        })
        .where(eq(restaurantsTable.id, restaurantId));

      await db
        .update(usersTable)
        .set({
          restaurantId: null,
          role: "user",
        })
        .where(eq(usersTable.id, req.user!.id));

      return res.status(200).json({
        success: true,
        message: "Restaurant deleted successfully",
      });
    } catch (error) {
      console.error("Delete restaurant error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new RestaurantController();
