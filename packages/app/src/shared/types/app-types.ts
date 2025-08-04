import { LucideIcon } from "lucide-react"

export interface AppCategory {
    id: string
    name: string
    icon: LucideIcon
    color: string
    description: string
    subCategories?: SubAppCategory[]
}

export interface SubAppCategory {
    id: string
    name: string
    description: string
}

export interface IApp {
    id: string
    name: string
    description: string
    categoryId: string
    subCategoryId?: string
    url: string
    isNew?: boolean
    isComingSoon?: boolean
}

// Helper type for tool definition files
export interface AppDefinition {
    category: AppCategory
    tools: IApp[]
}