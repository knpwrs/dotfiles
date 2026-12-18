import type { Preview } from '@storybook/react-vite';
import { create } from 'storybook/theming';

import '../src/styles.css';

// Stories follow the operating system's light or dark setting (Tailwind's `dark:` variants), but
// docs pages use Storybook's light theme unless told otherwise, which puts dark-mode components
// on a white page. Give docs pages the app's own colors for the same setting: the page
// background, text and borders from src/styles.css and the design language (stone, sky).
// Storybook reads the theme once, so reload the preview when the setting changes (the OS, or
// Playwright's emulateMedia) to keep docs pages and stories in step.
const scheme = window.matchMedia('(prefers-color-scheme: dark)');
scheme.addEventListener('change', () => window.location.reload());
const dark = scheme.matches;
const docsTheme = create(
  dark
    ? {
        base: 'dark',
        appContentBg: '#0c0a09', // stone-950
        appPreviewBg: '#0c0a09',
        appBorderColor: '#292524', // stone-800
        textColor: '#f5f5f4', // stone-100
        textMutedColor: '#a8a29e', // stone-400
        colorSecondary: '#38bdf8', // sky-400
      }
    : {
        base: 'light',
        appContentBg: '#f5f5f4', // stone-100
        appPreviewBg: '#f5f5f4',
        appBorderColor: '#e7e5e4', // stone-200
        textColor: '#1c1917', // stone-900
        textMutedColor: '#57534e', // stone-600
        colorSecondary: '#0369a1', // sky-700
      },
);

const preview: Preview = {
  parameters: {
    layout: 'padded',
    controls: { expanded: true },
    // Fail the a11y panel on violations instead of only listing them.
    a11y: { test: 'error' },
    docs: { theme: docsTheme },
  },
};

export default preview;
