package com.storeit.features.authentication.service;

import com.storeit.features.authentication.dto.SupabaseAuthErrorBody;
import com.storeit.web.InvalidCredentialsException;
import jakarta.annotation.Nullable;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.ws.rs.WebApplicationException;
import jakarta.ws.rs.core.Response;

@ApplicationScoped
public class SupabaseAuthErrors {

	public InvalidCredentialsException toInvalidCredentials(WebApplicationException exception) {
		return new InvalidCredentialsException(readMessage(exception));
	}

	private String readMessage(WebApplicationException exception) {
		Response response = exception.getResponse();
		if (response == null || !response.hasEntity()) {
			return "Authentication failed";
		}

		try {
			@Nullable
			SupabaseAuthErrorBody body = parseErrorBody(response);
			if (body == null) {
				return "Authentication failed";
			}
			if (body.message() != null && !body.message().isBlank()) {
				return body.message();
			}
			if (body.errorDescription() != null && !body.errorDescription().isBlank()) {
				return body.errorDescription();
			}
		} catch (RuntimeException ignored) {
			// fall through
		}

		return "Authentication failed";
	}

	private @Nullable SupabaseAuthErrorBody parseErrorBody(Response response) {
		response.bufferEntity();
		return response.readEntity(SupabaseAuthErrorBody.class);
	}
}