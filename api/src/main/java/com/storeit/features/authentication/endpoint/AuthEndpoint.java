package com.storeit.features.authentication.endpoint;

import com.storeit.api.contract.ApiRoutes;
import com.storeit.features.authentication.dto.AuthSessionResponse;
import com.storeit.features.authentication.dto.LoginRequest;
import com.storeit.features.authentication.service.AuthService;
import jakarta.annotation.security.PermitAll;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;

@Path(ApiRoutes.AUTH)
@PermitAll
public class AuthEndpoint {

	private final AuthService authService;

	public AuthEndpoint(AuthService authService) {
		this.authService = authService;
	}

	@POST
	@Path("/login")
	@Consumes(MediaType.APPLICATION_JSON)
	@Produces(MediaType.APPLICATION_JSON)
	public AuthSessionResponse login(LoginRequest request) {
		return authService.login(request);
	}

	@POST
	@Path("/register")
	@Consumes(MediaType.APPLICATION_JSON)
	@Produces(MediaType.APPLICATION_JSON)
	public AuthSessionResponse register(LoginRequest request) {
		return authService.register(request);
	}
}