import type { Preview } from '@storybook/react-vite';

import '../src/styles.css';

const preview: Preview = {
  parameters: {
    layout: 'padded',
    controls: { expanded: true },
    // Fail the a11y panel on violations instead of only listing them.
    a11y: { test: 'error' },
  },
};

export default preview;
