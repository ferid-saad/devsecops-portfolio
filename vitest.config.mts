import path from 'node:path';
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vitest/config';

// Étape 57 : tests du frontend Next.js
export default defineConfig({
  plugins: [react()],
  resolve: { alias: { '@': path.resolve(__dirname) } },
  test: { environment: 'jsdom', include: ['tests/**/*.test.tsx'] },
});
