package com.storeit.features.authentication.contract;

public final class SupabaseAuthPaths {

	public static final String TOKEN = "/auth/v1/token";
	/**
	 * Supabase Auth HTTP path; their API name is {@code signup}, we expose
	 * {@code register}.
	 */
	public static final String REGISTER = "/auth/v1/signup";
	public static final String GRANT_TYPE_PASSWORD = "password";

	private SupabaseAuthPaths() {
	}
}