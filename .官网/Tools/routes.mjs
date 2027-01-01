// 导出官网的离线路由和手机控件词典，双击首页无需 fetch。
import assert from 'node:assert/strict'
import { readFileSync, writeFileSync, existsSync } from 'node:fs'
import { resolve } from 'node:path'

const project = resolve(import.meta.dirname, '../..')
const read = path => readFileSync(resolve(project, path), 'utf8')
const languages = ['zh-CN', 'zh-TW', 'bo', 'en', 'ja', 'fr', 'es', 'de', 'ru', 'ko']

function publish(platform, routes, translate) {
  assert.equal(routes.length, new Set(routes.map(item => item.id)).size, '路由存在重复标识')
  const keys = new Set('功能实验室 菜单 更多 搜索 取消 设置 全部展开 全部收缩 点击展开 已展开 数据库 组件速览 当前时间 世界时钟 最近使用 关于 侧滑菜单 悬浮时间 悬浮时间按钮 返回首页时收缩分组 主题切换 跟随系统 白天 黑夜 全部 清空历史 搜索历史 没有匹配的功能 置顶 取消置顶 开始 暂停 重置 确定 删除 保存 添加 用户信息 崩溃日志 返回 点我填充示例数据 修改 数量'.split(' '))
  for (const word of ['搜索功能名','输入关键词，查找 Demo。','清空搜索历史','清空','没有匹配的 Demo','请尝试其他关键词。','清除搜索']) keys.add(word)
  for (const word of ['输入消息','发送到网页','发送给 Flutter','发送到 Unity','回传给 SwiftUI','等待操作','网页仅演示消息流程，不启动原生引擎。']) keys.add(word)
  for (const route of routes) {
    const {id, title, group, source, subtitle, section} = route
    assert.ok(id && title && group, JSON.stringify(route))
    assert.ok(source && !source.startsWith('/') && !source.includes('..') && existsSync(resolve(project, source)), id + ' ' + source)
    for (const value of [title, group, subtitle, section]) if (value) keys.add(value)
  }
  const labels = {}
  for (const key of keys) {
    const values = {}
    for (const lang of languages) {
      const value = translate(key, lang)
      if (value && value !== key) values[lang] = value
    }
    if (Object.keys(values).length) labels[key] = values
  }
  const remote = read('JobsSwiftUIBaseConfigDemo/Demos/Section@实用UI@Sys/Demo@JobsRemoteKits/JobsRemoteKitsDemo.html')
  const page = resolve(project, '.官网/Phone/Remote.html')
  if (process.argv.includes('--check')) assert.equal(remote, read(page), 'JobsRemoteKits 练习需要同步')
  else writeFileSync(page, remote)
  const output = resolve(project, '.官网/Phone/routes.js')
  const code = '// 来源为本仓工程目录。用 node .官网/Tools/routes.mjs 更新。\nwindow.JobsPhoneData = ' +
    JSON.stringify({ platform, routes, labels }, null, 2) + '\n'
  if (process.argv.includes('--check')) assert.ok(read(output) === code, '官网路由需要更新')
  else writeFileSync(output, code)
  console.log(platform, routes.length, 'routes,', Object.keys(labels).length, 'localized labels')
}

import { globSync } from 'node:fs'
const root = 'JobsSwiftUIBaseConfigDemo'
const catalog = root + '/DemoFeature.swift'
const source = read(catalog)
const dictionary = JSON.parse(read(root + '/Resources/AppText.json'))
const mobile = JSON.parse(read(root + '/Demos/Section@数据库/JobsMobileDBDemoView/JobsMobileDBDemo.json'))
function mobileSubtitle(language) {
  const {send, ack} = mobile[language] || mobile.en
  return send + ' · ' + ack
}
const files = globSync(root + '/Demos/**/*.swift', {cwd: project})
const database = source.match(/static let databaseFeatures[^=]+= \[([^\]]+)\]/)[1].match(/\w+/g)
function fields(name) {
  const text = source.split('var ' + name + ':')[1].split('\n    }')[0]
  const map = {}
  for (const [, items, value] of text.matchAll(/case ([.\w, ]+):\s*(?:AppText\.text\()?"([^"]+)"/g)) {
    for (const key of items.match(/\w+/g)) map[key] = value
  }
  return map
}
const titles = fields('title')
const subtitles = fields('subtitle')
const symbols = fields('symbol')
const destinations = source.split('var destination:')[1]
const filesByName = new Map(files.map(file => [file.split('/').pop(), file]))
const routes = [...source.split('var id:')[0].matchAll(/^    case (\w+)(?: = "([^"]+)")?/gm)].map(([, key, raw]) => {
  const name = destinations.match(new RegExp('case \\.' + key + ':\\s*(\\w+)\\('))[1]
  return {
    id: raw || key,
    title: titles[key],
    group: database.includes(key) ? '数据库' : '实用UI@Sys',
    subtitle: key === 'jobsMobileDB' ? mobileSubtitle('zh-Hans') : subtitles[key],
    symbol: symbols[key],
    source: filesByName.get(name + '.swift') || catalog,
    ...(key === 'debugPanel' && {debug: true})
  }
})
// 搜索使用 DemoFeature.allCases 的顺序，首页独立排列分组。
publish('SwiftUI', routes, (key, lang) => {
  const language = {'zh-CN':'zh-Hans', 'zh-TW':'zh-Hant'}[lang] || lang
  if (key === mobileSubtitle('zh-Hans')) return mobileSubtitle(language)
  return dictionary[language]?.[key] ?? dictionary.en?.[key]
})
