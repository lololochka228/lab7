const { test, expect } = require('@playwright/test');

test.use({
  // важное: у OpenBMC самоподписанный сертификат
  ignoreHTTPSErrors: true,
  // скриншоты только по запросу в коде
  screenshot: 'off',
});

const OOBMC = process.env.OOBMC_HTTPS || 'https://127.0.0.1:2443';
const USER  = process.env.OOBMC_USER  || 'root';
const PASS  = process.env.OOBMC_PASS  || '0penBmc';

test.describe.configure({ mode: 'serial' });

test('Login page opens and (optionally) login', async ({ page }) => {
  await page.context().setDefaultNavigationTimeout(30000);

  // Попытаемся basic-auth (если поддерживается сборкой)
  try {
    await page.context().setHTTPCredentials({ username: USER, password: PASS });
  } catch {}

  await page.goto(`${OOBMC}/`, { waitUntil: 'domcontentloaded' });
  await page.screenshot({ path: 'reports/webui-open.png' });

  // Если есть форма логина — попробуем ввести учётку
  const loginField = page.locator('input[type="text"], input[name="username"]');
  const passField  = page.locator('input[type="password"]');
  if (await loginField.count() && await passField.count()) {
    await loginField.first().fill(USER);
    await passField.first().fill(PASS);
    await page.keyboard.press('Enter');
    await page.waitForTimeout(2000);
  }

  const title = await page.title();
  expect(title).not.toBe('');
  await page.screenshot({ path: 'reports/webui-after-login.png' });
});
