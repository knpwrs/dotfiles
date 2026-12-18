import type { StorybookConfig } from '@storybook/react-vite';

// Storybook builds with its own Vite config (.storybook/vite.config.ts): the app's config adds
// the TanStack Start and Nitro plugins, which expect a server entry and break a component build.
const config: StorybookConfig = {
  stories: ['../src/**/*.mdx', '../src/**/*.stories.tsx'],
  addons: ['@storybook/addon-docs', '@storybook/addon-a11y'],
  framework: '@storybook/react-vite',
  core: {
    builder: {
      name: '@storybook/builder-vite',
      options: { viteConfigPath: '.storybook/vite.config.ts' },
    },
    disableTelemetry: true,
    // The dev container listens on 0.0.0.0 (docker-compose.yml publishes it on 127.0.0.1 only);
    // keep host validation on for the names the browser uses.
    allowedHosts: ['localhost', '127.0.0.1'],
  },
};

export default config;
