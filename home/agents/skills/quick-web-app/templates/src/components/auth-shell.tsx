import { Link } from '@tanstack/react-router';
import type { ReactNode } from 'react';

export function AuthShell({ title, children }: { title: string; children: ReactNode }) {
  return (
    <main className="mx-auto flex min-h-dvh max-w-sm flex-col justify-center px-4 py-10">
      <Link
        to="/"
        className="mb-6 text-sm text-stone-500 hover:text-stone-800 dark:hover:text-stone-300"
      >
        ← Home
      </Link>
      <section className="rounded-2xl border border-stone-200 bg-white p-6 shadow-sm dark:border-stone-800 dark:bg-stone-900/60">
        <h1 className="text-2xl font-semibold">{title}</h1>
        {children}
      </section>
    </main>
  );
}

/** Better Auth's client returns `{ error }`, but network failures throw. Normalizes both. */
export async function attempt<
  T extends { error: { message?: string; status?: number; code?: string } | null },
>(fn: () => Promise<T>): Promise<{ message?: string; status?: number; code?: string }> {
  try {
    const result = await fn();
    if (result.error) {
      return {
        message: result.error.message || 'Something went wrong.',
        status: result.error.status,
        code: result.error.code,
      };
    }
    return {};
  } catch (error) {
    return { message: error instanceof Error ? error.message : 'Something went wrong.' };
  }
}
