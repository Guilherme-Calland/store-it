package com.storeit.features.profile.client;

import com.storeit.features.profile.contract.ProfileJsonFields;
import com.storeit.features.profile.dto.ProfileResponse;
import com.storeit.supabase.SupabaseRestPaths;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.HeaderParam;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;
import java.util.List;
import org.eclipse.microprofile.rest.client.inject.RegisterRestClient;

@RegisterRestClient(configKey = "supabase-api")
@Path(SupabaseRestPaths.REST_V1 + "/profiles")
public interface SupabaseProfilesClient {

	@GET
	@Produces(MediaType.APPLICATION_JSON)
	List<ProfileResponse> list(@HeaderParam("Authorization") String authorization, @HeaderParam("apikey") String apiKey,
			@QueryParam("select") String select, @QueryParam(ProfileJsonFields.ID) String idFilter);
}