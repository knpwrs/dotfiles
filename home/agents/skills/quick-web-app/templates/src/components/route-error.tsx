import { type ErrorComponentProps, Link, useRouter } from '@tanstack/react-router';
import { useEffect } from 'react';

import { Button } from './ui';

const RETRY_MS = 5_000;

// Server-function error messages that mean "this record doesn't exist"; retrying won't help.
// Add your own (e.g. 'Item not found').
const MISSING = new Set<string>([]);

/**
 * Error screen for the signed-in area. Keeps retrying, so a redeploy or a dropped database
 * connection recovers on its own instead of leaving a dead page that stops updating.
 */
export function RouteError({ error }: ErrorComponentProps) {
  const router = useRouter();
  const message = error instanceof Error ? error.message : 'Something went wrong.';
  const missing = MISSING.has(message);
  useEffect(() => {
    if (missing) return;
    const id = window.setInterval(() => void router.invalidate(), RETRY_MS);
    return () => window.clearInterval(id);
  }, [missing, router]);

  return (
    <div className="mx-auto max-w-5xl px-4 py-6">
      <div className="rounded-2xl border border-stone-200 bg-white p-6 dark:border-stone-800 dark:bg-stone-900">
        <h1 className="text-xl font-semibold">
          {missing ? "This doesn't exist" : "Couldn't load this page"}
        </h1>
        <p className="mt-2 text-stone-600 dark:text-stone-400">
          {missing ? 'Someone may have deleted it.' : `${message} Retrying every few seconds…`}
        </p>
        <div className="mt-4 flex items-center gap-3">
          {!missing && (
            <Button variant="secondary" size="sm" onClick={() => router.invalidate()}>
              Try again now
            </Button>
          )}
          <Link
            to="/app"
            className="text-sm font-medium text-sky-700 hover:underline dark:text-sky-400"
          >
            ← Home
          </Link>
        </div>
      </div>
    </div>
  );
}
