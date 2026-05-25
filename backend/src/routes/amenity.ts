import { FastifyInstance } from 'fastify';
import { verifyToken } from '../middleware/auth';

export default async function amenityRoutes(server: FastifyInstance) {
  // Get all amenities for a complex
  server.get('/complex/:complexId', async (request, reply) => {
    const { complexId } = request.params as { complexId: string };
    const amenities = await server.prisma.amenity.findMany({
      where: { complex_id: BigInt(complexId) }
    });
    return amenities;
  });

  // Create a new amenity (Authenticated)
  server.post('/', { preHandler: verifyToken }, async (request, reply) => {
    const data = request.body as any;
    const amenity = await server.prisma.amenity.create({
      data: {
        complex_id: BigInt(data.complex_id),
        name: data.name,
        rentable: data.rentable ?? false,
        price: BigInt(data.price || 0),
        // period is Unsupported("interval") in schema, might need special handling if we want to set it
      }
    });
    return amenity;
  });
}
