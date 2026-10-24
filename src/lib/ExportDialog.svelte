<script lang="ts">
  /**
   * Take the displayed subtree out as markdown, by copy or by file — the
   * reverse of ImportDialog, and shaped like it.
   *
   * The text is shown as well as offered, so what is about to leave can be
   * checked first, and so there is still a way out where neither the
   * clipboard nor downloads work: select it by hand.
   */

  interface Props {
    open: boolean
    /** Snapshotted by the caller when the dialog opens. */
    markdown: string
    /** Without the extension. */
    name: string
    onclose: () => void
  }

  let { open, markdown, name, onclose }: Props = $props()

  let dialog: HTMLDialogElement | undefined = $state()
  let copied = $state(false)
  let copyError = $state<string | null>(null)

  const lines = $derived(
    markdown === '' ? 0 : markdown.trimEnd().split('\n').length,
  )

  /** Something every filesystem accepts, falling back when nothing is left. */
  const filename = $derived(
    `${
      name
        .replace(/[\\/:*?"<>|\u0000-\u001f]+/g, ' ')
        .replace(/\s+/g, ' ')
        .trim()
        .slice(0, 80) || 'outline'
    }.md`,
  )

  $effect(() => {
    const element = dialog
    if (element === undefined) return
    if (open && !element.open) {
      copied = false
      copyError = null
      element.showModal()
    } else if (!open && element.open) {
      element.close()
    }
  })

  async function copy(): Promise<void> {
    try {
      await navigator.clipboard.writeText(markdown)
      copied = true
      copyError = null
    } catch {
      copyError = 'Copying was refused. Select the text and copy it instead.'
    }
  }

  function download(): void {
    const url = URL.createObjectURL(new Blob([markdown], { type: 'text/markdown' }))
    const link = document.createElement('a')
    link.href = url
    link.download = filename
    link.click()
    // After the click has had its chance to start the download.
    setTimeout(() => URL.revokeObjectURL(url), 1000)
  }
</script>

<dialog bind:this={dialog} {onclose} oncancel={onclose}>
  <h2>Export markdown</h2>
  <p class="hint">
    What is on screen, folded items included, as a nested list. Importing it again
    gives back the same outline.
  </p>

  <textarea
    readonly
    wrap="off"
    value={markdown}
    rows="10"
    spellcheck="false"
    aria-label="Exported markdown"></textarea>

  {#if copyError !== null}
    <p class="error" role="alert">{copyError}</p>
  {/if}

  <div class="actions">
    <button type="button" class="ghost" onclick={onclose}>Close</button>
    <button type="button" class="ghost" disabled={lines === 0} onclick={copy}>
      {copied ? 'Copied' : 'Copy'}
    </button>
    <button type="button" class="primary" disabled={lines === 0} onclick={download}>
      Download
    </button>
  </div>
</dialog>

<style>
  /* The same frame as ImportDialog's. */
  dialog {
    width: min(34rem, calc(100vw - 2rem));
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
    margin: 0 0 0.25rem;
    font-size: 1rem;
  }

  .hint {
    margin: 0 0 0.75rem;
    font-size: 0.875rem;
    color: var(--fg-dim);
  }

  textarea {
    display: block;
    width: 100%;
    /* 16px minimum keeps iOS from zooming when the field takes focus. */
    font:
      1rem/1.45 ui-monospace,
      Menlo,
      Consolas,
      monospace;
    padding: 0.5rem;
    color: var(--fg);
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 0.5rem;
    resize: vertical;
    /* Unwrapped, so a long row cannot hide the indentation that carries the
       nesting; it scrolls sideways instead. */
    white-space: pre;
    overflow-x: auto;
  }

  .error {
    margin: 0.5rem 0 0;
    font-size: 0.875rem;
    color: var(--danger);
  }

  .actions {
    display: flex;
    justify-content: flex-end;
    gap: 0.5rem;
    margin-top: 1rem;
  }

  button {
    font: inherit;
    font-size: 0.9375rem;
    min-height: 2.5rem;
    padding-inline: 0.875rem;
    border-radius: 0.5rem;
    border: 1px solid var(--border);
  }

  .ghost {
    color: var(--fg);
    background: var(--surface);
  }

  .primary {
    color: #fff;
    background: var(--accent);
    border-color: transparent;
  }

  button:disabled {
    opacity: 0.45;
  }
</style>
