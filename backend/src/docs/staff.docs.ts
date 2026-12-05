/**
 * @swagger
 * tags:
 *   name: Staff
 *   description: Restaurant staff management (owner only)
 */

/**
 * @swagger
 * /staff:
 *   get:
 *     summary: Get all staff members
 *     description: Get all staff members working at the current user's restaurant. Only accessible by restaurant owners.
 *     tags: [Staff]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search staff by name, email, or phone number
 *     responses:
 *       200:
 *         description: Staff retrieved successfully
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /staff/{staffId}:
 *   get:
 *     summary: Get staff member by ID
 *     description: Get details of a specific staff member. Only accessible by the restaurant owner.
 *     tags: [Staff]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: staffId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the staff member
 *     responses:
 *       200:
 *         description: Staff retrieved successfully
 *       400:
 *         description: Invalid staff ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not have permission to view this staff
 *       404:
 *         description: Staff not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /staff/{staffId}:
 *   delete:
 *     summary: Remove staff member
 *     description: Soft delete a staff member and reset their role to 'user'. Only accessible by the restaurant owner.
 *     tags: [Staff]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: staffId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the staff member to remove
 *     responses:
 *       200:
 *         description: Staff deleted successfully
 *       400:
 *         description: Invalid staff ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not have permission to delete this staff
 *       404:
 *         description: Staff not found
 *       500:
 *         description: Internal server error
 */
