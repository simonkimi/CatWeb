import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'zh-CN',
  title: 'CatWeb',
  description: '网页采集器文档：站点规则编写与运行时数据流转',
  srcDir: 'src',
  lastUpdated: true,
  themeConfig: {
    nav: [
      { text: '首页', link: '/' },
      { text: '入门', link: '/guide/overview' },
      { text: '解析器', link: '/guide/parsers' },
      { text: '脚本', link: '/guide/scripts/' },
    ],
    sidebar: [
      {
        text: '入门',
        items: [
          { text: '功能与概念', link: '/guide/overview' },
          { text: '页面', link: '/guide/pages' },
          { text: '页面间数据', link: '/guide/data-flow' },
          { text: '请求插值', link: '/guide/interpolation' },
          { text: '镜像组', link: '/guide/mirrors' },
        ],
      },
      {
        text: '解析器',
        items: [
          { text: '解析器如何工作', link: '/guide/parsers' },
          { text: '附加字段', link: '/guide/extras' },
          { text: '字段一览', link: '/guide/selector-reference' },
        ],
      },
      {
        text: '脚本',
        items: [
          { text: '脚本总览', link: '/guide/scripts/' },
          { text: '字段脚本', link: '/guide/scripts/field' },
          { text: '整页脚本', link: '/guide/scripts/page' },
          { text: '结果处理', link: '/guide/scripts/post-process' },
          { text: '脚本函数', link: '/guide/scripts/host-api' },
          { text: '图片转换器', link: '/guide/scripts/image-transformers' },
          { text: '请求与响应处理器', link: '/guide/scripts/processors' },
          { text: '处理器示例', link: '/guide/scripts/processor-examples' },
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
