import { useMemo, useRef, useState } from 'react';

/** How a page's changes relate to its loaded rows. Define it at module level (it must be stable). */
export interface PendingChangeOps<Row, Change> {
  /** The rows with this change applied (a toggle flipped, a row removed). */
  apply: (rows: readonly Row[], change: Change) => readonly Row[];
  /** Whether loaded rows already show this change. */
  isReflected: (rows: readonly Row[], change: Change) => boolean;
  /** The field a change sets, e.g. `${id}:paid`: changes to one field are judged together. */
  field: (change: Change) => string;
}

type Pending<Change> = { key: number; change: Change; settledAt: number | null };
type Overlay<Change> = { loads: number; changes: Pending<Change>[] };

/** For each field: all its changes, once every one is saved and the rows show the last one. */
function doneKeys<Row, Change>(
  changes: readonly Pending<Change>[],
  rows: readonly Row[],
  ops: PendingChangeOps<Row, Change>,
) {
  const byField = new Map<string, Pending<Change>[]>();
  for (const c of changes) {
    const f = ops.field(c.change);
    byField.set(f, [...(byField.get(f) ?? []), c]);
  }
  const done = new Set<number>();
  for (const group of byField.values()) {
    if (
      group.every((c) => c.settledAt !== null) &&
      ops.isReflected(rows, group[group.length - 1].change)
    ) {
      for (const c of group) done.add(c.key);
    }
  }
  return done;
}

/**
 * Instant feedback for quick toggles without flicker. Changes are laid over the loaded rows in
 * click order (the last click always shows). A saved change stops applying once loaded rows show
 * it, or at the first load after it was saved: router.invalidate() cancels a load already running,
 * so those rows are the truth even if someone else changed the field. A failed save stops showing
 * at once. Not useOptimistic: router.invalidate() resolves a moment before the refreshed rows
 * render, so an optimistic value dropped when it resolves flickers back for a frame.
 *
 * Needs `loaded` to get a new identity on every load (TanStack Router's default; don't turn on
 * structural sharing for these loaders).
 */
export function usePendingChanges<Row, Change>(
  loaded: readonly Row[],
  ops: PendingChangeOps<Row, Change>,
) {
  const [overlay, setOverlay] = useState<Overlay<Change>>({ loads: 0, changes: [] });
  const [seen, setSeen] = useState(loaded);
  if (seen !== loaded) {
    // New loaded rows (adjusting state while rendering): drop what they show, and every change
    // saved before this load.
    setSeen(loaded);
    setOverlay((current) => {
      const loads = current.loads + 1;
      const done = doneKeys(current.changes, loaded, ops);
      return {
        loads,
        changes: current.changes.filter(
          (c) => !done.has(c.key) && (c.settledAt === null || loads - c.settledAt < 1),
        ),
      };
    });
  }
  const rows = useMemo(() => {
    const done = doneKeys(overlay.changes, loaded, ops);
    return overlay.changes
      .filter((c) => !done.has(c.key))
      .reduce<readonly Row[]>((acc, c) => ops.apply(acc, c.change), loaded);
  }, [loaded, overlay, ops]);
  const nextKey = useRef(0);

  /**
   * Shows `change` at once, runs `write` (put it through the page's write queue so writes land in
   * click order), then `refresh` (router.invalidate). Calls `onError` if the write fails; the
   * change then stops showing at once.
   */
  async function track(
    change: Change,
    write: () => Promise<unknown>,
    refresh: () => Promise<unknown>,
    onError: (error: unknown) => void,
  ) {
    const key = nextKey.current++;
    setOverlay((o) => ({ ...o, changes: [...o.changes, { key, change, settledAt: null }] }));
    try {
      await write();
    } catch (error) {
      setOverlay((o) => ({ ...o, changes: o.changes.filter((c) => c.key !== key) }));
      onError(error);
    }
    await refresh();
    setOverlay((o) => ({
      ...o,
      changes: o.changes.map((c) => (c.key === key ? { ...c, settledAt: o.loads } : c)),
    }));
  }

  return { rows, track };
}
