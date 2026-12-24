package com.storeit.features.household.service;

import com.storeit.config.SupabaseSettings;
import com.storeit.features.household.client.SupabaseHouseholdsClient;
import com.storeit.features.household.contract.HouseholdJsonFields;
import com.storeit.features.household.dto.HouseholdResponse;
import jakarta.enterprise.context.ApplicationScoped;
import java.util.List;
import org.eclipse.microprofile.rest.client.inject.RestClient;

@ApplicationScoped
public class HouseholdService {

	private final SupabaseHouseholdsClient householdsClient;
	private final SupabaseSettings supabaseSettings;

	public HouseholdService(@RestClient SupabaseHouseholdsClient householdsClient, SupabaseSettings supabaseSettings) {
		this.householdsClient = householdsClient;
		this.supabaseSettings = supabaseSettings;
	}

	public List<HouseholdResponse> householdsForMember(String authorizationHeader) {
		return householdsClient.list(authorizationHeader, supabaseSettings.anonKey(), HouseholdJsonFields.SELECT_LIST);
	}
}