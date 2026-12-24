package com.storeit.features.profile.endpoint;

import com.storeit.api.contract.ApiRoutes;
import com.storeit.features.profile.dto.ProfileResponse;
import com.storeit.features.profile.service.ProfileService;
import com.storeit.security.AuthenticatedUserIds;
import io.quarkus.security.Authenticated;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.HeaderParam;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;

@Path(ApiRoutes.PROFILE)
@Authenticated
public class ProfileEndpoint {

	private final ProfileService profileService;
	private final AuthenticatedUserIds authenticatedUserIds;

	public ProfileEndpoint(ProfileService profileService, AuthenticatedUserIds authenticatedUserIds) {
		this.profileService = profileService;
		this.authenticatedUserIds = authenticatedUserIds;
	}

	@GET
	@Produces(MediaType.APPLICATION_JSON)
	public ProfileResponse me(@HeaderParam("Authorization") String authorization) {
		return profileService.profileForUser(authenticatedUserIds.requireUserId(), authorization);
	}
}