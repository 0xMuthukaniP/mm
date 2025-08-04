'use client'

import { ChartAreaInteractive } from '@/components/dashboard/chart-area-interactive'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { ArrowDown, ArrowUp, DollarSign, TrendingUp, Users, Wallet } from 'lucide-react'

export function DashboardView() {
  return (
    <div className='container px-6 space-y-6'>
      <div className='grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4'>
        <Card>
          <CardContent className='p-6'>
            <div className='flex justify-between items-center'>
              <div>
                <p className='text-sm font-medium text-muted-foreground'>总交易量</p>
                <h3 className='text-2xl font-bold mt-1'>1,942.58 SOL</h3>
                <div className='flex items-center mt-1 text-sm text-green-500'>
                  <ArrowUp className='h-3 w-3 mr-1' />
                  <span>+15.6%</span>
                </div>
              </div>
              <div className='h-12 w-12 rounded-lg bg-primary/20 flex items-center justify-center'>
                <DollarSign className='h-6 w-6 text-primary' />
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className='p-6'>
            <div className='flex justify-between items-center'>
              <div>
                <p className='text-sm font-medium text-muted-foreground'>总持币地址</p>
                <h3 className='text-2xl font-bold mt-1'>4,285</h3>
                <div className='flex items-center mt-1 text-sm text-green-500'>
                  <ArrowUp className='h-3 w-3 mr-1' />
                  <span>+8.3%</span>
                </div>
              </div>
              <div className='h-12 w-12 rounded-lg bg-primary/20 flex items-center justify-center'>
                <Users className='h-6 w-6 text-primary' />
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className='p-6'>
            <div className='flex justify-between items-center'>
              <div>
                <p className='text-sm font-medium text-muted-foreground'>机器人总数</p>
                <h3 className='text-2xl font-bold mt-1'>312</h3>
                <div className='flex items-center mt-1 text-sm text-green-500'>
                  <ArrowUp className='h-3 w-3 mr-1' />
                  <span>+2.4%</span>
                </div>
              </div>
              <div className='h-12 w-12 rounded-lg bg-primary/20 flex items-center justify-center'>
                <Wallet className='h-6 w-6 text-primary' />
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardContent className='p-6'>
            <div className='flex justify-between items-center'>
              <div>
                <p className='text-sm font-medium text-muted-foreground'>交易成功率</p>
                <h3 className='text-2xl font-bold mt-1'>98.7%</h3>
                <div className='flex items-center mt-1 text-sm text-red-500'>
                  <ArrowDown className='h-3 w-3 mr-1' />
                  <span>-0.3%</span>
                </div>
              </div>
              <div className='h-12 w-12 rounded-lg bg-primary/20 flex items-center justify-center'>
                <TrendingUp className='h-6 w-6 text-primary' />
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      <div className='grid grid-cols-1 gap-6'>
        <Card>
          <CardHeader>
            <CardTitle>代币交易趋势</CardTitle>
            <CardDescription>过去30天交易量及价格变化</CardDescription>
          </CardHeader>
          <CardContent>
            <ChartAreaInteractive />
          </CardContent>
        </Card>
      </div>

      <div className='grid grid-cols-1 md:grid-cols-2 gap-6'>
        <Card>
          <CardHeader>
            <CardTitle>代币持有分布</CardTitle>
            <CardDescription>按钱包分组划分</CardDescription>
          </CardHeader>
          <CardContent>
            <div className='space-y-4'>
              <div className='flex items-center justify-between'>
                <div className='flex items-center'>
                  <div className='w-3 h-3 rounded-full bg-primary mr-2'></div>
                  <span>开发组 (DEV)</span>
                </div>
                <span className='font-medium'>35.8%</span>
              </div>
              <div className='flex items-center justify-between'>
                <div className='flex items-center'>
                  <div className='w-3 h-3 rounded-full bg-chart-2 mr-2'></div>
                  <span>交易组 (TR)</span>
                </div>
                <span className='font-medium'>28.4%</span>
              </div>
              <div className='flex items-center justify-between'>
                <div className='flex items-center'>
                  <div className='w-3 h-3 rounded-full bg-chart-3 mr-2'></div>
                  <span>营销组 (MK)</span>
                </div>
                <span className='font-medium'>15.2%</span>
              </div>
              <div className='flex items-center justify-between'>
                <div className='flex items-center'>
                  <div className='w-3 h-3 rounded-full bg-chart-4 mr-2'></div>
                  <span>流动性组 (LQ)</span>
                </div>
                <span className='font-medium'>12.5%</span>
              </div>
              <div className='flex items-center justify-between'>
                <div className='flex items-center'>
                  <div className='w-3 h-3 rounded-full bg-chart-5 mr-2'></div>
                  <span>其他持有者</span>
                </div>
                <span className='font-medium'>8.1%</span>
              </div>
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>近期交易活动</CardTitle>
            <CardDescription>最近的系统交易记录</CardDescription>
          </CardHeader>
          <CardContent>
            <div className='space-y-4'>
              {[
                {
                  type: '买入',
                  token: 'DUST',
                  amount: '12.5',
                  price: '0.052',
                  time: '10:32:45',
                  status: 'success'
                },
                {
                  type: '卖出',
                  token: 'DUST',
                  amount: '8.3',
                  price: '0.054',
                  time: '09:45:21',
                  status: 'success'
                },
                {
                  type: '买入',
                  token: 'RAY',
                  amount: '25.0',
                  price: '1.82',
                  time: '09:32:18',
                  status: 'success'
                },
                {
                  type: '转账',
                  token: 'SOL',
                  amount: '1.5',
                  price: '148.2',
                  time: '08:55:36',
                  status: 'success'
                },
                {
                  type: '买入',
                  token: 'DUST',
                  amount: '15.0',
                  price: '0.051',
                  time: '08:22:15',
                  status: 'failed'
                }
              ].map((tx, i) => (
                <div
                  key={i}
                  className='flex items-center justify-between p-2 rounded hover:bg-muted/50'
                >
                  <div className='flex items-center'>
                    <div
                      className={`w-2 h-2 rounded-full mr-2 ${
                        tx.type === '买入'
                          ? 'bg-green-500'
                          : tx.type === '卖出'
                          ? 'bg-red-500'
                          : 'bg-blue-500'
                      }`}
                    ></div>
                    <div>
                      <div className='text-sm font-medium'>
                        {tx.type} {tx.token}
                      </div>
                      <div className='text-xs text-muted-foreground'>{tx.time}</div>
                    </div>
                  </div>
                  <div className='text-right'>
                    <div className='text-sm font-medium'>
                      {tx.amount} @ {tx.price}
                    </div>
                    <div
                      className={`text-xs ${
                        tx.status === 'success' ? 'text-green-500' : 'text-red-500'
                      }`}
                    >
                      {tx.status === 'success' ? '成功' : '失败'}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}
