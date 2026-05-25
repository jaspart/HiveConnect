import { FastifyRequest, FastifyReply } from 'fastify';

export const verifyToken = async (request: FastifyRequest, reply: FastifyReply) => {
  try {
    const authHeader = request.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return reply.status(401).send({ error: 'Unauthorized: Missing token' });
    }

    const idToken = authHeader.split('Bearer ')[1];
    const decodedToken = await request.server.firebase.auth().verifyIdToken(idToken);
    
    // Add the user object to the request for use in routes
    request.user = decodedToken;
  } catch (error) {
    request.server.log.error(error);
    return reply.status(401).send({ error: 'Unauthorized: Invalid token' });
  }
};

// Module augmentation for request user
declare module 'fastify' {
  interface FastifyRequest {
    user: any;
  }
}
