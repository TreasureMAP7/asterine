import swaggerJsdoc, { type OAS3Options } from "swagger-jsdoc";
import OpenAPIV3 from "openapi-types";
import fs from "fs";
import path from "path";

const options: swaggerJsdoc.OAS3Options = {
  definition: {
    openapi: "3.0.3",
    info: {
      title: "Asterine API",
      version: "1.0.0",
      description: "API documentation for Asterine",
    },
    servers: [
      {
        url: "https://asterine.vercel.app/api/v1",
        description: "Production Server",
      },
      {
        url: "http://localhost:5000/api/v1",
        description: "Development Server",
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: "http",
          scheme: "bearer",
          bearerFormat: "JWT",
        },
      },
    },
  },
  apis: ["src/docs/*.ts"],
};

const specs = swaggerJsdoc(options);

const docsDir = path.resolve(process.cwd(), "src/docs");

console.log("CWD:", process.cwd());
console.log("Docs directory:", docsDir);
console.log("Docs exists:", fs.existsSync(docsDir));

if (fs.existsSync(docsDir)) {
  console.log("Docs files:", fs.readdirSync(docsDir));
}

console.log("Swagger paths:", JSON.stringify(specs, null, 2));

export default specs;
