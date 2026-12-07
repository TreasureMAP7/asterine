/**
 * @swagger
 * tags:
 *   name: Order
 *   description: Order management, processing, and rating
 */

/**
 * @swagger
 * /orders:
 *   post:
 *     summary: Create a new order
 *     description: Creates a new order. If context is "customer", user info is auto-filled from JWT token. Customer info fields will be rejected if sent in customer context.
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - context
 *               - restaurantId
 *               - orderType
 *               - items
 *             properties:
 *               context:
 *                 type: string
 *                 enum: [customer, business]
 *                 description: "Use 'customer' for normal users, 'business' for walk-in orders created by staff/owner"
 *                 example: "customer"
 *               restaurantId:
 *                 type: integer
 *                 example: 1
 *               orderType:
 *                 type: string
 *                 enum: [delivery, pickup, walk_in]
 *                 example: "delivery"
 *               items:
 *                 type: array
 *                 description: "List of products in the order"
 *                 items:
 *                   type: object
 *                   required:
 *                     - productId
 *                     - quantity
 *                   properties:
 *                     productId:
 *                       type: integer
 *                       example: 5
 *                     quantity:
 *                       type: integer
 *                       example: 2
 *                     note:
 *                       type: string
 *                       description: "Note for this specific item"
 *                       example: "No spicy, extra cheese"
 *               deliveryAddress:
 *                 type: string
 *                 description: "Required if orderType is 'delivery'"
 *                 example: "Jl. Sudirman No. 10, Jakarta"
 *               note:
 *                 type: string
 *                 description: "General note for the entire order"
 *                 example: "Please ring the doorbell"
 *     responses:
 *       201:
 *         description: Order created successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: "Order created successfully"
 *                 data:
 *                   type: object
 *                   properties:
 *                     order:
 *                       $ref: '#/components/schemas/OrderWithItems' # Asumsikan kamu punya schema ini
 *       400:
 *         description: Validation failed, insufficient stock, or customer info provided in customer context
 *       403:
 *         description: Forbidden (e.g., business context but not owner of the restaurant)
 *       404:
 *         description: Restaurant or Product not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders:
 *   get:
 *     summary: Get orders
 *     description: Get orders based on scope. 'customer' returns user's own orders, 'business' returns all orders for the user's restaurant.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: scope
 *         schema:
 *           type: string
 *           enum: [customer, business]
 *           default: customer
 *         description: The scope of orders to retrieve
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search orders by customer name, phone, email, or note
 *     responses:
 *       200:
 *         description: Orders retrieved successfully
 *       403:
 *         description: Forbidden - Business scope requires restaurant ownership
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders/statistics:
 *   get:
 *     summary: Get overall order statistics
 *     description: Get comprehensive all-time order statistics for the user's restaurant (includes 7-day daily sales chart data). Requires staff or owner role.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Statistics retrieved successfully
 *       403:
 *         description: Forbidden - Requires staff/owner role and restaurant ownership
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders/{orderId}:
 *   get:
 *     summary: Get order by ID
 *     description: Get details of a specific order. Accessible by the customer who made the order or the restaurant staff/owner.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: orderId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the order
 *     responses:
 *       200:
 *         description: Order retrieved successfully
 *       400:
 *         description: Invalid order ID
 *       403:
 *         description: Forbidden - You do not have permission to view this order
 *       404:
 *         description: Order not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders/{orderId}:
 *   delete:
 *     summary: Cancel an order
 *     description: Cancel a pending or preparing order. Automatically restores product stock. Accessible by the customer or restaurant staff/owner.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: orderId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the order to cancel
 *     responses:
 *       200:
 *         description: Order cancelled successfully
 *       400:
 *         description: Cannot cancel completed or already cancelled orders
 *       403:
 *         description: Forbidden - You do not have permission to cancel this order
 *       404:
 *         description: Order not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders/{orderId}/status:
 *   patch:
 *     summary: Update order status
 *     description: Update the status of an order. Valid transitions start from pending, then preparing, completed. Requires staff/owner role of the restaurant.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: orderId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the order
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - status
 *             properties:
 *               status:
 *                 type: string
 *                 enum: [preparing, completed]
 *                 example: "preparing"
 *     responses:
 *       200:
 *         description: Order status updated successfully
 *       400:
 *         description: Invalid status transition or validation failed
 *       403:
 *         description: Forbidden - This order is not from your restaurant
 *       404:
 *         description: Order not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /orders/{orderId}/rating:
 *   post:
 *     summary: Rate an order
 *     description: Submit a rating (1-5) for a completed order. Can only be done once per order by the customer who made it.
 *     tags: [Order]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: orderId
 *         required:
 *           true
 *         schema:
 *           type: integer
 *         description: The ID of the completed order
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - rating
 *             properties:
 *               rating:
 *                 type: integer
 *                 minimum: 1
 *                 maximum: 5
 *                 example: 5
 *     responses:
 *       200:
 *         description: Order rated successfully
 *       400:
 *         description: Order is not completed or has already been rated
 *       403:
 *         description: Forbidden - You can only rate your own orders
 *       404:
 *         description: Order not found
 *       500:
 *         description: Internal server error
 */
