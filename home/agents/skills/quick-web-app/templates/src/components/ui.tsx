import { Button as BaseButton } from '@base-ui/react/button';
import { Checkbox as BaseCheckbox } from '@base-ui/react/checkbox';
import { Dialog } from '@base-ui/react/dialog';
import { Field } from '@base-ui/react/field';
import { NumberField } from '@base-ui/react/number-field';
import { Radio } from '@base-ui/react/radio';
import { RadioGroup } from '@base-ui/react/radio-group';
import { Select } from '@base-ui/react/select';
import type { ComponentProps, ReactNode } from 'react';

export function cx(...classes: Array<string | false | null | undefined>) {
  return classes.filter(Boolean).join(' ');
}

export const focusRing =
  'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-sky-600 dark:focus-visible:outline-sky-400';

export const inputClass =
  'h-11 w-full rounded-lg border border-stone-300 bg-white px-3 text-base text-stone-900 placeholder:text-stone-400 focus:outline-2 focus:-outline-offset-1 focus:outline-sky-600 data-invalid:border-red-500 dark:border-stone-700 dark:bg-stone-900 dark:text-stone-100 dark:placeholder:text-stone-500 dark:focus:outline-sky-400';

// ---------------------------------------------------------------------------

type ButtonProps = ComponentProps<typeof BaseButton> & {
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost';
  size?: 'md' | 'sm';
};

export function Button({ variant = 'primary', size = 'md', className, ...props }: ButtonProps) {
  return (
    <BaseButton
      focusableWhenDisabled
      {...props}
      className={cx(
        'inline-flex items-center justify-center gap-2 rounded-lg font-medium whitespace-nowrap transition-colors select-none data-disabled:cursor-not-allowed data-disabled:opacity-50',
        focusRing,
        size === 'md' ? 'h-11 px-4 text-base' : 'h-8 px-3 text-sm',
        variant === 'primary' &&
          'bg-sky-700 text-white hover:not-data-disabled:bg-sky-800 dark:bg-sky-500 dark:text-stone-950 dark:hover:not-data-disabled:bg-sky-400',
        variant === 'secondary' &&
          'border border-stone-300 bg-white text-stone-900 hover:not-data-disabled:bg-stone-100 dark:border-stone-700 dark:bg-stone-900 dark:text-stone-100 dark:hover:not-data-disabled:bg-stone-800',
        variant === 'danger' &&
          'border border-red-300 bg-white text-red-700 hover:not-data-disabled:bg-red-50 dark:border-red-900 dark:bg-stone-900 dark:text-red-400 dark:hover:not-data-disabled:bg-red-950',
        variant === 'ghost' &&
          'text-stone-600 hover:not-data-disabled:bg-stone-100 hover:not-data-disabled:text-stone-900 dark:text-stone-400 dark:hover:not-data-disabled:bg-stone-800 dark:hover:not-data-disabled:text-stone-100',
        typeof className === 'string' ? className : undefined,
      )}
    />
  );
}

// ---------------------------------------------------------------------------

export function FormField({
  name,
  label,
  description,
  children,
  className,
}: {
  name: string;
  label: ReactNode;
  description?: ReactNode;
  children: ReactNode;
  className?: string;
}) {
  return (
    <Field.Root name={name} className={cx('flex flex-col gap-1.5', className)}>
      <Field.Label className="text-sm font-semibold text-stone-900 dark:text-stone-100">
        {label}
      </Field.Label>
      {description && (
        <Field.Description className="text-sm text-stone-600 dark:text-stone-400">
          {description}
        </Field.Description>
      )}
      {children}
      <Field.Error className="text-sm text-red-700 dark:text-red-400" />
    </Field.Root>
  );
}

export function TextInput(props: ComponentProps<typeof Field.Control>) {
  return <Field.Control {...props} className={inputClass} />;
}

// ---------------------------------------------------------------------------

const stepper = cx(
  'flex size-11 shrink-0 items-center justify-center border border-stone-300 bg-stone-50 text-stone-700 select-none hover:not-data-disabled:bg-stone-100 active:not-data-disabled:bg-stone-200 data-disabled:opacity-40 dark:border-stone-700 dark:bg-stone-800 dark:text-stone-200 dark:hover:not-data-disabled:bg-stone-700',
  focusRing,
);

