package com.storeit.features.authentication.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.authentication.contract.AuthJsonFields;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record AuthSessionResponse(@JsonProperty(AuthJsonFields.RESPONSE_ACCESS_TOKEN) String accessToken,
		@JsonProperty(AuthJsonFields.RESPONSE_REFRESH_TOKEN) String refreshToken,
		@JsonProperty(AuthJsonFields.RESPONSE_USER_ID) String userId,
		@JsonProperty(AuthJsonFields.RESPONSE_LOGIN) String login) {
}