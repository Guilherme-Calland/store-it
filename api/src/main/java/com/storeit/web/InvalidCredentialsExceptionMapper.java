package com.storeit.web;

import com.storeit.web.contract.ApiErrorResponse;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.ext.ExceptionMapper;
import jakarta.ws.rs.ext.Provider;

@Provider
public class InvalidCredentialsExceptionMapper implements ExceptionMapper<InvalidCredentialsException> {

	@Override
	public Response toResponse(InvalidCredentialsException exception) {
		return Response.status(Response.Status.UNAUTHORIZED).entity(new ApiErrorResponse(exception.getMessage()))
				.build();
	}
}