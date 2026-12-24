package com.storeit.supabase;

import java.util.UUID;

public final class PostgrestFilter {

	private PostgrestFilter() {
	}

	public static String equals(UUID value) {
		return "eq." + value;
	}
}