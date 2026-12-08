import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// The project page published on GitHub Pages, separate from the desktop app.
export default defineConfig({
  plugins: [react()],
  // Relative asset URLs, so the page works under /<repository>/.
  base: "./",
});
