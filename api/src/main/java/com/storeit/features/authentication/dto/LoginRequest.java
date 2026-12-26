package com.storeit.features.authentication.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.storeit.features.authentication.contract.AuthJsonFields;

public record LoginRequest(@JsonProperty(AuthJsonFields.LOGIN) String login,
		@JsonProperty(AuthJsonFields.PASSWORD) String password) {
}