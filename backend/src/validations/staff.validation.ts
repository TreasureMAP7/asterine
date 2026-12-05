import { z } from "zod";

export const staffIdSchema = z.object({
  staffId: z.coerce
    .number()
    .int("Staff ID must be an integer")
    .positive("Staff ID must be a positive number"),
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