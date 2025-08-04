import { WalletOption } from '../types'
import { useTokenBalance } from '@/hooks/use-token-balance'

interface WalletSelectItemProps {
  wallet: WalletOption
  tokenAddress: string
}

export function WalletSelectItem({ wallet, tokenAddress }: WalletSelectItemProps) {
  // Fetch token balance for this specific token
  const { balance: tokenBalance } = useTokenBalance({
    walletAddress: wallet.address,
    tokenMint: tokenAddress,
    enabled: !!tokenAddress && tokenAddress.length > 0
  })

  return (
    <div className="flex flex-col">
      <div className="flex items-center justify-between">
        <span className="font-medium">{wallet.name}</span>
        <span className="text-xs text-muted-foreground ml-2">
          {wallet.balance} SOL
        </span>
      </div>
      {tokenBalance && (
        <div className="text-xs text-muted-foreground mt-0.5">
          代币余额: {tokenBalance.formattedBalance}
        </div>
      )}
    </div>
  )
}