export function QuantityInput(
  props: Omit<ComponentProps<typeof NumberField.Root>, 'className'> & { 'aria-label'?: string },
) {
  const { 'aria-label': ariaLabel, ...rest } = props;
  return (
    <NumberField.Root min={0} max={100} step={1} {...rest}>
      <NumberField.Group className="flex">
        <NumberField.Decrement
          className={cx(stepper, 'rounded-l-lg border-r-0')}
          aria-label={ariaLabel ? `Fewer ${ariaLabel.toLowerCase()}` : 'Decrease'}
        >
          <MinusIcon />
        </NumberField.Decrement>
        <NumberField.Input
          aria-label={ariaLabel}
          inputMode="numeric"
          className="h-11 w-20 border border-stone-300 bg-white px-2 text-center text-base text-stone-900 tabular-nums focus:z-1 focus:outline-2 focus:-outline-offset-1 focus:outline-sky-600 dark:border-stone-700 dark:bg-stone-900 dark:text-stone-100 dark:focus:outline-sky-400"
        />
        <NumberField.Increment
          className={cx(stepper, 'rounded-r-lg border-l-0')}
          aria-label={ariaLabel ? `More ${ariaLabel.toLowerCase()}` : 'Increase'}
        >
          <PlusIcon />
        </NumberField.Increment>
      </NumberField.Group>
    </NumberField.Root>
  );
}

// ---------------------------------------------------------------------------

export function ChoiceGroup<T extends string>({
  options,
  ...props
}: Omit<ComponentProps<typeof RadioGroup>, 'className'> & {
  options: ReadonlyArray<{ value: T; label: ReactNode; hint?: ReactNode }>;
}) {
  return (
    <RadioGroup {...props} className="grid gap-2 sm:grid-cols-2">
      {options.map((option) => (
        <label
          key={option.value}
          className="flex cursor-pointer items-center gap-3 rounded-lg border border-stone-300 bg-white px-3 py-3 has-data-checked:border-sky-600 has-data-checked:bg-sky-50 dark:border-stone-700 dark:bg-stone-900 dark:has-data-checked:border-sky-400 dark:has-data-checked:bg-sky-950/40"
        >
          <Radio.Root
            value={option.value}
            className={cx(
              'flex size-5 shrink-0 items-center justify-center rounded-full border border-stone-400 bg-white data-checked:border-sky-700 data-checked:bg-sky-700 dark:border-stone-500 dark:bg-stone-900 dark:data-checked:border-sky-400 dark:data-checked:bg-sky-400',
              focusRing,
            )}
          >
            <Radio.Indicator className="flex before:size-2 before:rounded-full before:bg-white data-unchecked:hidden dark:before:bg-stone-950" />
          </Radio.Root>
          <span className="flex flex-col">
            <span className="text-base text-stone-900 dark:text-stone-100">{option.label}</span>
            {option.hint && (
              <span className="text-sm text-stone-500 dark:text-stone-400">{option.hint}</span>
            )}
          </span>
        </label>
      ))}
    </RadioGroup>
  );
}

// ---------------------------------------------------------------------------

export function Checkbox(props: Omit<ComponentProps<typeof BaseCheckbox.Root>, 'className'>) {
  return (
    <BaseCheckbox.Root
      {...props}
      className={cx(
        'flex size-5 shrink-0 items-center justify-center rounded border border-stone-400 bg-white text-white data-checked:border-sky-700 data-checked:bg-sky-700 data-disabled:opacity-50 dark:border-stone-500 dark:bg-stone-900 dark:text-stone-950 dark:data-checked:border-sky-400 dark:data-checked:bg-sky-400',
        focusRing,
      )}
    >
      <BaseCheckbox.Indicator className="flex data-unchecked:hidden">
        <CheckIcon />
      </BaseCheckbox.Indicator>
    </BaseCheckbox.Root>
  );
}

// ---------------------------------------------------------------------------

