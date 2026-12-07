import swaggerJsdoc, { type OAS3Options } from "swagger-jsdoc";

const options: swaggerJsdoc.OAS3Options = {
  definition: {
    openapi: "3.0.3",
    info: {
      title: "Asterine API",
      version: "1.1.0",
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
  apis: ["backend/src/docs/*.ts"],
};

const specs = swaggerJsdoc(options);

export default specs;
