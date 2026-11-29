// Clicks a button and checks: outline traces, glow plays, data-href opens.
// Run: tests/agent/check-button-trace.sh
import { chromium } from "playwright-core";

const CHROMIUM_PATH = process.env.CHROMIUM_PATH ?? "/usr/bin/chromium";
const PAGE_URL = process.argv[2];
const TARGET_URL = "https://example.com";

const browser = await chromium.launch({ executablePath: CHROMIUM_PATH });
const page = await browser.newPage();
await page.goto(PAGE_URL);
await page.evaluate(() => { window.open = (url) => { window.openedUrl = url; }; });
await page.waitForTimeout(1200);
await page.$eval(".link", (button, url) => (button.dataset.href = url), TARGET_URL);

console.log("→ Clicking first button");
await page.click(".link");
await page.waitForSelector(".link.is-tracing");
console.log("  ok: outline tracing");
await page.waitForSelector(".link.is-lit");
console.log("  ok: glow playing");
await page.waitForFunction(() => window.openedUrl, null, { timeout: 3000 });
const openedUrl = await page.evaluate(() => window.openedUrl);

// Regression: after the glow, the entry animation must not replay (button jumped 14px down, invisible)
await page.mouse.move(0, 0);
await page.waitForTimeout(300);
const afterGlow = await page.$eval(".link", (button) => {
  const style = getComputedStyle(button);
  return { transform: style.transform, opacity: style.opacity };
});
await browser.close();

if (openedUrl !== TARGET_URL) throw new Error(`opened ${openedUrl}, expected ${TARGET_URL}`);
console.log("✓ Button opened its link after the animation");
if (afterGlow.opacity !== "1" || !["none", "matrix(1, 0, 0, 1, 0, 0)"].includes(afterGlow.transform)) {
  throw new Error(`button displaced after glow: transform=${afterGlow.transform} opacity=${afterGlow.opacity}`);
}
console.log("✓ Button stays in place after the glow");
