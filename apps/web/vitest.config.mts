import { resolve } from "node:path";
import { defineConfig } from "vitest/config";

export default defineConfig({
  resolve: { alias: { "@": resolve(import.meta.dirname, "src") } },
  test: {
    setupFiles: ["./src/test-setup.ts"],
    // Parallel jsdom workers on Windows can exhaust the interaction timeout.
    maxWorkers: process.platform === "win32" ? 4 : undefined,
  },
});
