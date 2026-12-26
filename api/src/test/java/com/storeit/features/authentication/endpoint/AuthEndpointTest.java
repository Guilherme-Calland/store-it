package com.storeit.features.authentication.endpoint;

import static io.restassured.RestAssured.given;
import static org.hamcrest.CoreMatchers.is;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

import com.storeit.features.authentication.client.SupabaseAuthClient;
import com.storeit.features.authentication.contract.AuthRoutes;
import com.storeit.features.authentication.dto.SupabaseAuthUserResponse;
import com.storeit.features.authentication.dto.SupabaseEmailPasswordBody;
import com.storeit.features.authentication.dto.SupabaseTokenResponse;
import io.quarkus.test.InjectMock;
import io.quarkus.test.junit.QuarkusTest;
import org.eclipse.microprofile.rest.client.inject.RestClient;
import org.junit.jupiter.api.Test;

@QuarkusTest
class AuthEndpointTest {

	@InjectMock
	@RestClient
	SupabaseAuthClient authClient;

	@Test
	void login_returnsSessionJson() {
		when(authClient.signInWithPassword(any(), any(), any(SupabaseEmailPasswordBody.class))).thenReturn(
				new SupabaseTokenResponse("token-abc", null, new SupabaseAuthUserResponse("uuid-1", "user@test.com")));

		given().contentType("application/json").body("""
				{"login":"user@test.com","password":"secret"}
				""").when().post(AuthRoutes.LOGIN).then().statusCode(200).body("accessToken", is("token-abc"))
				.body("userId", is("uuid-1")).body("login", is("user@test.com"));
	}

	@Test
	void login_returns400WhenBodyMissingFields() {
		given().contentType("application/json").body("""
				{"login":""}
				""").when().post(AuthRoutes.LOGIN).then().statusCode(400);
	}
}