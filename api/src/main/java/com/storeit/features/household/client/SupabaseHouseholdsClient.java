package com.storeit.features.household.client;

import com.storeit.features.household.dto.HouseholdResponse;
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
@Path(SupabaseRestPaths.REST_V1 + "/households")
public interface SupabaseHouseholdsClient {

	@GET
	@Produces(MediaType.APPLICATION_JSON)
	List<HouseholdResponse> list(@HeaderParam("Authorization") String authorization,
			@HeaderParam("apikey") String apiKey, @QueryParam("select") String select);
}