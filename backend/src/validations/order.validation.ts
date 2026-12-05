import { z } from "zod";

export const createOrderSchema = z.object({
  context: z.enum(["customer", "business"], {
    error: "Context must be either 'customer' or 'business'",
  }),

  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),

  orderType: z.enum(["delivery", "pickup", "walk_in"], {
    error: "Order type must be either 'delivery', 'pickup', 'walk_in'",
  }),

  items: z
    .array(
      z.object({
        productId: z.coerce
          .number()
          .int("Product ID must be an integer")
          .positive("Product ID must be a positive number"),
        quantity: z.coerce
          .number()
          .int("Quantity must be an integer")
          .min(1, "Quantity must be at least 1"),
        note: z.string().max(500).optional(),
      }),
    )
    .min(1, "At least one item is required"),

  customerName: z
    .string()
    .min(1, "Customer name is required")
    .max(255, "Customer name can't be more than 255 character")
    .optional(),

  customerPhone: z
    .string()
    .min(8, "Phone number must be at least 8 characters")
    .max(20, "Phone number can't be more than 20 characters")
    .optional(),

  customerEmail: z
    .email()
    .max(100, "Email can't be more than 100 characters")
    .optional(),

  deliveryAddress: z.string().min(1).max(500).optional(),

  note: z.string().max(1000).optional(),
});

export const orderIdSchema = z.object({
  orderId: z.coerce
    .number()
    .int("Order ID must be an integer")
    .positive("Order ID must be a positive number"),
});

export const updateOrderStatusSchema = z.object({
  status: z.enum(["preparing", "completed"], {
    error: "Status must be either 'preparing', or 'completed'",
  }),
});

export const createRatingSchema = z.object({
  rating: z.coerce
    .number()
    .int("Rating must be an integer")
    .min(1, "Rating must be at least 1")
    .max(5, "Rating must be at most 5"),
});

export const getStatisticsSchema = z.object({}).optional();

export const searchQuerySchema = z.object({
  search: z.string().optional(),
});