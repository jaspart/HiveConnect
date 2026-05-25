import fastify from 'fastify';
import { PrismaClient } from '@prisma/client';
import fp from 'fastify-plugin';
import firebasePlugin from './plugins/firebase';
import { verifyToken } from './middleware/auth';
import complexRoutes from './routes/complex';
import amenityRoutes from './routes/amenity';

const prisma = new PrismaClient();

// Handle BigInt serialization
(BigInt.prototype as any).toJSON = function () {
  return this.toString();
};

const prismaPlugin = fp(async (server) => {
  server.decorate('prisma', prisma);
  server.addHook('onClose', async (server) => {
    await server.prisma.$disconnect();
  });
});

const server = fastify({
  logger: true
});

// Register Plugins
server.register(prismaPlugin);
server.register(firebasePlugin);

// Register Routes
server.register(complexRoutes, { prefix: '/api/complexes' });
server.register(amenityRoutes, { prefix: '/api/amenities' });

// Basic health check
server.get('/health', async (request, reply) => {
  return { status: 'ok' };
});

// Sample authenticated route
server.get('/me', { preHandler: verifyToken }, async (request, reply) => {
  const firebaseUser = request.user;
  
  // Find user in PostgreSQL via Prisma
  const dbUser = await server.prisma.user.findUnique({
    where: { email: firebaseUser.email }
  });

  return { firebaseUser, dbUser };
});

const start = async () => {
  try {
    const port = parseInt(process.env.PORT || '3000');
    await server.listen({ port, host: '0.0.0.0' });
    console.log(`Server listening at http://localhost:${port}`);
  } catch (err) {
    server.log.error(err);
    process.exit(1);
  }
};

start();

// Module augmentation for Prisma decorator
declare module 'fastify' {
  interface FastifyInstance {
    prisma: PrismaClient;
  }
}
