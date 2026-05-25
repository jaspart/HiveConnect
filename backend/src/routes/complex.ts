import { FastifyInstance } from 'fastify';
import { verifyToken } from '../middleware/auth';

export default async function complexRoutes(server: FastifyInstance) {
  // Get all complexes (Public or authenticated)
  server.get('/', async (request, reply) => {
    const complexes = await server.prisma.complex.findMany();
    return complexes;
  });

  // Get a specific complex
  server.get('/:id', async (request, reply) => {
    const { id } = request.params as { id: string };
    const complex = await server.prisma.complex.findUnique({
      where: { id: BigInt(id) },
      include: {
        buildings: true,
        amenities: true
      }
    });

    if (!complex) {
      return reply.status(404).send({ error: 'Complex not found' });
    }

    return complex;
  });

  // Create a new complex (Admin only - for now just authenticated)
  server.post('/', { preHandler: verifyToken }, async (request, reply) => {
    const data = request.body as any;
    const complex = await server.prisma.complex.create({
      data: {
        name: data.name,
        city: data.city,
        zip: data.zip,
        street: data.street,
        country: data.country,
        logo: data.logo || '',
        primary_color: data.primary_color || '#000000',
        secondary_color: data.secondary_color || '#ffffff',
        background: data.background || '#ffffff',
      }
    });
    return complex;
  });
}
