import { defineConfig, loadEnv } from 'vite';
import { tanstackStart } from '@tanstack/react-start/plugin/vite';
import viteReact from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
import { nitro } from 'nitro/vite';

export default defineConfig(({ command, mode }) => {
  // In dev, expose .env to server code via process.env. In production the
  // host (Coolify, docker compose) provides real environment variables.
  if (command === 'serve') {
    for (const [key, value] of Object.entries(loadEnv(mode, process.cwd(), ''))) {
      process.env[key] ??= value;
    }
  }

  return {
    resolve: { tsconfigPaths: true },
    plugins: [nitro(), tailwindcss(), tanstackStart(), viteReact()],
  };
});
