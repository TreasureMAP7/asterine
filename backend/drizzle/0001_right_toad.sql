ALTER TABLE `restaurants` DROP INDEX `restaurants_email_unique`;--> statement-breakpoint
ALTER TABLE `restaurants` DROP INDEX `restaurants_phone_unique`;--> statement-breakpoint
ALTER TABLE `users` DROP INDEX `users_email_unique`;--> statement-breakpoint
ALTER TABLE `users` DROP INDEX `users_phone_unique`;--> statement-breakpoint
ALTER TABLE `orders` ADD `rating` int;--> statement-breakpoint
ALTER TABLE `orders` ADD `rated_at` timestamp;