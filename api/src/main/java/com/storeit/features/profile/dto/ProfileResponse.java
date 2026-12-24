package com.storeit.features.profile.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.profile.contract.ProfileJsonFields;
import java.time.Instant;
import java.util.UUID;

public record ProfileResponse(@JsonProperty(ProfileJsonFields.ID) UUID id,
		@JsonProperty(ProfileJsonFields.NAME) String name,
		@JsonProperty(ProfileJsonFields.CREATED_AT) Instant createdAt,
		@JsonProperty(ProfileJsonFields.UPDATED_AT) Instant updatedAt) {
}