import { z } from "zod";

export const createEmploymentSchema = z.object({
  restaurantId: z.coerce
    .number()
    .int("Restaurant ID must be an integer")
    .positive("Restaurant ID must be a positive number"),

  message: z
    .string()
    .min(1, "Message is required")
    .max(2000, "Message can't be more than 2000 characters"),
});

export const createResignationSchema = z.object({
  message: z
    .string()
    .min(1, "Message is required")
    .max(2000, "Message can't be more than 2000 characters"),
});

export const applicationIdSchema = z.object({
  applicationId: z.coerce
    .number()
    .int("Application ID must be an integer")
    .positive("Application ID must be a positive number"),
});

export const updateApplicationStatusSchema = z.object({
  status: z.enum(["approved", "rejected"], {
    error: "Status must be either 'approved' or 'rejected'",
  }),
});

export const searchQuerySchema = z.object({
  search: z.string().optional(),
});
