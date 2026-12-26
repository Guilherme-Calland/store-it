package com.storeit.features.authentication.service;

import com.storeit.config.SupabaseSettings;
import com.storeit.features.authentication.client.SupabaseAuthClient;
import com.storeit.features.authentication.contract.SupabaseAuthPaths;
import com.storeit.features.authentication.dto.AuthSessionResponse;
import com.storeit.features.authentication.dto.LoginRequest;
import com.storeit.features.authentication.dto.SupabaseEmailPasswordBody;
import com.storeit.features.authentication.dto.SupabaseTokenResponse;
import com.storeit.web.BadRequestException;
import com.storeit.web.InvalidCredentialsException;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.ws.rs.WebApplicationException;
import org.eclipse.microprofile.rest.client.inject.RestClient;

@ApplicationScoped
public class AuthService {

	private final SupabaseAuthClient authClient;
	private final SupabaseSettings supabaseSettings;
	private final SupabaseAuthErrors supabaseAuthErrors;

	public AuthService(@RestClient SupabaseAuthClient authClient, SupabaseSettings supabaseSettings,
			SupabaseAuthErrors supabaseAuthErrors) {
		this.authClient = authClient;
		this.supabaseSettings = supabaseSettings;
		this.supabaseAuthErrors = supabaseAuthErrors;
	}

	public AuthSessionResponse login(LoginRequest request) {
		validateRequest(request);
		SupabaseTokenResponse tokenResponse = loginWithPassword(request);
		return sessionFrom(tokenResponse);
	}

	public AuthSessionResponse register(LoginRequest request) {
		validateRequest(request);
		SupabaseTokenResponse tokenResponse = registerWithPassword(request);
		return sessionFrom(tokenResponse);
	}

	private SupabaseTokenResponse loginWithPassword(LoginRequest request) {
		try {
			return authClient.loginWithPassword(SupabaseAuthPaths.GRANT_TYPE_PASSWORD, supabaseSettings.anonKey(),
					toSupabaseBody(request));
		} catch (WebApplicationException exception) {
			throw supabaseAuthErrors.toInvalidCredentials(exception);
		}
	}

	private SupabaseTokenResponse registerWithPassword(LoginRequest request) {
		try {
			return authClient.register(supabaseSettings.anonKey(), toSupabaseBody(request));
		} catch (WebApplicationException exception) {
			throw supabaseAuthErrors.toInvalidCredentials(exception);
		}
	}

	private void validateRequest(LoginRequest request) {
		if (request == null || isBlank(request.login()) || isBlank(request.password())) {
			throw new BadRequestException("login and password are required");
		}
	}

	private SupabaseEmailPasswordBody toSupabaseBody(LoginRequest request) {
		return new SupabaseEmailPasswordBody(request.login().trim(), request.password());
	}

	private AuthSessionResponse sessionFrom(SupabaseTokenResponse tokenResponse) {
		if (tokenResponse == null || isBlank(tokenResponse.accessToken())) {
			throw new InvalidCredentialsException("Register did not return a session. Confirm email may be required.");
		}

		String login = resolveLogin(tokenResponse);
		String userId = tokenResponse.user() != null ? tokenResponse.user().id() : null;

		return new AuthSessionResponse(tokenResponse.accessToken(), tokenResponse.refreshToken(), userId, login);
	}

	private String resolveLogin(SupabaseTokenResponse tokenResponse) {
		if (tokenResponse.user() != null && !isBlank(tokenResponse.user().email())) {
			return tokenResponse.user().email();
		}

		return null;
	}

	private boolean isBlank(String value) {
		return value == null || value.isBlank();
	}
}