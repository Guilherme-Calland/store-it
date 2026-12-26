package com.storeit.api.contract;

import com.storeit.features.authentication.contract.AuthRoutes;

public final class ApiRoutes {

	public static final String API_V1 = "/api/v1";
	public static final String AUTH = AuthRoutes.BASE;
	public static final String AUTH_LOGIN = AuthRoutes.LOGIN;
	public static final String AUTH_REGISTER = AuthRoutes.REGISTER;
	public static final String PROFILE = API_V1 + "/profile";
	public static final String HOUSEHOLDS = API_V1 + "/households";
	public static final String HEALTH = "/health";

	private ApiRoutes() {
	}
}