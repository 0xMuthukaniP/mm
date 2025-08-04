import { WalletOption } from '../types'
import { useTokenBalance } from '@/hooks/use-token-balance'

interface WalletSelectValueProps {
  wallet?: WalletOption
  tokenAddress: string
}

export function WalletSelectValue({ wallet, tokenAddress }: WalletSelectValueProps) {
  // Fetch token balance for this specific token
  const { balance: tokenBalance } = useTokenBalance({
    walletAddress: wallet?.address || '',
    tokenMint: tokenAddress,
    enabled: !!wallet && !!tokenAddress && tokenAddress.length > 0
  })

  if (!wallet) return null

  return (
    <span className="text-xs">
      {wallet.name} 
      <span className="text-muted-foreground ml-1">
        ({wallet.balance} SOL
        {tokenBalance && `, ${tokenBalance.formattedBalance} 代币`})
      </span>
    </span>
  )
}