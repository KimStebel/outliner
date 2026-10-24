<script lang="ts">
  /**
   * Which build is running, mainly so that "is the fix live on this phone
   * yet?" has an answer without opening developer tools: the service worker
   * can keep an old version running until the next reload.
   */

  interface Props {
    open: boolean
    onclose: () => void
  }

  let { open, onclose }: Props = $props()

  let dialog: HTMLDialogElement | undefined = $state()

  // A clean build carries its commit's time rather than the clock's (see
  // vite.config.ts), so it is labelled as such rather than passed off as when
  // it was built.
  const timeLabel = __APP_VERSION__.endsWith('-dirty') ? 'Built' : 'Committed'
  const built = new Date(__BUILD_TIME__)
  // In the viewer's own time zone, which is the one they will compare it to.
  const builtLabel = Number.isNaN(built.getTime())
    ? __BUILD_TIME__
    : built.toLocaleString(undefined, {
        dateStyle: 'medium',
        timeStyle: 'short',
      })

  $effect(() => {
    const element = dialog
    if (element === undefined) return
    if (open && !element.open) element.showModal()
    else if (!open && element.open) element.close()
  })
</script>

<dialog bind:this={dialog} {onclose} oncancel={onclose}>
  <h2>Outliner</h2>
  <dl>
    <dt>Version</dt>
    <dd><code>{__APP_VERSION__}</code></dd>
    <dt>{timeLabel}</dt>
    <dd><time datetime={__BUILD_TIME__}>{builtLabel}</time></dd>
  </dl>

  <div class="actions">
    <button type="button" onclick={onclose}>Close</button>
  </div>
</dialog>

<style>
  /* The frame matches ImportDialog's, narrower since there is less to say. */
  dialog {
    width: min(22rem, calc(100vw - 2rem));
    padding: 1rem;
    color: var(--fg);
    background: var(--bg);
    border: 1px solid var(--border);
    border-radius: 0.875rem;
    box-shadow: 0 12px 40px rgb(0 0 0 / 28%);
  }

  dialog::backdrop {
    background: rgb(0 0 0 / 45%);
  }

  h2 {
    margin: 0 0 0.75rem;
    font-size: 1rem;
  }

  dl {
    display: grid;
    grid-template-columns: auto 1fr;
    gap: 0.375rem 1rem;
    margin: 0;
    font-size: 0.875rem;
  }

  dt {
    color: var(--fg-dim);
  }

  dd {
    margin: 0;
  }

  code {
    font-family: ui-monospace, Menlo, Consolas, monospace;
  }

  .actions {
    display: flex;
    justify-content: flex-end;
    margin-top: 1rem;
  }

  button {
    font: inherit;
    font-size: 0.9375rem;
    min-height: 2.5rem;
    padding-inline: 0.875rem;
    color: var(--fg);
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 0.5rem;
  }
</style>
