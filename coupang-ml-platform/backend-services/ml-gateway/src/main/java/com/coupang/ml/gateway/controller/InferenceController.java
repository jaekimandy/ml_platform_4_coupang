package com.coupang.ml.gateway.controller;

import com.coupang.ml.gateway.service.InferenceService;
import com.coupang.ml.gateway.model.InferenceRequest;
import com.coupang.ml.gateway.model.InferenceResponse;
import io.micrometer.core.annotation.Timed;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * Inference Controller - Routes ML inference requests
 * 
 * Supports Coupang's key ML use cases:
 * - Search ranking and recommendation
 * - Ads optimization and ROAS prediction
 * - Real-time personalization
 */
@RestController
@RequestMapping("/api/v1/inference")
public class InferenceController {

    @Autowired
    private InferenceService inferenceService;

    /**
     * Search ranking inference - handles 20M+ weekly search queries
     */
    @PostMapping("/search/ranking")
    @Timed(value = "inference.search.ranking", description = "Search ranking inference time")
    public ResponseEntity<InferenceResponse> searchRanking(@RequestBody InferenceRequest request) {
        // Validate request contains required fields for search ranking
        if (!request.hasRequiredFields("query", "user_id", "products")) {
            return ResponseEntity.badRequest().build();
        }

        InferenceResponse response = inferenceService.invokeSearchRanking(request);
        return ResponseEntity.ok(response);
    }

    /**
     * Ads optimization inference - GMV forecasting and ROAS prediction
     */
    @PostMapping("/ads/optimization")
    @Timed(value = "inference.ads.optimization", description = "Ads optimization inference time")
    public ResponseEntity<InferenceResponse> adsOptimization(@RequestBody InferenceRequest request) {
        if (!request.hasRequiredFields("campaign_id", "budget", "target_audience")) {
            return ResponseEntity.badRequest().build();
        }

        InferenceResponse response = inferenceService.invokeAdsOptimization(request);
        return ResponseEntity.ok(response);
    }

    /**
     * Real-time recommendation - personalized product suggestions
     */
    @PostMapping("/recommendation")
    @Timed(value = "inference.recommendation", description = "Recommendation inference time")
    public ResponseEntity<InferenceResponse> recommendation(@RequestBody InferenceRequest request) {
        if (!request.hasRequiredFields("user_id", "context")) {
            return ResponseEntity.badRequest().build();
        }

        InferenceResponse response = inferenceService.invokeRecommendation(request);
        return ResponseEntity.ok(response);
    }

    /**
     * Batch inference for large-scale processing
     */
    @PostMapping("/batch")
    @Timed(value = "inference.batch", description = "Batch inference time")
    public ResponseEntity<Map<String, Object>> batchInference(@RequestBody Map<String, Object> batchRequest) {
        Map<String, Object> response = inferenceService.invokeBatchInference(batchRequest);
        return ResponseEntity.ok(response);
    }

    /**
     * Health check for inference services
     */
    @GetMapping("/health")
    public ResponseEntity<Map<String, String>> health() {
        Map<String, String> status = inferenceService.getHealthStatus();
        return ResponseEntity.ok(status);
    }
}