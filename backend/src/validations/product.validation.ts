import z from "zod";

export const createProductSchema = z.object({
  categoryId: z.coerce
    .number()
    .int("Category ID must be an integer")
    .positive("Category ID must be a positive number"),

  name: z
    .string()
    .min(1, "Product name is required")
    .max(255, "Product name can't be more than 255 characters"),

  description: z
    .string()
    .max(1000, "Description can't be more than 1000 characters")
    .optional(),

  price: z.coerce.number().positive("Price must be a positive number"),

  stock: z.coerce
    .number()
    .int("Stock must be an integer")
    .min(0, "Stock can't be negative"),
});

export const updateProductSchema = z
  .object({
    categoryId: z.coerce
      .number()
      .int("Category ID must be an integer")
      .positive("Category ID must be a positive number")
      .optional(),

    name: z
      .string()
      .min(1, "Product name is required")
      .max(255, "Product name can't be more than 255 characters")
      .optional(),

    description: z
      .string()
      .max(1000, "Description can't be more than 1000 characters")
      .optional(),

    price: z.coerce
      .number()
      .positive("Price must be a positive number")
      .optional(),

    stock: z.coerce
      .number()
      .int("Stock must be an integer")
      .min(0, "Stock can't be negative")
      .optional(),
  })
  .refine((data) => Object.keys(data).length > 0, {
    message: "Provide at least one field for updates",
  });

export const productParamsSchema = z.object({
  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),
  productId: z.coerce
    .number()
    .int("Product ID must be an integer")
    .positive("Product ID must be a positive number"),
});

export const restaurantIdSchema = z.object({
  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),
});

export const searchQuerySchema = z.object({
  search: z.string().optional(),
});