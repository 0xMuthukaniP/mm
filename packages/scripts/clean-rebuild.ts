#!/usr/bin/env bun

import { execSync } from 'child_process'
import { existsSync, rmSync } from 'fs'
import { join } from 'path'
import { fileURLToPath } from 'url'
import { dirname } from 'path'

const __dirname = dirname(fileURLToPath(import.meta.url))
const rootDir = join(__dirname, '../..')

const packages = [
  { name: 'APP', path: 'packages/app' },
  { name: 'SDK', path: 'packages/sdk' },
  { name: 'TASK-RUNNER', path: 'packages/task-runner' },
  { name: 'TASK-SCHEDULER', path: 'packages/task-scheduler' },
  { name: 'SHARED', path: 'packages/shared' }
]

// 要删除的目录
const dirsToDelete = ['dist', 'bin', 'node_modules']

console.log('=== 开始清理构建文件 ===')

// 删除根目录的node_modules
const rootNodeModules = join(rootDir, 'node_modules')
if (existsSync(rootNodeModules)) {
  console.log(`删除根目录 node_modules...`)
  rmSync(rootNodeModules, { recursive: true, force: true })
}

// 删除每个包目录中的构建文件
for (const pkg of packages) {
  const pkgPath = join(rootDir, pkg.path)

  for (const dir of dirsToDelete) {
    const dirPath = join(pkgPath, dir)
    if (existsSync(dirPath)) {
      console.log(`删除 ${pkg.name} 的 ${dir}...`)
      rmSync(dirPath, { recursive: true, force: true })
    }
  }
}

console.log('\n=== 开始重新安装依赖 ===')

// 重新安装依赖
try {
  console.log('在根目录执行 bun install...')
  execSync('bun install', { cwd: rootDir, stdio: 'inherit' })
} catch (error) {
  console.error('安装依赖失败:', error)
  process.exit(1)
}

console.log('\n=== 开始重新构建项目 ===')

// 构建所有包
try {
  console.log('执行 bun run build...')
  execSync('bun run build', { cwd: rootDir, stdio: 'inherit' })
} catch (error) {
  console.error('构建项目失败:', error)
  process.exit(1)
}

console.log('\n=== 清理和重新构建完成 ===')
console.log('现在可以运行 bun run dev 启动开发服务器')
