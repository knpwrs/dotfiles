import { Form } from '@base-ui/react/form';
import { Link, createFileRoute } from '@tanstack/react-router';
import { useState } from 'react';

import { AuthShell, attempt } from '#/components/auth-shell';
import { Button, FormField, Notice, TextInput } from '#/components/ui';
import { authClient } from '#/lib/auth-client';

// Also the account setup page (?setup): new users get their first password from the same link.
export const Route = createFileRoute('/forgot-password')({
  validateSearch: (search: Record<string, unknown>): { setup?: boolean } =>
    search.setup ? { setup: true } : {},
  ssr: false,
  component: ForgotPasswordPage,
});

function ForgotPasswordPage() {
  const { setup } = Route.useSearch();
  const [sentTo, setSentTo] = useState<string>();
  const [error, setError] = useState<string>();
  const [pending, setPending] = useState(false);

  return (
    <AuthShell title={setup ? 'Set up your account' : 'Reset your password'}>
      {sentTo ? (
        <div className="mt-4 flex flex-col gap-4">
          <Notice>
            If {sentTo} can have an account, we sent it a link to choose {setup ? 'your' : 'a new'}{' '}
            password.
          </Notice>
          <Link
            to="/sign-in"
            className="text-sm font-medium text-sky-700 hover:underline dark:text-sky-400"
          >
            Back to sign in
          </Link>
        </div>
      ) : (
        <Form
          className="mt-5 flex flex-col gap-4"
          onFormSubmit={async (values) => {
            setPending(true);
            setError(undefined);
            const email = String(values.email ?? '').trim();
            const result = await attempt(() =>
              authClient.requestPasswordReset({
                email,
                redirectTo: `${window.location.origin}/reset-password`,
              }),
            );
            setPending(false);
            if (result.message) setError(result.message);
            else setSentTo(email);
          }}
        >
          {setup && (
            <p className="text-stone-600 dark:text-stone-400">
              Enter your email. If it can have an account, we'll send you a link to choose your
              password.
            </p>
          )}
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
          {error && <Notice tone="error">{error}</Notice>}
          <Button type="submit" disabled={pending}>
            {pending ? 'Sending…' : setup ? 'Email me a link' : 'Email me a reset link'}
          </Button>
        </Form>
      )}
    </AuthShell>
  );
}
