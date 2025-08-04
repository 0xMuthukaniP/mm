-- Grant read permissions to anon role for network_settings table
GRANT SELECT ON TABLE public.network_settings TO anon;

-- Also ensure authenticated users have full permissions
GRANT ALL ON TABLE public.network_settings TO authenticated;