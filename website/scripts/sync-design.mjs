// 把仓库根目录 design/ 的设计稿同步到 website/public/design/，
// 供官网的 /design/ 在线预览使用。
//
// 单一来源是 ../../design/index.html；public/design/ 只是构建产物，不入版本库。
// `pnpm dev` / `pnpm build` 都会先跑这一步。

import { copyFileSync, existsSync, mkdirSync, statSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const src = resolve(here, '../../design/index.html');
const outDir = resolve(here, '../public/design');
const out = resolve(outDir, 'index.html');

if (!existsSync(src)) {
  console.error(`[sync-design] 找不到 ${src}，官网将没有 /design/ 页面。`);
  process.exit(1);
}

mkdirSync(outDir, { recursive: true });
copyFileSync(src, out);

const kb = (statSync(out).size / 1024).toFixed(1);
console.log(`[sync-design] design/index.html → website/public/design/index.html (${kb} KB)`);
