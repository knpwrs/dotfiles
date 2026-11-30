import { createAuthClient } from 'better-auth/react';

// Same origin: talks to the /api/auth route.
export const authClient = createAuthClient();
