import { Form } from '@base-ui/react/form';
import { Link, createFileRoute } from '@tanstack/react-router';
import { useState } from 'react';

import { AuthShell, attempt } from '#/components/auth-shell';
import { Button, FormField, Notice, TextInput } from '#/components/ui';
import { authClient } from '#/lib/auth-client';

export const Route = createFileRoute('/reset-password')({
  validateSearch: (search: Record<string, unknown>): { token?: string; error?: string } => ({
    token: typeof search.token === 'string' ? search.token : undefined,
    error: typeof search.error === 'string' ? search.error : undefined,
  }),
  ssr: false,
  component: ResetPasswordPage,
});

function ResetPasswordPage() {
  const { token, error: linkError } = Route.useSearch();
  const [error, setError] = useState<string>();
  const [pending, setPending] = useState(false);

  if (!token || linkError) {
    return (
      <AuthShell title="Link expired">
        <div className="mt-4 flex flex-col gap-4">
          <Notice tone="error">This reset link is invalid or has expired.</Notice>
          <Link
            to="/forgot-password"
            className="text-sm font-medium text-sky-700 hover:underline dark:text-sky-400"
          >
            Send a new link
          </Link>
        </div>
      </AuthShell>
    );
  }

  return (
    <AuthShell title="Choose a password">
      <Form
        className="mt-5 flex flex-col gap-4"
        onFormSubmit={async (values) => {
          const newPassword = String(values.password ?? '');
          if (newPassword !== String(values.confirm ?? '')) {
            setError("The passwords don't match.");
            return;
          }
          setPending(true);
          setError(undefined);
          const result = await attempt(() => authClient.resetPassword({ newPassword, token }));
          if (result.message) {
            setPending(false);
            setError(result.message);
            return;
          }
          window.location.assign('/sign-in?reset=1');
        }}
      >
        <FormField name="password" label="New password">
          <TextInput type="password" required minLength={8} autoComplete="new-password" />
        </FormField>
        <FormField name="confirm" label="Confirm new password">
          <TextInput type="password" required minLength={8} autoComplete="new-password" />
        </FormField>
        {error && <Notice tone="error">{error}</Notice>}
        <Button type="submit" disabled={pending}>
          {pending ? 'Saving…' : 'Save new password'}
        </Button>
      </Form>
    </AuthShell>
  );
}
