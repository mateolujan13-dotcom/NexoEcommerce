export class AppError extends Error {
  constructor(
    public statusCode: number,
    message: string,
    public code?: string
  ) {
    super(message);
    this.name = "AppError";
  }
}

export function handlePrismaError(error: unknown): AppError {
  if (error instanceof AppError) return error;

  const msg = String(error);
  if (msg.includes("45000") || msg.includes("SIGNAL")) {
    const match = msg.match(/SQLSTATE\[45000\]: (.*?)(?:\n|$)/);
    const userMessage = match ? match[1].trim() : "Regla de negocio violada";
    return new AppError(409, userMessage, "BUSINESS_RULE");
  }

  if (msg.includes("Unique constraint")) {
    return new AppError(409, "El recurso ya existe", "CONFLICT");
  }

  if (msg.includes("Foreign key constraint")) {
    return new AppError(400, "Referencia inválida", "FK_VIOLATION");
  }

  console.error("[DB Error]", error);
  return new AppError(500, "Error interno del servidor", "INTERNAL");
}
