/**
 * @swagger
 * tags:
 *   name: Category
 *   description: Restaurant menu category management
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/categories:
 *   get:
 *     summary: Get all categories for a restaurant
 *     description: Get all active categories for the specified restaurant. Public endpoint.
 *     tags: [Category]
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search categories by name or description
 *     responses:
 *       200:
 *         description: Categories retrieved successfully
 *       400:
 *         description: Invalid restaurant ID
 *       404:
 *         description: Restaurant not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/categories/{categoryId}:
 *   get:
 *     summary: Get category by ID
 *     description: Get details of a specific category. Public endpoint.
 *     tags: [Category]
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *       - in: path
 *         name: categoryId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the category
 *     responses:
 *       200:
 *         description: Category retrieved successfully
 *       400:
 *         description: Invalid category ID
 *       404:
 *         description: Category not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/categories:
 *   post:
 *     summary: Create a new category
 *     description: Create a new category for the specified restaurant. Only accessible by staff/owner of the restaurant.
 *     tags: [Category]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - name
 *             properties:
 *               name:
 *                 type: string
 *                 example: "Main Course"
 *               description:
 *                 type: string
 *                 example: "Hearty and satisfying main dishes."
 *     responses:
 *       201:
 *         description: Category created successfully
 *       400:
 *         description: Validation failed
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Restaurant not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/categories/{categoryId}:
 *   patch:
 *     summary: Update category
 *     description: Update category details. Requires at least one field. Only accessible by staff/owner of the restaurant.
 *     tags: [Category]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *       - in: path
 *         name: categoryId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the category
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *                 example: "Premium Main Course"
 *               description:
 *                 type: string
 *                 example: "Upgraded hearty and satisfying main dishes."
 *     responses:
 *       200:
 *         description: Category updated successfully
 *       400:
 *         description: Validation failed or no fields provided
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Category not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/categories/{categoryId}:
 *   delete:
 *     summary: Delete category
 *     description: Soft delete a category. Only accessible by staff/owner of the restaurant.
 *     tags: [Category]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *       - in: path
 *         name: categoryId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the category
 *     responses:
 *       200:
 *         description: Category deleted successfully
 *       400:
 *         description: Invalid category ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Category not found
 *       500:
 *         description: Internal server error
 */