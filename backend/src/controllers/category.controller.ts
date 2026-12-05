import { Request, Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import {
  categoryParamsSchema,
  createCategorySchema,
  restaurantIdSchema,
  updateCategorySchema,
} from "../validations/category.validation";
import { db } from "../config/db";
import { and, eq, like, or } from "drizzle-orm";
import { categoriesTable, restaurantsTable } from "../config/schema";

export class CategoryController {
  createCategory = async (req: AuthRequest, res: Response) => {
    try {
      const params = restaurantIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { restaurantId } = params.data;

      const validation = createCategorySchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { name, description } = validation.data;

      if (req.user!.restaurantId !== restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work in this restaurant",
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

      const [insertedCategory] = await db
        .insert(categoriesTable)
        .values({
          restaurantId,
          name,
          description,
        })
        .$returningId();

      const newCategory = await db.query.categoriesTable.findFirst({
        where: eq(categoriesTable.id, insertedCategory.id),
      });

      if (!newCategory) {
        return res.status(500).json({
          success: false,
          message: "Failed to retrieve created category",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Category created successfully",
        data: {
          category: {
            id: newCategory.id,
            restaurantId: newCategory.restaurantId,
            name: newCategory.name,
            description: newCategory.description,
          },
        },
      });
    } catch (error) {
      console.error("Create category error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getCategories = async (req: Request, res: Response) => {
    try {
      const params = restaurantIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { restaurantId } = params.data;
      const { search } = req.query;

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

      const whereConditions = [
        eq(categoriesTable.restaurantId, restaurantId),
        eq(categoriesTable.isDeleted, false),
      ];

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(categoriesTable.name, `%${search}%`),
            like(categoriesTable.description, `%${search}%`),
          )!,
        );
      }

      const categories = await db.query.categoriesTable.findMany({
        where: and(...whereConditions),
      });

      return res.status(200).json({
        success: true,
        message: "Categories retrieved successfully",
        data: {
          categories: categories.map((c) => ({
            id: c.id,
            restaurantId: c.restaurantId,
            name: c.name,
            description: c.description,
          })),
        },
      });
    } catch (error) {
      console.error("Get categories error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getCategoryById = async (req: Request, res: Response) => {
    try {
      const params = categoryParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { restaurantId, categoryId } = params.data;

      const category = await db.query.categoriesTable.findFirst({
        where: and(
          eq(categoriesTable.id, categoryId),
          eq(categoriesTable.restaurantId, restaurantId),
          eq(categoriesTable.isDeleted, false),
        ),
      });

      if (!category) {
        return res.status(404).json({
          success: false,
          message: "Category not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Category retrieved successfully",
        data: {
          category: {
            id: category.id,
            restaurantId: category.restaurantId,
            name: category.name,
            description: category.description,
          },
        },
      });
    } catch (error) {
      console.error("Get category by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateCategory = async (req: AuthRequest, res: Response) => {
    try {
      const params = categoryParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { categoryId } = params.data;

      const validation = updateCategorySchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { name, description } = validation.data;

      const category = await db.query.categoriesTable.findFirst({
        where: and(
          eq(categoriesTable.id, categoryId),
          eq(categoriesTable.isDeleted, false),
        ),
      });

      if (!category) {
        return res.status(404).json({
          success: false,
          message: "Category not found",
        });
      }

      if (req.user!.restaurantId !== category.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work in this restaurant",
        });
      }

      await db
        .update(categoriesTable)
        .set({
          ...(name !== undefined && { name }),
          ...(description !== undefined && { description }),
        })
        .where(eq(categoriesTable.id, categoryId));

      const updatedCategory = await db.query.categoriesTable.findFirst({
        where: eq(categoriesTable.id, categoryId),
      });

      return res.status(200).json({
        success: true,
        message: "Category updated successfully",
        data: {
          category: {
            id: updatedCategory?.id,
            restaurantId: updatedCategory?.restaurantId,
            name: updatedCategory?.name,
            description: updatedCategory?.description,
          },
        },
      });
    } catch (error) {
      console.error("Update category error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  deleteCategory = async (req: AuthRequest, res: Response) => {
    try {
      const params = categoryParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { categoryId } = params.data;

      const category = await db.query.categoriesTable.findFirst({
        where: and(
          eq(categoriesTable.id, categoryId),
          eq(categoriesTable.isDeleted, false),
        ),
      });

      if (!category) {
        return res.status(404).json({
          success: false,
          message: "Category not found",
        });
      }

      if (req.user!.restaurantId !== category.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work in this restaurant",
        });
      }

      await db
        .update(categoriesTable)
        .set({
          isDeleted: true,
        })
        .where(eq(categoriesTable.id, categoryId));

      return res.status(200).json({
        success: true,
        message: "Category deleted successfully",
      });
    } catch (error) {
      console.error("Delete category error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new CategoryController();
