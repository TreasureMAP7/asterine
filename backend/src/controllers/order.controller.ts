import { Response } from "express";
import { AuthRequest } from "../middlewares/auth.middleware";
import {
  createOrderSchema,
  createRatingSchema,
  getStatisticsSchema,
  orderIdSchema,
  updateOrderStatusSchema,
} from "../validations/order.validation";
import { db } from "../config/db";
import { and, eq, inArray, like, or, sql } from "drizzle-orm";
import {
  orderItemsTable,
  ordersTable,
  productsTable,
  restaurantsTable,
  usersTable,
} from "../config/schema";

export class OrderController {
  createOrder = async (req: AuthRequest, res: Response) => {
    try {
      const validation = createOrderSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const {
        context,
        restaurantId,
        orderType,
        items,
        customerName,
        customerPhone,
        customerEmail,
        deliveryAddress,
        note,
      } = validation.data;

      const { id: userId, role, restaurantId: userRestaurantId } = req.user!;

      if (context === "business") {
        if (!userRestaurantId || userRestaurantId !== restaurantId) {
          return res.status(403).json({
            success: false,
            message: "You can only create orders for your own restaurant",
          });
        }
      }

      if (orderType === "delivery" && !deliveryAddress) {
        return res.status(400).json({
          success: false,
          message: "Delivery address is required for delivery orders",
        });
      }

      if (
        context === "customer" &&
        (customerName || customerPhone || customerEmail)
      ) {
        return res.status(400).json({
          success: false,
          message: "Customer info cannot be specified in customer context",
        });
      }

      const result = await db.transaction(async (tx) => {
        const restaurant = await tx.query.restaurantsTable.findFirst({
          where: and(
            eq(restaurantsTable.id, restaurantId),
            eq(restaurantsTable.isDeleted, false),
          ),
        });

        if (!restaurant) {
          throw new Error("Restaurant not found");
        }

        let finalCustomerName = customerName;
        let finalCustomerPhone = customerPhone;
        let finalCustomerEmail = customerEmail;
        let customerId: number | null = null;

        if (context === "customer") {
          customerId = userId;

          const customer = await tx.query.usersTable.findFirst({
            where: eq(usersTable.id, userId),
          });

          if (!customer) {
            throw new Error("Customer not found");
          }

          finalCustomerName = customer.username;
          finalCustomerPhone = customer.phone;
          finalCustomerEmail = customer.email;
        } else {
          if (customerEmail) {
            const customer = await tx.query.usersTable.findFirst({
              where: eq(usersTable.email, customerEmail),
            });

            if (!customer) {
              throw new Error("Customer with this email not found");
            }

            customerId = customer.id;
            finalCustomerName = customer.username;
            finalCustomerPhone = customer.phone;
            finalCustomerEmail = customer.email;
          } else {
            if (!customerName || !customerPhone) {
              throw new Error(
                "Customer name and phone are required for walk-in orders",
              );
            }
          }
        }

        let subtotal = 0;
        const orderItemsData: {
          productId: number;
          productName: string;
          productPrice: string;
          quantity: number;
          subtotal: string;
          note?: string;
        }[] = [];

        for (const item of items) {
          const product = await tx.query.productsTable.findFirst({
            where: and(
              eq(productsTable.id, item.productId),
              eq(productsTable.restaurantId, restaurantId),
              eq(productsTable.isDeleted, false),
            ),
          });

          if (!product) {
            throw new Error(`Product ${item.productId} not found`);
          }

          if (product.stock < item.quantity) {
            throw new Error(`Insufficient stock for ${product.name}`);
          }

          const price = parseFloat(product.price || "0");
          const itemSubtotal = price * item.quantity;
          subtotal += itemSubtotal;

          orderItemsData.push({
            productId: product.id,
            productName: product.name,
            productPrice: String(price),
            quantity: item.quantity,
            subtotal: String(itemSubtotal),
            note: item.note,
          });
        }

        const deliveryFee =
          orderType === "delivery"
            ? parseFloat(restaurant.deliveryFee || "0")
            : 0;
        const total = subtotal + deliveryFee;

        const [insertedOrder] = await tx
          .insert(ordersTable)
          .values({
            restaurantId,
            createdBy: userId,
            customerId,
            orderType,
            customerName: finalCustomerName,
            customerPhone: finalCustomerPhone,
            customerEmail: finalCustomerEmail,
            status: "pending",
            subtotal: String(subtotal),
            deliveryAddress,
            deliveryFee: String(deliveryFee),
            total: String(total),
            note,
          })
          .$returningId();

        await tx.insert(orderItemsTable).values(
          orderItemsData.map((item) => ({
            orderId: insertedOrder.id,
            ...item,
          })),
        );

        for (const item of items) {
          const [result] = await tx
            .update(productsTable)
            .set({ stock: sql`${productsTable.stock} - ${item.quantity}` })
            .where(
              and(
                eq(productsTable.id, item.productId),
                sql`${productsTable.stock} >= ${item.quantity}`,
              ),
            );

          if (!result.affectedRows) {
            throw new Error(
              `Failed to reduce stock for product ${item.productId}`,
            );
          }
        }

        const newOrder = await tx.query.ordersTable.findFirst({
          where: eq(ordersTable.id, insertedOrder.id),
        });
        const orderItems = await tx.query.orderItemsTable.findMany({
          where: eq(orderItemsTable.orderId, insertedOrder.id),
        });

        return { newOrder, orderItems };
      });

      return res.status(201).json({
        success: true,
        message: "Order created successfully",
        data: {
          order: {
            ...result.newOrder,
            items: result.orderItems,
          },
        },
      });
    } catch (error) {
      console.error("Create order error:", error);
      if (error instanceof Error) {
        const message = error.message;
        const status = message.toLowerCase().includes("not found") ? 404 : 400;

        return res.status(status).json({
          success: false,
          message,
        });
      }

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getOrders = async (req: AuthRequest, res: Response) => {
    try {
      const scope = req.query.scope === "business" ? "business" : "customer";
      const { id: userId, role, restaurantId: userRestaurantId } = req.user!;
      const { search } = req.query;

      let whereConditions: any[] = [];

      if (scope === "business") {
        if (!userRestaurantId) {
          return res.status(403).json({
            success: false,
            message: "You do not own or work in any restaurant",
          });
        }
        whereConditions.push(eq(ordersTable.restaurantId, userRestaurantId));
      } else {
        whereConditions.push(eq(ordersTable.customerId, userId));
      }

      if (search && typeof search === "string") {
        whereConditions.push(
          or(
            like(ordersTable.customerName, `%${search}%`),
            like(ordersTable.customerPhone, `%${search}%`),
            like(ordersTable.customerEmail, `%${search}%`),
            like(ordersTable.note, `%${search}%`),
          )!,
        );
      }

      const orders = await db.query.ordersTable.findMany({
        where: and(...whereConditions),
      });

      return res.status(200).json({
        success: true,
        message: "Orders retrieved successfully",
        data: {
          orders: orders.map((order) => ({
            id: order.id,
            restaurantId: order.restaurantId,
            createdBy: order.createdBy,
            customerId: order.customerId,
            orderType: order.orderType,
            customerName: order.customerName,
            customerPhone: order.customerPhone,
            customerEmail: order.customerEmail,
            status: order.status,
            subtotal: order.subtotal,
            deliveryAddress: order.deliveryAddress,
            deliveryFee: order.deliveryFee,
            total: order.total,
            note: order.note,
            rating: order.rating,
            ratedAt: order.ratedAt,
            createdAt: order.createdAt,
            updatedAt: order.updatedAt,
          })),
        },
      });
    } catch (error) {
      console.error("Get orders error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getOrderById = async (req: AuthRequest, res: Response) => {
    try {
      const params = orderIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { orderId } = params.data;
      const scope = req.query.scope === "business" ? "business" : "customer";
      const { id: userId, restaurantId: userRestaurantId } = req.user!;

      const order = await db.query.ordersTable.findFirst({
        where: eq(ordersTable.id, orderId),
      });

      if (!order) {
        return res.status(404).json({
          success: false,
          message: "Order not found",
        });
      }

      if (scope === "business") {
        if (!userRestaurantId || order.restaurantId !== userRestaurantId) {
          return res.status(403).json({
            success: false,
            message: "This order is not your restaurant's order",
          });
        }
      } else {
        if (order.customerId !== userId) {
          return res.status(403).json({
            success: false,
            message: "This order is not your order",
          });
        }
      }

      const orderItems = await db.query.orderItemsTable.findMany({
        where: eq(orderItemsTable.orderId, orderId),
      });

      return res.status(200).json({
        success: true,
        message: "Order retrieved successfully",
        data: {
          order: {
            id: order.id,
            restaurantId: order.restaurantId,
            createdBy: order.createdBy,
            customerId: order.customerId,
            orderType: order.orderType,
            customerName: order.customerName,
            customerPhone: order.customerPhone,
            customerEmail: order.customerEmail,
            status: order.status,
            subtotal: order.subtotal,
            deliveryAddress: order.deliveryAddress,
            deliveryFee: order.deliveryFee,
            total: order.total,
            note: order.note,
            createdAt: order.createdAt,
            updatedAt: order.updatedAt,
            items: orderItems.map((item) => ({
              id: item.id,
              productId: item.productId,
              productName: item.productName,
              productPrice: item.productPrice,
              quantity: item.quantity,
              subtotal: item.subtotal,
              note: item.note,
              createdAt: item.createdAt,
              updatedAt: item.updatedAt,
            })),
          },
        },
      });
    } catch (error) {
      console.error("Get order by ID error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  updateOrderStatus = async (req: AuthRequest, res: Response) => {
    try {
      const params = orderIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { orderId } = params.data;

      const validation = updateOrderStatusSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { status } = validation.data;
      const { restaurantId: userRestaurantId } = req.user!;

      const order = await db.query.ordersTable.findFirst({
        where: eq(ordersTable.id, orderId),
      });

      if (!order) {
        return res.status(404).json({
          success: false,
          message: "Order not found",
        });
      }

      if (order.restaurantId !== userRestaurantId) {
        return res.status(403).json({
          success: false,
          message: "This order is not your restaurant's order",
        });
      }

      const validTransitions: Record<string, string[]> = {
        pending: ["preparing"],
        preparing: ["completed"],
        completed: [],
        cancelled: [],
      };

      if (!validTransitions[order.status]?.includes(status)) {
        return res.status(400).json({
          success: false,
          message: `Cannot change status from ${order.status} to ${status}`,
        });
      }

      await db
        .update(ordersTable)
        .set({ status })
        .where(eq(ordersTable.id, orderId));

      return res.status(200).json({
        success: true,
        message: `Order status updated to ${status} successfully`,
      });
    } catch (error) {
      console.error("Update order status error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  cancelOrder = async (req: AuthRequest, res: Response) => {
    try {
      const params = orderIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { orderId } = params.data;
      const scope = req.query.scope === "business" ? "business" : "customer";
      const { id: userId, role, restaurantId: userRestaurantId } = req.user!;

      const order = await db.query.ordersTable.findFirst({
        where: eq(ordersTable.id, orderId),
      });

      if (!order) {
        return res.status(404).json({
          success: false,
          message: "Order not found",
        });
      }

      if (scope === "business") {
        if (!userRestaurantId || order.restaurantId !== userRestaurantId) {
          return res.status(403).json({
            success: false,
            message: "This order is not your restaurant's order",
          });
        }
      } else {
        if (order.customerId !== userId) {
          return res
            .status(403)
            .json({ success: false, message: "This is not your order" });
        }
      }

      if (order.status === "completed") {
        return res.status(400).json({
          success: false,
          message: "Cannot cancel completed order",
        });
      }

      if (order.status === "cancelled") {
        return res.status(400).json({
          success: false,
          message: "Order is already cancelled",
        });
      }

      await db.transaction(async (tx) => {
        await tx
          .update(ordersTable)
          .set({ status: "cancelled" })
          .where(eq(ordersTable.id, orderId));

        const orderItems = await tx.query.orderItemsTable.findMany({
          where: eq(orderItemsTable.orderId, orderId),
        });

        for (const item of orderItems) {
          await tx
            .update(productsTable)
            .set({ stock: sql`${productsTable.stock} + ${item.quantity}` })
            .where(eq(productsTable.id, item.productId));
        }
      });

      return res.status(200).json({
        success: true,
        message: "Order cancelled successfully",
      });
    } catch (error) {
      console.error("Cancel order error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  createRating = async (req: AuthRequest, res: Response) => {
    try {
      const params = orderIdSchema.safeParse(req.params);

      if (!params.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: params.error.issues,
        });
      }

      const { orderId } = params.data;

      const validation = createRatingSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Validation failed",
          errors: validation.error.issues,
        });
      }

      const { rating } = validation.data;
      const { id: userId } = req.user!;

      const order = await db.query.ordersTable.findFirst({
        where: eq(ordersTable.id, orderId),
      });

      if (!order) {
        return res.status(404).json({
          success: false,
          message: "Order not found",
        });
      }

      if (order.customerId !== userId) {
        return res.status(403).json({
          success: false,
          message: "Forbidden: You can only rate your own orders",
        });
      }

      if (order.status !== "completed") {
        return res.status(400).json({
          success: false,
          message: "Only completed orders can be rated",
        });
      }

      if (order.rating !== null) {
        return res.status(400).json({
          success: false,
          message: "This order has already been rated",
        });
      }

      await db
        .update(ordersTable)
        .set({
          rating,
          ratedAt: new Date(),
        })
        .where(eq(ordersTable.id, orderId));

      return res.status(200).json({
        success: true,
        message: "Order rated successfully",
        data: {
          orderId: order.id,
          rating,
        },
      });
    } catch (error) {
      console.error("Create rating error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  getOrderStatistics = async (req: AuthRequest, res: Response) => {
    try {
      const { restaurantId: userRestaurantId } = req.user!;

      if (!userRestaurantId) {
        return res.status(403).json({
          success: false,
          message: "You do not own or work in any restaurant",
        });
      }

      const restaurant = await db.query.restaurantsTable.findFirst({
        where: eq(restaurantsTable.id, userRestaurantId),
      });

      if (!restaurant) {
        return res.status(404).json({
          success: false,
          message: "Restaurant not found",
        });
      }

      const restaurantCreatedAt = new Date(restaurant.createdAt!);
      const today = new Date();
      const daysSinceCreation = Math.max(
        1,
        Math.ceil(
          (today.getTime() - restaurantCreatedAt.getTime()) /
            (1000 * 60 * 60 * 24),
        ),
      );

      const allOrders = await db.query.ordersTable.findMany({
        where: eq(ordersTable.restaurantId, userRestaurantId),
      });

      const pendingOrders = allOrders.filter(
        (o) => o.status === "pending",
      ).length;
      const preparingOrders = allOrders.filter(
        (o) => o.status === "preparing",
      ).length;
      const completedOrders = allOrders.filter((o) => o.status === "completed");
      const cancelledOrders = allOrders.filter(
        (o) => o.status === "cancelled",
      ).length;

      const totalOrders = allOrders.length;
      const totalRevenue = completedOrders.reduce(
        (sum, order) => sum + parseFloat(order.total || "0"),
        0,
      );
      const averageOrderValue =
        completedOrders.length > 0 ? totalRevenue / completedOrders.length : 0;

      const completedOrderIds = completedOrders.map((o) => o.id);
      const orderItems =
        completedOrderIds.length > 0
          ? await db.query.orderItemsTable.findMany({
              where: inArray(orderItemsTable.orderId, completedOrderIds),
            })
          : [];

      const totalItemsSold = orderItems.reduce(
        (sum, item) => sum + item.quantity,
        0,
      );

      const productStats = new Map<
        number,
        {
          productId: number;
          productName: string;
          totalSold: number;
          totalRevenue: number;
        }
      >();

      for (const item of orderItems) {
        const existing = productStats.get(item.productId);

        if (existing) {
          existing.totalSold += item.quantity;
          existing.totalRevenue += parseFloat(item.subtotal || "0");
        } else {
          productStats.set(item.productId, {
            productId: item.productId,
            productName: item.productName,
            totalSold: item.quantity,
            totalRevenue: parseFloat(item.subtotal || "0"),
          });
        }
      }

      const bestSellingProducts = Array.from(productStats.values())
        .sort((a, b) => b.totalSold - a.totalSold)
        .slice(0, 5)
        .map((p) => ({
          productId: p.productId,
          productName: p.productName,
          totalSold: p.totalSold,
          totalRevenue: String(p.totalRevenue),
        }));

      const daysToShow = Math.min(daysSinceCreation, 7);
      const startDate = new Date(today);
      startDate.setDate(startDate.getDate() - (daysToShow - 1));

      startDate.setHours(0, 0, 0, 0);

      const recentOrders = await db.query.ordersTable.findMany({
        where: and(
          eq(ordersTable.restaurantId, userRestaurantId),
          eq(ordersTable.status, "completed"),
          sql`${ordersTable.createdAt} >= ${startDate}`,
        ),
      });

      const dailySales = [];

      for (let i = daysToShow - 1; i >= 0; i--) {
        const date = new Date(today);
        date.setDate(date.getDate() - i);

        const startOfDay = new Date(date);
        startOfDay.setHours(0, 0, 0, 0);

        const endOfDay = new Date(date);
        endOfDay.setHours(23, 59, 59, 999);

        const dateStr = date.toISOString().split("T")[0];

        const dayOrders = recentOrders.filter((order) => {
          const orderDate = new Date(order.createdAt!);
          return orderDate >= startOfDay && orderDate <= endOfDay;
        });

        const dayRevenue = dayOrders.reduce(
          (sum, order) => sum + parseFloat(order.total || "0"),
          0,
        );

        dailySales.push({
          date: dateStr,
          revenue: String(dayRevenue),
          orderCount: dayOrders.length,
        });
      }

      const averageDailyRevenue =
        daysSinceCreation > 0 ? totalRevenue / daysSinceCreation : 0;

      const totalRevenueLast7Days = dailySales.reduce(
        (sum, day) => sum + parseFloat(day.revenue || "0"),
        0,
      );
      const averageDailyRevenueLast7Days =
        daysToShow > 0 ? totalRevenueLast7Days / daysToShow : 0;

      const ratedOrders = completedOrders.filter((o) => o.rating !== null);
      const totalRatings = ratedOrders.length;
      const averageRating =
        totalRatings > 0
          ? ratedOrders.reduce((sum, order) => sum + (order.rating || 0), 0) /
            totalRatings
          : 0;

      return res.status(200).json({
        success: true,
        message: "Statistics retrieved successfully",
        statistics: {
          totalOrders,
          totalRevenue: String(totalRevenue),
          averageOrderValue: String(averageOrderValue),
          totalItemsSold,
          pendingOrders,
          preparingOrders,
          completedOrders: completedOrders.length,
          cancelledOrders,
          averageDailyRevenue: String(averageDailyRevenue),
          averageDailyRevenueLast7Days: String(averageDailyRevenueLast7Days),
          averageRating: Number(averageRating.toFixed(1)),
          totalRatings,
        },
        dailySales,
        bestSellingProducts,
      });
    } catch (error) {
      console.error("Get order statistics error:", error);
      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new OrderController();
