package com.storeit.security;

import io.quarkus.security.AuthenticationFailedException;
import jakarta.enterprise.context.ApplicationScoped;
import java.util.UUID;
import org.eclipse.microprofile.jwt.JsonWebToken;

@ApplicationScoped
public class AuthenticatedUserIds {

	private final JsonWebToken jwt;

	public AuthenticatedUserIds(JsonWebToken jwt) {
		this.jwt = jwt;
	}

	public UUID requireUserId() {
		String subject = jwt.getSubject();
		if (subject == null || subject.isBlank()) {
			throw new AuthenticationFailedException("JWT has no subject");
		}

		try {
			return UUID.fromString(subject);
		} catch (IllegalArgumentException exception) {
			throw new AuthenticationFailedException("JWT subject is not a user id");
		}
	}
}