import { createMiddleware, createServerFn } from '@tanstack/react-start';
import { getRequestHeaders, setResponseHeader } from '@tanstack/react-start/server';

import { auth } from '#/server/auth.server';

export interface SessionUser {
  id: string;
  email: string;
  name: string;
}

async function readSessionUser(): Promise<SessionUser | null> {
  const session = await auth.api.getSession({ headers: getRequestHeaders() });
  const user = session?.user;
  return user ? { id: user.id, email: user.email, name: user.name } : null;
}

/** Reads the session without throwing, for route guards (`beforeLoad`). */
export const getSessionUser = createServerFn({ method: 'GET' }).handler(async () => {
  setResponseHeader('Cache-Control', 'private, no-store');
  return readSessionUser();
});

/**
 * Guard for server functions: `.middleware([requireUser])`, then `context.user` in the handler.
 * Route guards only hide UI; this is what actually protects data.
 */
export const requireUser = createMiddleware({ type: 'function' }).server(async ({ next }) => {
  const user = await readSessionUser();
  if (!user) throw new Error('Unauthorized');
  return next({ context: { user } });
});
