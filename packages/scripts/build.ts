#!/usr/bin/env bun

import { spawnSync } from 'child_process'
import { existsSync } from 'fs'
import { dirname, join } from 'path'
import { fileURLToPath } from 'url'

// 获取目录路径
const __dirname = dirname(fileURLToPath(import.meta.url))
const rootDir = join(__dirname, '../..')

// 包定义
interface Package {
  name: string
  path: string
}

// 要构建的包（按依赖顺序排列）
const packagesToBuild: Package[] = [
  { name: 'SHARED', path: 'packages/shared' },
  { name: 'SDK', path: 'packages/sdk' },
  { name: 'TASK-RUNNER', path: 'packages/task-runner' },
  { name: 'TASK-SCHEDULER', path: 'packages/task-scheduler' },
  { name: 'APP', path: 'packages/app' }
]

// 构建单个包的函数
function buildPackage(packageInfo: Package): boolean {
  const { name, path } = packageInfo
  const fullPath = join(rootDir, path)

  if (!existsSync(fullPath)) {
    console.error(`[${name}] 错误: 目录 ${path} 不存在。`)
    return false
  }

  console.log(`[${name}] 正在构建...`)

  const result = spawnSync('bun', ['run', 'build'], {
    cwd: fullPath,
    shell: true,
    stdio: 'inherit'
  })

  if (result.status === 0) {
    console.log(`[${name}] 构建成功。`)
    return true
  } else {
    console.error(`[${name}] 构建失败，退出码: ${result.status}`)
    return false
  }
}

// 主函数
function main() {
  console.log('🔨 开始按顺序构建所有包...\n')

  let allSuccessful = true

  // 按顺序构建所有包
  for (const pkg of packagesToBuild) {
    const success = buildPackage(pkg)
    if (!success) {
      allSuccessful = false
      console.error(`❌ ${pkg.name} 构建失败，停止构建流程。`)
      process.exit(1)
    }
  }

  if (allSuccessful) {
    console.log('\n✅ 所有包构建成功！')
  }
}

// 执行主函数
main()
