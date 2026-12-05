import express from "express";
import swaggerUi from "swagger-ui-express";

import authRouter from "./routes/auth.route";
import orderRouter from "./routes/order.route";
import restaurantRouter from "./routes/restaurant.route";
import staffRouter from "./routes/staff.route";
import applicationRouter from "./routes/application.route";
import specs from "./config/swagger";
import cors from "cors";

const app = express();

app.use(
  cors({
    origin: true,
    methods: ["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  }),
);

app.use(express.json());

app.use("/api/v1/auth", authRouter);
app.use("/api/v1/orders", orderRouter);
app.use("/api/v1/restaurants", restaurantRouter);
app.use("/api/v1/staff", staffRouter);
app.use("/api/v1/applications", applicationRouter);

app.get("/api-docs.json", (req, res) => {
  res.json(specs);
});

app.get("/api-docs", (req, res) => {
  res.send(`
    <!DOCTYPE html>
    <html>
      <head>
        <title>Asterine API Documentation</title>
        <link
          rel="stylesheet"
          href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css"
        />
      </head>
      <body>
        <div id="swagger-ui"></div>

        <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
        <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-standalone-preset.js"></script>

        <script>
          window.onload = () => {
            SwaggerUIBundle({
              url: "/api-docs.json",
              dom_id: "#swagger-ui",
              presets: [
                SwaggerUIBundle.presets.apis,
                SwaggerUIStandalonePreset
              ],
              layout: "StandaloneLayout",
              validatorUrl: null
            });
          };
        </script>
      </body>
    </html>
  `);
});

app.get("/", (req, res) => {
  res.send(`
  Welcome to MCSME App,
  visit <a href="/api-docs">API Documentation</a>
  to get started.
`);
});

export default app;
