import type { Meta, StoryObj } from '@storybook/react-vite';
import { useState } from 'react';

import {
  Button,
  Checkbox,
  ChoiceGroup,
  FormField,
  Message,
  Modal,
  Notice,
  PencilIcon,
  QuantityInput,
  SelectInput,
  TextInput,
} from './ui';

// The component half of the design language: one story per wrapper in ui.tsx (and per shared
// pattern), in every state screens use. src/design/design-language.mdx shows each of these with
// its usage rules. Add or change a component here and there before a screen uses it.
const meta: Meta = { title: 'Design language/Components' };
export default meta;
type Story = StoryObj;

export const Buttons: Story = {
  render: () => (
    <div className="flex flex-col gap-4">
      {(['primary', 'secondary', 'danger', 'ghost'] as const).map((variant) => (
        <div key={variant} className="flex flex-wrap items-center gap-3">
          <Button variant={variant}>{variant[0].toUpperCase() + variant.slice(1)}</Button>
          <Button variant={variant} size="sm">
            Small
          </Button>
          <Button variant={variant} disabled>
            Disabled
          </Button>
        </div>
      ))}
      <div>
        <Button variant="ghost" size="sm" aria-label="Edit Jane Smith's entry">
          <PencilIcon />
        </Button>
      </div>
    </div>
  ),
};

export const TextFields: Story = {
  render: () => (
    <div className="grid max-w-md gap-4">
      <FormField name="name" label="Name" description="As it should appear on printouts.">
        <TextInput placeholder="Jane Smith" />
      </FormField>
      <FormField name="date" label="Date">
        <TextInput type="date" defaultValue="2026-12-05" />
      </FormField>
      <FormField name="disabled" label="Disabled">
        <TextInput disabled defaultValue="Can't change this" />
      </FormField>
    </div>
  ),
};

export const Quantity: Story = {
  render: function Render() {
    const [value, setValue] = useState<number | null>(2);
    return (
      <FormField name="quantity" label="Quantity">
        <QuantityInput value={value} onValueChange={setValue} aria-label="Quantity" />
      </FormField>
    );
  },
};

export const Choices: Story = {
  render: () => (
    <div className="max-w-xl">
      <ChoiceGroup
        aria-label="Delivery"
        defaultValue="pickup"
        options={[
          { value: 'pickup', label: 'Pick up', hint: 'Collect it yourself' },
          { value: 'delivery', label: 'Delivery', hint: 'We bring it to you' },
        ]}
      />
    </div>
  ),
};

export const Checkboxes: Story = {
  render: () => (
    <div className="flex flex-col gap-3">
      <label className="flex items-center gap-2">
        <Checkbox defaultChecked /> Done
      </label>
      <label className="flex items-center gap-2">
        <Checkbox /> Archived
      </label>
      <label className="flex items-center gap-2 text-stone-500">
        <Checkbox disabled /> Disabled
      </label>
    </div>
  ),
};

export const Select: Story = {
  render: function Render() {
    const [value, setValue] = useState('a');
    return (
      <div className="max-w-xs">
        <FormField name="group" label="Group">
          <SelectInput
            items={[
              { value: 'a', label: 'First group' },
              { value: 'b', label: 'Second group' },
              {
                value: 'c',
                label: 'A very long option label that has to be truncated in the trigger',
              },
            ]}
            value={value}
            onValueChange={setValue}
          />
        </FormField>
      </div>
    );
  },
};

export const Dialog: Story = {
  // In the guide, render in its own frame so the open dialog doesn't cover the docs page.
  parameters: { docs: { story: { inline: false, height: '320px' } } },
  render: function Render() {
    const [open, setOpen] = useState(true);
    return (
      <>
        <Button onClick={() => setOpen(true)}>Open dialog</Button>
        <Modal
          open={open}
          onOpenChange={setOpen}
          title="Edit Jane Smith's entry"
          description="Changes save when you press Save."
        >
          <div className="flex justify-end gap-2">
            <Button variant="ghost" onClick={() => setOpen(false)}>
              Cancel
            </Button>
            <Button onClick={() => setOpen(false)}>Save changes</Button>
          </div>
        </Modal>
      </>
    );
  },
};

export const Surfaces: Story = {
  render: () => (
    <div className="flex max-w-xl flex-col gap-4">
      <section className="rounded-2xl border border-stone-200 bg-white p-5 dark:border-stone-800 dark:bg-stone-900">
        <h2 className="text-lg font-semibold">Section card</h2>
        <p className="mt-1 text-sm text-stone-600 dark:text-stone-400">
          Groups one task: a form, a list, a set of actions.
        </p>
      </section>
      <ul className="divide-y divide-stone-200 overflow-hidden rounded-2xl border border-stone-200 bg-white dark:divide-stone-800 dark:border-stone-800 dark:bg-stone-900">
        <li className="px-5 py-4">List row</li>
        <li className="px-5 py-4">Another row</li>
      </ul>
    </div>
  ),
};

export const Notices: Story = {
  render: () => (
    <div className="flex max-w-xl flex-col gap-3">
      <Notice>Your changes were saved.</Notice>
      <Notice tone="error">Couldn't save the change: That entry no longer exists</Notice>
    </div>
  ),
};

export const Messages: Story = {
  render: () => (
    <div className="flex max-w-md flex-col gap-2">
      <Message tone="error">Pick a date after today</Message>
      <Message tone="success">Saved 12 entries.</Message>
      <Message tone="guidance">Still needed: a name.</Message>
    </div>
  ),
};
