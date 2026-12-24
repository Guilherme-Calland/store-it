package com.storeit.api;

import static io.restassured.RestAssured.given;
import static org.hamcrest.CoreMatchers.is;

import com.storeit.api.contract.ApiRoutes;
import io.quarkus.test.junit.QuarkusTest;
import org.junit.jupiter.api.Test;

@QuarkusTest
class HealthEndpointTest {

	@Test
	void health_isPublicAndReturnsOk() {
		given().when().get(ApiRoutes.HEALTH).then().statusCode(200).body("status", is("ok"));
	}
}