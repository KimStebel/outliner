/** Baked in at build time by `define` in vite.config.ts. */
declare const __APP_VERSION__: string
/**
 * ISO 8601, in UTC. The commit's time for a clean build, so that rebuilding a
 * commit reproduces it exactly; the actual build time for a `-dirty` one.
 */
declare const __BUILD_TIME__: string
