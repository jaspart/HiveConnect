import fp from 'fastify-plugin';
import * as admin from 'firebase-admin';
import { FastifyPluginAsync } from 'fastify';

const firebasePlugin: FastifyPluginAsync = async (server) => {
  // Only initialize if it hasn't been initialized already (useful for testing/hot-reload)
  if (admin.apps.length === 0) {
    admin.initializeApp({
      credential: admin.credential.applicationDefault(), // This will work in Cloud Run
    });
  }

  server.decorate('firebase', admin);
};

export default fp(firebasePlugin);

declare module 'fastify' {
  interface FastifyInstance {
    firebase: typeof admin;
  }
}
