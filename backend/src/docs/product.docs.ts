/**
 * @swagger
 * tags:
 *   name: Product
 *   description: Restaurant product management
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products:
 *   get:
 *     summary: Get all products for a restaurant
 *     description: Get all active products for the specified restaurant. Supports searching by product name, description, or category name.
 *     tags: [Product]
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
 *         description: Search products by name, description, or category name
 *     responses:
 *       200:
 *         description: Products retrieved successfully
 *       400:
 *         description: Invalid restaurant ID
 *       404:
 *         description: Restaurant not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products/{productId}:
 *   get:
 *     summary: Get product by ID
 *     description: Get details of a specific product. Public endpoint.
 *     tags: [Product]
 *     parameters:
 *       - in: path
 *         name: restaurantId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the restaurant
 *       - in: path
 *         name: productId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the product
 *     responses:
 *       200:
 *         description: Product retrieved successfully
 *       400:
 *         description: Invalid product ID
 *       404:
 *         description: Product not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products:
 *   post:
 *     summary: Create a new product
 *     description: Create a new product for the specified restaurant. Image upload is optional. Only accessible by staff/owner of the restaurant.
 *     tags: [Product]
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
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - categoryId
 *               - name
 *               - price
 *               - stock
 *             properties:
 *               categoryId:
 *                 type: integer
 *                 example: 1
 *               name:
 *                 type: string
 *                 example: "Signature Truffle Pasta"
 *               description:
 *                 type: string
 *                 example: "Fresh handmade pasta with black truffle cream sauce."
 *               price:
 *                 type: number
 *                 example: 85000
 *               stock:
 *                 type: integer
 *                 example: 50
 *               image:
 *                 type: string
 *                 format: binary
 *                 description: Product image (optional)
 *     responses:
 *       201:
 *         description: Product created successfully
 *       400:
 *         description: Validation failed
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Category not found or does not belong to this restaurant
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products/{productId}:
 *   patch:
 *     summary: Update product
 *     description: Update product details. Requires at least one field. Only accessible by staff/owner of the restaurant.
 *     tags: [Product]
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
 *         name: productId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the product
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               categoryId:
 *                 type: integer
 *                 example: 1
 *               name:
 *                 type: string
 *                 example: "Signature Truffle Pasta (Spicy)"
 *               description:
 *                 type: string
 *                 example: "Now with a hint of chili flakes."
 *               price:
 *                 type: number
 *                 example: 90000
 *               stock:
 *                 type: integer
 *                 example: 45
 *     responses:
 *       200:
 *         description: Product updated successfully
 *       400:
 *         description: Validation failed or no fields provided
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Product not found or category not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products/{productId}/image:
 *   patch:
 *     summary: Update product image only
 *     description: Update only the product image. Only accessible by staff/owner of the restaurant.
 *     tags: [Product]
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
 *         name: productId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the product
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
 *         description: Product image updated successfully
 *       400:
 *         description: Image is required or invalid
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Product not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /restaurants/{restaurantId}/products/{productId}:
 *   delete:
 *     summary: Delete product
 *     description: Soft delete a product. Only accessible by staff/owner of the restaurant.
 *     tags: [Product]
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
 *         name: productId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the product
 *     responses:
 *       200:
 *         description: Product deleted successfully
 *       400:
 *         description: Invalid product ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own or work in this restaurant
 *       404:
 *         description: Product not found
 *       500:
 *         description: Internal server error
 */
