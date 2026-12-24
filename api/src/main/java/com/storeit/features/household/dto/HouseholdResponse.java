package com.storeit.features.household.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.household.contract.HouseholdJsonFields;
import java.time.Instant;
import java.util.UUID;

public record HouseholdResponse(@JsonProperty(HouseholdJsonFields.ID) UUID id,
		@JsonProperty(HouseholdJsonFields.NAME) String name,
		@JsonProperty(HouseholdJsonFields.CREATED_AT) Instant createdAt,
		@JsonProperty(HouseholdJsonFields.UPDATED_AT) Instant updatedAt) {
}