package com.storeit.features.profile.service;

import com.storeit.config.SupabaseSettings;
import com.storeit.features.profile.client.SupabaseProfilesClient;
import com.storeit.features.profile.contract.ProfileJsonFields;
import com.storeit.features.profile.dto.ProfileResponse;
import com.storeit.supabase.PostgrestFilter;
import com.storeit.web.NotFoundException;
import jakarta.enterprise.context.ApplicationScoped;
import java.util.List;
import java.util.UUID;
import org.eclipse.microprofile.rest.client.inject.RestClient;

@ApplicationScoped
public class ProfileService {

	private final SupabaseProfilesClient profilesClient;
	private final SupabaseSettings supabaseSettings;

	public ProfileService(@RestClient SupabaseProfilesClient profilesClient, SupabaseSettings supabaseSettings) {
		this.profilesClient = profilesClient;
		this.supabaseSettings = supabaseSettings;
	}

	public ProfileResponse profileForUser(UUID userId, String authorizationHeader) {
		List<ProfileResponse> rows = profilesClient.list(authorizationHeader, supabaseSettings.anonKey(),
				ProfileJsonFields.SELECT_ME, PostgrestFilter.equals(userId));

		if (rows.isEmpty()) {
			throw new NotFoundException("Profile not found");
		}

		return rows.getFirst();
	}
}