import { drizzleAdapter } from '@better-auth/drizzle-adapter';
import { betterAuth } from 'better-auth';
import { APIError, createAuthMiddleware } from 'better-auth/api';
import { tanstackStartCookies } from 'better-auth/tanstack-start';
import { eq } from 'drizzle-orm';

import * as schema from '../db/schema';
import { db } from './db.server';
import { sendInBackground, sendLinkEmail } from './mailer.server';

/** ALLOWED_EMAILS (comma-separated) limits who can have an account. Empty = anyone. */
export function isAllowedEmail(email: string | null | undefined) {
  const allowed = (process.env.ALLOWED_EMAILS ?? '')
    .split(',')
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
  if (allowed.length === 0) return true;
  return !!email && allowed.includes(email.toLowerCase());
}

// Self-hosted Better Auth. Users and sessions live in this app's SQLite database.
export const auth = betterAuth({
  secret: process.env.BETTER_AUTH_SECRET,
  baseURL: process.env.BETTER_AUTH_URL,
  database: drizzleAdapter(db, { provider: 'sqlite', schema }),
  emailAndPassword: {
    enabled: true,
    // No sign-up endpoint. Every password, including the first, is set from an emailed link
    // (the reset flow). Whoever sets it has proved they own the address, so nobody can create a
    // user's account ahead of time with a password of their own (account pre-hijacking).
    disableSignUp: true,
    minPasswordLength: 8,
    // Set by onPasswordReset below; blocks sign-in for accounts that never finished setup.
    requireEmailVerification: true,
    revokeSessionsOnPasswordReset: true,
    sendResetPassword: async ({ user, url }) => {
      const setup = !user.emailVerified;
      sendInBackground(
        sendLinkEmail({
          to: user.email,
          subject: setup ? 'Set up your __APP_NAME__ account' : 'Reset your __APP_NAME__ password',
          intro: setup
            ? 'Choose a password to finish setting up your __APP_NAME__ account.'
            : 'Someone asked to reset the password for your __APP_NAME__ account.',
          linkText: setup ? 'Choose a password' : 'Choose a new password',
          url,
        }),
      );
    },
    // The emailed link proves ownership of the address.
    onPasswordReset: async ({ user }) => {
      if (!user.emailVerified) {
        await db
          .update(schema.user)
          .set({ emailVerified: true })
          .where(eq(schema.user.id, user.id));
      }
    },
  },
  hooks: {
    // Account setup: asking for a password link for an allowed email that has no account yet
    // creates the account (without a password). The link then sets the first password.
    before: createAuthMiddleware(async (ctx) => {
      if (ctx.path !== '/request-password-reset') return;
      const email = String(ctx.body?.email ?? '')
        .trim()
        .toLowerCase();
      if (!isAllowedEmail(email)) return;
      if (await ctx.context.internalAdapter.findUserByEmail(email)) return;
      try {
        await ctx.context.internalAdapter.createUser(
          { email, name: email.split('@')[0], emailVerified: false },
          { method: 'email-password' },
        );
      } catch {
        // A concurrent request created it first; the reset flow continues either way.
      }
    }),
  },
  databaseHooks: {
    user: {
      create: {
        // Only allowed emails get accounts (defense in depth for the hook above).
        before: async (user) => {
          if (!isAllowedEmail(user.email)) {
            throw new APIError('FORBIDDEN', { message: "That email can't have an account." });
          }
        },
      },
    },
  },
  advanced: {
    ipAddress: {
      // Client IPs (for rate limiting) come from X-Forwarded-For. Behind a proxy like
      // Coolify's Traefik, list its address so multi-hop headers can be trusted.
      trustedProxies: process.env.TRUSTED_PROXIES?.split(',')
        .map((s) => s.trim())
        .filter(Boolean),
    },
  },
  plugins: [tanstackStartCookies()], // must be last
});
