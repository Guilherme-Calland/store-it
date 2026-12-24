package com.storeit.features.household.endpoint;

import com.storeit.api.contract.ApiRoutes;
import com.storeit.features.household.dto.HouseholdResponse;
import com.storeit.features.household.service.HouseholdService;
import io.quarkus.security.Authenticated;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.HeaderParam;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import java.util.List;

@Path(ApiRoutes.HOUSEHOLDS)
@Authenticated
public class HouseholdEndpoint {

	private final HouseholdService householdService;

	public HouseholdEndpoint(HouseholdService householdService) {
		this.householdService = householdService;
	}

	@GET
	@Produces(MediaType.APPLICATION_JSON)
	public List<HouseholdResponse> list(@HeaderParam("Authorization") String authorization) {
		return householdService.householdsForMember(authorization);
	}
}