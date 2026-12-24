package com.storeit.config;

import io.smallrye.config.ConfigMapping;
import io.smallrye.config.WithName;

@ConfigMapping(prefix = "store-it.supabase")
public interface SupabaseSettings {

	@WithName("url")
	String url();

	@WithName("anon-key")
	String anonKey();
}