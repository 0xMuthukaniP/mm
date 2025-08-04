export type Json =
    | string
    | number
    | boolean
    | null
    | { [key: string]: Json | undefined }
    | Json[]

export interface Database {
    public: {
        Tables: {
            wallet_groups: {
                Row: {
                    id: string
                    name: string
                    user_id: string
                    created_at: string
                    updated_at: string
                }
                Insert: {
                    id?: string
                    name: string
                    user_id?: string
                    created_at?: string
                    updated_at?: string
                }
                Update: {
                    id?: string
                    name?: string
                    user_id?: string
                    created_at?: string
                    updated_at?: string
                }
            }
            wallets: {
                Row: {
                    id: string
                    address: string
                    name: string | null
                    wallet_group_id: string
                    user_id: string
                    wallet_key_pair_encrypted: Json | null
                    tags: string[]
                    created_at: string
                    updated_at: string
                }
                Insert: {
                    id?: string
                    address: string
                    name?: string | null
                    wallet_group_id: string
                    user_id?: string
                    wallet_key_pair_encrypted?: Json | null
                    tags?: string[]
                    created_at?: string
                    updated_at?: string
                }
                Update: {
                    id?: string
                    address?: string
                    name?: string | null
                    wallet_group_id?: string
                    user_id?: string
                    wallet_key_pair_encrypted?: Json | null
                    tags?: string[]
                    created_at?: string
                    updated_at?: string
                }
            }
            wallet_audit_logs: {
                Row: {
                    id: number
                    wallet_id: string
                    user_id: string
                    operation: string
                    timestamp: string
                    metadata: Json
                }
                Insert: {
                    id?: number
                    wallet_id: string
                    user_id?: string
                    operation: string
                    timestamp?: string
                    metadata?: Json
                }
                Update: {
                    id?: number
                    wallet_id?: string
                    user_id?: string
                    operation?: string
                    timestamp?: string
                    metadata?: Json
                }
            }
            tasks: {
                Row: {
                    id: number
                    created_time: number
                    updated_time: number
                    status: Database['public']['Enums']['task_status']
                    type: Database['public']['Enums']['task_type']
                    priority: number
                    user_id: string
                    wallet_group_id: string | null
                    target_token: string | null
                    metadata: Json
                    progress: number | null
                    result: Json | null
                    error_count: number | null
                    max_retries: number | null
                    estimated_completion_time: number | null
                    dependencies: number[] | null
                    process_info: Json | null
                }
                Insert: {
                    id?: number
                    created_time?: number
                    updated_time?: number
                    status?: Database['public']['Enums']['task_status']
                    type: Database['public']['Enums']['task_type']
                    priority?: number
                    user_id?: string
                    wallet_group_id?: string | null
                    target_token?: string | null
                    metadata?: Json
                    progress?: number | null
                    result?: Json | null
                    error_count?: number | null
                    max_retries?: number | null
                    estimated_completion_time?: number | null
                    dependencies?: number[] | null
                    process_info?: Json | null
                }
                Update: {
                    id?: number
                    created_time?: number
                    updated_time?: number
                    status?: Database['public']['Enums']['task_status']
                    type?: Database['public']['Enums']['task_type']
                    priority?: number
                    user_id?: string
                    wallet_group_id?: string | null
                    target_token?: string | null
                    metadata?: Json
                    progress?: number | null
                    result?: Json | null
                    error_count?: number | null
                    max_retries?: number | null
                    estimated_completion_time?: number | null
                    dependencies?: number[] | null
                    process_info?: Json | null
                }
            }
        }
        Views: {
            [_ in never]: never
        }
        Functions: {
            get_wallet_with_key_pair: {
                Args: {
                    p_wallet_id: string
                }
                Returns: {
                    id: string
                    address: string
                    name: string | null
                    wallet_group_id: string
                    wallet_key_pair_encrypted: Json
                    created_at: string
                    updated_at: string
                }[]
            }
            get_wallets_by_group: {
                Args: {
                    p_wallet_group_id: string
                }
                Returns: {
                    id: string
                    address: string
                    name: string | null
                    wallet_group_id: string
                    has_key_pair: boolean
                    created_at: string
                    updated_at: string
                }[]
            }
            insert_wallet_with_encrypted_key_pair: {
                Args: {
                    p_address: string
                    p_name: string
                    p_wallet_group_id: string
                    p_wallet_key_pair_encrypted: Json
                }
                Returns: string
            }
            update_wallet_key_pair_encrypted: {
                Args: {
                    p_wallet_id: string
                    p_wallet_key_pair_encrypted: Json
                }
                Returns: boolean
            }
            delete_wallet: {
                Args: {
                    p_wallet_id: string
                }
                Returns: boolean
            }
            verify_wallet_ownership: {
                Args: {
                    p_wallet_id: string
                }
                Returns: boolean
            }
        }
        Enums: {
            task_status: 'SUBMITTED' | 'IN_PROGRESS' | 'CANCELLED' | 'ERRORED' | 'SUCCESS'
            task_type: 'token-release' | 'token-snipe' | 'batch-buy' | 'batch-sell' | 'auto-maker' | 'random-trading' | 'address-gen' | 'auto-transfer' | 'sol-transfer' | 'token-transfer' | 'script-execution'
            log_level: 'debug' | 'info' | 'warning' | 'error'
        }
    }
} 