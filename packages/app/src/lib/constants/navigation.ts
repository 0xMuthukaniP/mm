import { BiTransferAlt } from '@react-icons/all-files/bi/BiTransferAlt'
import {
  ChartCandlestick,
  HandIcon,
  LayoutDashboard,
  List,
  SettingsIcon,
  Wallet,
  Zap
} from 'lucide-react'
import { ReactNode } from 'react'

export type NavItem = {
  title: string
  url: string
  icon: ReactNode
}

export const navigationRoutes = {
  navOverview: [
    {
      title: '仪表盘',
      url: '/dashboard',
      icon: LayoutDashboard
    },
    {
      title: '任务列表',
      url: '/tasks',
      icon: List
    }
  ],
  navMain: [
    {
      title: 'Pumpfun 发币',
      url: '/release',
      icon: HandIcon
    },
    {
      title: '交易和市值管理',
      url: '/trading',
      icon: ChartCandlestick
    },
    {
      title: '钱包管理',
      url: '/wallet',
      icon: Wallet
    },
    {
      title: '资金分配和转账',
      url: '/transfer',
      icon: BiTransferAlt
    }
  ],
  navBottom: [
    {
      title: '交易加速配置',
      url: '/acceleration',
      icon: Zap
    },
    {
      title: '系统设置',
      url: '/settings',
      icon: SettingsIcon
    }
  ]
}

export const getAllNavItems = (): NavItem[] => {
  return [
    ...navigationRoutes.navOverview,
    ...navigationRoutes.navMain,
    ...navigationRoutes.navBottom
  ]
}

export const getCurrentPageTitle = (pathname: string): string => {
  const allNavItems = getAllNavItems()

  const currentItem = allNavItems.find(item => {
    // Check if the pathname starts with this item's URL
    // This handles nested routes (e.g., /wallet-management/details)
    return pathname === item.url || (pathname.startsWith(item.url) && item.url !== '/')
  })

  return currentItem?.title || '仪表盘'
}
