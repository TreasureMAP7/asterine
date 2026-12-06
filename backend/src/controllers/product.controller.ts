import { Request, Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import {
  createProductSchema,
  productParamsSchema,
  restaurantIdSchema,
  updateProductSchema,
} from "../validations/product.validation";
import { db } from "../config/db";
import { and, desc, eq, like, or } from "drizzle-orm";
import {
  categoriesTable,
  productsTable,
  restaurantsTable,
} from "../config/schema";
import {
  deleteFromCloudinary,
  uploadToCloudinary,
} from "../services/cloudinary.service";

export class ProductController {
  createProduct = async (req: AuthRequest, res: Response) => {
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

      const validation = createProductSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { categoryId, name, description, price, stock } = validation.data;

      if (req.user!.restaurantId !== restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work this restaurant",
        });
      }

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
          message: "Category not found or does not belong to this restaurant",
        });
      }

      let imageUrl: string | null = null;
      let imagePublicId: string | null = null;

      if (req.file) {
        const uploadResult = await uploadToCloudinary(req.file.buffer);
        imageUrl = uploadResult.secure_url;
        imagePublicId = uploadResult.public_id;
      }

      const [insertedProduct] = await db
        .insert(productsTable)
        .values({
          categoryId,
          restaurantId,
          name,
          description,
          price: String(price),
          stock,
          imageUrl,
          imagePublicId,
        })
        .$returningId();

      const newProduct = await db.query.productsTable.findFirst({
        where: eq(productsTable.id, insertedProduct.id),
      });

      if (!newProduct) {
        return res.status(500).json({
          success: false,
          message: "Failed to retrieve created product",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Product created successfully",
        data: {
          product: {
            id: newProduct.id,
            categoryId: newProduct.categoryId,
            restaurantId: newProduct.restaurantId,
            name: newProduct.name,
            description: newProduct.description,
            price: newProduct.price,
            stock: newProduct.stock,
            imageUrl: newProduct.imageUrl,
          },
        },
      });
    } catch (error) {
      console.error("Create product error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getProducts = async (req: Request, res: Response) => {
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
      const search = (req.query.search as string) || "";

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

      const whereConditions: any[] = [
        eq(productsTable.restaurantId, restaurantId),
        eq(productsTable.isDeleted, false),
        eq(categoriesTable.isDeleted, false),
      ];

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(productsTable.name, `%${search}%`),
            like(productsTable.description, `%${search}%`),
          )!,
        );
      }

      const products = await db
        .select({
          id: productsTable.id,
          categoryId: productsTable.categoryId,
          restaurantId: productsTable.restaurantId,
          name: productsTable.name,
          description: productsTable.description,
          price: productsTable.price,
          stock: productsTable.stock,
          imageUrl: productsTable.imageUrl,
          categoryName: categoriesTable.name || null,
        })
        .from(productsTable)
        .leftJoin(
          categoriesTable,
          eq(productsTable.categoryId, categoriesTable.id),
        )
        .where(and(...whereConditions))
        .orderBy(desc(productsTable.createdAt));

      return res.status(200).json({
        success: true,
        message: "Products retrieved successfully",
        data: {
          products: products.map((p) => ({
            id: p.id,
            categoryId: p.categoryId,
            restaurantId: p.restaurantId,
            name: p.name,
            description: p.description,
            price: p.price,
            stock: p.stock,
            imageUrl: p.imageUrl,
            categoryName: p.categoryName || "none",
          })),
        },
      });
    } catch (error) {
      console.error("Get products error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getProductById = async (req: Request, res: Response) => {
    try {
      const params = productParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { restaurantId, productId } = params.data;

      const product = await db.query.productsTable.findFirst({
        where: and(
          eq(productsTable.id, productId),
          eq(productsTable.restaurantId, restaurantId),
          eq(productsTable.isDeleted, false),
        ),
      });

      if (!product) {
        return res.status(404).json({
          success: false,
          message: "Product not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Product retrieved successfully",
        data: {
          product: {
            id: product.id,
            categoryId: product.categoryId,
            restaurantId: product.restaurantId,
            name: product.name,
            description: product.description,
            price: product.price,
            stock: product.stock,
            imageUrl: product.imageUrl,
          },
        },
      });
    } catch (error) {
      console.error("Get product by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateProduct = async (req: AuthRequest, res: Response) => {
    try {
      const params = productParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { productId } = params.data;

      const validation = updateProductSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { categoryId, name, description, price, stock } = validation.data;

      const product = await db.query.productsTable.findFirst({
        where: and(
          eq(productsTable.id, productId),
          eq(productsTable.isDeleted, false),
        ),
      });

      if (!product) {
        return res.status(404).json({
          success: false,
          message: "Product not found",
        });
      }

      if (req.user!.restaurantId !== product.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work this restaurant",
        });
      }

      if (categoryId !== undefined) {
        const category = await db.query.categoriesTable.findFirst({
          where: and(
            eq(categoriesTable.id, categoryId),
            eq(categoriesTable.restaurantId, product.restaurantId),
            eq(categoriesTable.isDeleted, false),
          ),
        });

        if (!category) {
          return res.status(404).json({
            success: false,
            message: "Category not found or does not belong to this restaurant",
          });
        }
      }

      await db
        .update(productsTable)
        .set({
          ...(categoryId !== undefined && { categoryId }),
          ...(name !== undefined && { name }),
          ...(description !== undefined && { description }),
          ...(price !== undefined && { price: String(price) }),
          ...(stock !== undefined && { stock }),
        })
        .where(eq(productsTable.id, productId));

      const updatedProduct = await db.query.productsTable.findFirst({
        where: eq(productsTable.id, productId),
      });

      return res.status(200).json({
        success: true,
        message: "Product updated successfully",
        data: {
          product: {
            id: updatedProduct?.id,
            categoryId: updatedProduct?.categoryId,
            restaurantId: updatedProduct?.restaurantId,
            name: updatedProduct?.name,
            description: updatedProduct?.description,
            price: updatedProduct?.price,
            stock: updatedProduct?.stock,
            imageUrl: updatedProduct?.imageUrl,
          },
        },
      });
    } catch (error) {
      console.error("Update product error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateProductImage = async (req: AuthRequest, res: Response) => {
    try {
      const params = productParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { productId } = params.data;

      const product = await db.query.productsTable.findFirst({
        where: and(
          eq(productsTable.id, productId),
          eq(productsTable.isDeleted, false),
        ),
      });

      if (!product) {
        return res.status(404).json({
          success: false,
          message: "Product not found",
        });
      }

      if (req.user!.restaurantId !== product.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work this restaurant",
        });
      }

      if (!req.file) {
        return res.status(400).json({
          success: false,
          message: "Product image is required",
        });
      }

      const uploadedImage = await uploadToCloudinary(req.file.buffer);

      await db
        .update(productsTable)
        .set({
          imageUrl: uploadedImage.secure_url,
          imagePublicId: uploadedImage.public_id,
        })
        .where(eq(productsTable.id, productId));

      if (product.imagePublicId) {
        try {
          await deleteFromCloudinary(product.imagePublicId);
        } catch (error) {
          console.error("Failed to delete old product image:", error);
        }
      }

      return res.status(200).json({
        success: true,
        message: "Product image updated successfully",
        data: {
          imageUrl: uploadedImage.secure_url,
        },
      });
    } catch (error) {
      console.error("Update product image error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  deleteProduct = async (req: AuthRequest, res: Response) => {
    try {
      const params = productParamsSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { productId } = params.data;

      const product = await db.query.productsTable.findFirst({
        where: and(
          eq(productsTable.id, productId),
          eq(productsTable.isDeleted, false),
        ),
      });

      if (!product) {
        return res.status(404).json({
          success: false,
          message: "Product not found",
        });
      }

      if (req.user!.restaurantId !== product.restaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work this restaurant",
        });
      }

      await db
        .update(productsTable)
        .set({
          isDeleted: true,
        })
        .where(eq(productsTable.id, productId));

      return res.status(200).json({
        success: true,
        message: "Product deleted successfully",
      });
    } catch (error) {
      console.error("Delete product error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new ProductController();
