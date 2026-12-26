package com.storeit.features.authentication.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.authentication.contract.AuthJsonFields;

public record SupabaseEmailPasswordBody(@JsonProperty(AuthJsonFields.EMAIL) String email,
		@JsonProperty(AuthJsonFields.PASSWORD) String password) {
}