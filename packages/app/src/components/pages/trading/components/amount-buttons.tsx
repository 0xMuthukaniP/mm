import { Button } from '@/components/ui/button'
import { TradingRow } from '../types'

interface AmountButtonsProps {
    row: TradingRow
    onAmountClick: (rowId: number, amount: string, mode: 'buy' | 'sell') => void
}

export function AmountButtons({ row, onAmountClick }: AmountButtonsProps) {
    if (row.mode === 'sell') {
        return (
            <div className="flex gap-1 w-full">
                <Button
                    size="sm"
                    variant={row.amount === '5%' ? 'default' : 'outline'}
                    className="h-6 px-1 text-xs flex-1 min-w-0"
                    onClick={() => onAmountClick(row.id, '5%', 'sell')}
                >
                    5%
                </Button>
                <Button
                    size="sm"
                    variant={row.amount === '10%' ? 'default' : 'outline'}
                    className="h-6 px-1 text-xs flex-1 min-w-0"
                    onClick={() => onAmountClick(row.id, '10%', 'sell')}
                >
                    10%
                </Button>
                <Button
                    size="sm"
                    variant={row.amount === '50%' ? 'default' : 'outline'}
                    className="h-6 px-1 text-xs flex-1 min-w-0"
                    onClick={() => onAmountClick(row.id, '50%', 'sell')}
                >
                    50%
                </Button>
                <Button
                    size="sm"
                    variant={row.amount === '100%' ? 'default' : 'outline'}
                    className="h-6 px-1 text-xs flex-1 min-w-0"
                    onClick={() => onAmountClick(row.id, '100%', 'sell')}
                >
                    100%
                </Button>
            </div>
        )
    }

    return (
        <div className="flex gap-1 w-full">
            <Button
                size="sm"
                variant={row.amount === '1 sol' ? 'default' : 'outline'}
                className="h-6 px-1 text-xs flex-1 min-w-0"
                onClick={() => onAmountClick(row.id, '1 sol', 'buy')}
            >
                1 sol
            </Button>
            <Button
                size="sm"
                variant={row.amount === '5 sol' ? 'default' : 'outline'}
                className="h-6 px-1 text-xs flex-1 min-w-0"
                onClick={() => onAmountClick(row.id, '5 sol', 'buy')}
            >
                5 sol
            </Button>
            <Button
                size="sm"
                variant={row.amount === '10 sol' ? 'default' : 'outline'}
                className="h-6 px-1 text-xs flex-1 min-w-0"
                onClick={() => onAmountClick(row.id, '10 sol', 'buy')}
            >
                10 sol
            </Button>
            <Button
                size="sm"
                variant={row.amount === 'ALL' ? 'default' : 'outline'}
                className="h-6 px-1 text-xs flex-1 min-w-0"
                onClick={() => onAmountClick(row.id, 'ALL', 'buy')}
            >
                全部
            </Button>
        </div>
    )
} 