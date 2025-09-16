package com.coupang.ml.gateway;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * ML Gateway Application - API Gateway for Coupang ML Platform
 * 
 * Handles:
 * - Request routing to ML services
 * - Authentication and authorization
 * - Rate limiting and throttling
 * - Request/response logging and metrics
 */
@SpringBootApplication
public class MlGatewayApplication {

    public static void main(String[] args) {
        SpringApplication.run(MlGatewayApplication.class, args);
    }

    @Bean
    public WebMvcConfigurer corsConfigurer() {
        return new WebMvcConfigurer() {
            @Override
            public void addCorsMappings(CorsRegistry registry) {
                registry.addMapping("/api/**")
                        .allowedOrigins("http://localhost:3000")
                        .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                        .allowedHeaders("*");
            }
        };
    }
}