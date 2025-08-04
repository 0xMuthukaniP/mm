import { createClient } from '@supabase/supabase-js';
import config from '../config';

const supabase = createClient(config.supabase.url, config.supabase.key);

export interface WalletData {
    id: string;
    address: string;
    encrypted_private_key?: string;
    name?: string;
    wallet_group_id: string;
    created_at: string;
    updated_at: string;
}

/**
 * Get wallet data by address
 */
export async function getWalletByAddress(address: string): Promise<WalletData | null> {
    try {
        const { data, error } = await supabase
            .from('wallets')
            .select('*')
            .eq('address', address)
            .single();

        if (error) {
            console.error('Error fetching wallet:', error);
            return null;
        }

        return data;
    } catch (error) {
        console.error('Error in getWalletByAddress:', error);
        return null;
    }
}