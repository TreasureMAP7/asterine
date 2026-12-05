import { z } from "zod";

export const createCategorySchema = z.object({
  name: z
    .string()
    .min(1, "Category name is required")
    .max(255, "Category name can't be more than 255 characters"),

  description: z
    .string()
    .max(1000, "Description can't be more than 1000 characters")
    .optional(),
});

export const updateCategorySchema = z
  .object({
    name: z
      .string()
      .min(1, "Category name is required")
      .max(255, "Category name can't be more than 255 characters")
      .optional(),

    description: z
      .string()
      .max(1000, "Description can't be more than 1000 characters")
      .optional(),
  })
  .refine((data) => Object.keys(data).length > 0, {
    message: "Provide at least one field for updates",
  });

export const categoryParamsSchema = z.object({
  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),
  categoryId: z.coerce
    .number()
    .int("Category ID must be an integer")
    .positive("Category ID must be a positive number"),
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