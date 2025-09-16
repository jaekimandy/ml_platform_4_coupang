package com.coupang.ml.gateway.model;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.HashMap;
import java.util.Map;

/**
 * Inference Response Model
 * 
 * Standardized response format for all ML inference results
 * Includes performance metrics and metadata for monitoring
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public class InferenceResponse {

    @JsonProperty("request_id")
    private String requestId;

    @JsonProperty("status")
    private String status; // success, error, timeout

    @JsonProperty("predictions")
    private Object predictions;

    @JsonProperty("metadata")
    private Map<String, Object> metadata;

    @JsonProperty("performance_metrics")
    private PerformanceMetrics performanceMetrics;

    @JsonProperty("model_info")
    private ModelInfo modelInfo;

    @JsonProperty("error_message")
    private String errorMessage;

    // Constructors
    public InferenceResponse() {
        this.metadata = new HashMap<>();
        this.performanceMetrics = new PerformanceMetrics();
        this.status = "success";
    }

    public InferenceResponse(Object predictions) {
        this();
        this.predictions = predictions;
    }

    public InferenceResponse(Map<String, Object> data) {
        this();
        this.predictions = data.get("predictions");
        this.metadata.putAll(data);
    }

    // Static factory methods
    public static InferenceResponse success(Object predictions) {
        InferenceResponse response = new InferenceResponse(predictions);
        response.setStatus("success");
        return response;
    }

    public static InferenceResponse error(String errorMessage) {
        InferenceResponse response = new InferenceResponse();
        response.setStatus("error");
        response.setErrorMessage(errorMessage);
        return response;
    }

    public static InferenceResponse timeout() {
        InferenceResponse response = new InferenceResponse();
        response.setStatus("timeout");
        response.setErrorMessage("Request timed out");
        return response;
    }

    // Nested classes for structured data
    public static class PerformanceMetrics {
        @JsonProperty("latency_ms")
        private Long latencyMs;

        @JsonProperty("throughput_qps")
        private Double throughputQps;

        @JsonProperty("memory_usage_mb")
        private Double memoryUsageMb;

        @JsonProperty("cpu_usage_percent")
        private Double cpuUsagePercent;

        @JsonProperty("cache_hit_rate")
        private Double cacheHitRate;

        // Getters and setters
        public Long getLatencyMs() { return latencyMs; }
        public void setLatencyMs(Long latencyMs) { this.latencyMs = latencyMs; }

        public Double getThroughputQps() { return throughputQps; }
        public void setThroughputQps(Double throughputQps) { this.throughputQps = throughputQps; }

        public Double getMemoryUsageMb() { return memoryUsageMb; }
        public void setMemoryUsageMb(Double memoryUsageMb) { this.memoryUsageMb = memoryUsageMb; }

        public Double getCpuUsagePercent() { return cpuUsagePercent; }
        public void setCpuUsagePercent(Double cpuUsagePercent) { this.cpuUsagePercent = cpuUsagePercent; }

        public Double getCacheHitRate() { return cacheHitRate; }
        public void setCacheHitRate(Double cacheHitRate) { this.cacheHitRate = cacheHitRate; }
    }

    public static class ModelInfo {
        @JsonProperty("model_name")
        private String modelName;

        @JsonProperty("model_version")
        private String modelVersion;

        @JsonProperty("framework")
        private String framework; // tensorflow, pytorch, onnx

        @JsonProperty("deployment_timestamp")
        private Long deploymentTimestamp;

        // Getters and setters
        public String getModelName() { return modelName; }
        public void setModelName(String modelName) { this.modelName = modelName; }

        public String getModelVersion() { return modelVersion; }
        public void setModelVersion(String modelVersion) { this.modelVersion = modelVersion; }

        public String getFramework() { return framework; }
        public void setFramework(String framework) { this.framework = framework; }

        public Long getDeploymentTimestamp() { return deploymentTimestamp; }
        public void setDeploymentTimestamp(Long deploymentTimestamp) { this.deploymentTimestamp = deploymentTimestamp; }
    }

    // Main class getters and setters
    public String getRequestId() {
        return requestId;
    }

    public void setRequestId(String requestId) {
        this.requestId = requestId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Object getPredictions() {
        return predictions;
    }

    public void setPredictions(Object predictions) {
        this.predictions = predictions;
    }

    public Map<String, Object> getMetadata() {
        return metadata;
    }

    public void setMetadata(Map<String, Object> metadata) {
        this.metadata = metadata;
    }

    public PerformanceMetrics getPerformanceMetrics() {
        return performanceMetrics;
    }

    public void setPerformanceMetrics(PerformanceMetrics performanceMetrics) {
        this.performanceMetrics = performanceMetrics;
    }

    public ModelInfo getModelInfo() {
        return modelInfo;
    }

    public void setModelInfo(ModelInfo modelInfo) {
        this.modelInfo = modelInfo;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public void setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
    }

    public boolean isSuccess() {
        return "success".equals(status);
    }

    public boolean isError() {
        return "error".equals(status);
    }

    public boolean isTimeout() {
        return "timeout".equals(status);
    }

    @Override
    public String toString() {
        return "InferenceResponse{" +
                "requestId='" + requestId + '\'' +
                ", status='" + status + '\'' +
                ", errorMessage='" + errorMessage + '\'' +
                '}';
    }
}