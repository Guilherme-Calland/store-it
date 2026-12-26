package com.storeit.features.authentication.dto;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.authentication.contract.AuthJsonFields;

@JsonIgnoreProperties(ignoreUnknown = true)
public record SupabaseTokenResponse(@JsonProperty(AuthJsonFields.ACCESS_TOKEN) String accessToken,
		@JsonProperty(AuthJsonFields.REFRESH_TOKEN) String refreshToken,
		@JsonProperty(AuthJsonFields.USER) SupabaseAuthUserResponse user) {
}