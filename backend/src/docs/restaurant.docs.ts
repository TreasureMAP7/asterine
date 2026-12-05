/**
 * @swagger
 * tags:
 *   name: Restaurant
 *   description: Restaurant management, browsing, and owner operations
 */

/**
 * @swagger
 * /restaurants:
 *   get:
 *     summary: Get all active restaurants
 *     tags: [Restaurant]
 *     parameters:
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search restaurants by name, description, or address
 *     responses:
 *       200:
 *         description: List of restaurants retrieved successfully
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}:
 *   get:
 *     summary: Get a restaurant by ID
 *     tags: [Restaurant]
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *     responses:
 *       200:
 *         description: Restaurant retrieved successfully
 *       400:
 *         description: Invalid restaurant ID
 *       404:
 *         description: Restaurant not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants:
 *   post:
 *     summary: Create a new restaurant
 *     description: Creates a new restaurant and automatically updates the current user's role to 'owner'
 *     tags: [Restaurant]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - name
 *               - address
 *               - email
 *               - phone
 *               - deliveryFee
 *             properties:
 *               name:
 *                 type: string
 *                 example: "Asterine On Top"
 *               description:
 *                 type: string
 *                 example: "Serves high quality food with decent pricing."
 *               address:
 *                 type: string
 *                 example: "Jl. Merdeka No. 10, Jakarta"
 *               email:
 *                 type: string
 *                 example: "asterine@example.com"
 *               phone:
 *                 type: string
 *                 example: "081234567890"
 *               deliveryFee:
 *                 type: number
 *                 example: 10000
 *               image:
 *                 type: string
 *                 format: binary
 *                 description: Restaurant profile image (optional)
 *     responses:
 *       201:
 *         description: Restaurant created successfully
 *       400:
 *         description: Validation failed
 *       401:
 *         description: Unauthorized
 *       409:
 *         description: Restaurant email or phone already exists
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/me:
 *   patch:
 *     summary: Update current user's restaurant
 *     description: Update restaurant details. Requires at least one field to be provided.
 *     tags: [Restaurant]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *                 example: "Asterine On Top Updated"
 *               description:
 *                 type: string
 *                 example: "Now serving even better quality food."
 *               address:
 *                 type: string
 *                 example: "Jl. Sudirman No. 5, Jakarta"
 *               email:
 *                 type: string
 *                 example: "newasterine@example.com"
 *               phone:
 *                 type: string
 *                 example: "089876543210"
 *               deliveryFee:
 *                 type: number
 *                 example: 15000
 *     responses:
 *       200:
 *         description: Restaurant updated successfully
 *       400:
 *         description: Validation failed or no fields provided
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant
 *       409:
 *         description: Restaurant email or phone already exists
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/me/image:
 *   patch:
 *     summary: Update current user's restaurant image
 *     tags: [Restaurant]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - image
 *             properties:
 *               image:
 *                 type: string
 *                 format: binary
 *     responses:
 *       200:
 *         description: Restaurant image updated successfully
 *       400:
 *         description: Image is required or invalid
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant
 *       404:
 *         description: Restaurant not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/me:
 *   delete:
 *     summary: Delete current user's restaurant (soft delete)
 *     description: Soft deletes the restaurant and resets the user's role to 'user' and restaurantId to null.
 *     tags: [Restaurant]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Restaurant deleted successfully
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant
 *       500:
 *         description: Internal server error
 */
