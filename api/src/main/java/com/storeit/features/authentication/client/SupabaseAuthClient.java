package com.storeit.features.authentication.client;

import com.storeit.features.authentication.contract.SupabaseAuthPaths;
import com.storeit.features.authentication.dto.SupabaseEmailPasswordBody;
import com.storeit.features.authentication.dto.SupabaseTokenResponse;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.HeaderParam;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;
import org.eclipse.microprofile.rest.client.inject.RegisterRestClient;

@RegisterRestClient(configKey = "supabase-api")
@Path("")
public interface SupabaseAuthClient {

	@POST
	@Path(SupabaseAuthPaths.TOKEN)
	@Consumes(MediaType.APPLICATION_JSON)
	@Produces(MediaType.APPLICATION_JSON)
	SupabaseTokenResponse loginWithPassword(@QueryParam("grant_type") String grantType,
			@HeaderParam("apikey") String apiKey, SupabaseEmailPasswordBody body);

	@POST
	@Path(SupabaseAuthPaths.REGISTER)
	@Consumes(MediaType.APPLICATION_JSON)
	@Produces(MediaType.APPLICATION_JSON)
	SupabaseTokenResponse register(@HeaderParam("apikey") String apiKey, SupabaseEmailPasswordBody body);
}