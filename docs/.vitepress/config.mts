import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'zh-CN',
  title: 'CatWeb',
  description: '网页采集器文档：站点规则编写与运行时数据流转',
  srcDir: 'src',
  lastUpdated: true,
  // 正文里指向仓库其他目录的链接，例如 rust/README.md，不在文档站内
  ignoreDeadLinks: [/\.\.\/rust\/README/],
  themeConfig: {
    nav: [
      { text: '首页', link: '/' },
      { text: '站点运行时', link: '/site-runtime-v7' },
      { text: '网络处理器', link: '/network-processors' },
    ],
    sidebar: [
      {
        text: '站点规则',
        items: [
          { text: '运行时 v7 数据流转', link: '/site-runtime-v7' },
          { text: '请求与响应处理器', link: '/network-processors' },
          { text: '处理器示例与调试', link: '/processor-examples' },
        ],
      },
    ],
    socialLinks: [
      { icon: 'github', link: 'https://github.com/simonkimi/CatWeb' },
    ],
    search: {
      provider: 'local',
      options: {
        translations: {
          button: {
            buttonText: '搜索',
            buttonAriaLabel: '搜索',
          },
          modal: {
            noResultsText: '没有找到结果',
            resetButtonTitle: '清除',
            footer: {
              selectText: '选择',
              navigateText: '切换',
              closeText: '关闭',
            },
          },
        },
      },
    },
    outline: {
      label: '本页目录',
      level: [2, 3],
    },
    docFooter: {
      prev: '上一页',
      next: '下一页',
    },
    lastUpdated: {
      text: '最后更新于',
    },
    darkModeSwitchLabel: '外观',
    lightModeSwitchTitle: '切换到浅色模式',
    darkModeSwitchTitle: '切换到深色模式',
    sidebarMenuLabel: '菜单',
    returnToTopLabel: '回到顶部',
  },
})
