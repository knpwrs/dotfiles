import { Link, Outlet, createFileRoute, redirect } from '@tanstack/react-router';
import { useState } from 'react';

import { attempt } from '#/components/auth-shell';
import { RouteError } from '#/components/route-error';
import { Button, Message } from '#/components/ui';
import { authClient } from '#/lib/auth-client';
import { getSessionUser } from '#/lib/session';

// Signed-in area. Client-rendered; put pages under src/routes/app/. Give each child route with a
// loader `errorComponent: RouteError` too: routes don't inherit their parent's error component.
export const Route = createFileRoute('/app')({
  ssr: false,
  beforeLoad: async () => {
    const user = await getSessionUser();
    if (!user) throw redirect({ to: '/sign-in' });
    return { user };
  },
  component: AppLayout,
  errorComponent: RouteError,
});

function AppLayout() {
  const { user } = Route.useRouteContext();
  const [signOutError, setSignOutError] = useState<string>();

  async function signOut() {
    setSignOutError(undefined);
    const result = await attempt(() => authClient.signOut());
    if (result.message) return setSignOutError(`Couldn't sign out: ${result.message}`);
    window.location.assign('/'); // full page load drops any previous user's state
  }

  return (
    <div className="min-h-dvh print:min-h-0">
      <header className="border-b border-stone-200 bg-white dark:border-stone-800 dark:bg-stone-900 print:hidden">
        <div className="mx-auto flex max-w-5xl items-center justify-between gap-4 px-4 py-3">
          <Link to="/app" className="text-lg font-bold">
            __APP_NAME__
          </Link>
          <div className="flex items-center gap-2 text-sm">
            <span className="hidden text-stone-500 sm:inline">{user.email}</span>
            <Button variant="ghost" size="sm" onClick={signOut}>
              Sign out
            </Button>
          </div>
        </div>
      </header>
      {signOutError && (
        <Message tone="error" className="mx-auto max-w-5xl px-4 pt-4 print:hidden">
          {signOutError}
        </Message>
      )}
      <main className="mx-auto max-w-5xl px-4 py-6 print:max-w-none print:p-0">
        <Outlet />
      </main>
    </div>
  );
}
