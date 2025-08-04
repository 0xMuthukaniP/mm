# 交易金额格式修复

## 问题描述

用户在使用自定义输入功能时遇到错误：
```
Invalid buy amount format. Use "X sol" or "ALL"
```

## 根本原因

API验证逻辑要求：
- **买入操作**: 金额必须严格匹配 `"数字 sol"` 格式（如："1.5 sol"）或 `"ALL"`
- **卖出操作**: 金额必须匹配 `"数字%"` 格式（如："50%"）

原有的 `AdvancedAmountSelector` 组件直接使用用户输入作为API参数，没有进行格式标准化。

## 解决方案

### 1. 输入格式化逻辑

在 `AdvancedAmountSelector` 组件中添加了智能格式化：

```typescript
const handleCustomInput = (value: string) => {
  let formattedAmount = value
  
  if (value.trim()) {
    if (row.amountInputMode === 'percentage') {
      // 百分比模式：提取数字，自动添加%
      const numericValue = value.replace(/[^\d.]/g, '')
      if (numericValue) {
        formattedAmount = `${numericValue}%`
      }
    } else {
      // 数量模式：处理特殊情况和格式化
      const cleanValue = value.toLowerCase().trim()
      if (cleanValue === 'all' || cleanValue === '全部') {
        formattedAmount = 'ALL'
      } else {
        const numericValue = value.replace(/[^\d.]/g, '')
        if (numericValue) {
          formattedAmount = `${numericValue} sol`
        }
      }
    }
  }
  
  // 分别保存原始输入和格式化结果
  onUpdateRow(row.id, { 
    customAmount: value,        // 用于显示
    amount: formattedAmount     // 用于API调用
  })
}
```

### 2. 预设选项更新

将预设选项中的"全部"改为"ALL"以匹配API要求：

```typescript
const quantityOptions = [
  '0.1 sol', '0.5 sol', '1 sol', 
  '2 sol', '5 sol', '10 sol', 'ALL'  // 改为大写ALL
]
```

### 3. 用户提示优化

更新输入框占位符，让用户只需输入数字：

```typescript
placeholder={
  row.amountInputMode === 'percentage' 
    ? '输入数字 (如: 15.5)' 
    : '输入数字 (如: 1.5) 或输入 ALL'
}
```

### 4. 调试支持

添加开发环境调试组件 `AmountFormatDebug`，显示：
- 输入模式
- 原始用户输入
- 格式化后的API参数
- 交易类型

## 支持的输入格式

### 百分比模式（卖出）
- 用户输入: `15.5`, `15.5%`, `50`, `100`
- 格式化为: `15.5%`, `15.5%`, `50%`, `100%`

### 数量模式（买入）
- 用户输入: `1.5`, `1.5 sol`, `2`, `all`, `全部`, `ALL`
- 格式化为: `1.5 sol`, `1.5 sol`, `2 sol`, `ALL`, `ALL`, `ALL`

## 兼容性

- ✅ 完全向后兼容现有功能
- ✅ 预设按钮继续正常工作
- ✅ 原有的简化界面不受影响
- ✅ 支持中英文输入（all/全部 → ALL）

## 测试验证

1. **基本功能**: 预设按钮正常工作
2. **自定义输入**: 各种格式输入都能正确格式化
3. **API兼容**: 格式化后的值符合API验证要求
4. **用户体验**: 输入提示清晰，实时格式化反馈

通过这个修复，用户现在可以灵活输入各种格式，系统会自动格式化为API要求的标准格式，消除了格式错误的问题。 
