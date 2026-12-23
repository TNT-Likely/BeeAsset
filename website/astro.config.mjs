// BeeAssets official site —— 静态构建，给 Cloudflare Pages 托管。
//
// i18n：默认 en（不带前缀），zh 走 /zh/* 前缀。
// 部署：Cloudflare Pages 关联 repo → build dir = website → command = npm run build → output = website/dist

import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://assets.beejz.com',
  output: 'static',
  i18n: {
    defaultLocale: 'en',
    locales: ['en', 'zh'],
    routing: {
      prefixDefaultLocale: false, // / -> en；/zh/* -> zh
    },
  },
  build: {
    inlineStylesheets: 'auto',
  },
});
