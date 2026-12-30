import { defineConfig, devices } from '@playwright/test';

// Direcciones configurables: BASE_URL es la app web y API_URL el microservicio.
// Los valores por defecto son los puertos de docker-compose.yml.
const BASE_URL = process.env.BASE_URL ?? 'http://localhost:8092';
const API_URL = process.env.API_URL ?? 'http://localhost:8082';

const informes = '../../informes/playwright';

export default defineConfig({
  testDir: './tests',
  outputDir: `${informes}/resultados`,
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: 0, // una prueba que solo pasa al repetirla es un fallo que hay que ver
  workers: 4,
  timeout: 60_000,
  expect: { timeout: 15_000 },
  reporter: [
    ['list'],
    ['html', { outputFolder: `${informes}/html`, open: 'never' }],
    ['junit', { outputFile: `${informes}/junit.xml` }],
  ],
  use: {
    actionTimeout: 15_000,
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
  },
  metadata: { app: BASE_URL, api: API_URL },
  projects: [
    { name: 'api', testDir: './tests/api', use: { baseURL: API_URL } },
    {
      name: 'chromium',
      testDir: './tests/e2e',
      workers: 1, // varios navegadores grabando a la vez saturan un PC de 8 GB
      use: {
        ...devices['Desktop Chrome'],
        baseURL: BASE_URL,
        apiURL: API_URL,
        // NAVEGADOR=chrome usa el Chrome instalado en vez del Chromium de Playwright.
        channel: process.env.NAVEGADOR,
      },
    },
  ],
});
