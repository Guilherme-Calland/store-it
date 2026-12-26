package com.storeit.features.authentication.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.storeit.config.SupabaseSettings;
import com.storeit.features.authentication.client.SupabaseAuthClient;
import com.storeit.features.authentication.contract.SupabaseAuthPaths;
import com.storeit.features.authentication.dto.LoginRequest;
import com.storeit.features.authentication.dto.SupabaseAuthUserResponse;
import com.storeit.features.authentication.dto.SupabaseEmailPasswordBody;
import com.storeit.features.authentication.dto.SupabaseTokenResponse;
import com.storeit.web.BadRequestException;
import com.storeit.web.InvalidCredentialsException;
import jakarta.ws.rs.WebApplicationException;
import jakarta.ws.rs.core.Response;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

	private static final String ANON_KEY = "test-anon";

	@Mock
	SupabaseAuthClient authClient;

	@Mock
	SupabaseSettings supabaseSettings;

	@Test
	void login_returnsSessionWhenSupabaseSucceeds() {
		AuthService authService = authService();
		when(supabaseSettings.anonKey()).thenReturn(ANON_KEY);
		when(authClient.loginWithPassword(eq(SupabaseAuthPaths.GRANT_TYPE_PASSWORD), eq(ANON_KEY),
				any(SupabaseEmailPasswordBody.class)))
				.thenReturn(new SupabaseTokenResponse("access", "refresh",
						new SupabaseAuthUserResponse("user-id", "a@b.com")));

		var session = authService.login(new LoginRequest("a@b.com", "secret"));

		assertEquals("access", session.accessToken());
		assertEquals("user-id", session.userId());
		assertEquals("a@b.com", session.login());
		verify(authClient).loginWithPassword(eq(SupabaseAuthPaths.GRANT_TYPE_PASSWORD), eq(ANON_KEY),
				any(SupabaseEmailPasswordBody.class));
	}

	@Test
	void login_rejectsBlankLogin() {
		AuthService authService = authService();
		BadRequestException thrown = assertThrows(BadRequestException.class,
				() -> authService.login(new LoginRequest("  ", "secret")));
		assertEquals("login and password are required", thrown.getMessage());
	}

	@Test
	void login_mapsSupabaseFailureToInvalidCredentials() {
		SupabaseAuthErrors supabaseAuthErrors = mock(SupabaseAuthErrors.class);
		AuthService service = new AuthService(authClient, supabaseSettings, supabaseAuthErrors);

		when(supabaseSettings.anonKey()).thenReturn(ANON_KEY);
		WebApplicationException failure = new WebApplicationException(
				Response.status(400).entity("{\"message\":\"Invalid login credentials\"}").build());
		when(authClient.loginWithPassword(eq(SupabaseAuthPaths.GRANT_TYPE_PASSWORD), eq(ANON_KEY),
				any(SupabaseEmailPasswordBody.class))).thenThrow(failure);
		when(supabaseAuthErrors.toInvalidCredentials(failure))
				.thenReturn(new InvalidCredentialsException("Invalid login credentials"));

		InvalidCredentialsException thrown = assertThrows(InvalidCredentialsException.class,
				() -> service.login(new LoginRequest("a@b.com", "wrong")));

		assertEquals("Invalid login credentials", thrown.getMessage());
	}

	private AuthService authService() {
		return new AuthService(authClient, supabaseSettings, new SupabaseAuthErrors());
	}
}