import nodemailer from 'nodemailer';

// Plain SMTP. Locally this is Mailpit (docker compose); in production, any SMTP provider.
const transport = nodemailer.createTransport({
  host: process.env.SMTP_HOST ?? 'localhost',
  port: Number(process.env.SMTP_PORT ?? 1025),
  secure: process.env.SMTP_SECURE === 'true',
  auth: process.env.SMTP_USER
    ? { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS }
    : undefined,
});

const from = process.env.MAIL_FROM ?? '__APP_NAME__ <__APP_SLUG__@localhost>';

function escapeHtml(s: string) {
  return s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
}

export async function sendLinkEmail(opts: {
  to: string;
  subject: string;
  intro: string;
  linkText: string;
  url: string;
}) {
  const { to, subject, intro, linkText, url } = opts;
  await transport.sendMail({
    from,
    to,
    subject,
    text: `${intro}\n\n${linkText}: ${url}\n\nIf you didn't ask for this, you can ignore this email.`,
    html: `<p>${escapeHtml(intro)}</p>
<p><a href="${escapeHtml(url)}" style="display:inline-block;padding:10px 16px;background:#0369a1;color:#fff;border-radius:8px;text-decoration:none">${escapeHtml(linkText)}</a></p>
<p style="color:#78716c;font-size:13px">If you didn't ask for this, you can ignore this email.</p>`,
  });
}

/** Fire-and-forget so response timing doesn't reveal whether an account exists. */
export function sendInBackground(send: Promise<unknown>) {
  send.catch((error) => console.error('email send failed', error));
}
