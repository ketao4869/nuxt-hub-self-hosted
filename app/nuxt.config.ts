// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
    modules: [
    '@nuxthub/core',
  ],
  compatibilityDate: '2025-07-15',
  devtools: { enabled: true },
   hub: {
    // 启用所有功能
    database: true,
    blob: true,
    kv: true,
    cache: true,
  },
  nitro: {
    // 存储配置
    storage: {
      // 数据库存储
      db: {
        driver: 'postgres',
      },
      // Blob 存储
      blob: {
        driver: 's3',
      },
      // 键值存储
      kv: {
        driver: 'redis',
      },
      // 缓存存储
      cache: {
        driver: 'redis',
      },
    },
  },
})
