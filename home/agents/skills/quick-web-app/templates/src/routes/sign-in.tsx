import { Form } from '@base-ui/react/form';
import { Link, createFileRoute, redirect } from '@tanstack/react-router';
import { useState } from 'react';

import { AuthShell, attempt } from '#/components/auth-shell';
import { Button, FormField, Notice, TextInput } from '#/components/ui';
import { authClient } from '#/lib/auth-client';
import { getSessionUser } from '#/lib/session';

const AFTER_SIGN_IN = '/app';

export const Route = createFileRoute('/sign-in')({
  validateSearch: (search: Record<string, unknown>): { reset?: boolean } =>
    search.reset ? { reset: true } : {},
  ssr: false,
  beforeLoad: async () => {
    if (await getSessionUser()) throw redirect({ to: AFTER_SIGN_IN });
  },
  component: SignInPage,
});

function SignInPage() {
  const { reset } = Route.useSearch();
  const [error, setError] = useState<string>();
  const [notice, setNotice] = useState<string | undefined>(
    reset ? 'Your password is set. Sign in with it.' : undefined,
  );
  const [pending, setPending] = useState(false);

  return (
    <AuthShell title="Sign in">
      <Form
        className="mt-5 flex flex-col gap-4"
        onFormSubmit={async (values) => {
          setPending(true);
          setError(undefined);
          setNotice(undefined);
          const result = await attempt(() =>
            authClient.signIn.email({
              email: String(values.email ?? '').trim(),
              password: String(values.password ?? ''),
              callbackURL: `${window.location.origin}${AFTER_SIGN_IN}`,
            }),
          );
          if (result.message) {
            setPending(false);
            setError(
              result.code === 'EMAIL_NOT_VERIFIED'
                ? 'Finish setting up your account first: use “Set up your account” below.'
                : result.message,
            );
            return;
          }
          // Full page load so the signed-in area starts from a clean session.
          window.location.assign(AFTER_SIGN_IN);
        }}
      >
        <FormField name="email" label="Email">
          <TextInput
            type="email"
            required
            autoComplete="email"
            autoCapitalize="none"
            autoCorrect="off"
            spellCheck={false}
          />
        </FormField>
        <FormField name="password" label="Password">
          <TextInput type="password" required minLength={8} autoComplete="current-password" />
        </FormField>
        {notice && <Notice>{notice}</Notice>}
        {error && <Notice tone="error">{error}</Notice>}
        <Button type="submit" disabled={pending}>
          {pending ? 'One moment…' : 'Sign in'}
        </Button>
      </Form>
      <div className="mt-4 flex flex-col items-center gap-2 text-sm text-stone-600 dark:text-stone-400">
        <Link
          to="/forgot-password"
          className="font-medium text-sky-700 hover:underline dark:text-sky-400"
        >
          Forgot password?
        </Link>
        <p>
          New here?{' '}
          <Link
            to="/forgot-password"
            search={{ setup: true }}
            className="font-medium text-sky-700 hover:underline dark:text-sky-400"
          >
            Set up your account
          </Link>
        </p>
      </div>
    </AuthShell>
  );
}
