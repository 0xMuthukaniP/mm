# 新增功能使用说明

本文档介绍了 Market Maker 系统新增的三个重要功能：

## 1. 增强的 Token Release 功能

### 新增特性：

- **Sniper 钱包支持**：可以配置多个 sniper 钱包，在 token 创建后自动购买
- **分离的购买金额**：dev wallet 和 sniper wallet 可以设置不同的购买金额
- **环境检测**：自动检测 devnet/mainnet 环境，在 devnet 环境下禁用 Jito
- **Jito Bundle 支持**：在 mainnet 环境下可选择使用 Jito bundle 发送交易

### 配置示例：

```json
{
  "create_token_params": {
    "name": "Test Token",
    "symbol": "TEST",
    "description": "Test token description",
    "image": "https://example.com/image.png",
    "initialSolInPool": 1.0
  },
  "priority_fee_config": {
    "priorityFee": {
      "microLamports": 100000
    },
    "jitoConfig": {
      "tipLamports": 1000000,
      "useJito": true
    }
  },
  "dev_wallet_address": "Dev钱包地址",
  "dev_amount": 0.5,
  "sniper_wallet_addresses": ["sniper1地址", "sniper2地址"],
  "sniper_amount": 0.1,
  "slippage": 0.01,
  "environment": "mainnet"
}
```

## 2. 批量转账功能 (batch-transfer)

### 模式一：分发模式 (distribute)

将一个钱包中的 token 随机分配给多个钱包。

```json
{
  "mode": "distribute",
  "source_wallet_address": "源钱包地址",
  "target_wallet_tag": "目标钱包组标签",
  "token_mint_address": "token地址",
  "total_amount": 1000000,
  "min_amount_per_wallet": 1000,
  "max_amount_per_wallet": 50000,
  "randomize_amounts": true
}
```

### 模式二：收集模式 (collect)

将多个钱包中的某个 token 全部转移到指定钱包。

```json
{
  "mode": "collect",
  "source_wallet_tag": "源钱包组标签",
  "target_wallet_address": "目标钱包地址",
  "token_mint_address": "token地址"
}
```

### 钱包组标签

批量转账功能使用钱包组的`name`字段作为标签。在数据库中：

1. 钱包组表(`wallet_groups`)的`name`字段作为标签
2. 通过标签查找对应组 ID，再获取该组下的所有钱包

## 3. Pump AMM Swap 功能 (pump-amm-swap)

使用 pump-swap-sdk 进行 AMM 池交换，支持更复杂的交易策略。

### 配置示例：

```json
{
  "wallet_address": "交易钱包地址",
  "pool_address": "AMM池地址",
  "from_mint_address": "输入token地址",
  "to_mint_address": "输出token地址",
  "amount": 1000000,
  "amount_type": "input",
  "swap_direction": "buy",
  "slippage": 0.05,
  "use_base_amount": true
}
```

### 参数说明：

- `amount_type`: "input"表示输入金额，"output"表示期望输出金额
- `swap_direction`: "buy"=quoteToBase, "sell"=baseToQuote
- `use_base_amount`: true 使用 base token 数量，false 使用 quote token 数量
- `slippage`: 滑点容忍度 (0.05 = 5%)

## 环境配置

### 开发环境 vs 主网环境

- **开发环境** (`devnet`): 自动禁用 Jito bundle，所有交易分开执行
- **主网环境** (`mainnet`): 允许使用 Jito bundle，提高交易成功率和速度

### RPC 配置

确保在 task 的 metadata 中设置正确的 RPC 端点：

```json
{
  "metadata": {
    "rpc_endpoint": "https://api.mainnet-beta.solana.com"
  }
}
```

## 数据库变更

已添加新的任务类型到数据库枚举：

- `batch-transfer`: 批量转账任务
- `pump-amm-swap`: Pump AMM 交换任务

## 错误处理

所有新功能都包含完整的错误处理和日志记录：

- 余额检查
- 交易确认
- 详细的错误信息（中文翻译）
- 任务状态追踪

## 监控和日志

每个功能都提供详细的执行日志：

- 执行进度
- 交易哈希
- 成功/失败统计
- 执行时间统计

## 注意事项

1. **钱包安全**：确保钱包私钥加密存储
2. **网络环境**：根据实际网络选择合适的 RPC 端点
3. **滑点设置**：根据市场条件合理设置滑点
4. **Jito 使用**：仅在 mainnet 环境下使用 Jito bundle
5. **批量操作**：大批量操作时注意网络限制和手续费