/** A centered dialog. Controlled: the caller owns `open`. */
export function Modal({
  open,
  onOpenChange,
  title,
  description,
  children,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: ReactNode;
  description?: ReactNode;
  children: ReactNode;
}) {
  return (
    <Dialog.Root open={open} onOpenChange={(next) => onOpenChange(next)}>
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 min-h-dvh bg-black/30 transition-opacity duration-150 data-ending-style:opacity-0 data-starting-style:opacity-0 supports-[-webkit-touch-callout:none]:absolute dark:bg-black/60" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 max-h-[calc(100dvh-2rem)] w-[34rem] max-w-[calc(100vw-2rem)] -translate-x-1/2 -translate-y-1/2 overflow-y-auto rounded-2xl border border-stone-200 bg-white p-6 text-stone-900 shadow-xl transition-[scale,opacity] duration-150 data-ending-style:scale-95 data-ending-style:opacity-0 data-starting-style:scale-95 data-starting-style:opacity-0 dark:border-stone-800 dark:bg-stone-900 dark:text-stone-100">
          <Dialog.Title className="text-lg font-semibold">{title}</Dialog.Title>
          {description && (
            <Dialog.Description className="mt-1 text-sm text-stone-600 dark:text-stone-400">
              {description}
            </Dialog.Description>
          )}
          <div className="mt-5">{children}</div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}

// ---------------------------------------------------------------------------

/** A single-choice dropdown. Use inside a FormField; its label names the trigger. */
export function SelectInput<T extends string>({
  items,
  value,
  onValueChange,
}: {
  items: ReadonlyArray<{ value: T; label: string }>;
  value: T;
  onValueChange: (value: T) => void;
}) {
  return (
    <Select.Root
      items={items}
      value={value}
      onValueChange={(v) => v != null && onValueChange(v as T)}
    >
      <Select.Trigger
        className={cx(inputClass, 'flex items-center justify-between gap-3 text-left')}
      >
        <Select.Value />
        <Select.Icon className="text-stone-500">
          <ChevronIcon />
        </Select.Icon>
      </Select.Trigger>
      <Select.Portal>
        <Select.Positioner className="z-50 outline-hidden select-none" sideOffset={4}>
          <Select.Popup className="min-w-(--anchor-width) origin-(--transform-origin) rounded-lg border border-stone-200 bg-white py-1 text-stone-900 shadow-lg transition-[scale,opacity] duration-100 data-ending-style:scale-95 data-ending-style:opacity-0 data-starting-style:scale-95 data-starting-style:opacity-0 data-[side=none]:data-starting-style:scale-100 data-[side=none]:data-starting-style:opacity-100 dark:border-stone-700 dark:bg-stone-900 dark:text-stone-100">
            <Select.List className="max-h-(--available-height) overflow-y-auto">
              {items.map((item) => (
                <Select.Item
                  key={item.value}
                  value={item.value}
                  className="grid cursor-default grid-cols-[1rem_1fr] items-center gap-2 py-2 pr-4 pl-3 text-base outline-hidden select-none data-highlighted:bg-sky-50 dark:data-highlighted:bg-sky-950/50"
                >
                  <Select.ItemIndicator className="col-start-1 text-sky-700 dark:text-sky-400">
                    <CheckIcon />
                  </Select.ItemIndicator>
                  <Select.ItemText className="col-start-2">{item.label}</Select.ItemText>
                </Select.Item>
              ))}
            </Select.List>
          </Select.Popup>
        </Select.Positioner>
      </Select.Portal>
    </Select.Root>
  );
}

// ---------------------------------------------------------------------------

/** A tinted banner for page-level news (info) or failures (error). Errors are announced. */
export function Notice({
  tone = 'info',
  children,
}: {
  tone?: 'info' | 'error';
  children: ReactNode;
}) {
  return (
    <p
      role={tone === 'error' ? 'alert' : 'status'}
      className={cx(
        'rounded-lg px-4 py-3 text-sm',
        tone === 'error'
          ? 'bg-red-50 text-red-800 dark:bg-red-950/50 dark:text-red-300'
          : 'bg-sky-50 text-sky-900 dark:bg-sky-950/40 dark:text-sky-200',
      )}
    >
      {children}
    </p>
  );
}

/** A short message next to the control or section it's about. Errors are announced. */
export function Message({
  tone,
  className,
  children,
}: {
  tone: 'error' | 'success' | 'guidance';
  className?: string;
  children: ReactNode;
}) {
  return (
    <div
      role={tone === 'error' ? 'alert' : 'status'}
      className={cx(
        'text-sm',
        tone === 'error' && 'text-red-700 dark:text-red-400',
        tone === 'success' && 'text-emerald-700 dark:text-emerald-400',
        tone === 'guidance' && 'text-amber-800 dark:text-amber-300',
        className,
      )}
    >
      {children}
    </div>
  );
}

// ---------------------------------------------------------------------------

function svgProps(props: ComponentProps<'svg'>): ComponentProps<'svg'> {
  return {
    width: 16,
    height: 16,
    viewBox: '0 0 16 16',
    fill: 'none',
    stroke: 'currentColor',
    strokeWidth: 1.75,
    strokeLinecap: 'round',
    strokeLinejoin: 'round',
    'aria-hidden': true,
    ...props,
  };
}

export function PlusIcon(props: ComponentProps<'svg'>) {
  return (
    <svg {...svgProps(props)}>
      <path d="M2 8h12M8 14V2" />
    </svg>
  );
}

export function MinusIcon(props: ComponentProps<'svg'>) {
  return (
    <svg {...svgProps(props)}>
      <path d="M2 8h12" />
    </svg>
  );
}

export function CheckIcon(props: ComponentProps<'svg'>) {
  return (
    <svg {...svgProps(props)}>
      <path d="m3 8.5 3.5 3.5 6.5-8" />
    </svg>
  );
}

export function ChevronIcon(props: ComponentProps<'svg'>) {
  return (
    <svg {...svgProps(props)}>
      <path d="m4 6 4 4 4-4" />
    </svg>
  );
}

export function PencilIcon(props: ComponentProps<'svg'>) {
  return (
    <svg {...svgProps(props)}>
      <path d="M10.5 2.5a1.4 1.4 0 0 1 2 2L5 12l-3 1 1-3z" />
    </svg>
  );
}
