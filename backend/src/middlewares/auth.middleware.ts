import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";
import { db } from "../config/db";
import { and, eq } from "drizzle-orm";
import { usersTable } from "../config/schema";

export interface AuthRequest extends Request {
  user?: {
    id: number;
    username: string;
    role: string;
    restaurantId: number | null;
  };
}

export const authenticate = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction,
) => {
  const authHeader = req.headers.authorization;

  if (!authHeader?.startsWith("Bearer ")) {
    return res.status(401).json({
      success: false,
      message: "Authorization token is required",
    });
  }

  const token = authHeader.split(" ")[1];

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET as string) as {
      id: number;
    };

    const user = await db.query.usersTable.findFirst({
      where: and(
        eq(usersTable.id, decoded.id),
        eq(usersTable.isDeleted, false),
      ),
    });

    if (!user) {
      return res.status(401).json({
        success: false,
        message: "User not found, please log in or register",
      });
    }

    req.user = {
      id: user.id,
      username: user.username,
      role: user.role,
      restaurantId: user.restaurantId,
    };

    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: "Invalid or expired token, please log in",
    });
  }
};
