package com.storeit.api;

import com.storeit.api.contract.ApiRoutes;
import com.storeit.api.dto.HealthResponse;
import jakarta.annotation.security.PermitAll;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;

@Path(ApiRoutes.HEALTH)
@PermitAll
public class HealthEndpoint {

	@GET
	@Produces(MediaType.APPLICATION_JSON)
	public HealthResponse health() {
		return HealthResponse.ok();
	}
}