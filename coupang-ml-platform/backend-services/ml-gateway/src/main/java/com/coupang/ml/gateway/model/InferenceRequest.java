package com.coupang.ml.gateway.model;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.Map;
import java.util.Arrays;

/**
 * Inference Request Model
 * 
 * Represents incoming ML inference requests from various sources:
 * - Search & Discovery team requests
 * - Ads Growth team requests  
 * - Real-time recommendation requests
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public class InferenceRequest {

    @JsonProperty("request_id")
    private String requestId;

    @JsonProperty("user_id")
    private String userId;

    @JsonProperty("model_name")
    private String modelName;

    @JsonProperty("model_version")
    private String modelVersion;

    @JsonProperty("data")
    private Map<String, Object> data;

    @JsonProperty("metadata")
    private Map<String, Object> metadata;

    @JsonProperty("timeout_ms")
    private Integer timeoutMs = 5000; // Default 5 second timeout

    @JsonProperty("priority")
    private String priority = "normal"; // normal, high, critical

    // Constructors
    public InferenceRequest() {}

    public InferenceRequest(String requestId, String userId, String modelName, Map<String, Object> data) {
        this.requestId = requestId;
        this.userId = userId;
        this.modelName = modelName;
        this.data = data;
    }

    // Validation methods
    public boolean hasRequiredFields(String... requiredFields) {
        if (data == null) {
            return false;
        }
        
        return Arrays.stream(requiredFields)
                    .allMatch(field -> data.containsKey(field) && data.get(field) != null);
    }

    public boolean isHighPriority() {
        return "high".equals(priority) || "critical".equals(priority);
    }

    public boolean isCriticalRequest() {
        return "critical".equals(priority);
    }

    // Getters and Setters
    public String getRequestId() {
        return requestId;
    }

    public void setRequestId(String requestId) {
        this.requestId = requestId;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getModelName() {
        return modelName;
    }

    public void setModelName(String modelName) {
        this.modelName = modelName;
    }

    public String getModelVersion() {
        return modelVersion;
    }

    public void setModelVersion(String modelVersion) {
        this.modelVersion = modelVersion;
    }

    public Map<String, Object> getData() {
        return data;
    }

    public void setData(Map<String, Object> data) {
        this.data = data;
    }

    public Map<String, Object> getMetadata() {
        return metadata;
    }

    public void setMetadata(Map<String, Object> metadata) {
        this.metadata = metadata;
    }

    public Integer getTimeoutMs() {
        return timeoutMs;
    }

    public void setTimeoutMs(Integer timeoutMs) {
        this.timeoutMs = timeoutMs;
    }

    public String getPriority() {
        return priority;
    }

    public void setPriority(String priority) {
        this.priority = priority;
    }

    @Override
    public String toString() {
        return "InferenceRequest{" +
                "requestId='" + requestId + '\'' +
                ", userId='" + userId + '\'' +
                ", modelName='" + modelName + '\'' +
                ", modelVersion='" + modelVersion + '\'' +
                ", priority='" + priority + '\'' +
                ", timeoutMs=" + timeoutMs +
                '}';
    }
}