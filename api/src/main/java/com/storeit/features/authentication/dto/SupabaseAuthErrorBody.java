package com.storeit.features.authentication.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.authentication.contract.AuthJsonFields;

@JsonIgnoreProperties(ignoreUnknown = true)
public record SupabaseAuthErrorBody(@JsonProperty(AuthJsonFields.MESSAGE) String message,
		@JsonProperty(AuthJsonFields.ERROR_DESCRIPTION) String errorDescription) {
}