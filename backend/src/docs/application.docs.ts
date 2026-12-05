/**
 * @swagger
 * tags:
 *   name: Application
 *   description: Employment and resignation application management
 */

/**
 * @swagger
 * /applications:
 *   post:
 *     summary: Create employment application
 *     description: Apply to work at a restaurant. File upload is optional (CV/portfolio).
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - restaurantId
 *               - message
 *             properties:
 *               restaurantId:
 *                 type: integer
 *                 example: 1
 *               message:
 *                 type: string
 *                 example: "Saya tertarik untuk bekerja di restoran Anda"
 *               file:
 *                 type: string
 *                 format: binary
 *                 description: CV or portfolio file (optional)
 *     responses:
 *       201:
 *         description: Employment application created successfully
 *       400:
 *         description: Validation failed
 *       401:
 *         description: Unauthorized
 *       404:
 *         description: Restaurant not found
 *       409:
 *         description: You already have a pending application for this restaurant
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /applications/resign:
 *   post:
 *     summary: Create resignation application
 *     description: Submit resignation request from current restaurant. Only accessible by staff members.
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - message
 *             properties:
 *               message:
 *                 type: string
 *                 example: "Saya ingin mengundurkan diri karena alasan pribadi"
 *               file:
 *                 type: string
 *                 format: binary
 *                 description: Resignation letter file (optional)
 *     responses:
 *       201:
 *         description: Resignation application created successfully
 *       400:
 *         description: Validation failed or not currently employed
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - Only staff can resign, owner cannot resign
 *       409:
 *         description: You already have a pending resignation request
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /applications/me:
 *   get:
 *     summary: Get my applications
 *     description: Get all applications submitted by the current user
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: status
 *         schema:
 *           type: string
 *           enum: [pending, approved, rejected]
 *         description: Filter by application status (optional)
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search applications by message or file name
 *     responses:
 *       200:
 *         description: Applications retrieved successfully
 *       401:
 *         description: Unauthorized
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /applications:
 *   get:
 *     summary: Get all applications for my restaurant
 *     description: Get all applications for the restaurant owned by the current user
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: status
 *         schema:
 *           type: string
 *           enum: [pending, approved, rejected]
 *         description: Filter by application status (optional)
 *       - in: query
 *         name: search
 *         schema:
 *           type: string
 *         description: Search applications by message or file name
 *     responses:
 *       200:
 *         description: Applications retrieved successfully
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /applications/{applicationId}:
 *   get:
 *     summary: Get application by ID
 *     description: Get details of a specific application. Accessible by the applicant or the restaurant owner.
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: applicationId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the application
 *     responses:
 *       200:
 *         description: Application retrieved successfully
 *       400:
 *         description: Invalid application ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not have permission to view this application
 *       404:
 *         description: Application not found
 *       500:
 *         description: Internal server error
 */

/**
 * @swagger
 * /applications/{applicationId}/status:
 *   patch:
 *     summary: Update application status
 *     description: Approve or reject an application. If approved, the user's role and restaurantId will be updated accordingly. Only accessible by restaurant owners.
 *     tags: [Application]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: applicationId
 *         required: true
 *         schema:
 *           type: integer
 *         description: The ID of the application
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
 *                 enum: [approved, rejected]
 *                 example: "approved"
 *     responses:
 *       200:
 *         description: Application status updated successfully
 *       400:
 *         description: Validation failed or application has already been processed
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Forbidden - You do not own any restaurant or do not have permission
 *       404:
 *         description: Application not found
 *       500:
 *         description: Internal server error
 */