import { z } from "zod";

export const createRestaurantSchema = z.object({
  name: z
    .string()
    .min(1, "Restaurant name is required")
    .max(255, "Restaurant name can't be more than 255 characters"),

  description: z
    .string()
    .max(1000, "Description can't be more than 1000 characters")
    .optional(),

  address: z
    .string()
    .min(1, "Address is required")
    .max(500, "Address can't be more than 500 characters"),

  email: z
    .email("Invalid email address")
    .max(100, "Email can't be more than 100 characters"),

  phone: z
    .string()
    .min(8, "Phone number must be at least 8 characters")
    .max(20, "Phone can't be more than 20 characters"),

  deliveryFee: z.coerce.number().min(0, "Delivery fee can't be negative"),
});

export const updateRestaurantSchema = z
  .object({
    name: z
      .string()
      .min(1, "Restaurant name is required")
      .max(255, "Restaurant name can't be more than 255 characters")
      .optional(),

    description: z
      .string()
      .max(1000, "Description can't be more than 1000 characters")
      .optional(),

    address: z
      .string()
      .min(1, "Address is required")
      .max(500, "Address can't be more than 500 characters")
      .optional(),

    email: z
      .email("Invalid email address")
      .max(100, "Email can't be more than 100 characters")
      .optional(),

    phone: z
      .string()
      .min(8, "Phone number must be at least 8 characters")
      .max(20, "Phone can't be more than 20 characters")
      .optional(),

    deliveryFee: z.coerce
      .number()
      .min(0, "Delivery fee can't be negative")
      .optional(),
  })
  .refine((data) => Object.keys(data).length > 0, {
    message: "Provide at least one field for updates",
  });

export const idSchema = z.object({
  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),
});

export const searchQuerySchema = z.object({
  search: z.string().optional(),
});